-- SafeStep Supabase Seed Data
-- Seeds all curated scenarios and Panduan Penipuan (scam_guides) into PostgreSQL.
-- Run this AFTER supabase_schema.sql in your Supabase project's SQL Editor.

-- =============================================================================
-- 1. SCENARIOS (24 curated scenarios: 8 easy, 8 medium, 8 hard)
-- =============================================================================
insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  1, null, true, true, 'easy', 'whatsapp', 'Penipuan Sokongan Teknikal & Bank', 'Social Engineering, Penyalahgunaan Jenama', 'Maybank Customer Alert', '10:15 AM',
  'AMARAN MAYBANK: Kami mengesan cubaan pemindahan wang mencurigakan RM1,500 ke akaun ''Lazada Malaysia''. Sila balas mesej WhatsApp ini dengan kod ''BATAL'' atau hubungi kami segera melalui chat ini untuk membatalkan transaksi.', true, 'Pihak bank tidak pernah menghubungi pelanggan melalui chat WhatsApp biasa untuk meminta pengesahan transaksi atau mengarahkan pembatalan melalui pemesejan.',
  '["Abaikan chat WhatsApp ini serta-merta", "Semak sejarah transaksi sebenar di portal rasmi Maybank2u", "Jangan sesekali menghantar maklumat peribadi menerusi WhatsApp"]'::jsonb,
  '[{"text": "Batal! Sila batalkan transaksi itu sekarang, saya tidak meluluskannya.", "safety": "bahaya"}, {"text": "Betul ke ini pihak Maybank? Kenapa tak hubungi telefon?", "safety": "berisiko"}, {"text": "Saya letak telefon, abaikan chat ini, dan periksa terus di Maybank2u.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  2, null, true, true, 'easy', 'sms', 'Penipuan Sokongan Teknikal & Bank', 'Phishing Link (Laman Web Bank Palsu)', 'CIMB-SECURE', 'Baru Sahaja',
  'Akaun CIMB Clicks anda telah dinyahaktifkan kerana isu keselamatan. Sila layari https://clicks-verify-mobile.com untuk pengesahan identiti dan memulihkan akses serta-merta.', true, 'SMS yang mendakwa akaun bank dinyahaktifkan berserta pautan luar (.com) adalah taktik pancingan (phishing) untuk mencuri ID pengguna dan kata laluan perbankan anda.',
  '["Jangan sesekali menekan pautan di dalam SMS", "Hubungi talian di belakang kad ATM/Debit untuk pengesahan akaun", "Padamkan SMS tersebut demi keselamatan diri"]'::jsonb,
  '[{"text": "Saya klik pautan untuk mengaktifkan semula akaun saya secepat mungkin.", "safety": "bahaya"}, {"text": "Saya balas SMS bertanya kenapa akaun saya dinyahaktifkan.", "safety": "berisiko"}, {"text": "Saya abaikan SMS ini and terus ke cawangan bank atau portal rasmi CIMB.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  3, null, true, true, 'medium', 'email', 'Penipuan Sokongan Teknikal & Bank', 'Phishing (Penyamaran E-mel Keselamatan Bank)', 'Bank Islam Security <support@bankislam-alert-my.com>', '8:45 AM',
  'AMARAN PINDAHAN: Penukaran nombor telefon TAC/OTP untuk akaun Bank Islam anda sedang diproses. Jika anda tidak meminta perubahan ini, sila batalkan transaksi serta-merta dengan mengesahkan ID anda di: https://bankislam-cancel-phone.com', true, 'Alamat e-mel pengirim bukan daripada domain rasmi Bank Islam. Pihak bank tidak pernah menghantar e-mel dengan pautan luar untuk membatalkan sesuatu transaksi.',
  '["Abaikan e-mel palsu ini dan tandakan ia sebagai Spam", "Gunakan aplikasi perbankan rasmi untuk menyemak profil peranti anda", "Laporkan e-mel tersebut kepada khidmat pelanggan Bank Islam"]'::jsonb,
  '[{"text": "Tekan pautan untuk membatalkan pertukaran nombor TAC tersebut dengan cemas.", "safety": "bahaya"}, {"text": "Balas e-mel untuk menafikan sebarang pertukaran nombor telefon.", "safety": "berisiko"}, {"text": "Padam e-mel ini dan log masuk ke portal perbankan rasmi secara asing.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  4, null, true, true, 'hard', 'phone', 'Penipuan Sokongan Teknikal & Bank', 'Phone Spoofing, Vishing (Social Engineering)', 'Maybank Customer Support', 'Sedang Berlangsung',
  'PANGGILAN MASUK: Encik, kami mengesan transaksi kad kredit anda sebanyak RM5,500 di KLIA. Jika anda tidak melakukan pembelian ini, sila berikan nombor kad kredit dan kod CVV anda sekarang untuk kami lakukan sekatan kecemasan.', true, 'Pegawai bank tidak akan meminta butiran kad kredit sensitif seperti tarikh luput atau kod CVV 3-digit menerusi panggilan telefon untuk sebarang pembatalan.',
  '["Letakkan panggilan telefon serta-merta", "Hubungi talian hotline khidmat pelanggan bank yang tertera di belakang kad bank", "Jangan kongsi nombor kad atau kod OTP/TAC kepada pemanggil"]'::jsonb,
  '[{"text": "Sebutkan butiran kad kredit kepada pegawai untuk keselamatan akaun.", "safety": "bahaya"}, {"text": "Tanya pegawai tersebut di kedai mana kad tersebut digunakan.", "safety": "berisiko"}, {"text": "Letakkan panggilan telefon dan hubungi talian rasmi di belakang kad saya.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  5, null, true, true, 'medium', 'whatsapp', 'Penyamaran Pihak Berkuasa & Agensi Kerajaan', 'Social Engineering, Pemasangan APK Palsu', 'Inspektor Firdaus (PDRM)', '9:30 AM',
  'TUNTUTAN MAHKAMAH: Saya Inspektor Firdaus dari JSJK Bukit Aman. Kad pengenalan anda terlibat kes jenayah dadah. Sila muat turun fail apk ini [Sistem_Semakan_PDRM.apk] untuk melakukan pengesahan cap jari digital bagi membersihkan nama anda.', true, 'Polis Diraja Malaysia (PDRM) tidak pernah menjalankan siasatan atau menghantar dokumen waran menerusi WhatsApp, apatah lagi meminta anda memasang aplikasi (.apk) luaran.',
  '["Jangan sesekali memasang fail .apk yang dihantar di WhatsApp", "Sahkan identiti pegawai dengan merujuk balai polis yang berhampiran", "Laporkan nombor WhatsApp tersebut kepada pihak berkuasa"]'::jsonb,
  '[{"text": "Pasang fail APK tersebut supaya nama saya dibersihkan daripada kes jenayah.", "safety": "bahaya"}, {"text": "Tanya Inspektor tersebut jika saya boleh hadir sendiri ke balai polis.", "safety": "berisiko"}, {"text": "Abaikan mesej, sekat nombor, and tidak sesekali memuat turun fail apk tersebut.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  6, null, true, true, 'hard', 'sms', 'Penyamaran Pihak Berkuasa & Agensi Kerajaan', 'Phishing Link (Portal LHDN Palsu)', 'LHDN-INFO', 'Baru Sahaja',
  'NOTIS LHDN: Pengesahan tunggakan cukai pendapatan taksiran 2025 berjumlah RM2,850. Sila buat pembayaran dalam masa 24 jam di portal https://lhdn-online-pay.info bagi mengelakkan waran sita dikeluarkan.', true, 'Urusan rasmi Lembaga Hasil Dalam Negeri (LHDN) menggunakan domain rasmi ''.gov.my'' bukan ''.info''. Urusan tunggakan cukai rasmi akan diuruskan menerusi surat berdaftar atau portal MyTax rasmi sahaja.',
  '["Abaikan pautan asing .info yang mendakwa dari agensi kerajaan", "Log masuk ke portal MyTax rasmi (mytax.hasil.gov.my) untuk menyemak status cukai sebenar", "Jangan terpedaya dengan ugutan sita harta atau denda dalam masa 24 jam"]'::jsonb,
  '[{"text": "Buka pautan tersebut dan terus buat pembayaran cukai untuk elak waran sivil.", "safety": "bahaya"}, {"text": "Balas SMS ini untuk merayu denda atau denda pengampunan.", "safety": "berisiko"}, {"text": "Padam SMS dan buat semakan tunggakan secara terus di portal rasmi MyTax.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  7, null, true, true, 'easy', 'email', 'Penyamaran Pihak Berkuasa & Agensi Kerajaan', 'Phishing (Penyamaran Portal Mahkamah)', 'Pendaftar Mahkamah Tinggi <summons-notice@mahkamah-gov-portal.org>', '11:00 AM',
  'TUNTUTAN SIVIL: Satu tuntutan saman sivil telah difailkan terhadap anda atas kesalahan penipuan dokumen. Sila muat turun salinan saman sivil ini untuk memfailkan bantuhan dalam talian sebelum akaun bank anda dibekukan: https://mahkamah-e-filing.com', true, 'Segala urusan pertuduhan atau saman mahkamah di Malaysia dihantar secara surat fizikal berdaftar (serahan tangan/pos berdaftar) ke alamat kediaman rasmi, bukannya menggunakan e-mel dengan pautan portal siber asing.',
  '["Jangan menekan pautan di dalam e-mel yang mendakwa dari mahkamah", "Sahkan status saman anda dengan merujuk terus ke Kaunter Pendaftaran Mahkamah rasmi", "Gunakan portal e-Filing rasmi kerajaan Malaysia (efiling.kehakiman.gov.my) untuk semakan"]'::jsonb,
  '[{"text": "Klik pautan tersebut untuk mengisi maklumat bank bagi menafikan tuntutan.", "safety": "bahaya"}, {"text": "Balas e-mel untuk menerangkan bahawa ini adalah kesilapan identiti.", "safety": "berisiko"}, {"text": "Padam e-mel ini dan tidak membalas sebarang maklumat peribadi.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  8, null, true, true, 'medium', 'phone', 'Penyamaran Pihak Berkuasa & Agensi Kerajaan', 'Macau Scam (Panggilan Palsu PDRM / SPRM)', 'Sarjan Rosli (Ibu Pejabat Polis Bukit Aman)', 'Sedang Berlangsung',
  'PANGGILAN KECEMASAN: Anda dikesan terlibat dalam sindiket haram pengubahan wang haram bernilai RM1.2 Juta. Waran tangkap mahkamah telah dikeluarkan atas nama anda. Untuk mengelakkan tangkapan serta-merta, anda wajib memindahkan semua dana anda ke Akaun Transit Selamat Negara (CIMB Bank: 7062491024) semasa siasatan rahsia ini berjalan.', true, 'Pihak polis tidak pernah meminta mangsa melakukan pindahan wang ke mana-mana akaun pihak ketiga (keldai akaun) bagi tujuan ''auditing'' atau membersihkan rekod jenayah.',
  '["Letakkan panggilan telefon dengan serta-merta tanpa ragu-ragu", "Jangan sesekali mendedahkan maklumat kewangan atau perbankan anda kepada pemanggil", "Hubungi talian NSRC 997 untuk melaporkan cubaan Macau Scam ini"]'::jsonb,
  '[{"text": "Saya pindahkan semua wang simpanan saya ke akaun transit tersebut sekarang.", "safety": "bahaya"}, {"text": "Saya minta pegawai tersebut memberikan nombor rujukan kes dan nama ketuanya.", "safety": "berisiko"}, {"text": "Saya letakkan telefon sekarang juga dan laporkan kes ini ke talian NSRC 997.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  9, null, true, true, 'hard', 'whatsapp', 'Cabutan Bertuah & Hadiah Palsu', 'Social Engineering, Umpan Ganjaran Wang', 'Urusetia Hadiah Petronas', '11:15 AM',
  'TAHNIAH! Nombor telefon anda terpilih memenangi wang tunai bernilai RM8,000 sempena Hari Kebangsaan Petronas. Sila kemukakan nama penuh, nombor kad pengenalan, serta nombor kad bank anda untuk kemasukan wang kemenangan serta-merta.', true, 'Syarikat besar seperti Petronas tidak menggunakan nombor WhatsApp individu atau meminta butiran kewangan sensitif untuk menyalurkan hadiah cabutan bertuah.',
  '["Abaikan mesej promosi hadiah ini", "Semak berita kemenangan rasmi melalui media sosial Petronas yang disahkan (blue tick)", "Jangan sesekali berkongsi butiran kad bank kepada orang asing"]'::jsonb,
  '[{"text": "Hantar butiran kad bank dan gambar kad pengenalan demi menuntut hadiah wang tersebut.", "safety": "bahaya"}, {"text": "Adakah ini betul? Saya mahu bercakap dengan pengurus Petronas terlebih dahulu.", "safety": "berisiko"}, {"text": "Saya tahu ini scam. Abaikan mesej ini dan sekat nombor pengirim serta-merta.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  10, null, true, true, 'medium', 'sms', 'Cabutan Bertuah & Hadiah Palsu', 'Phishing Link (Tebus Hadiah Shopee)', 'WINNER-INFO', 'Baru Sahaja',
  'TAHNIAH! Anda memenangi cabutan bertuah Bonanza Shopee bernilai RM5,000. Untuk menuntut ganjaran tunai anda, sila layari pautan pengesahan ini sebelum luput: https://shopee-bonanza-rewards.click', true, 'Platform Shopee hanya akan memaklumkan sebarang ganjaran rasmi melalui sistem aplikasi mereka sendiri, bukan menerusi SMS rawak daripada penghantar tidak dikenali dengan pautan bukan rasmi (.click).',
  '["Jangan klik pautan ganjil di dalam SMS", "Sahkan sebarang promosi secara terus di dalam aplikasi Shopee rasmi", "Laporkan nombor pengirim tersebut kepada SKMM"]'::jsonb,
  '[{"text": "Klik pautan ganjil tersebut untuk mengisi maklumat perbankan.", "safety": "bahaya"}, {"text": "Tanya kawan-kawan sama ada mereka mendapat SMS yang serupa.", "safety": "berisiko"}, {"text": "Abaikan SMS ini dan padamkannya serta-merta.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  11, null, true, true, 'hard', 'email', 'Cabutan Bertuah & Hadiah Palsu', 'Phishing (Umpan Loteri Antarabangsa)', 'Google Promo Team <rewards@google-sweepstakes-2026.net>', 'Yesterday',
  'CONGRATULATIONS! Your active email has won a cash prize of USD 50,000 in our global internet promotion. To claim your prize, please fill out the claims form and pay a processing fee of RM250 via bank transfer to our Malaysian local agent.', true, 'Penganjur cabutan bertuah atau loteri yang sah tidak akan sesekali meminta pemenang membuat sebarang bayaran yuran pemprosesan, denda, atau deposit terlebih dahulu sebelum boleh menerima hadiah.',
  '["Padamkan e-mel ini dengan segera kerana ia adalah taktik penipuan bayaran pendahuluan", "Jangan sekali-kali menghantar wang ke akaun individu asing atas nama ejen rasmi", "Abaikan segala ancaman kehilangan hadiah jika tidak membuat bayaran dalam tempoh singkat"]'::jsonb,
  '[{"text": "Buat pemindahan RM250 ke akaun ejen tersebut demi mendapatkan hadiah lumayan.", "safety": "bahaya"}, {"text": "Balas e-mel untuk meminta mereka memotong yuran RM250 dari jumlah hadiah utama.", "safety": "berisiko"}, {"text": "Abaikan dan padam e-mel ini kerana ia merupakan penipuan loteri.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  12, null, true, true, 'easy', 'phone', 'Cabutan Bertuah & Hadiah Palsu', 'Vishing (Social Engineering, Umpan Wang)', 'Pegawai Program Astro', 'Sedang Berlangsung',
  'PANGGILAN MASUK: Helo Encik! Kami dari Astro ingin mengucapkan tahniah kerana bil bulanan anda terpilih untuk menerima rebat wang tunai RM3,000. Saya baru sahaja hantar kod pengesahan TAC ke telefon anda, sila bacakan kod 6-digit tersebut sekarang untuk kemasukan wang segera.', true, 'Pihak Astro tidak akan meminta kod TAC/OTP perbankan anda untuk sebarang pembayaran rebat. Scammer menggunakan kod TAC tersebut untuk mendaftarkan akaun bank anda di peranti mereka.',
  '["Jangan sekali-kali berkongsi atau membacakan kod TAC/OTP kepada sesiapa sahaja", "Segera letakkan panggilan telefon tanpa melayan pemanggil", "Letakkan panggilan telefon dan hubungi talian khidmat pelanggan Astro rasmi jika musykil"]'::jsonb,
  '[{"text": "Sebutkan 6-digit kod TAC yang diterima di SMS kepada pegawai tersebut.", "safety": "bahaya"}, {"text": "Tanya kenapa mereka memerlukan kod TAC jika mereka mahu memberi wang.", "safety": "berisiko"}, {"text": "Jangan berikan kod TAC, letakkan telefon, dan terus sekat nombor tersebut.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  13, null, true, true, 'easy', 'whatsapp', 'Phishing & Smishing', 'Phishing (Pencerobohan Akaun Rakan)', '019-2458 1192 (Akaun Kenalan Digodam)', '2:15 PM',
  'Eh, kau ada dalam gambar video viral ni ke? Terkejut aku tengok tadi! Cuba kau tengok dekat pautan video-viral-melayu.com ni sekarang sebelum kena padam oleh admin!', true, 'Penggodam kerap menceroboh akaun WhatsApp seseorang untuk menghantar pautan palsu kepada kenalan mereka bagi memperdaya pengguna supaya memasukkan kata laluan atau memasang perisian hasad.',
  '["Jangan tekan pautan tidak dikenali walaupun dihantar oleh rakan atau keluarga", "Hubungi rakan anda menerusi talian telefon biasa (suara) untuk mengesahkan jika dia yang menghantar mesej tersebut", "Amaran kepada rakan anda bahawa akaun WhatsApp beliau berkemungkinan besar telah digodam"]'::jsonb,
  '[{"text": "Tekan pautan video viral itu dengan rasa ingin tahu dan masukkan maklumat log masuk jika diminta.", "safety": "bahaya"}, {"text": "Balas mesej bertanya video apa tu dan adakah ia benar-benar saya.", "safety": "berisiko"}, {"text": "Saya abaikan pautan itu dan hubungi rakan tersebut secara terus menerusi panggilan suara biasa.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  14, null, true, true, 'easy', 'sms', 'Phishing & Smishing', 'Smishing (Umpan Caj Penghantaran Parcel)', 'POS-INFO', 'Baru Sahaja',
  'RM0.00 Pos Laju: Penghantaran bungkusan anda (PL940182) ditangguhkan kerana maklumat alamat tidak lengkap. Sila kemaskini alamat penghantaran dan jelaskan baki caj tambahan RM1.50 di: https://pos-laju-redelivery.info', true, 'Pos Laju tidak pernah menghantar SMS meminta bayaran tambahan kecil menerusi pautan laman web luar. Ini merupakan taktik mencuri data kad debit/kredit perbankan anda.',
  '["Abaikan SMS ini dan padamkannya", "Gunakan kod penjejakan (tracking number) di aplikasi atau laman web rasmi Pos Malaysia untuk semakan", "Jangan sekali-kali memasukkan butiran kad perbankan menerusi pautan tidak rasmi"]'::jsonb,
  '[{"text": "Buka pautan tersebut, kemaskini alamat, and bayar caj RM1.50 guna kad perbankan saya.", "safety": "bahaya"}, {"text": "Adakah bungkusan ini betul? Saya balas SMS untuk minta alamat pejabat pos mereka.", "safety": "berisiko"}, {"text": "Abaikan SMS tersebut dan periksa terus no tracking di laman rasmi Pos Malaysia.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  15, null, true, true, 'medium', 'email', 'Phishing & Smishing', 'Phishing (Palsu Langganan Akaun)', 'Sokongan Netflix <billing@netflix-update-my.com>', '10:00 AM',
  'KEMASKINI SEGERA: Langganan bulanan Netflix anda telah digantung kerana kegagalan transaksi kad bank. Sila kemaskini maklumat kad debit/kredit anda menerusi pautan di bawah dalam tempoh 48 jam sebelum akaun anda ditutup sepenuhnya: https://netflix-billing-renew.com', true, 'Pengirim menggunakan alamat e-mel tidak rasmi (netflix-update-my.com). Pihak Netflix yang sah tidak pernah menghantar e-mel dengan pautan luaran untuk menuntut maklumat kad kredit penuh.',
  '["Tandakan e-mel sebagai spam and padamkannya", "Buka aplikasi Netflix secara terus atau layari laman web rasmi Netflix sendiri untuk menyemak pengebilan", "Jangan klik pautan di dalam e-mel pengebilan yang mencurigakan"]'::jsonb,
  '[{"text": "Klik pautan tersebut and segera masukkan butiran kad bank baharu saya.", "safety": "bahaya"}, {"text": "Balas e-mel untuk menanyakan mengapa caj bulanan saya gagal diselesaikan.", "safety": "berisiko"}, {"text": "Saya abaikan e-mel palsu ini and periksa pengebilan saya terus di aplikasi Netflix.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  16, null, true, true, 'hard', 'phone', 'Phishing & Smishing', 'Vishing (Social Engineering, Umpan Penghantaran)', 'Penghantar Kurier J&T', 'Sedang Berlangsung',
  'PANGGILAN MASUK: Helo encik, saya dari J&T. Ada barang atas nama encik tapi alamatnya kabur. Saya baru sahaja hantar SMS yang ada pautan, encik klik pautan itu sekarang dan muat turun aplikasi pengesan untuk kemaskini alamat ya.', true, 'Penghantar barangan (kurier) tidak akan mengarahkan pelanggan memuat turun aplikasi (.apk atau aplikasi luar) menerusi panggilan telefon atau SMS untuk menyelesaikan masalah alamat.',
  '["Jangan menekan sebarang pautan SMS yang diarahkan oleh penghantar barang di telefon", "Jangan sesekali memasang fail aplikasi luar (.apk) yang tidak berasal dari Google Play Store", "Letakkan panggilan telefon dan rujuk nombor tracking barang anda secara berasingan"]'::jsonb,
  '[{"text": "Tekan pautan SMS tersebut dan pasang aplikasi tersebut seperti yang diarahkan.", "safety": "bahaya"}, {"text": "Tanya pemanggil jenis barang yang dihantar dan nama pengirimnya.", "safety": "berisiko"}, {"text": "Letakkan panggilan telefon, abaikan SMS tersebut, and periksa terus di laman web rasmi J&T.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  17, null, true, true, 'medium', 'whatsapp', 'Penipuan Penyamar Keluarga', 'Social Engineering, Penyamaran Identiti Anak', '011-3921 4482', '10:24 AM',
  'Mak, adik ni. Sumpah telefon adik pecah tadi, ini guna nombor kawan sekejap. Tolong mak, adik ada dekat balai polis sekarang kena denda kes trafik, polis minta bayar RM500 segera atau kena masuk lokap. Tolong transfer ke akaun Maybank kawan adik ni dulu: 1628394050. Tolong sangat mak, jangan bagitahu ayah ya!', true, 'Penipu menyamar sebagai anak atau ahli keluarga dalam kecemasan palsu untuk mencetuskan panik. Mereka mendesak pindahan wang segera ke akaun pihak ketiga (keldai akaun) dan melarang anda memberitahu ahli keluarga lain.',
  '["Hubungi terus nombor biasa anak anda untuk pengesahan", "Hubungi ahli keluarga lain (cth: ayah) untuk memeriksa status anak", "Jangan sesekali memindahkan wang ke akaun individu asing"]'::jsonb,
  '[{"text": "Mak hantar sekarang, tolong jangan masuk lokap!", "safety": "bahaya"}, {"text": "Adik kat balai mana? Mak hantar peguam ke sana.", "safety": "berisiko"}, {"text": "Saya letak telefon dan hubungi nombor asal adik untuk pengesahan.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  18, null, true, true, 'hard', 'sms', 'Penipuan Penyamar Keluarga', 'Social Engineering (Menyamar Ahli Keluarga)', '014-9901 2341', 'Baru Sahaja',
  'Ibu, telefon saya hilang kena ragut tadi. Saya sekarang terkandas dekat stesen bas KL Sentral tak ada wang nak beli tiket pulang. Tolong bank in RM150 ke akaun Maybank pemandu teksi baik hati ini: 1642938102, tolong cepat ibu!', true, 'Mesej kecemasan dari nombor tidak dikenali yang mengaku sebagai ahli keluarga dan meminta pindahan wang ke akaun bank pihak ketiga yang tidak dikenali adalah taktik penyamaran keluarga.',
  '["Dapatkan pengesahan dahulu dengan menelefon terus nombor asal ahli keluarga tersebut", "Jangan sesekali memindahkan wang ke akaun bank yang tidak dikenali", "Hubungi ahli keluarga yang lain untuk memeriksa status mangsa kecemasan"]'::jsonb,
  '[{"text": "Terus pindahkan RM150 ke akaun Maybank pemandu teksi tersebut tanpa usul periksa.", "safety": "bahaya"}, {"text": "Hantar mesej balasan bertanya adakah dia cedera atau sudah melaporkan kepada polis.", "safety": "berisiko"}, {"text": "Abaikan SMS tersebut, dan segera hubungi nombor asal anak saya untuk pengesahan.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  19, null, true, true, 'easy', 'email', 'Penipuan Penyamar Keluarga', 'Social Engineering, Penyamaran E-mel Saudara', 'Zulkifli (Abang Sepupu) <zulkifli-travel@gmail-secure.com>', 'Yesterday',
  'SALAM KELUARGA: Saya sekarang berada di London atas urusan kerja, tetapi malangnya dompet dan beg pasport saya telah hilang dicuri semalam. Saya memerlukan bantuan wang kecemasan RM2,000 untuk bayar hotel dan tiket pulang segera. Tolong transfer ke akaun Maybank pengurus agensi pelancongan tempatan saya: 1560938102.', true, 'E-mel ini menggunakan domain tidak rasmi dan memanipulasi emosi bimbang mangsa dengan cerita kecemasan luar negara palsu bagi mengarah pemindahan wang segera ke akaun pihak ketiga (keldai akaun).',
  '["Hubungi ibu bapa atau adik-beradik terdekat abang sepupu tersebut untuk mengesahkan keberadaannya", "Jangan sesekali menghantar wang ke akaun individu lain atas nama ejen pelancongan atau pihak ketiga", "Hubungi abang sepupu anda di platform media sosial rasmi beliau untuk pengesahan"]'::jsonb,
  '[{"text": "Segera lakukan pindahan RM2,000 kerana bimbangkan keselamatan ahli keluarga di luar negara.", "safety": "bahaya"}, {"text": "Balas e-mel untuk menyatakan saya mahu menderma sedikit wang sahaja.", "safety": "berisiko"}, {"text": "Saya abaikan e-mel ini, dan terus membuat panggilan telefon ke nombor asal abang sepupu saya.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  20, null, true, true, 'medium', 'phone', 'Penipuan Penyamar Keluarga', 'Vishing (Social Engineering, Suara Menangis)', 'Panggilan Cucu Menangis', 'Sedang Berlangsung',
  'PANGGILAN MASUK: (Suara menangis teresak-esak) Tok, tolong adik Tok! Adik kena tangkap dengan polis dekat stesen bas semalam sebab kawan bawa barang terlarang. Polis kata kena bayar ikat jamin RM3,000 sekarang juga atau masuk lokap. Tolong Tok, jangan beritahu mak ayah, adik takut gila!', true, 'Scammer menggunakan suara menangis untuk mengaburkan suara sebenar dan menakutkan warga emas supaya memindahkan wang tebusan secara terburu-buru tanpa menghubungi ibu bapa mereka.',
  '["Letakkan panggilan telefon tersebut serta-merta", "Hubungi ibu bapa cucu tersebut secara langsung untuk mengesahkan keberadaan cucu anda", "Jangan sesekali memindahkan wang tebusan sivil secara panggilan telefon"]'::jsonb,
  '[{"text": "Pergi ke ATM sekarang juga and pindahkan wang ikat jamin RM3,000 itu.", "safety": "bahaya"}, {"text": "Cuba tanya cucu tersebut nama penuh and di balai polis mana dia berada.", "safety": "berisiko"}, {"text": "Letakkan panggilan telefon dengan tenang and segera telefon ibu bapanya untuk semakan.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  21, null, true, true, 'hard', 'whatsapp', 'Lain-lain Jenis Modus Operandi', 'Job Scam (Tawaran Kerja Sambilan Palsu)', 'Agensi Kerjaya Flexi', '1:30 PM',
  'PELUANG WORK FROM HOME: Tugas mudah hanya menonton dan menyukai video YouTube untuk komisen RM150-RM300 sehari! Sila sertai kumpulan Telegram kami untuk bermula.', true, 'Ini merupakan modus operandi ''Job Scam''. Mangsa pada mulanya akan dibayar komisen kecil, kemudian diarah mendepositkan wang sendiri yang besar sebagai ''yuran peningkatan tugasan'' sebelum wang dilarikan.',
  '["Abaikan sebarang iklan kerja sambilan yang menawarkan komisen luar biasa mudah", "Jangan sesekali memindahkan wang deposit bagi tujuan bekerja sambilan", "Sekat nombor WhatsApp pengirim tersebut serta-merta"]'::jsonb,
  '[{"text": "Tekan pautan Telegram tersebut dan sedia mendepositkan wang untuk tugasan komisen tinggi.", "safety": "bahaya"}, {"text": "Tanya adakah kerja ini sah dan jika saya boleh buat kerja tanpa membayar sebarang yuran.", "safety": "berisiko"}, {"text": "Abaikan tawaran ini dan sekat nombor pengirim tersebut demi keselamatan kewangan saya.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  22, null, true, true, 'medium', 'sms', 'Lain-lain Jenis Modus Operandi', 'Loan Scam (Tawaran Pinjaman Wang Tidak Sah)', 'PINJAMAN-EKSPRES', 'Baru Sahaja',
  'PINJAMAN PERIBADI LULUS SEGERA! Kadar bunga serendah 1.5% tanpa dokumen rumit dan tiada bayaran muka. Sila mohon di pautan kami sekarang untuk kelulusan dalam tempoh 1 jam: https://pinjaman-ekspres-lulus.com', true, 'Syarikat pinjaman wang berlesen yang sah dilarang mempromosikan perkhidmatan menerusi SMS rawak. Penipu akan meminta ''yuran guaman'' atau ''deposit insurans'' pendahuluan sebelum menghilangkan diri.',
  '["Abaikan SMS tawaran pinjaman segera yang mencurigakan ini", "Jangan sesekali menghantar wang pendahuluan kepada syarikat pinjaman peribadi", "Rujuk institusi perbankan berlesen yang sah jika memerlukan bantuan pembiayaan kewangan"]'::jsonb,
  '[{"text": "Mohon pinjaman melalui pautan tersebut dan bayar yuran pendahuluan yang diminta.", "safety": "bahaya"}, {"text": "Balas SMS ini untuk bertanyakan sama ada saya boleh meminjam RM10,000 dahulu.", "safety": "berisiko"}, {"text": "Abaikan iklan ini dan padam SMS ini bagi mengelakkan diri daripada terpedaya.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  23, null, true, true, 'hard', 'email', 'Lain-lain Jenis Modus Operandi', 'Investment Scam (Skim Cepat Kaya / Kripto Palsu)', 'Pelaburan Shariah Global <info@shariah-crypto-investment.org>', '4:00 PM',
  'PELUANG EMAS: Jana keuntungan pasif 300% dalam masa 48 jam sahaja! Skim pelaburan kripto patuh syariah yang diluluskan antarabangsa. Deposit serendah RM300 dan dapatkan pulangan RM900 dijamin selamat tanpa sebarang risiko kerugian: https://shariah-crypto-investment.org', true, 'Sebarang skim pelaburan yang menjanjikan keuntungan luar biasa tinggi (Skim Cepat Kaya) dalam tempoh singkat tanpa risiko kerugian adalah 100% penipuan kewangan.',
  '["Padamkan e-mel ini serta-merta", "Rujuk portal Alert List Bank Negara Malaysia (BNM) untuk memeriksa syarikat pelaburan tidak berlesen", "Jangan terpedaya dengan istilah ''Patuh Syariah'' or ''Dijamin Selamat'' yang digunakan sebarangan"]'::jsonb,
  '[{"text": "Daftar akaun di pautan tersebut dan labur RM300 untuk mencuba nasib.", "safety": "bahaya"}, {"text": "Balas e-mel untuk bertanyakan sijil kelulusan daripada Bank Negara Malaysia.", "safety": "berisiko"}, {"text": "Abaikan e-mel palsu ini dan padamkannya terus.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;

