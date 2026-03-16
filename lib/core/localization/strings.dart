abstract class AppStrings {
  String get appName;
  String get languageCode;
  String get languageName;

  // Onboarding
  String stepOf(int step, int total);
  String get obLangTitle;
  String get obLangDesc;
  String get obAppsTitle;
  String get obAppsDesc;
  String get obModeTitle;
  String get obModeDesc;
  String get modeWarnTitle;
  String get modeWarnDesc;
  String get modeBlockTitle;
  String get modeBlockDesc;
  String get remindMeEvery;
  String get blockAfterLabel;
  String get swipes;
  String get swipesToday;
  String get obPermTitle;
  String get obPermDesc;
  String get btnContinue;
  String get btnSkipForNow;
  String get btnAllow;
  String get btnAllowed;
  String get btnSave;

  // Permissions / Setup
  String get permissions;
  String get setupDesc;
  String get stepAccessTitle;
  String get stepAccessDesc;
  String get stepBatteryTitle;
  String get stepBatteryDesc;
  String get stepAutostartTitle;
  String get stepAutostartDesc;
  String get stepPopupTitle;
  String get stepPopupDesc;
  String get privacyNote;
  String get finishSetupTitle;
  String get finishSetupDesc;

  // Accessibility Disclosure
  String get a11yDisclosureTitle;
  String get a11yDisclosureIntro;
  String get a11yReadsTitle;
  String get a11yReadsBody;
  String get a11yWhyTitle;
  String get a11yWhyBody;
  String get a11yPrivateTitle;
  String get a11yPrivateBody;
  String get a11yControlTitle;
  String get a11yControlBody;
  String get a11yAgree;

  // Dashboard
  String nextCheckInAt(int count);
  String feedsLockAt(int count);
  String checkInEveryCaption(int count);
  String hardBlockCaption(int count);
  String get justCountingCaption;
  String get protectionOn;
  String get protectionOnDesc;
  String get protectionOff;
  String get protectionOffDesc;
  String get statToday;
  String get statBreaks;
  String get statSaved;
  String get swipesTodayHeader;
  String get moodCalm;
  String get moodTired;
  String get moodFried;
  String get snoozedTitle;
  String get snoozedDesc;
  String get resumeBtn;
  String get demoSwipeBtn;

  // Settings / Blocklist
  String get settings;
  String get whenToStop;
  String get checkInsTitle;
  String get checkInsDesc;
  String get checkInEveryLabel;
  String get hardBlockTitle;
  String get off;
  String blockAfterSwipes(int count);
  String get checkInSheetTitle;
  String get checkInSheetHint;
  String get hardBlockSheetTitle;
  String get hardBlockSheetHint;
  String get appsToWatch;
  String get general;
  String get floatingCounterTitle;
  String get floatingCounterDesc;
  String get language;
  String get needsAction;
  String get allSet;
  String get previewBreak;
  String get supportTitle;
  String get becomeSupporter;
  String get becomeSupporterDesc;
  String get about;
  String get viewSource;
  String get licenses;
  String get licensesDesc;
  String get openSourceFooter;

  // Break & Overlay Preview
  String get breakCheckInTitle;
  String get breakCheckInQuote;
  String swipesInARow(int count);
  String get breakHardBlockTitle;
  String breakHardBlockBody(int limit);
  String get stopHere;
  String get keepGoing;
  String get snoozeForToday;
  String get breakPreviewBadge;
  String get previewModeCheckIn;
  String get previewModeHardBlock;

  // Thank You / Support Sheet
  String get thanksTitle;
  String get thanksBody;
  String get thanksCta;
  String get thanksLater;
  String get thanksFreeNote;
  String get supporterThanksTitle;
  String get supporterThanksDesc;
  String get supporterClose;
}

class EnStrings implements AppStrings {
  const EnStrings();

  @override
  String get appName => 'Unscroll';
  @override
  String get languageCode => 'en';
  @override
  String get languageName => 'English';

