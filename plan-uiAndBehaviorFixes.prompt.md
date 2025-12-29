## Plan: Flutter UI + Theme + Progress fixes

Bu plan, 5 başlıktaki UI/akış problemlerini kalıcı şekilde düzeltmek için net dosya ve sembol referanslarıyla adımları toplar. Liderlik sekmeleri hizalanır, quiz “Sonraki” butonu sabitlenir, kalıcı karanlık mod eklenir, yarışma detay butonları taşmadan görünür ve başlat/devam davranışı ProgressService ile tutarlı hale getirilir.

### Steps
1. Düzenle `lib/screens/leaderboard_screen.dart` içinde `LeaderboardScreen` header: `SafeArea` üstte, TabBar’ı `Align(center)` ile ortala; `indicatorSize: TabBarIndicatorSize.tab`, `labelPadding` ve `indicatorPadding` ayarla; alternatif: `CupertinoSlidingSegmentedControl` ile “Genel/Kategori”.
2. Düzenle `lib/screens/quiz_screen.dart`: “Sonraki/Tamamla” butonunu `Scaffold.bottomNavigationBar`’a taşı; `SafeArea` + sabit yükseklik 56; gövde kaydırılabilir kalsın; `_showResult` durumu ile enable/disable yönet.
3. Tema altyapısı: ekle `shared_preferences` ve `provider` bağımlılıkları; oluştur `lib/services/theme_service.dart` `ThemeService extends ChangeNotifier` (persist ThemeMode); güncelle `lib/main.dart` `MaterialApp.themeMode`’u `ChangeNotifierProvider<ThemeService>` + `Consumer` ile bağla; ekle tema anahtarı `SwitchListTile` `lib/screens/profil_screen.dart` içinde “Tema” bölümüne.
4. Düzenle `lib/screens/yarisma_detay_screen.dart`: “Devam Et” ve “Yarışmayı Başlat” için `ElevatedButton.styleFrom(minimumSize: Size.fromHeight(56), padding: EdgeInsets.symmetric(...))`; `TextStyle`’da uygun `height` ve `overflow: TextOverflow.ellipsis`; alt kenar boşluklarını `SafeArea(bottom: true)` ile garanti et.
5. İlerleme/deneme yönetimi: oluştur `lib/services/progress_service.dart` (Firestore + lokal fallback) `getActiveAttempt`, `startNewAttempt`, `resumeAttempt`, `completeOrCancelAttempt`; güncelle `YarismaDetayScreen._startYarisma` ve `_continueYarisma` (aktif deneme varsa “Yeniden başlat?” onayı, iptal et ve yeni set üret); güncelle `lib/screens/quiz_screen.dart` başlatma bayraklarını (`startNew/resume`) ve yükleme akışını `ProgressService` ile hizala.

### Further Considerations
1. Sekme bileşeni tercihi: Option A TabBar (mevcut yapı) / Option B `CupertinoSlidingSegmentedControl` (iOS benzeri).
2. ProgressService lokal fallback: Option A sadece Firestore / Option B `SharedPreferences` ile “son soru index” ek buffer.

### File-level Change Checklist
- `pubspec.yaml`
  - dependencies: provider, shared_preferences ekle; versiyonları sabit ve Flutter 3.10+ ile uyumlu seç.
- `lib/services/theme_service.dart` (yeni)
  - API: `ThemeMode currentMode`, `Future<void> load()`, `void toggle(bool isDark)`, `Future<void> setMode(ThemeMode)`.
  - SharedPreferences anahtarı: `theme_mode`.
- `lib/main.dart`
  - `WidgetsFlutterBinding.ensureInitialized()` var; `ThemeService` örneğini `await load()` ile başlat ya da `FutureBuilder`/`ChangeNotifierProvider` içinde çöz.
  - `MaterialApp.theme` = `AppTheme.lightTheme`, `darkTheme` = `AppTheme.darkTheme`, `themeMode` = `context.watch<ThemeService>().currentMode`.
- `lib/screens/profil_screen.dart`
  - “Görünüm” kartı: `SwitchListTile` veya `ListTile` + `Switch` (etiket: “Karanlık Mod”).
  - Switch değeri `context.watch<ThemeService>().isDark`; `onChanged` => `context.read<ThemeService>().toggle(value)`.
