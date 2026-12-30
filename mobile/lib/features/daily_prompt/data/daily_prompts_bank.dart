import '../../../core/domain/models/prompt.dart';

/// Template satu Daily Prompt pada bank rotasi 30 hari Stillness.
/// Disinkronkan 1:1 dengan `backend/src/db/seed_prompts.js` dan `assets/data/daily_prompts.json`.
class DailyPromptTemplate {
  const DailyPromptTemplate({
    required this.dayIndex,
    required this.topic,
    required this.question,
    required this.subtitle,
    required this.options,
  });

  final int dayIndex;
  final String topic;
  final String question;
  final String subtitle;
  final List<PromptOption> options;

  Prompt toPrompt(String dateKey) {
    final dayNum = (dayIndex + 1).toString().padLeft(2, '0');
    return Prompt(
      id: 'prompt-day-$dayNum',
      dateKey: dateKey,
      topic: topic,
      question: question,
      subtitle: subtitle,
      options: options,
    );
  }
}

const List<DailyPromptTemplate> kDailyPrompts30 = [
  DailyPromptTemplate(
    dayIndex: 0,
    topic: 'Kuliah',
    question: 'Hal kecil apa yang bikin kamu tetap jalan hari ini?',
    subtitle: 'Pilih yang paling menggambarkan perasaanmu saat ini',
    options: [
      PromptOption(code: 'A', label: 'Secangkir kopi / teh hangat di pagi hari'),
      PromptOption(code: 'B', label: 'Istirahat sejenak dari tugas & kuliah'),
      PromptOption(code: 'C', label: 'Obrolan ringan bareng teman / keluarga'),
      PromptOption(code: 'D', label: 'Menyelesaikan satu hal kecil hari ini'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 1,
    topic: 'Lelah',
    question: 'Kalau tubuhmu bisa bicara sekarang, apa yang paling ia minta?',
    subtitle: 'Dengarkan sinyal kecil tanpa menghakimi dirimu',
    options: [
      PromptOption(code: 'A', label: 'Tidur lebih cepat tanpa menatap layar'),
      PromptOption(code: 'B', label: 'Minum air dan peregangan 5 menit'),
      PromptOption(code: 'C', label: 'Hening sebentar jauh dari notifikasi'),
      PromptOption(code: 'D', label: 'Makan makanan hangat dengan tenang'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 2,
    topic: 'Overthinking',
    question: 'Pikiran apa yang hari ini berputar paling kencang di kepalamu?',
    subtitle: 'Mengenalinya sering kali cukup untuk sedikit melonggarkannya',
    options: [
      PromptOption(code: 'A', label: 'Takut progresku tertinggal dari orang lain'),
      PromptOption(code: 'B', label: 'Khawatir hasil tugas / ujian belum maksimal'),
      PromptOption(code: 'C', label: 'Memikirkan percakapan yang sudah lewat'),
      PromptOption(code: 'D', label: 'Bingung memilih langkah setelah lulus nanti'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 3,
    topic: 'Harapan',
    question: 'Satu hal sederhana apa yang ingin kamu nantikan minggu ini?',
    subtitle: 'Tidak harus besar—hal kecil pun layak dinantikan',
    options: [
      PromptOption(code: 'A', label: 'Akhir pekan tanpa alarm pagi'),
      PromptOption(code: 'B', label: 'Menonton film atau membaca santai'),
      PromptOption(code: 'C', label: 'Bertemu atau telepon orang terdekat'),
      PromptOption(code: 'D', label: 'Melihat satu tugas besar akhirnya beres'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 4,
    topic: 'Kuliah',
    question: 'Bagian tersulit dari aktivitas kuliahmu hari ini adalah...',
    subtitle: 'Tidak apa-apa mengakui kalau hari ini cukup menantang',
    options: [
      PromptOption(code: 'A', label: 'Memulai langkah pertama saat malas datang'),
      PromptOption(code: 'B', label: 'Menjaga fokus di kelas atau saat revisi'),
      PromptOption(code: 'C', label: 'Membagi waktu antara kuliah dan istirahat'),
      PromptOption(code: 'D', label: 'Koordinasi kelompok dan deadline berdekatan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 5,
    topic: 'Lelah',
    question: 'Batas sehat apa yang ingin kamu izinkan untuk dirimu malam ini?',
    subtitle: 'Istirahat adalah bagian dari bertumbuh, bukan kemunduran',
    options: [
      PromptOption(code: 'A', label: 'Berhenti bekerja saat jam sudah malam'),
      PromptOption(code: 'B', label: 'Menunda membalas pesan yang tidak mendesak'),
      PromptOption(code: 'C', label: 'Mengatakan tidak pada agenda tambahan'),
      PromptOption(code: 'D', label: 'Menutup media sosial lebih awal'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 6,
    topic: 'Overthinking',
    question: 'Hal mana yang sebenarnya berada di luar kendalimu hari ini?',
    subtitle: 'Boleh dilepaskan pelan-pelan satu per satu',
    options: [
      PromptOption(code: 'A', label: 'Penilaian atau respons orang lain terhadapku'),
      PromptOption(code: 'B', label: 'Jadwal mendadak yang berubah di luar rencana'),
      PromptOption(code: 'C', label: 'Kesalahan kecil yang sudah terlanjur terjadi'),
      PromptOption(code: 'D', label: 'Masa depan yang belum pasti bentuknya'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 7,
    topic: 'Harapan',
    question: 'Hal kecil apa dari dirimu hari ini yang patut diapresiasi?',
    subtitle: 'Sekecil apa pun usahamu, itu tetap berarti',
    options: [
      PromptOption(code: 'A', label: 'Tetap bangun dan menjalani hari meski lelah'),
      PromptOption(code: 'B', label: 'Berani minta bantuan atau bertanya'),
      PromptOption(code: 'C', label: 'Tetap bersikap ramah ke orang sekitar'),
      PromptOption(code: 'D', label: 'Meluangkan waktu 1 menit untuk refleksi ini'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 8,
    topic: 'Kuliah',
    question: 'Saat tugas terasa menumpuk, cara apa yang paling membantumu?',
    subtitle: 'Ingat strategi kecil yang pernah berhasil untukmu',
    options: [
      PromptOption(code: 'A', label: 'Memecah tugas jadi langkah 15 menit saja'),
      PromptOption(code: 'B', label: 'Pindah suasana belajar ke tempat lebih tenang'),
      PromptOption(code: 'C', label: 'Belajar bareng teman tanpa banyak bicara'),
      PromptOption(code: 'D', label: 'Tarik napas dulu sebelum membuka laptop'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 9,
    topic: 'Lelah',
    question: 'Momen paling tenang yang sempat kamu rasakan hari ini?',
    subtitle: 'Mungkin hanya 30 detik, tapi tetap nyata',
    options: [
      PromptOption(code: 'A', label: 'Perjalanan pulang sambil dengar musik'),
      PromptOption(code: 'B', label: 'Mandi air hangat setelah seharian beraktivitas'),
      PromptOption(code: 'C', label: 'Duduk diam menatap langit / jendela'),
      PromptOption(code: 'D', label: 'Baru akan merasakannya malam ini'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 10,
    topic: 'Overthinking',
    question: 'Kalimat ramah apa yang akan kamu ucapkan ke sahabat jika ia di posisimu?',
    subtitle: 'Sering kali kita lebih keras pada diri sendiri dibanding ke teman',
    options: [
      PromptOption(code: 'A', label: 'Kamu sudah berusaha semampumu hari ini'),
      PromptOption(code: 'B', label: 'Tidak perlu sempurna untuk tetap layak dihargai'),
      PromptOption(code: 'C', label: 'Pelan-pelan saja, satu langkah tiap waktu'),
      PromptOption(code: 'D', label: 'Istirahat dulu, besok kita lihat lagi'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 11,
    topic: 'Harapan',
    question: 'Kebaikan kecil apa yang sempat kamu terima atau lihat hari ini?',
    subtitle: 'Hal hangat sering hadir tanpa suara keras',
    options: [
      PromptOption(code: 'A', label: 'Senyum atau sapaan ramah di perjalanan'),
      PromptOption(code: 'B', label: 'Pesan singkat menanyakan kabar'),
      PromptOption(code: 'C', label: 'Bantuan kecil dari teman atau keluarga'),
      PromptOption(code: 'D', label: 'Cuaca atau suasana sore yang bersahabat'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 12,
    topic: 'Kuliah',
    question: 'Pelajaran kecil apa yang kamu dapat di luar materi kuliah hari ini?',
    subtitle: 'Hidup kampus tidak hanya soal nilai dan slide',
    options: [
      PromptOption(code: 'A', label: 'Pentingnya menjaga energi sebelum habis total'),
      PromptOption(code: 'B', label: 'Tidak semua hal harus dikerjakan sendirian'),
      PromptOption(code: 'C', label: 'Kesabaran saat rencana tidak berjalan mulus'),
      PromptOption(code: 'D', label: 'Menghargai proses kecil meski belum selesai'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 13,
    topic: 'Lelah',
    question: 'Apa yang paling banyak menyedot energimu hari ini?',
    subtitle: 'Menyadari sumber lelah membantumu merawat diri lebih baik',
    options: [
      PromptOption(code: 'A', label: 'Terlalu lama di depan layar & tugas'),
      PromptOption(code: 'B', label: 'Interaksi sosial yang padat sepanjang hari'),
      PromptOption(code: 'C', label: 'Kurang tidur dari malam sebelumnya'),
      PromptOption(code: 'D', label: 'Beban pikiran yang belum sempat diceritakan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 14,
    topic: 'Overthinking',
    question: 'Jika kecemasanmu hari ini diberi volume 1–10, bagaimana rasanya sekarang?',
    subtitle: 'Tidak ada angka yang salah—semuanya valid',
    options: [
      PromptOption(code: 'A', label: 'Ringan (1–3), cukup tenang dan terkendali'),
      PromptOption(code: 'B', label: 'Sedang (4–6), naik-turun sepanjang hari'),
      PromptOption(code: 'C', label: 'Cukup bising (7–8), butuh ruang hening'),
      PromptOption(code: 'D', label: 'Sulit dijelaskan, campur aduk saja'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 15,
    topic: 'Harapan',
    question: 'Satu kebiasaan kecil apa yang sedang ingin kamu rawat pelan-pelan?',
    subtitle: 'Konsistensi lembut mengalahkan kesempurnaan sesaat',
    options: [
      PromptOption(code: 'A', label: 'Tidur dan bangun di jam yang lebih ramah'),
      PromptOption(code: 'B', label: 'Menulis 1–2 kalimat refleksi setiap malam'),
      PromptOption(code: 'C', label: 'Bergerak ringan atau jalan kaki 10 menit'),
      PromptOption(code: 'D', label: 'Lebih jarang membandingkan diri di medsos'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 16,
    topic: 'Kuliah',
    question: 'Satu kemajuan kecil apa yang berhasil kamu capai minggu ini?',
    subtitle: 'Progres 1% tetap jauh lebih baik daripada diam',
    options: [
      PromptOption(code: 'A', label: 'Menyicil tugas yang sebelumnya kutunda'),
      PromptOption(code: 'B', label: 'Tetap hadir di kelas meski sedang capek'),
      PromptOption(code: 'C', label: 'Merapikan catatan atau jadwal mingguan'),
      PromptOption(code: 'D', label: 'Berhasil bertahan melewati hari yang padat'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 17,
    topic: 'Lelah',
    question: 'Aktivitas tanpa layar apa yang terasa menenangkan buatmu saat ini?',
    subtitle: 'Beri jeda kecil untuk mata dan kepalamu',
    options: [
      PromptOption(code: 'A', label: 'Minum teh/air sambil duduk santai'),
      PromptOption(code: 'B', label: 'Merapikan meja atau kamar pelan-pelan'),
      PromptOption(code: 'C', label: 'Mendengarkan suara hujan / musik instrumental'),
      PromptOption(code: 'D', label: 'Rebahan sebentar tanpa memikirkan to-do list'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 18,
    topic: 'Overthinking',
    question: 'Ekspektasi siapa yang paling terasa membebanimu akhir-akhir ini?',
    subtitle: 'Jawab jujur—ruang ini aman dan bebas penghakiman',
    options: [
      PromptOption(code: 'A', label: 'Standar tinggiku sendiri yang terlalu ketat'),
      PromptOption(code: 'B', label: 'Harapan keluarga atau orang terdekat'),
      PromptOption(code: 'C', label: 'Tuntutan akademik dan organisasi kampus'),
      PromptOption(code: 'D', label: 'Perbandingan dengan pencapaian di media sosial'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 19,
    topic: 'Harapan',
    question: 'Kalau besok berjalan sedikit lebih ringan, seperti apa gambarannya?',
    subtitle: 'Bayangkan satu versi hari esok yang ramah',
    options: [
      PromptOption(code: 'A', label: 'Bangun dengan tubuh lebih segar'),
      PromptOption(code: 'B', label: 'Semua agenda selesai tanpa terburu-buru'),
      PromptOption(code: 'C', label: 'Ada waktu makan siang dan ngobrol santai'),
      PromptOption(code: 'D', label: 'Hati terasa lega tanpa cemas berlebihan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 20,
    topic: 'Kuliah',
    question: 'Kapan terakhir kali kamu merasa bangga pada usahamu sendiri?',
    subtitle: 'Usaha tetap berharga meski hasilnya belum terlihat penuh',
    options: [
      PromptOption(code: 'A', label: 'Saat berhasil melewati presentasi / ujian sulit'),
      PromptOption(code: 'B', label: 'Saat tidak menyerah walau sempat mentok'),
      PromptOption(code: 'C', label: 'Saat bisa membantu teman yang kesulitan'),
      PromptOption(code: 'D', label: 'Hari ini—karena aku masih terus mencoba'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 21,
    topic: 'Lelah',
    question: 'Bagaimana kamu memperlakukan dirimu saat energimu tinggal 20%?',
    subtitle: 'Tidak apa-apa masuk mode hemat energi',
    options: [
      PromptOption(code: 'A', label: 'Mengerjakan yang paling penting saja'),
      PromptOption(code: 'B', label: 'Meminta waktu jeda sebelum lanjut lagi'),
      PromptOption(code: 'C', label: 'Masih sering memaksakan diri—ingin belajar pelan'),
      PromptOption(code: 'D', label: 'Langsung istirahat agar besok bisa pulih'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 22,
    topic: 'Overthinking',
    question: 'Hal apa yang dulu sangat kamu khawatirkan, tapi ternyata berhasil kamu lewati?',
    subtitle: 'Pengingat lembut bahwa kamu lebih tangguh dari yang kamu kira',
    options: [
      PromptOption(code: 'A', label: 'Masa adaptasi awal kuliah / lingkungan baru'),
      PromptOption(code: 'B', label: 'Tugas besar atau ujian yang terasa mustahil'),
      PromptOption(code: 'C', label: 'Konflik atau masa sulit dengan orang terdekat'),
      PromptOption(code: 'D', label: 'Rasa ragu yang akhirnya reda seiring waktu'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 23,
    topic: 'Harapan',
    question: 'Siapa atau hal apa yang ingin kamu ucapkan terima kasih hari ini?',
    subtitle: 'Bisa ke orang lain, momen kecil, atau dirimu sendiri',
    options: [
      PromptOption(code: 'A', label: 'Diriku sendiri yang sudah bertahan sejauh ini'),
      PromptOption(code: 'B', label: 'Teman yang mau mendengarkan tanpa menghakimi'),
      PromptOption(code: 'C', label: 'Keluarga yang diam-diam selalu mendoakan'),
      PromptOption(code: 'D', label: 'Hal-hal kecil yang membuat hari terasa hangat'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 24,
    topic: 'Kuliah',
    question: 'Satu tugas kecil apa yang kalau selesai besok akan membuatmu paling lega?',
    subtitle: 'Cukup pilih satu saja agar kepala tidak penuh',
    options: [
      PromptOption(code: 'A', label: 'Menyelesaikan 1 bagian laporan / kodingan'),
      PromptOption(code: 'B', label: 'Merangkum materi untuk kelas berikutnya'),
      PromptOption(code: 'C', label: 'Membalas pesan diskusi kelompok / dosen'),
      PromptOption(code: 'D', label: 'Merapikan file & jadwal minggu depan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 25,
    topic: 'Lelah',
    question: 'Perasaan apa yang paling mendominasi harimu hari ini?',
    subtitle: 'Semua emosi boleh hadir sebentar lalu berlalu',
    options: [
      PromptOption(code: 'A', label: 'Tenang dan cukup bersyukur'),
      PromptOption(code: 'B', label: 'Lelah tapi lega sudah hampir selesai'),
      PromptOption(code: 'C', label: 'Cemas dan kepala terasa penuh'),
      PromptOption(code: 'D', label: 'Datar saja, sedang butuh kehangatan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 26,
    topic: 'Overthinking',
    question: 'Saat malam mulai sepi, apa yang biasanya membantumu lebih mudah tidur?',
    subtitle: 'Ritual sederhana membantu pikiran tahu waktunya istirahat',
    options: [
      PromptOption(code: 'A', label: 'Menuliskan isi kepala supaya tidak menumpuk'),
      PromptOption(code: 'B', label: 'Tarik napas pelan dan redupkan lampu'),
      PromptOption(code: 'C', label: 'Dengar audio tenang / suara alam'),
      PromptOption(code: 'D', label: 'Meletakkan HP agak jauh dari tempat tidur'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 27,
    topic: 'Harapan',
    question: 'Versi dirimu 6 bulan lalu pasti lega melihat kamu hari ini karena...',
    subtitle: 'Lihat ke belakang sebentar untuk menghargai perjalananmu',
    options: [
      PromptOption(code: 'A', label: 'Aku lebih bisa mengenali batas lelahku'),
      PromptOption(code: 'B', label: 'Banyak hal sulit ternyata berhasil kulewati'),
      PromptOption(code: 'C', label: 'Aku belajar lebih ramah pada diriku sendiri'),
      PromptOption(code: 'D', label: 'Aku tetap melangkah meski pelan-pelan'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 28,
    topic: 'Kuliah',
    question: 'Ruang atau dukungan seperti apa yang paling kamu butuhkan saat sedang berat?',
    subtitle: 'Mengetahui kebutuhanmu membuatmu lebih mudah merawat diri',
    options: [
      PromptOption(code: 'A', label: 'Sekadar didengarkan tanpa langsung dinasihati'),
      PromptOption(code: 'B', label: 'Tahu bahwa orang lain juga merasakan hal sama'),
      PromptOption(code: 'C', label: 'Waktu sendiri yang hening tanpa gangguan'),
      PromptOption(code: 'D', label: 'Semangat singkat yang tulus dan hangat'),
    ],
  ),
  DailyPromptTemplate(
    dayIndex: 29,
    topic: 'Harapan',
    question: 'Satu kalimat penutup yang ingin kamu titipkan untuk dirimu malam ini?',
    subtitle: 'Tutup hari dengan lembut sebelum beristirahat',
    options: [
      PromptOption(code: 'A', label: 'Terima kasih sudah berjuang hari ini'),
      PromptOption(code: 'B', label: 'Tidak apa-apa belum selesai semua hari ini'),
      PromptOption(code: 'C', label: 'Aku pantas mendapatkan istirahat yang tenang'),
      PromptOption(code: 'D', label: 'Besok adalah lembaran baru yang bisa kupelankan'),
    ],
  ),
];