  @override
  String stepOf(int step, int total) => 'STEP $step OF $total';
  @override
  String get obLangTitle => 'Choose your language';
  @override
  String get obLangDesc => 'You can change this later in Settings.';
  @override
  String get obAppsTitle => 'Which apps pull you in?';
  @override
  String get obAppsDesc => 'Unscroll only counts swipes in the apps you pick.';
  @override
  String get obModeTitle => 'How should Unscroll stop you?';
  @override
  String get obModeDesc => 'Pick one. You can change it any time.';
  @override
  String get modeWarnTitle => 'Check in with me';
  @override
  String get modeWarnDesc => 'Every few swipes, choose to keep going or stop.';
  @override
  String get modeBlockTitle => 'Block me';
  @override
  String get modeBlockDesc =>
      'Feeds lock for the rest of the day at a number you choose.';
  @override
  String get remindMeEvery => 'Remind me every';
  @override
  String get blockAfterLabel => 'Block after';
  @override
  String get swipes => 'swipes';
  @override
  String get swipesToday => 'swipes today';
  @override
  String get obPermTitle => 'Last step: permissions';
  @override
  String get obPermDesc =>
      'A few quick steps so Unscroll can count your swipes and keep running.';
  @override
  String get btnContinue => 'Continue';
  @override
  String get btnSkipForNow => 'Skip for now';
  @override
  String get btnAllow => 'Allow';
  @override
  String get btnAllowed => 'Allowed';
  @override
  String get btnSave => 'Save';

  @override
  String get permissions => 'Permissions';
  @override
  String get setupDesc =>
      'A few quick steps so Unscroll can count your swipes and keep running.';
  @override
  String get stepAccessTitle => 'Allow accessibility';
  @override
  String get stepAccessDesc =>
      'Lets Unscroll notice swipes in short-video apps.';
  @override
  String get stepBatteryTitle => 'Keep it running';
  @override
  String get stepBatteryDesc =>
      'Stops your phone from closing Unscroll in the background.';
  @override
  String get stepAutostartTitle => 'Allow autostart';
  @override
  String get stepAutostartDesc =>
      'Brings Unscroll back after you close it or restart your phone.';
  @override
  String get stepPopupTitle => 'Background pop-ups';
  @override
  String get stepPopupDesc =>
      'Lets the break screen open Unscroll while another app is open.';
  @override
  String get privacyNote =>
      'Everything stays on your phone. Unscroll never reads your messages or uploads anything.';
  @override
  String get finishSetupTitle => 'Finish setup';
  @override
  String get finishSetupDesc =>
      'Unscroll needs permission to see when you scroll.';

  @override
  String get a11yDisclosureTitle => 'Before you turn on Accessibility';
  @override
  String get a11yDisclosureIntro =>
      "Unscroll uses Android's Accessibility Service to count short videos. Here is exactly what it does with it.";
  @override
  String get a11yReadsTitle => 'What it reads';
  @override
  String get a11yReadsBody =>
      'Only in the short-video apps you picked (TikTok, Instagram, YouTube, Facebook, X): which screen is open, and the creator name and caption of the video on screen.';
  @override
  String get a11yWhyTitle => 'Why';
  @override
  String get a11yWhyBody =>
      'To know when you are in a video feed, to recognise each video so it is counted once, and to show the counter, check-ins and block screen on top of the feed.';
  @override
  String get a11yPrivateTitle => 'What stays private';
  @override
  String get a11yPrivateBody =>
      'Everything is processed on your phone by our Rust core. Only a short hash of each video is kept, never the text, and nothing is sent anywhere.';
  @override
  String get a11yControlTitle => "You're in control";
  @override
  String get a11yControlBody =>
      'You can turn it off any time in Android Settings > Accessibility. Without it, Unscroll cannot count videos.';
  @override
  String get a11yAgree => 'Agree and continue';

  @override
  String nextCheckInAt(int count) => 'Next check-in at $count';
  @override
  String feedsLockAt(int count) => 'Feeds lock at $count';
  @override
  String checkInEveryCaption(int count) =>
      "You'll get a check-in every $count swipes.";
  @override
  String hardBlockCaption(int count) =>
      'Feeds stay locked for the day at $count swipes.';
  @override
  String get justCountingCaption => 'Just counting. No check-ins or blocks.';
  @override
  String get protectionOn => 'Protection is on';
  @override
  String get protectionOnDesc => 'Watching your selected short-video feeds';
  @override
  String get protectionOff => 'Protection is off';
  @override
  String get protectionOffDesc => 'Turn on to start counting';
  @override
  String get statToday => 'Today';
  @override
  String get statBreaks => 'Breaks';
  @override
  String get statSaved => 'Saved';
  @override
  String get swipesTodayHeader => 'Swipes today';
  @override
  String get moodCalm => 'CALM';
  @override
  String get moodTired => 'TIRED';
  @override
  String get moodFried => 'FRIED';
  @override
  String get snoozedTitle => 'Snoozed for today';
  @override
  String get snoozedDesc => 'Check-ins and blocks are off until tomorrow.';
  @override
  String get resumeBtn => 'Resume';
  @override
  String get demoSwipeBtn => '+10 test swipes';