- `lib/screens/leaderboard_screen.dart`
  - Header: `SafeArea(top: true, bottom: false)`; TabBar sarmalayıcı `Padding(horizontal: 16)` + `Align(alignment: Alignment.center)`.
  - TabBar: `indicator: BoxDecoration(borderRadius: 12, color: Colors.white)`, `indicatorSize: TabBarIndicatorSize.tab`, `labelPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)`, `isScrollable: false`.
  - Alternatif: `CupertinoSlidingSegmentedControl<int>`; state ile 0/1, içerikte `IndexedStack`.
- `lib/screens/quiz_screen.dart`
  - İçerikteki “Sonraki” buton bloğunu kaldır.
  - `Scaffold.bottomNavigationBar`: `SafeArea` içinde, `ConstrainedBox(minHeight: 56)`; buton `enabled: _showResult && !_isSubmitting`; son soru ise “Tamamla”.
  - Başlatma parametreleri: `final bool startNew`, `final bool resume`;
  - Yükleme akışı: `ProgressService` ile soru listesi ve son index tek yerden alınır.
- `lib/screens/yarisma_detay_screen.dart`
  - Buton stilleri: `minimumSize: Size.fromHeight(56)`, `textStyle` fontSize 18, `height: 1.2`, `overflow: ellipsis`.
  - Alt kısım: `SafeArea(bottom: true)` + `SizedBox(height: 12-16)`.
  - Davranış: “Devam Et” -> `progressService.getActiveAttempt()` ile `resume`; “Yarışmayı Başlat” -> aktif varsa `showDialog` ile onay; `completeOrCancelAttempt(cancel: true)` ardından `startNewAttempt()`.
- `lib/services/progress_service.dart` (yeni)
  - Contract:
    - `Future<Attempt?> getActiveAttempt({required String yarismaId, required String userId})`
    - `Future<Attempt> startNewAttempt({required String yarismaId, required String userId, required List<String> soruIds})`
    - `Future<Attempt?> resumeAttempt({required String yarismaId, required String userId})`
    - `Future<void> completeOrCancelAttempt({required String yarismaId, required String userId, bool cancel})`
  - İçeride servis/metot eşlemeleri: `getDevamEdenKatilim`, `kaydetKatilim`, `guncelleSonSoruIndex`, `tamamlaKatilim`.
  - Opsiyonel lokal cache: son index ve soruId listesi için `SharedPreferences`.
- `lib/theme/app_theme.dart`
  - Tema hazır; modlar `ThemeService` ile yönetilecek.

### Minimal Testing Steps
- Liderlik sekmeleri
  - “Genel/Kategori” başlığı farklı diller/uzun metinlerle taşma yapmıyor; gösterge metni taşmıyor.
  - Küçük ekran ve metin ölçeklendirme (%120, %140) ile hizalama korunuyor.
- Quiz “Sonraki” butonu
  - Uzun soru ve çok seçenekli durumda bile buton her zaman ekranda; SafeArea altında görünür.
  - Son soruda “Tamamla” oluyor ve submit sonrası geri dönüp Snackbar gösteriyor.
- Tema kalıcılığı
  - Profil ekranından Karanlık Mod aç/kapat; uygulamayı kapatıp açınca seçim korunuyor.
  - Açılışta göz kırpma olmaması (ilk frame’de doğru tema).
- Yarışma detay butonları
  - “Devam Et” ve “Yarışmayı Başlat” metinleri kesilmeden, min 56 px yükseklikle görünür.
  - iOS/Android ve farklı metin skalalarında taşma yok.
- Başlat/Devam davranışı
  - Aktif deneme varken “Devam Et” direkt kaldığı yerden açar.
  - Aktif deneme varken “Yarışmayı Başlat” onay ister; onay sonrası eski denemeyi iptal eder ve yeni soru setiyle sıfırdan başlar.
  - Aktif deneme yokken her iki buton doğru akışa gider.

### Further Considerations
1. Sekme bileşeni tercihi: Option A TabBar (mevcut estetikle uyum) / Option B Cupertino (iOS görünümü).
2. ProgressService lokal cache: Option A sadece Firestore (basit) / Option B SharedPreferences ile offline dayanıklılık.
3. Quiz alt bar: Option A bottomNavigationBar / Option B persistentBottomSheet (animasyonlu aç/kapa).
