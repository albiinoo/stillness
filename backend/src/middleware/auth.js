import jwt from 'jsonwebtoken';

const DEFAULT_ACCESS_SECRET = 'stillness-dev-access-secret-change-me';
const DEFAULT_REFRESH_SECRET = 'stillness-dev-refresh-secret-change-me';

export function getJwtConfig(overrides = {}) {
  return {
    accessSecret:
      overrides.accessSecret || process.env.JWT_ACCESS_SECRET || DEFAULT_ACCESS_SECRET,
    refreshSecret:
      overrides.refreshSecret || process.env.JWT_REFRESH_SECRET || DEFAULT_REFRESH_SECRET,
    accessTtl: overrides.accessTtl || process.env.JWT_ACCESS_TTL || '1h',
    refreshTtl: overrides.refreshTtl || process.env.JWT_REFRESH_TTL || '30d',
  };
}

export function signTokenPair(userId, jwtConfig) {
  const accessToken = jwt.sign(
    { sub: userId, type: 'access' },
    jwtConfig.accessSecret,
    { expiresIn: jwtConfig.accessTtl },
  );
  const refreshToken = jwt.sign(
    { sub: userId, type: 'refresh' },
    jwtConfig.refreshSecret,
    { expiresIn: jwtConfig.refreshTtl },
  );
  return { accessToken, refreshToken };
}

export function verifyRefreshToken(token, jwtConfig) {
  const payload = jwt.verify(token, jwtConfig.refreshSecret);
  if (payload?.type !== 'refresh' || !payload?.sub) {
    throw new Error('Invalid refresh token payload');
  }
  return payload.sub;
}

export function createRequireAuth(jwtConfig, db) {
  return function requireAuth(req, res, next) {
    const authHeader = req.headers.authorization || '';
    if (!authHeader.startsWith('Bearer ')) {
      return res.status(401).json({
        error: {
          code: 'UNAUTHORIZED',
          message: 'Token autentikasi anonim diperlukan.',
          details: null,
        },
      });
    }

    const token = authHeader.slice(7).trim();
    try {
      const payload = jwt.verify(token, jwtConfig.accessSecret);
      if (payload?.type !== 'access' || !payload?.sub) {
        return res.status(401).json({
          error: {
            code: 'INVALID_TOKEN',
            message: 'Token akses tidak valid.',
            details: null,
          },
        });
      }

      const user = db.prepare('SELECT id, alias_name, avatar_seed FROM users WHERE id = ?').get(payload.sub);
      if (!user) {
        return res.status(401).json({
          error: {
            code: 'USER_NOT_FOUND',
            message: 'Sesi anonim tidak ditemukan.',
            details: null,
          },
        });
      }

      req.userId = user.id;
      req.anonUser = user;
      return next();
    } catch {
      return res.status(401).json({
        error: {
          code: 'TOKEN_EXPIRED_OR_INVALID',
          message: 'Sesi akses telah kedaluwarsa atau tidak valid.',
          details: null,
        },
      });
    }
  };
}