  @override
  String get settings => 'Settings';
  @override
  String get whenToStop => 'When to stop';
  @override
  String get checkInsTitle => 'Check-ins';
  @override
  String get checkInsDesc => 'You decide: keep going or stop.';
  @override
  String get checkInEveryLabel => 'Check in every';
  @override
  String get hardBlockTitle => 'Hard block';
  @override
  String get off => 'Off';
  @override
  String blockAfterSwipes(int count) => 'Block after $count swipes';
  @override
  String get checkInSheetTitle => 'Check in every how many swipes?';
  @override
  String get checkInSheetHint =>
      'A break screen asks if you want to keep going each time you reach this many swipes.';
  @override
  String get hardBlockSheetTitle => 'Block after how many swipes?';
  @override
  String get hardBlockSheetHint =>
      'Once you reach this number, short-video feeds stay locked until tomorrow.';
  @override
  String get appsToWatch => 'Apps to watch';
  @override
  String get general => 'General';
  @override
  String get floatingCounterTitle => 'Floating counter';
  @override
  String get floatingCounterDesc => 'A small counter on screen while you scroll.';
  @override
  String get language => 'Language';
  @override
  String get needsAction => 'Needs action';
  @override
  String get allSet => 'All set';
  @override
  String get previewBreak => 'Preview break screen';
  @override
  String get supportTitle => 'Support Unscroll';
  @override
  String get becomeSupporter => 'Support the project';
  @override
  String get becomeSupporterDesc => '100% free & offline · powered by Rust';
  @override
  String get about => 'About';
  @override
  String get viewSource => 'Unscroll Architecture';
  @override
  String get licenses => 'Licenses';
  @override
  String get licensesDesc => 'Unscroll and the libraries it uses';
  @override
  String get openSourceFooter =>
      'Unscroll · Cyber Calm Edition · Built with Rust + Flutter';

  @override
  String get breakCheckInTitle => 'Still worth it?';
  @override
  String get breakCheckInQuote =>
      'The real world holds infinitely more meaning than an endless algorithmic feed.';
  @override
  String swipesInARow(int count) => '$count swipes in a row';
  @override
  String get breakHardBlockTitle => 'Done for today';
  @override
  String breakHardBlockBody(int limit) =>
      "You hit your limit of $limit swipes. Feeds stay blocked until tomorrow.";
  @override
  String get stopHere => 'Stop here';
  @override
  String get keepGoing => 'Keep going';
  @override
  String get snoozeForToday => 'Snooze for today';
  @override
  String get breakPreviewBadge => 'Break screen preview';
  @override
  String get previewModeCheckIn => 'Check-in';
  @override
  String get previewModeHardBlock => 'Hard block';

  @override
  String get thanksTitle => 'Thanks for using Unscroll';
  @override
  String get thanksBody =>
      'Unscroll runs 100% offline with a Rust FFI core and zero tracking. Take a breath and look up more often.';
  @override
  String get thanksCta => 'Keep mindful';
  @override
  String get thanksLater => 'Back to Dashboard';
  @override
  String get thanksFreeNote =>
      'Counting, check-ins and blocks stay free for everyone.';
  @override
  String get supporterThanksTitle => 'You are taking back your focus';
  @override
  String get supporterThanksDesc =>
      'One deep, conscious breath is worth more than a hundred short videos.';
  @override
  String get supporterClose => 'Back to Unscroll';
}

class IdStrings implements AppStrings {
  const IdStrings();

  @override
  String get appName => 'Unscroll';
  @override
  String get languageCode => 'id';
  @override
  String get languageName => 'Bahasa Indonesia';

  @override
  String stepOf(int step, int total) => 'LANGKAH $step DARI $total';
  @override
  String get obLangTitle => 'Pilih bahasa';
  @override
  String get obLangDesc => 'Kamu bisa mengubahnya nanti di Pengaturan.';
  @override
  String get obAppsTitle => 'Aplikasi mana yang bikin kamu lupa waktu?';
  @override
  String get obAppsDesc =>
      'Unscroll hanya menghitung swipe di aplikasi yang kamu pilih.';
  @override
  String get obModeTitle => 'Gimana Unscroll menghentikanmu?';
  @override
  String get obModeDesc => 'Pilih satu. Bisa diubah kapan saja.';
  @override
  String get modeWarnTitle => 'Check-in dengan aku';
  @override
  String get modeWarnDesc => 'Setiap beberapa swipe, pilih lanjut atau berhenti.';
  @override
  String get modeBlockTitle => 'Blokir aku';
  @override
  String get modeBlockDesc =>
      'Feed terkunci sampai besok di angka yang kamu pilih.';
  @override
  String get remindMeEvery => 'Ingatkan setiap';
  @override
  String get blockAfterLabel => 'Blokir setelah';
  @override
  String get swipes => 'swipe';
  @override
  String get swipesToday => 'swipe hari ini';
  @override
  String get obPermTitle => 'Langkah terakhir: izin';
  @override
  String get obPermDesc =>
      'Beberapa langkah singkat agar Unscroll bisa menghitung swipe dan tetap berjalan.';
  @override
  String get btnContinue => 'Lanjut';
  @override
  String get btnSkipForNow => 'Lewati dulu';
  @override
  String get btnAllow => 'Izinkan';
  @override
  String get btnAllowed => 'Diizinkan';
  @override
  String get btnSave => 'Simpan';

