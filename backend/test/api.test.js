import test from 'node:test';
import assert from 'node:assert/strict';
import { initDatabase } from '../src/db/database.js';
import { createApp } from '../src/app.js';

async function startTestServer(options = {}) {
  const db = initDatabase(':memory:');
  const app = createApp(db, {
    jwt: {
      accessSecret: 'test-access-secret',
      refreshSecret: 'test-refresh-secret',
    },
    ...options,
  });

  const server = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const { port } = server.address();
  const baseUrl = `http://127.0.0.1:${port}`;

  async function api(method, path, { token, body, headers = {} } = {}) {
    const reqHeaders = { ...headers };
    if (token) reqHeaders.Authorization = `Bearer ${token}`;
    if (body !== undefined) reqHeaders['Content-Type'] = 'application/json';

    const res = await fetch(`${baseUrl}${path}`, {
      method,
      headers: reqHeaders,
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });
    const text = await res.text();
    const json = text ? JSON.parse(text) : null;
    return { status: res.status, json };
  }

  async function createAnonUser(alias = 'Senja Tenang') {
    const res = await api('POST', '/api/v1/auth/anonymous', {
      body: {
        alias_name: alias,
        avatar_seed: 'leaf_blue',
        accepted_disclaimer: true,
      },
    });
    assert.equal(res.status, 201);
    return res.json;
  }

  return {
    db,
    api,
    createAnonUser,
    async close() {
      await new Promise((resolve) => server.close(resolve));
      db.close();
    },
  };
}

test('Health & Crisis Resources publik (tanpa auth) + 30 prompt aktif', async () => {
  const ctx = await startTestServer();
  try {
    const health = await ctx.api('GET', '/health');
    assert.equal(health.status, 200);
    assert.equal(health.json.active_prompts, 30);

    const crisis = await ctx.api('GET', '/api/v1/crisis-resources');
    assert.equal(crisis.status, 200);
    assert.ok(crisis.json.disclaimer.includes('bukan layanan diagnosis'));
    assert.equal(crisis.json.resources.length, 3);
  } finally {
    await ctx.close();
  }
});

test('Auth anonim wajib disclaimer, menghasilkan JWT & mendukung refresh', async () => {
  const ctx = await startTestServer();
  try {
    const rejected = await ctx.api('POST', '/api/v1/auth/anonymous', {
      body: { alias_name: 'Awan', accepted_disclaimer: false },
    });
    assert.equal(rejected.status, 400);
    assert.equal(rejected.json.error.code, 'DISCLAIMER_REQUIRED');

    const created = await ctx.createAnonUser('Awan Pagi');
    assert.ok(created.access_token);
    assert.ok(created.refresh_token);

    const refreshed = await ctx.api('POST', '/api/v1/auth/refresh', {
      body: { refresh_token: created.refresh_token },
    });
    assert.equal(refreshed.status, 200);
    assert.ok(refreshed.json.access_token);
  } finally {
    await ctx.close();
  }
});

test('Rotasi 30 Daily Prompts deterministik tanpa duplikat dalam 30 hari berurutan', async () => {
  const ctx = await startTestServer();
  try {
    const user = await ctx.createAnonUser('Pohon Teduh');
    const seenIds = new Set();

    for (let day = 1; day <= 30; day++) {
      const dateStr = `2026-05-${String(day).padStart(2, '0')}`;
      const res = await ctx.api('GET', `/api/v1/prompts/today?local_date=${dateStr}`, {
        token: user.access_token,
      });
      assert.equal(res.status, 200);
      assert.equal(res.json.total_prompts_in_rotation, 30);
      assert.equal(res.json.prompt.options.length, 4);
      seenIds.add(res.json.prompt.id);
    }

    assert.equal(seenIds.size, 30);

    // Hari ke-31 (2026-05-31) berputar kembali ke prompt yang sama dengan hari ke-1 (2026-05-01)
    const day1 = await ctx.api('GET', '/api/v1/prompts/today?local_date=2026-05-01', {
      token: user.access_token,
    });
    const day31 = await ctx.api('GET', '/api/v1/prompts/today?local_date=2026-05-31', {
      token: user.access_token,
    });
    assert.equal(day1.json.prompt.id, day31.json.prompt.id);
  } finally {
    await ctx.close();
  }
});