insert into public.scenarios (
  id, user_id, is_active, is_default, difficulty, type, category, technique, sender, timestamp,
  message, is_scam, explanation, recommended_actions, reply_options
) values (
  24, null, true, true, 'easy', 'phone', 'Lain-lain Jenis Modus Operandi', 'E-Commerce / Buyer Scam', 'Pembeli Mudah.my', 'Sedang Berlangsung',
  'PANGGILAN MASUK: Helo encik, saya sangat berminat nak beli barang yang encik iklankan di Mudah.my. Saya dah bayar guna akaun PayPal antarabangsa, tapi PayPal hantar e-mel kata wang ditangguhkan. Encik kena bayar ''yuran pengaktifan'' sebanyak RM200 ke akaun ejen tempatan untuk lepaskan bayaran tersebut.', true, 'Penipu menyamar sebagai pembeli, mendakwa telah memindahkan bayaran elektronik, and menghantar mesej/panggilan palsu yang mengarahkan penjual membayar ''yuran pengaktifan/pelepasan'' terlebih dahulu untuk memperoleh wang tersebut.',
  '["Jangan sesekali membayar sebarang yuran untuk membolehkan anda menerima wang jualan barangan anda", "Hanya terima pembayaran secara bersemuka (COD) atau pindahan bank langsung ke akaun bank anda sendiri", "Letakkan panggilan telefon serta-merta apabila diarahkan membuat pembayaran pendahuluan"]'::jsonb,
  '[{"text": "Bayar yuran pelepasan RM200 tersebut ke akaun ejen agar bayaran barangan saya dilepaskan.", "safety": "bahaya"}, {"text": "Minta pembeli tersebut menanggung sendiri yuran pelepasan akaun dan menolaknya dari harga barang.", "safety": "berisiko"}, {"text": "Letakkan panggilan telefon, abaikan tawaran pembeli tersebut, and sekat nombornya.", "safety": "selamat"}]'::jsonb
)
on conflict (id) do update set
  is_active = excluded.is_active,
  is_default = excluded.is_default,
  difficulty = excluded.difficulty,
  type = excluded.type,
  category = excluded.category,
  technique = excluded.technique,
  sender = excluded.sender,
  timestamp = excluded.timestamp,
  message = excluded.message,
  is_scam = excluded.is_scam,
  explanation = excluded.explanation,
  recommended_actions = excluded.recommended_actions,
  reply_options = excluded.reply_options;