  @override
  String get permissions => 'Izin';
  @override
  String get setupDesc =>
      'Beberapa langkah singkat agar Unscroll bisa menghitung swipe dan tetap berjalan.';
  @override
  String get stepAccessTitle => 'Izinkan aksesibilitas';
  @override
  String get stepAccessDesc =>
      'Agar Unscroll bisa mendeteksi swipe di aplikasi video pendek.';
  @override
  String get stepBatteryTitle => 'Tetap berjalan';
  @override
  String get stepBatteryDesc =>
      'Agar HP tidak menutup Unscroll di latar belakang.';
  @override
  String get stepAutostartTitle => 'Izinkan mulai otomatis';
  @override
  String get stepAutostartDesc =>
      'Agar Unscroll jalan lagi setelah ditutup atau HP dinyalakan ulang.';
  @override
  String get stepPopupTitle => 'Pop-up latar belakang';
  @override
  String get stepPopupDesc =>
      'Agar layar istirahat bisa membuka Unscroll saat app lain terbuka.';
  @override
  String get privacyNote =>
      'Semua data tetap di HP kamu. Unscroll tidak membaca pesan atau mengunggah apa pun.';
  @override
  String get finishSetupTitle => 'Selesaikan pengaturan';
  @override
  String get finishSetupDesc =>
      'Unscroll butuh izin untuk tahu saat kamu scroll.';

  @override
  String get a11yDisclosureTitle => 'Sebelum menyalakan Aksesibilitas';
  @override
  String get a11yDisclosureIntro =>
      'Unscroll memakai Layanan Aksesibilitas Android untuk menghitung video pendek. Ini persis apa yang dilakukannya.';
  @override
  String get a11yReadsTitle => 'Apa yang dibaca';
  @override
  String get a11yReadsBody =>
      'Hanya di aplikasi video pendek yang kamu pilih (TikTok, Instagram, YouTube, Facebook, X): layar mana yang terbuka, serta nama kreator dan caption video yang sedang tampil.';
  @override
  String get a11yWhyTitle => 'Mengapa';
  @override
  String get a11yWhyBody =>
      'Untuk mengetahui saat kamu di feed video, mengenali tiap video agar dihitung sekali, dan menampilkan counter, check-in, serta layar blokir di atas feed.';
  @override
  String get a11yPrivateTitle => 'Yang tetap rahasia';
  @override
  String get a11yPrivateBody =>
      'Semuanya diproses di HP kamu oleh core Rust kami. Hanya hash pendek tiap video yang disimpan, bukan teksnya, dan tidak ada yang dikirim ke mana pun.';
  @override
  String get a11yControlTitle => 'Kamu pegang kendali';
  @override
  String get a11yControlBody =>
      'Kamu bisa mematikannya kapan saja di Pengaturan Android > Aksesibilitas. Tanpa ini, Unscroll tidak bisa menghitung video.';
  @override
  String get a11yAgree => 'Setuju dan lanjutkan';

  @override
  String nextCheckInAt(int count) => 'Check-in berikutnya di $count';
  @override
  String feedsLockAt(int count) => 'Feed terkunci di $count';
  @override
  String checkInEveryCaption(int count) =>
      'Kamu akan dapat check-in setiap $count swipe.';
  @override
  String hardBlockCaption(int count) =>
      'Feed terkunci seharian setelah $count swipe.';
  @override
  String get justCountingCaption =>
      'Hanya menghitung. Tanpa check-in atau blokir.';
  @override
  String get protectionOn => 'Proteksi aktif';
  @override
  String get protectionOnDesc => 'Memantau feed video pendek pilihanmu';
  @override
  String get protectionOff => 'Proteksi mati';
  @override
  String get protectionOffDesc => 'Nyalakan untuk mulai menghitung';
  @override
  String get statToday => 'Hari ini';
  @override
  String get statBreaks => 'Istirahat';
  @override
  String get statSaved => 'Dihemat';
  @override
  String get swipesTodayHeader => 'Swipe hari ini';
  @override
  String get moodCalm => 'TENANG';
  @override
  String get moodTired => 'LELAH';
  @override
  String get moodFried => 'JENUH';
  @override
  String get snoozedTitle => 'Dijeda untuk hari ini';
  @override
  String get snoozedDesc => 'Check-in dan blokir mati sampai besok.';
  @override
  String get resumeBtn => 'Lanjutkan';
  @override
  String get demoSwipeBtn => '+10 swipe uji';