test('Isolasi Private Journal, Moderasi/Crisis Guard, Rate Limit Wall & Idempotency-Key', async () => {
  const ctx = await startTestServer({ wallDailyLimit: 2 });
  try {
    const alice = await ctx.createAnonUser('Bintang Tenang');
    const bob = await ctx.createAnonUser('Ombak Teduh');

    // 1. Crisis keyword pada Wall of Empathy ditolak (422 CRISIS_WALL_BLOCKED)
    const crisisWall = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Aku rasanya tidak kuat hidup lagi hari ini.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(crisisWall.status, 422);
    assert.equal(crisisWall.json.error.code, 'CRISIS_WALL_BLOCKED');

    // 2. Crisis keyword pada Private Journal tetap disimpan aman + crisis_support_recommended: true
    const crisisPrivate = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      headers: { 'Idempotency-Key': 'req-alice-private-1' },
      body: {
        content: 'Hari ini berat banget, sempat muncul pikiran tidak kuat hidup.',
        visibility: 'private',
        local_date: '2026-05-10',
      },
    });
    assert.equal(crisisPrivate.status, 201);
    assert.equal(crisisPrivate.json.crisis_support_recommended, true);
    const privateId = crisisPrivate.json.reflection.id;

    // 3. Idempotency replay tidak membuat duplikat
    const replay = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      headers: { 'Idempotency-Key': 'req-alice-private-1' },
      body: {
        content: 'Hari ini berat banget, sempat muncul pikiran tidak kuat hidup.',
        visibility: 'private',
        local_date: '2026-05-10',
      },
    });
    assert.equal(replay.status, 200);
    assert.equal(replay.json.idempotent_replay, true);
    assert.equal(replay.json.reflection.id, privateId);

    // 4. Bob tidak bisa mengubah atau menghapus Private Journal milik Alice (403)
    const bobPatch = await ctx.api('PATCH', `/api/v1/reflections/${privateId}/visibility`, {
      token: bob.access_token,
      body: { visibility: 'public_anonymous' },
    });
    assert.equal(bobPatch.status, 403);

    const bobDelete = await ctx.api('DELETE', `/api/v1/reflections/${privateId}`, {
      token: bob.access_token,
    });
    assert.equal(bobDelete.status, 403);

    // 5. PII & Profanity ditolak pada Wall of Empathy (422)
    const piiPost = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Hubungi aku di 081234567890 atau @alice_campus ya.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(piiPost.status, 422);
    assert.equal(piiPost.json.error.code, 'MODERATION_REJECTED');

    const profanityPost = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Tugas kelompok ini bikin kesel banget dasar bangsat.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(profanityPost.status, 422);
    assert.equal(profanityPost.json.error.code, 'MODERATION_REJECTED');

    // 6. Wall Rate Limit: 2 postingan publik sukses, ke-3 ditolak (429), tapi Private tetap bisa
    const pub1 = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Capek banget hari ini, tapi masih bersyukur bisa selesai satu bab.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(pub1.status, 201);

    const pub2 = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Semoga malam ini bisa tidur lebih nyenyak tanpa overthinking.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(pub2.status, 201);

    const pub3 = await ctx.api('POST', '/api/v1/reflections', {
      token: alice.access_token,
      body: {
        content: 'Postingan publik ketiga dalam 24 jam seharusnya dibatasi.',
        visibility: 'public_anonymous',
        local_date: '2026-05-10',
      },
    });
    assert.equal(pub3.status, 429);
    assert.equal(pub3.json.error.code, 'WALL_RATE_LIMIT');
  } finally {
    await ctx.close();
  }
});