-- =============================================================================
-- 2. PANDUAN PENIPUAN (scam_guides: 5 scam types + 4 communication guides)
-- =============================================================================
insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Phishing & Smishing', 'scam_type', 1, true, 'mail', 'muted',
  'Penipuan melalui e-mel, SMS, WhatsApp, atau mesej lain yang menyamar sebagai organisasi sah seperti bank, agensi kerajaan, syarikat penghantaran, atau jenama terkenal dengan tujuan mencuri maklumat peribadi dan kewangan.',
  '["Penipu menghantar mesej yang mendakwa akaun anda dikunci atau bungkusan tertahan.", "Mesej mengandungi pautan ke laman web palsu yang kelihatan hampir sama dengan laman web rasmi.", "Apabila anda memasukkan maklumat peribadi atau perbankan, penipu akan mencurinya secara langsung."]'::jsonb,
  '["Mesej mengatakan akaun anda dikunci secara tiba-tiba.", "Diminta mengesahkan maklumat akaun melalui pautan yang diberikan.", "Alamat pengirim kelihatan pelik atau ada perbezaan kecil daripada organisasi sebenar.", "Menggunakan bahasa mendesak seperti \"bertindak sekarang\" atau \"akaun digantung\".", "Lampiran fail atau invois yang mencurigakan.", "Ucapan am seperti \"Dear customer\" dan kesalahan ejaan/tatabahasa."]'::jsonb,
  '["Jangan sekali-kali klik pada pautan atau muat turun lampiran yang mencurigakan.", "Jangan balas mesej tersebut, padamkannya segera.", "Tandakan mesej atau e-mel tersebut sebagai spam/junk.", "Imbas peranti anda dengan antivirus jika anda telah terklik pautan."]'::jsonb,
  '["Tukar kata laluan perbankan dan akaun penting anda dengan segera.", "Hubungi bank anda dengan kadar segera sekiranya maklumat perbankan telah didedahkan."]'::jsonb,
  '["Hubungi National Scam Response Centre (NSRC) di talian 997.", "Laporkan kepada MCMC di aduan.skmm.gov.my, PDRM CCID, atau bank anda."]'::jsonb,
  'ZOZGQeG8avQ', 'Video: Modus Operandi Phishing & Smishing di Malaysia', null, '+60 11-2893 4812', '[RM0.00 BANK]: Akaun perbankan anda telah DISEKAT kerana aktiviti mencurigakan. Sila klik pautan segera untuk aktifkan semula akaun: http://maybank2u-keselamatan-kemaskini.top/verify', 'Bank tidak pernah menggunakan nombor telefon bimbit peribadi (+6011) atau pautan domain yang bukan rasmi (.top) untuk sebarang notifikasi akaun.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Penyamaran Pihak Berkuasa & Agensi Kerajaan', 'scam_type', 2, true, 'user_check', 'muted',
  'Penipuan di mana penipu menyamar sebagai ahli keluarga, rakan, pegawai kerajaan (PDRM, LHDN), pekerja bank, jenama terkenal, atau selebriti untuk memperdayakan anda.',
  '["Penipu mencipta akaun media sosial atau WhatsApp palsu menggunakan nama dan gambar orang sebenar.", "Mereka menghantar mesej mendakwa ada kecemasan dan memerlukan bantuan kewangan segera.", "Mereka menggunakan Caller ID palsu (spoofing), logo rasmi palsu, atau teknologi deepfake/suara AI untuk meyakinkan mangsa."]'::jsonb,
  '["Permintaan wang secara tiba-tiba atas alasan kecemasan.", "Akaun baru yang mencurigakan dengan sejarah aktiviti yang sangat sedikit.", "Penggunaan e-mel peribadi (seperti Gmail) untuk urusan rasmi agensi kerajaan.", "Video atau rakaman suara yang kelihatan/kedengaran tidak semula jadi.", "Peluang pelaburan atau promosi hadiah yang disokong oleh \"selebriti\" tanpa pengesahan."]'::jsonb,
  '["Hubungi terus individu tersebut melalui nombor telefon yang anda memang ketahui sah.", "Sahkan identiti pegawai atau agensi melalui saluran/laman web rasmi mereka.", "Semak umur akaun media sosial, bilangan rakan bersama, dan sejarah hantarannya.", "Jangan sesekali klik pautan atau memindahkan wang secara tergesa-gesa."]'::jsonb,
  '["Laporkan akaun palsu tersebut kepada platform media sosial berkenaan.", "Tukar kata laluan dan aktifkan Pengesahan 2-Faktor (2FA) pada akaun anda.", "Beritahu rakan-rakan dan keluarga anda mengenai penyamaran tersebut.", "Hubungi bank segera jika wang telah dipindahkan dan buat laporan polis."]'::jsonb,
  '["Hubungi National Scam Response Centre (NSRC) di talian 997.", "Laporkan kepada PDRM CCID di talian 03-2610 1559 atau Balai Polis berhampiran."]'::jsonb,
  'wFk7hH9T4V8', 'Video: Taktik Penyamaran Polis, Mahkamah & LHDN (Macau Scam)', null, 'Panggilan Caller ID (+603-2610 1559)', '"Saya Inspektor Azman dari Bukit Aman. Akaun bank anda terlibat dalam sindiket dadah antarabangsa berjumlah RM2.3 juta. Waran tangkap telah dikeluarkan! Untuk elak reman, pindahkan semua simpanan anda ke akaun audit sementara mahkamah sekarang juga!"', 'PDRM, Mahkamah, atau LHDN TIDAK PERNAH mengarahkan sebarang pemindahan wang ke akaun lain melalui telefon dan tidak pernah mengendalikan siasatan jenayah melalui WhatsApp.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Penipuan Sokongan Teknikal & Bank', 'scam_type', 3, true, 'monitor_play', 'muted',
  'Penipu menyamar sebagai kakitangan sokongan teknikal atau pegawai bank untuk mendapatkan akses ke peranti atau akaun kewangan anda bagi mencuri wang dan data peribadi.',
  '["Pop-up amaran virus palsu muncul pada pelayar web meminta anda hubungi nombor sokongan.", "Penipu mendesak anda pasang perisian kawalan jauh (TeamViewer, AnyDesk) untuk akses peranti.", "Penipu menyamar sebagai pegawai bank dan mendakwa akaun anda terlibat dalam aktiviti haram.", "Mereka meminta OTP/TAC, PIN, atau maklumat kad melalui telefon atau pautan.", "Ada yang menggunakan Caller ID Spoofing supaya nombor mereka kelihatan seperti nombor bank rasmi.", "Mangsa diarahkan pindahkan wang ke \"akaun selamat\" yang sebenarnya dikawali penipu."]'::jsonb,
  '["Syarikat teknologi atau bank menghubungi anda secara tiba-tiba tanpa sebarang permintaan.", "Dakwaan komputer anda dijangkiti virus atau akaun bank anda disekat.", "Didesak memasang aplikasi kawalan peranti jarak jauh.", "Bank tidak pernah meminta OTP, TAC, PIN, atau kata laluan melalui telefon atau WhatsApp.", "Diminta pindahkan wang ke akaun lain atas sebab \"keselamatan\" atau \"siasatan\".", "Nombor telefon kelihatan seperti nombor bank rasmi tetapi meminta tindakan luar biasa."]'::jsonb,
  '["Letak telefon segera jika menerima panggilan sokongan teknikal atau bank yang mencurigakan.", "Jangan sesekali pasang aplikasi kawalan jauh atau kongsi OTP/TAC kepada sesiapa.", "Tutup pop-up palsu dengan selamat (guna Task Manager jika pelayar terkunci).", "Sahkan dengan bank menggunakan nombor rasmi di belakang kad atau laman web bank.", "Jangan ikut arahan pindah wang walaupun kononnya \"pegawai bank\" yang minta."]'::jsonb,
  '["Putuskan sambungan internet peranti anda dengan kadar segera.", "Nyahpasang semua perisian akses jauh yang dipasang oleh penipu.", "Hubungi bank dengan segera untuk bekukan akaun dan hentikan sebarang transaksi.", "Tukar semua kata laluan akaun penting dan imbas peranti daripada malware.", "Minta chargeback jika bayaran dibuat menggunakan kad kredit.", "Buat laporan polis dan laporkan kepada Bank Negara Malaysia."]'::jsonb,
  '["National Scam Response Centre (NSRC): 997.", "Cyber999: 1-300-88-2999.", "Bank Negara Malaysia: 1-300-88-5465.", "PDRM CCID: 03-2610 1559."]'::jsonb,
  'f0sTz_3mJkY', 'Video: Modus Operandi Scam Pegawai Bank & Pop-up Virus', null, 'Amaran Keselamatan / SMS (+6013-882 1904)', '"AMARAN: Komputer atau telefon anda dikesan dijangkiti virus perbankan berbahaya. Untuk elak akaun simpanan disekat, segera pasang aplikasi kawalan jauh AnyDesk atau klik pautan ini untuk juruteknik kami bantu: http://support-security-clean.net"', 'Jangan sesekali pasang aplikasi AnyDesk atau TeamViewer atas arahan orang lain. Bank tidak pernah meminta anda berkongsi akses skrin atau memberikan nombor TAC/OTP.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Cabutan Bertuah & Hadiah Palsu', 'scam_type', 4, true, 'gift', 'muted',
  'Penipuan di mana mangsa diberitahu mereka telah memenangi hadiah lumayan, loteri, atau pertandingan walaupun mereka tidak pernah menyertainya, sebagai umpan untuk memeras wang.',
  '["Mangsa menerima SMS, e-mel, atau mesej media sosial yang mendakwa mereka memenangi hadiah eksklusif.", "Penipu meminta mangsa membuat bayaran awal (cukai, duti kastam, yuran proses) sebelum hadiah boleh dihantar.", "Mangsa diarahkan ke laman web palsu untuk mengisi maklumat kad kredit/perbankan."]'::jsonb,
  '["Hadiah yang ditawarkan terlalu tidak realistik atau terlalu bagus untuk dipercayai.", "Pengumuman kemenangan untuk pertandingan yang tidak pernah anda sertai.", "Diminta membuat bayaran awal bagi menuntut hadiah (syarikat sah tidak akan berbuat demikian).", "Tekanan psikologi seperti \"tawaran tamat hari ini\" atau \"peluang terakhir anda\".", "E-mel atau mesej rasmi yang dihantar daripada domain e-mel yang mencurigakan."]'::jsonb,
  '["Jangan balas mesej tersebut, jangan klik pautan, dan sekat penghantar segera.", "Lakukan carian Google menggunakan nama pertandingan ditambah dengan perkataan \"scam\".", "Hubungi terus syarikat rasmi yang kononnya menganjurkan pertandingan melalui saluran rasmi."]'::jsonb,
  '["Hubungi bank anda dengan kadar segera untuk membekukan akaun atau kad bank anda.", "Minta pengembalian caj (chargeback) sekiranya anda membayar menggunakan kad kredit.", "Lakukan tetapan semula kilang (factory reset) pada telefon jika anda telah memuat turun aplikasi yang mencurigakan.", "Buat laporan polis rasmi dengan segera."]'::jsonb,
  '["Hubungi National Scam Response Centre di 997.", "Laporkan kepada MCMC dan PDRM CCID."]'::jsonb,
  '8z3YnI9Q2bE', 'Video: Taktik Cabutan Bertuah & Hadiah Wang Tunai Palsu', null, 'SMS Notifikasi Hadiah (+6019-338 7201)', '"TAHNIAH! Nombor telefon anda telah dipilih memenangi Hadiah Utama Cabutan Bertuah Shopee / Petronas bernilai RM50,000 Tunai! Sila hubungi Pegawai Khidmat Pelanggan En. Razak di WhatsApp 011-xxxxxxx dan buat bayaran duti setem sebanyak RM350 untuk menuntut hadiah."', 'Penganjur peraduan sah tidak akan meminta sebarang bayaran wang pendahuluan untuk menuntut hadiah kemenangan. Jika perlu bayar untuk menang, itu adalah SCAM.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Penipuan Penyamar Keluarga', 'scam_type', 5, true, 'users', 'muted',
  'Penipuan di mana penipu menyamar sebagai ahli keluarga atau rakan rapat untuk meminta wang atau maklumat peribadi sensitif atas alasan kecemasan.',
  '["Penipu mengklon akaun media sosial atau WhatsApp menggunakan gambar dan nama orang yang anda kenali.", "Mereka menggunakan nombor telefon baru dengan alasan telefon lama telah hilang, rosak, atau bertukar nombor.", "Mengirim mesej mendesak meminta pinjaman wang kecemasan untuk membayar bil, hutang, atau urusan kecemasan lain.", "Menggunakan teknologi klon suara AI atau deepfake video untuk meniru wajah dan suara ahli keluarga."]'::jsonb,
  '["Permintaan wang secara tiba-tiba ke akaun bank pihak ketiga (akaun keldai) atas nama orang lain.", "Menghubungi menggunakan nombor baru dan meminta anda memadam atau mengabaikan nombor telefon lama mereka.", "Bahasa, panggilan manja, atau gaya mesej yang janggal dan berbeza daripada kebiasaan.", "Mengelak daripada menjawab panggilan suara atau video langsung dengan pelbagai alasan teknikal."]'::jsonb,
  '["Tamatkan perbualan dan terus hubungi nombor telefon lama/rasmi orang tersebut untuk pengesahan.", "Tanya soalan peribadi (soalan ujian) yang hanya diketahui oleh anda berdua untuk menguji identiti mereka.", "Semak nama pemilik akaun bank penerima terlebih dahulu (jangan pindah jika nama berbeza daripada nama ahli keluarga).", "Jangan sesekali memindahkan wang secara tergesa-gesa tanpa pengesahan lisan."]'::jsonb,
  '["Hubungi bank anda dengan kadar segera untuk membekukan akaun dan transaksi.", "Laporkan akaun palsu atau WhatsApp tersebut kepada platform media sosial berkaitan.", "Beritahu ahli keluarga dan rakan-rakan lain mengenai penyamaran tersebut agar mereka tidak turut terkena.", "Buat laporan polis rasmi dengan membawa bukti tangkapan skrin dan transaksi bank."]'::jsonb,
  '["Hubungi National Scam Response Centre (NSRC) di talian 997.", "Laporkan kepada PDRM CCID atau balai polis berhampiran."]'::jsonb,
  '6qG1Y7T6GjM', 'Video: Taktik Scammer Menyamar Sebagai Anak / Ahli Keluarga', null, 'WhatsApp Nombor Baru (+6011-6482 9102)', '"Assalamualaikum mak/ayah. Telefon saya jatuh dalam air tadi rosak teruk, ni saya guna nombor sementara kawan saya. Mak, boleh tolong transferkan RM900 ke akaun kawan saya ni dulu tak? Urgent sangat nak bayar bil bengkel petang ni mak. Nanti esok gaji saya ganti balik."', 'Scammer sentiasa menggunakan alasan "telefon rosak" dan meminta wang dipindahkan ke akaun pihak ketiga (keldai akaun). Sentiasa telefon nombor asal ahli keluarga untuk mendengar suara sebenar mereka sebelum buat apa-apa pemindahan.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Perlindungan Penipuan WhatsApp', 'communication_guide', 1, true, 'message_square', 'muted',
  'Lindungi Diri Anda di WhatsApp: Ketahui cara mengenal pasti dan mengelakkan penipuan WhatsApp yang menyasarkan rakyat Malaysia. Daripada mesej palsu hinggalah penipuan penyamaran. Lebih 30% penipuan dalam talian di Malaysia bermula di WhatsApp.',
  '["Pemberitahuan Penghantaran Palsu: Scammer menghantar mesej menyamar sebagai syarikat kurier dan meminta anda mengklik pautan atau membayar yuran. (Contoh: Bungkusan anda ditahan di kastam. Klik di sini untuk membayar yuran kastam RM15: [pautan berniat jahat])", "Penipuan Penyamaran: Penipu menyamar sebagai rakan atau ahli keluarga anda untuk meminta pemindahan wang dengan segera. (Contoh: Hi, ini anak mak. Telefon saya rosak, boleh tak transfer wang sikit dengan segera?)", "Penipuan Tawaran Pekerjaan: Perekrut palsu menawarkan kerja dari rumah berpendapatan tinggi yang memerlukan pembayaran pendahuluan. (Contoh: Jana RM5000/sebulan bekerja dari rumah! Hanya bayar yuran pendaftaran RM300 untuk bermula.)", "Skim Pelaburan: Skim cepat kaya yang menjanjikan pulangan tidak masuk akal untuk mata wang kripto, forex, atau pelaburan lain. (Contoh: Sertai kumpulan pelaburan eksklusif kami! Jaminan pulangan 300% dalam masa 30 hari!)", "Khidmat Pelanggan Palsu: Penipu menyamar sebagai kakitangan sokongan rasmi syarikat untuk meminta maklumat peribadi atau pembayaran. (Contoh: Akaun anda telah digantung. Hubungi pasukan sokongan kami di [nombor palsu] untuk mengaktifkannya semula.)"]'::jsonb,
  '["Mesej daripada nombor tidak dikenali yang mendakwa mereka adalah seseorang yang anda kenali", "Permintaan mendesak untuk wang atau maklumat peribadi", "Pautan yang dipendekkan (bit.ly, tinyurl, dll.)", "Kesilapan ejaan dan tatabahasa dalam mesej rasmi", "Tawaran yang kelihatan terlalu bagus untuk menjadi kenyataan", "Tekanan untuk bertindak segera tanpa masa untuk membuat pengesahan", "Permintaan untuk beralih ke platform perbualan yang lain", "Mesej yang tidak diminta mengenai hadiah, bayaran balik, atau bungkusan"]'::jsonb,
  '["Aktifkan pengesahan dua langkah di tetapan WhatsApp", "Jangan sesekali berkongsi kod OTP atau TAC dengan sesiapa melalui WhatsApp", "Sahkan identiti dengan menelefon individu tersebut menggunakan nombor mereka yang anda ketahui", "Jangan klik pautan yang mencurigakan - taip URL secara manual", "Gunakan ciri Lihat Kod Keselamatan WhatsApp untuk kenalan penting", "Berhati-hati dengan mesej daripada nombor menggunakan kod negara asing", "Sekat dan laporkan akaun yang mencurigakan dengan segera", "Jangan muat turun fail daripada penghantar yang tidak dikenali", "Sahkan nombor telefon syarikat melalui laman web rasmi mereka", "Aktifkan tetapan privasi untuk mengehadkan siapa yang boleh memasukkan anda ke dalam kumpulan WhatsApp"]'::jsonb,
  '["Tangkap layar perbualan tersebut sebagai bukti", "Sekat nombor penipu tersebut di WhatsApp", "Laporkan akaun kepada WhatsApp (Tekan lama pada mesej > Lapor)", "Jika wang telah dipindahkan, hubungi bank anda dengan segera", "Buat laporan polis di CCID PDRM (03-2610-1559)", "Lapor kepada talian hotline Cyber999 SKMM (1-300-88-2999)", "Kongsi nombor penipu di ScamChecker untuk memberi amaran kepada orang lain"]'::jsonb,
  '["Talian Hotline PDRM CCID: 03-2610-1559", "Talian Hotline Cyber999: 1-300-88-2999", "Bank Negara (BNMTELELINK): 1-300-88-5465"]'::jsonb,
  '3d8K1VqJ5Z8', 'Video: Lindungi WhatsApp Daripada Digodam & Diperdaya', null, 'WhatsApp Nombor Asing (+62 812-9938 1204)', '"Hai, bungkusan kurier anda telah tiba di pusat agihan tetapi alamat tidak lengkap. Sila klik pautan ini untuk sahkan penghantaran dan bayar caj simpanan RM10: http://poslaju-express-redelivery.info/track"', 'Pos Laju atau J&T tidak pernah menghantar mesej WhatsApp menggunakan nombor luar negara untuk meminta pembayaran caj tambahan melalui pautan luar.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Perlindungan Penipuan E-mel', 'communication_guide', 2, true, 'mail', 'muted',
  'Perlindungan Phishing E-mel: Ketahui cara mengenal pasti dan mengelakkan penipuan e-mel termasuk pemancingan data, penyamaran e-mel, dan kompromi e-mel perniagaan. E-mel kekal sebagai vektor #1 untuk serangan siber di Malaysia.',
  '["E-mel Phishing Bank: E-mel palsu yang menyamar sebagai bank anda untuk meminta anda mengesahkan butiran akaun atau mengklik pautan berniat jahat. (Contoh: Subjek: SEGERA - Akaun Digantung. Klik di sini dalam masa 24 jam untuk mengaktifkan semula akaun anda.)", "Penipuan Penghantaran Bungkusan: E-mel yang mendakwa dari syarikat kurier tentang kegagalan penghantaran atau yuran kastam. (Contoh: Penghantaran bungkusan anda gagal. Bayar yuran penghantaran semula RM20 di sini: [pautan phishing])", "Penipuan Bayaran Balik Cukai: E-mel palsu daripada LHDN atau pihak berkuasa cukai yang menjanjikan bayaran balik atau mengancam dengan penalti. (Contoh: Anda layak menerima bayaran balik cukai sebanyak RM2,350. Klik di sini untuk menuntut dalam masa 7 hari.)", "Kompromi E-mel Perniagaan: Penipu menyamar sebagai eksekutif syarikat dan meminta pekerja memindahkan wang atau berkongsi data sensitif. (Contoh: Daripada: CEO ceo@syarikat-palsu.com - SEGERA: Pindahkan RM50,000 ke akaun ini segera untuk urusan pengambilalihan.)", "Penipuan Invois: Invois palsu atau permintaan pembayaran yang kelihatan sah tetapi mengubah hala pembayaran ke akaun penipu. (Contoh: Invois tertunggak. Akaun bank kami telah bertukar. Sila kemas kini butiran pembayaran dan masukkan wang ke akaun baharu.)"]'::jsonb,
  '["Sapaan umum (Pelanggan Dihormati, Pengguna Dihormati)", "Kesilapan ejaan dan tatabahasa", "Mewujudkan rasa terdesak atau ancaman (akaun akan ditutup, tindakan undang-undang)", "E-mel penghantar tidak sepadan dengan domain rasmi", "Lampiran yang mencurigakan (fail .exe, .zip daripada penghantar tidak dikenali)", "Pautan dengan URL yang salah eja atau domain pelik", "Permintaan untuk maklumat sensitif melalui e-mel", "Invois atau permintaan pembayaran yang tidak dijangka", "Tawaran yang terlalu bagus (hadiah, bayaran balik, harta pusaka)"]'::jsonb,
  '["Halakan kursor pada pautan untuk menyemak URL sebenar sebelum klik", "Sahkan alamat e-mel penghantar dengan teliti (semak alamat penuh, bukan nama paparan sahaja)", "Jangan sesekali memuat turun lampiran daripada penghantar tidak dikenali", "Taip URL bank atau laman web rasmi secara manual dan elakkan mengklik pautan e-mel", "Aktifkan penapis spam dan pastikan ia sentiasa dikemas kini", "Gunakan pengesahan e-mel (SPF, DKIM) untuk e-mel perniagaan", "Latih pekerja untuk mengenal pasti cubaan phishing", "Sentiasa sahkan permintaan pembayaran melalui saluran sekunder (panggilan telefon)", "Pastikan perisian dan pelanggan e-mel dikemas kini", "Laporkan e-mel mencurigakan kepada jabatan IT atau pembekal e-mel anda"]'::jsonb,
  '["Jangan klik sebarang pautan atau memuat turun lampiran", "Tandakan e-mel sebagai spam atau phishing dalam pelanggan e-mel anda", "Majukan e-mel phishing kepada pasukan penyalahgunaan pembekal e-mel anda", "Jika mereka menyamar sebagai sebuah syarikat, laporkan kepada e-mel rasmi syarikat tersebut", "Padamkan e-mel dari peti masuk dan tong sampah anda", "Jika anda telah klik pautan, tukar kata laluan anda dengan segera", "Jalankan imbasan antivirus jika anda telah memuat turun apa-apa", "Lapor kepada CyberSecurity Malaysia (cyber999@cybersecurity.my)"]'::jsonb,
  '["Talian Hotline PDRM CCID: 03-2610-1559", "Talian Hotline Cyber999: 1-300-88-2999", "Bank Negara (BNMTELELINK): 1-300-88-5465"]'::jsonb,
  '3d8K1VqJ5Z8', 'Video: Lindungi WhatsApp Daripada Digodam & Diperdaya', null, 'WhatsApp Nombor Asing (+62 812-9938 1204)', '"Hai, bungkusan kurier anda telah tiba di pusat agihan tetapi alamat tidak lengkap. Sila klik pautan ini untuk sahkan penghantaran dan bayar caj simpanan RM10: http://poslaju-express-redelivery.info/track"', 'Pos Laju atau J&T tidak pernah menghantar mesej WhatsApp menggunakan nombor luar negara untuk meminta pembayaran caj tambahan melalui pautan luar.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Perlindungan Penipuan SMS', 'communication_guide', 3, true, 'smartphone', 'muted',
  'Pencegahan Penipuan SMS: Lindungi diri anda daripada penipuan SMS termasuk pemberitahuan penghantaran palsu, amaran bank, dan penyamaran kerajaan. Jutaan mesej SMS penipuan dihantar kepada rakyat Malaysia setiap bulan.',
  '["SMS Penghantaran Palsu: Mesej yang mendakwa daripada perkhidmatan kurier (PosLaju, J&T, dll.) yang mengandungi pautan berniat jahat. (Contoh: PosLaju: Bungkusan anda gagal dihantar. Dijadualkan semula ke [tarikh]. Jejaki di sini: http://poslaju-my.com)", "Penipuan SMS Bank: Mesej palsu yang menyamar sebagai bank mengenai isu akaun, transaksi mencurigakan, atau sekatan kad. (Contoh: Maybank: Akaun anda digantung sementara kerana aktiviti mencurigakan. Sahkan sekarang: [pautan])", "Penyamaran Kerajaan: SMS yang mendakwa daripada LHDN, PDRM, JPJ, atau agensi lain mengenai saman, bayaran balik, atau isu undang-undang. (Contoh: LHDN: Anda mempunyai bayaran balik cukai yang belum dituntut sebanyak RM3,200. Klik untuk tuntut: [pautan phishing])", "Kecurian OTP/TAC: Penipu menelefon dan menyamar sebagai bank/syarikat meminta anda berkongsi OTP/TAC yang baru anda terima. (Contoh: Terima OTP: 123456. Kemudian pemanggil: Saya dari bank anda, tolong beritahu kod yang baru anda terima untuk pengesahan.)", "Penipuan Hadiah & Cabutan Bertuah: SMS mendakwa anda memenangi hadiah dari peraduan yang anda tidak pernah sertai. (Contoh: Tahniah! Anda memenangi RM50,000 dalam Cabutan Bertuah Shopee! Klik untuk tebus: [pautan scam])"]'::jsonb,
  '["Nombor penghantar tidak dikenali (terutamanya nombor antarabangsa)", "Kesilapan ejaan nama syarikat atau domain pelik pada pautan", "Taktik mendesak (bertindak dalam 24 jam, akaun akan ditutup)", "Permintaan untuk mengklik pautan atau memuat turun aplikasi", "Kesilapan ejaan dan tatabahasa", "Permintaan untuk maklumat peribadi atau kata laluan melalui SMS", "Hadiah dari peraduan yang anda tidak pernah sertai", "URL dipendekkan yang mencurigakan (bit.ly, dll.)", "Mesej tentang bungkusan yang tidak anda pesan"]'::jsonb,
  '["Jangan sesekali klik pautan dalam SMS yang tidak dijangka", "Buat pengesahan dengan menghubungi nombor rasmi (dari laman web/kad bank, bukan dari SMS)", "Semak nombor penghantar - syarikat rasmi menggunakan kod pendek atau nombor yang disahkan", "Jangan sesekali berkongsi kod OTP/TAC dengan sesiapa, walaupun mereka mendakwa dari bank anda", "Taip URL laman web rasmi secara manual dan elakkan klik pautan SMS", "Aktifkan penapis SMS pada telefon anda", "Simpan nombor rasmi syarikat untuk mengenali mesej yang sah", "Lebih berhati-hati dengan mesej yang mendesak atau berbaur ancaman", "Laporkan SMS penipuan kepada penyedia syarikat telekomunikasi anda", "Didik ahli keluarga, terutamanya warga emas, tentang penipuan SMS"]'::jsonb,
  '["Jangan klik sebarang pautan dalam SMS", "Tangkap layar mesej sebagai bukti", "Majukan SMS penipuan kepada SKMM di 15888 (untuk Malaysia)", "Sekat nombor penghantar pada telefon anda", "Lapor kepada penyedia perkhidmatan mudah alih anda (Maxis, Celcom, Digi, dll.)", "Jika anda klik pautan dan memasukkan butiran, hubungi bank anda dengan segera", "Tukar kata laluan yang terjejas dan aktifkan 2FA", "Buat laporan polis di CCID PDRM jika anda kehilangan wang", "Kongsi nombor penipu di ScamChecker untuk memberi amaran kepada orang lain"]'::jsonb,
  '["Talian Hotline PDRM CCID: 03-2610-1559", "Talian Hotline Cyber999: 1-300-88-2999", "Bank Negara (BNMTELELINK): 1-300-88-5465"]'::jsonb,
  '3d8K1VqJ5Z8', 'Video: Lindungi WhatsApp Daripada Digodam & Diperdaya', null, 'WhatsApp Nombor Asing (+62 812-9938 1204)', '"Hai, bungkusan kurier anda telah tiba di pusat agihan tetapi alamat tidak lengkap. Sila klik pautan ini untuk sahkan penghantaran dan bayar caj simpanan RM10: http://poslaju-express-redelivery.info/track"', 'Pos Laju atau J&T tidak pernah menghantar mesej WhatsApp menggunakan nombor luar negara untuk meminta pembayaran caj tambahan melalui pautan luar.'
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();