  @override
  String get settings => 'Pengaturan';
  @override
  String get whenToStop => 'Kapan berhenti';
  @override
  String get checkInsTitle => 'Check-in';
  @override
  String get checkInsDesc => 'Kamu tentukan: lanjut atau berhenti.';
  @override
  String get checkInEveryLabel => 'Check-in setiap';
  @override
  String get hardBlockTitle => 'Blokir paksa';
  @override
  String get off => 'Mati';
  @override
  String blockAfterSwipes(int count) => 'Blokir setelah $count swipe';
  @override
  String get checkInSheetTitle => 'Check-in setiap berapa swipe?';
  @override
  String get checkInSheetHint =>
      'Setiap kelipatan angka ini, layar istirahat bertanya apakah kamu mau lanjut.';
  @override
  String get hardBlockSheetTitle => 'Blokir setelah berapa swipe?';
  @override
  String get hardBlockSheetHint =>
      'Setelah angka ini tercapai, feed video pendek terkunci sampai besok.';
  @override
  String get appsToWatch => 'Aplikasi yang dipantau';
  @override
  String get general => 'Umum';
  @override
  String get floatingCounterTitle => 'Counter melayang';
  @override
  String get floatingCounterDesc => 'Penghitung kecil di layar saat kamu scroll.';
  @override
  String get language => 'Bahasa';
  @override
  String get needsAction => 'Perlu tindakan';
  @override
  String get allSet => 'Semua siap';
  @override
  String get previewBreak => 'Lihat layar istirahat';
  @override
  String get supportTitle => 'Dukung Unscroll';
  @override
  String get becomeSupporter => 'Dukung project ini';
  @override
  String get becomeSupporterDesc => '100% gratis & offline · ditenagai Rust';
  @override
  String get about => 'Tentang';
  @override
  String get viewSource => 'Arsitektur Unscroll';
  @override
  String get licenses => 'Lisensi';
  @override
  String get licensesDesc => 'Unscroll dan library yang dipakai';
  @override
  String get openSourceFooter =>
      'Unscroll · Edisi Cyber Calm · Dibangun dengan Rust + Flutter';

  @override
  String get breakCheckInTitle => 'Masih mau lanjut?';
  @override
  String get breakCheckInQuote =>
      'Dunia nyata jauh lebih berharga daripada endless scrolling.';
  @override
  String swipesInARow(int count) => '$count swipe berturut-turut';
  @override
  String get breakHardBlockTitle => 'Cukup untuk hari ini';
  @override
  String breakHardBlockBody(int limit) =>
      'Kamu sudah mencapai batas $limit swipe. Feed diblokir sampai besok.';
  @override
  String get stopHere => 'Berhenti di sini';
  @override
  String get keepGoing => 'Lanjut';
  @override
  String get snoozeForToday => 'Jeda sampai besok';
  @override
  String get breakPreviewBadge => 'Pratinjau layar istirahat';
  @override
  String get previewModeCheckIn => 'Check-in';
  @override
  String get previewModeHardBlock => 'Blokir paksa';

  @override
  String get thanksTitle => 'Terima kasih sudah pakai Unscroll';
  @override
  String get thanksBody =>
      'Unscroll berjalan 100% offline dengan core Rust FFI tanpa pelacakan. Tarik napas dulu dan lihat sekitar.';
  @override
  String get thanksCta => 'Tetap sadar waktu';
  @override
  String get thanksLater => 'Kembali ke Dashboard';
  @override
  String get thanksFreeNote =>
      'Menghitung, check-in, dan blokir tetap gratis untuk semua.';
  @override
  String get supporterThanksTitle => 'Kendali ada di tanganmu';
  @override
  String get supporterThanksDesc =>
      'Satu napas dalam bernilai lebih dari 100 video singkat.';
  @override
  String get supporterClose => 'Kembali ke Unscroll';
}