test('Wall of Empathy Zero-PII, Reaksi Empati (PUT/DELETE), dan Auto-Hide 3 Pelapor Unik', async () => {
  const ctx = await startTestServer({ reportAutoHideThreshold: 3 });
  try {
    const author = await ctx.createAnonUser('Daun Embun');
    const u1 = await ctx.createAnonUser('Pelapor 1');
    const u2 = await ctx.createAnonUser('Pelapor 2');
    const u3 = await ctx.createAnonUser('Pelapor 3');
    const observer = await ctx.createAnonUser('Pengamat');

    const created = await ctx.api('POST', '/api/v1/reflections', {
      token: author.access_token,
      body: {
        content: 'Hari ini revisi skripsi cukup melelahkan, tapi aku tetap jalan pelan.',
        visibility: 'public_anonymous',
        local_date: '2026-05-12',
      },
    });
    assert.equal(created.status, 201);
    const postId = created.json.reflection.id;

    // Wall tidak boleh mengekspos user_id
    const wallBefore = await ctx.api('GET', '/api/v1/wall', { token: u1.access_token });
    assert.equal(wallBefore.status, 200);
    assert.equal(wallBefore.json.items.length, 1);
    assert.equal('user_id' in wallBefore.json.items[0], false);

    // Reaksi empati PUT (idempotent) & DELETE (undo)
    const react1 = await ctx.api('PUT', `/api/v1/wall/${postId}/reactions/hug`, {
      token: u1.access_token,
    });
    assert.equal(react1.status, 200);
    assert.equal(react1.json.reactions.hug, 1);

    const reactDup = await ctx.api('PUT', `/api/v1/wall/${postId}/reactions/hug`, {
      token: u1.access_token,
    });
    assert.equal(reactDup.status, 200);
    assert.equal(reactDup.json.reactions.hug, 1);

    const unreact = await ctx.api('DELETE', `/api/v1/wall/${postId}/reactions/hug`, {
      token: u1.access_token,
    });
    assert.equal(unreact.status, 204);

    // Report ke-1: langsung hilang dari feed u1, masih terlihat bagi observer
    const rep1 = await ctx.api('POST', `/api/v1/wall/${postId}/reports`, {
      token: u1.access_token,
      body: { reason: 'other' },
    });
    assert.equal(rep1.status, 201);
    assert.equal(rep1.json.hidden_globally, false);

    const u1Feed = await ctx.api('GET', '/api/v1/wall', { token: u1.access_token });
    assert.equal(u1Feed.json.items.length, 0);

    // Report duplikat dari u1 ditolak (409)
    const rep1Dup = await ctx.api('POST', `/api/v1/wall/${postId}/reports`, {
      token: u1.access_token,
      body: { reason: 'other' },
    });
    assert.equal(rep1Dup.status, 409);

    // Report ke-2 oleh u2
    const rep2 = await ctx.api('POST', `/api/v1/wall/${postId}/reports`, {
      token: u2.access_token,
      body: { reason: 'pii_or_spam' },
    });
    assert.equal(rep2.status, 201);
    assert.equal(rep2.json.hidden_globally, false);

    // Report ke-3 oleh u3 -> otomatis hidden_under_review secara global!
    const rep3 = await ctx.api('POST', `/api/v1/wall/${postId}/reports`, {
      token: u3.access_token,
      body: { reason: 'triggering_or_harmful' },
    });
    assert.equal(rep3.status, 201);
    assert.equal(rep3.json.hidden_globally, true);

    const observerFeed = await ctx.api('GET', '/api/v1/wall', {
      token: observer.access_token,
    });
    assert.equal(observerFeed.json.items.length, 0);
  } finally {
    await ctx.close();
  }
});

test('Mindfulness Garden Gentle Streak: absen >= 2 hari menjadi wilted tanpa reset, lalu pulih', async () => {
  const ctx = await startTestServer();
  try {
    const user = await ctx.createAnonUser('Bunga Biru');

    // 3 hari aktif berturut-turut -> growth_stage 3 (Tunas Harapan)
    for (const date of ['2026-05-01', '2026-05-02', '2026-05-03']) {
      const res = await ctx.api('POST', '/api/v1/reflections', {
        token: user.access_token,
        body: {
          content: `Refleksi tenang tanggal ${date}`,
          visibility: 'private',
          local_date: date,
        },
      });
      assert.equal(res.status, 201);
    }

    const day3Garden = await ctx.api('GET', '/api/v1/garden/me?local_date=2026-05-03', {
      token: user.access_token,
    });
    assert.equal(day3Garden.json.garden.total_active_days, 3);
    assert.equal(day3Garden.json.garden.growth_stage, 3);
    assert.equal(day3Garden.json.garden.health_status, 'healthy');

    // Absen 2 hari (cek tanggal 2026-05-05) -> wilted, TANPA reset total_active_days / growth_stage
    const day5Garden = await ctx.api('GET', '/api/v1/garden/me?local_date=2026-05-05', {
      token: user.access_token,
    });
    assert.equal(day5Garden.json.garden.health_status, 'wilted');
    assert.equal(day5Garden.json.garden.total_active_days, 3);
    assert.equal(day5Garden.json.garden.growth_stage, 3);

    // Menulis refleksi lagi pada 2026-05-05 -> pulih (healthy) & total_active_days naik jadi 4
    const recover = await ctx.api('POST', '/api/v1/reflections', {
      token: user.access_token,
      body: {
        content: 'Kembali menulis pelan-pelan hari ini.',
        visibility: 'private',
        local_date: '2026-05-05',
      },
    });
    assert.equal(recover.status, 201);
    assert.equal(recover.json.garden.health_status, 'healthy');
    assert.equal(recover.json.garden.recovered_from_wilt, true);
    assert.equal(recover.json.garden.total_active_days, 4);
    assert.equal(recover.json.garden.growth_stage, 3);
  } finally {
    await ctx.close();
  }
});
