# Bilgi Arena

Bilgi Arena; kullanıcıların bilgi yarışmalarına katılabildiği, puanlarını takip edebildiği ve arkadaşlarıyla çevrim içi rekabet edebildiği bir Flutter bitirme projesidir. Uygulama Firebase Authentication ile kullanıcı oturumlarını, Cloud Firestore ile yarışma ve skor verilerini yönetir.

## Özellikler

- E-posta/şifre veya Google hesabıyla kayıt ve giriş
- Tek oyunculu yarışmalar ve soru ilerlemesini kaydetme
- Oda koduyla arkadaşlarla çevrim içi yarışma: oda başına 2–10 oyuncu
- Çevrim içi oyun sırasında gerçek zamanlı oyuncu ve puan takibi
- Genel ve kategori bazlı liderlik tabloları
- Profil ve kullanıcı puanlarının görüntülenmesi
- Açık ve koyu tema

## Ekran Görüntüleri

| Giriş | Yarışma | Liderlik Tablosu | Çevrim İçi Lobi |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/Screenshot_1797549706.png" alt="Bilgi Arena giriş ekranı" width="180"> | <img src="screenshots/Screenshot_1797549860.png" alt="Bilgi Arena yarışma ekranı" width="180"> | <img src="screenshots/Screenshot_1797549815.jpeg" alt="Bilgi Arena liderlik tablosu" width="180"> | <img src="screenshots/Screenshot_1797549829.png" alt="Bilgi Arena çevrim içi lobi ve oda kodu" width="180"> |

## Teknolojiler

- **Flutter & Dart** — mobil uygulama ve kullanıcı arayüzü
- **Firebase Authentication** — e-posta/şifre ve Google ile kimlik doğrulama
- **Cloud Firestore** — yarışmalar, sorular, oyuncular ve puanlar
- **Provider** — tema durumu yönetimi
- **Google Fonts** — tipografi

## Gereksinimler

- Flutter SDK ve Dart SDK (proje, Dart `^3.10.3` ile tanımlanmıştır)
- Firebase projesi
- Android Studio veya VS Code ve hedef platform için gerekli Flutter araçları

## Kurulum ve Çalıştırma

1. Depoyu klonlayıp proje klasörüne geçin:

	```bash
	git clone https://github.com/yakupyigittek/bilgiArenaFlutter.git
	cd bilgiArenaFlutter
	```

2. Paketleri yükleyin:

	```bash
	flutter pub get
	```

3. Örnek Firebase yapılandırmasını gizli yerel dosyaya kopyalayın:

	```bash
	cp firebase_config.example.json .firebase-config.json
	```

	`.firebase-config.json` içindeki `YOUR_...` alanlarını kendi Firebase projenizin uygulama ayarlarıyla doldurun. Android, Web ve Windows için gereken Firebase app ID ve API key'leri Firebase Console'daki uygulama ayarlarından; Google Sign-In için Web OAuth client ID'sini Google Cloud Console'dan alın. Bu yerel dosya `.gitignore` içindedir; **gerçek değerleri örnek JSON'a veya Git'e eklemeyin**.

	Firebase Console'da **Authentication** bölümünden e-posta/şifre ve Google sağlayıcılarını etkinleştirin; **Cloud Firestore** oluşturup uygulamanın beklediği yarışma ve soru verilerini ekleyin. Firestore güvenlik kurallarını dağıtımdan önce uygulamanızın erişim modeline göre yapılandırın.

4. Uygulamayı bağlı cihazda veya emülatörde başlatın:

	```bash
	flutter run --dart-define-from-file=.firebase-config.json
	```

### Firebase ve gizli bilgiler

Gerçek Firebase değerleri ve Google Sign-In istemci kimliği `.firebase-config.json` içinde yerel tutulur. `lib/firebase_options.dart` ve `android/app/google-services.json` artık depoya eklenmez; Firebase ayarları `--dart-define-from-file` ile derleme sırasında verilir.

Firebase istemci yapılandırmasındaki API key ve uygulama kimlikleri tek başına servis hesabı parolası değildir; yine de Firebase erişimini güvenli **Security Rules** ile sınırlandırın, API anahtarlarını uygun uygulama/API kısıtlamalarıyla koruyun ve üretimde **Firebase App Check** kullanmayı değerlendirin. Servis hesabı JSON dosyalarını, `.env` dosyalarını ve Android imzalama anahtarlarını asla commit etmeyin. Daha önce public commit edilmiş gerçek bir sır varsa anahtarı iptal edip yenilemek ve Git geçmişini ayrıca temizlemek gerekir.

## Proje Yapısı

```text
lib/
├── models/      # Kullanıcı, soru, yarışma ve çevrim içi oda modelleri
├── screens/     # Giriş, ana sayfa, quiz, profil ve liderlik ekranları
├── services/    # Firebase Auth, Firestore ve uygulama servisleri
├── theme/       # Uygulama temaları
└── widgets/     # Yeniden kullanılabilir arayüz bileşenleri
screenshots/    # Uygulama ekran görüntüleri
```

## Geliştirme Kontrolleri

```bash
flutter analyze
flutter test
```

## Depo

[github.com/yakupyigittek/bilgiArenaFlutter](https://github.com/yakupyigittek/bilgiArenaFlutter)