insert into public.scam_guides (
  title, section_type, sort_order, is_active, icon_key, theme_color_key,
  definition, how_it_works, warning_signs, what_to_do, if_already_scammed, reporting_contacts,
  youtube_video_id, youtube_video_title, example_image_path, example_sender, example_message, example_warning_notes
) values (
  'Perlindungan Penipuan Panggilan Telefon', 'communication_guide', 4, true, 'phone_call', 'muted',
  'Pencegahan Penipuan Panggilan Telefon: Ketahui cara mengenal pasti dan melindungi diri anda daripada penipuan panggilan suara termasuk penipuan Macau Scam, penyamaran pegawai bank, ugutan penguat kuasa, dan panggilan robotik automatik. Panggilan suara merupakan taktik manipulasi psikologi yang paling agresif dan mengakibatkan kerugian kewangan terbesar di Malaysia.',
  '["Penyamaran Agensi Penguatkuasa dan Mahkamah: Penipu menyamar sebagai pegawai polis, pegawai mahkamah, SPRM, atau LHDN yang mendakwa anda terlibat dalam jenayah penggubahan wang haram atau tunggakan cukai dan mengugut untuk menangkap anda. (Contoh: Panggilan mendakwa daripada Ibu Pejabat Polis Bukit Aman menyatakan akaun anda digunakan untuk transaksi dadah bernilai RM2.5 juta dan waran tangkap telah dikeluarkan atas nama anda.)", "Penipuan Pegawai Bank dan Kad Kredit: Pemanggil mendakwa daripada jabatan keselamatan bank menyatakan kad kredit anda telah digunakan di lokasi lain atau pinjaman peribadi telah diluluskan atas nama anda. (Contoh: Selamat pagi, saya dari Bahagian Pencegahan Penipuan Bank. Kami mengesan transaksi kad kredit sebanyak RM4,800 di KLIA. Sila sahkan atau batalkan transaksi ini segera.)", "Penipuan Pakej Kurier dan Kastam: Pemanggil mendakwa dari syarikat penghantaran bungkusan atau Jabatan Kastam menyatakan ada bungkusan haram yang dihantar atas nama anda dan memerlukan pembayaran rasmi untuk diselesaikan. (Contoh: Bungkusan anda mengandungi barang terlarang seperti kad pengenalan palsu dan ditahan di pejabat pos. Panggilan anda akan disambungkan terus ke balai polis untuk siasatan.)", "Kecurian Kod OTP dan Pengesahan Transaksi: Penipu mendakwa telah tersalah memasukkan nombor telefon anda untuk urusan bank dan memohon anda membaca kod pengesahan yang baru dihantar ke telefon anda. (Contoh: Maaf encik, saya tersilap letak nombor telefon semasa daftar akaun online. Boleh tolong beritahu nombor enam digit yang baru masuk ke SMS encik?)", "Panggilan Robotik Automatik Interaktif: Panggilan suara rakaman berkomputer yang menyamar sebagai kementerian, syarikat telekomunikasi, atau bank yang mengarahkan anda menekan butang nombor untuk bercakap dengan pegawai. (Contoh: Rakaman suara: Ini adalah amaran terakhir daripada Mahkamah Tinggi. Talian anda akan dipotong dalam tempoh dua jam. Tekan nombor sembilan untuk berhubung dengan pegawai bertugas.)", "Penipuan Penyamaran Suara Keluarga: Penipu menggunakan teknik tiruan suara atau penyamaran rakan lama atau ahli keluarga yang menangis atau terdesak meminta wang ikat jamin atau bayaran hospital kecemasan. (Contoh: Pemanggil menangis: Tolong saya, saya ditahan polis sebab kemalangan jalan raya. Tolong jangan beritahu sesiapa dan pindahkan wang jaminan RM10,000 ke akaun peguam ini segera.)"]'::jsonb,
  '["Pemanggil mendakwa dari agensi kerajaan tetapi menyambungkan panggilan anda terus ke balai polis atau mahkamah dalam satu talian", "Meminta anda memindahkan wang ke akaun peribadi pihak ketiga atau akaun audit keselamatan", "Menggunakan ugutan waran tangkap, akaun dibekukan, atau tindakan mahkamah segera", "Melarang anda memutuskan panggilan, berbincang dengan ahli keluarga, atau memberitahu pihak ketiga", "Meminta nombor kad pengenalan, nombor kad bank, nombor CVV di belakang kad, kata laluan, atau kod OTP", "Panggilan menggunakan nombor telefon bimbit peribadi atau nombor antarabangsa yang menyerupai nombor rasmi", "Menggunakan nada suara yang menengking, mendesak, atau cuba menimbulkan rasa panik dan takut", "Nada suara rakaman automatik yang meminta anda menekan nombor telefon tertentu", "Mendakwa wang dalam akaun bank anda perlu disiasat atau diaudit oleh Bank Negara Malaysia"]'::jsonb,
  '["Letakkan panggilan telefon dengan serta-merta jika pemanggil mula bercakap mengenai kes polis, cukai, mahkamah, atau pemindahan wang", "Sahkan sebarang dakwaan dengan menghubungi nombor rasmi agensi tersebut melalui carian sendiri di portal rasmi", "Ingat bahawa agensi kerajaan dan pihak polis tidak pernah menyelesaikan kes jenayah atau waran tangkap melalui telefon", "Bank Negara Malaysia dan pihak bank tidak pernah meminta pengguna memindahkan wang ke akaun audit keselamatan", "Jangan sesekali membacakan atau berkongsi kod OTP, TAC, nombor PIN, atau kata laluan kepada mana-mana pemanggil", "Pasang aplikasi pengesanan nombor telefon yang sah pada peranti anda untuk mengenal pasti panggilan penipuan", "Hubungi ahli keluarga secara terus melalui nombor yang anda simpan jika menerima panggilan kecemasan mengenai mereka", "Bertenang dan jangan panik apabila pemanggil cuba mengugut atau menggunakan bahasa yang mendesak", "Jangan tekan sebarang nombor pada papan kekunci telefon semasa menerima panggilan robotik automatik", "Jangan percayai paparan nombor pemanggil kerana penipu boleh memalsukan identiti nombor menggunakan teknologi pengklonan"]'::jsonb,
  '["Hentikan perbualan dan jangan buat sebarang pemindahan wang tambahan", "Hubungi Pusat Tindak Balas Penipuan Kebangsaan di talian 997 dengan kadar segera jika transaksi baru sahaja berlaku", "Hubungi bahagian khidmat pelanggan bank anda serta-merta untuk membekukan akaun dan menyekat kad perbankan", "Tangkap layar rekod panggilan telefon, nombor pemanggil, dan bukti transaksi pemindahan wang", "Buat laporan polis di Balai Polis berhampiran atau hubungi Jabatan Siasatan Jenayah Komersil PDRM", "Laporkan nombor pemanggil penipu tersebut kepada penyedia perkhidmatan telekomunikasi anda", "Sekat nombor telefon tersebut pada peranti mudah alih anda", "Kongsi nombor telefon penipu di portal SemakMule PDRM dan platform ScamChecker untuk memberi amaran kepada orang ramai"]'::jsonb,
  '["Pusat Tindak Balas Penipuan Kebangsaan (NSRC): 997", "Talian Hotline PDRM CCID: 03-2610-1559", "Talian Hotline Cyber999: 1-300-88-2999", "Bank Negara (BNMTELELINK): 1-300-88-5465"]'::jsonb,
  null, null, null, null, null, null
)
on conflict (title) do update set
  section_type = excluded.section_type,
  sort_order = excluded.sort_order,
  is_active = excluded.is_active,
  icon_key = excluded.icon_key,
  theme_color_key = excluded.theme_color_key,
  definition = excluded.definition,
  how_it_works = excluded.how_it_works,
  warning_signs = excluded.warning_signs,
  what_to_do = excluded.what_to_do,
  if_already_scammed = excluded.if_already_scammed,
  reporting_contacts = excluded.reporting_contacts,
  youtube_video_id = excluded.youtube_video_id,
  youtube_video_title = excluded.youtube_video_title,
  example_image_path = excluded.example_image_path,
  example_sender = excluded.example_sender,
  example_message = excluded.example_message,
  example_warning_notes = excluded.example_warning_notes,
  updated_at = now();
