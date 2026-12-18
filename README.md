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

| Giriş | Yarışma | Liderlik Tablosu |
|:---:|:---:|:---:|
| <img src="screenshots/Screenshot_1797549706.png" alt="Bilgi Arena giriş ekranı" width="220"> | <img src="screenshots/Screenshot_1797549860.png" alt="Bilgi Arena yarışma ekranı" width="220"> | <img src="screenshots/Screenshot_1797549815.jpeg" alt="Bilgi Arena liderlik tablosu" width="220"> |

> Güvenlik notu: Lobi ekranı görüntüsünde gerçek bir oda davet kodu göründüğü için bu kod gizlenene kadar galeriye eklenmedi.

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

3. Firebase yapılandırmanızı projeye ekleyin. Kendi Firebase projeniz için FlutterFire CLI ile platform yapılandırmasını oluşturun:

	```bash
	dart pub global activate flutterfire_cli
	flutterfire configure
	```

	Android'de Firebase Console'dan indirilen `google-services.json` dosyasını `android/app/` altına ekleyin. Firebase Console'da **Authentication** bölümünden e-posta/şifre ve Google sağlayıcılarını etkinleştirin; **Cloud Firestore** oluşturup uygulamanın beklediği yarışma ve soru verilerini ekleyin. Firestore güvenlik kurallarını dağıtımdan önce uygulamanızın erişim modeline göre yapılandırın.

4. Uygulamayı bağlı cihazda veya emülatörde başlatın:

	```bash
	flutter run
	```

### Firebase ve gizli bilgiler

`google-services.json` ve `lib/firebase_options.dart`, uygulamanın Firebase'e bağlanması için kullanılan istemci yapılandırmalarıdır. Bunlarda proje kimliği ve istemci API anahtarları bulunabilir; Firebase istemci anahtarları uygulamanın içinde dağıtıldığından gizli kimlik bilgisi (şifre veya servis hesabı anahtarı) olarak değerlendirilmemelidir. Depo taramasında servis hesabı özel anahtarı veya OAuth istemci sırrı bulunmadı.

Kendi Firebase projenizle çalışırken yapılandırmaları yenileyin. Firestore erişimini güvenli **Security Rules** ile sınırlandırın, API anahtarlarını uygun uygulama/API kısıtlamalarıyla koruyun ve üretimde **Firebase App Check** kullanmayı değerlendirin. Servis hesabı JSON dosyalarını, `.env` dosyalarını ve Android imzalama anahtarlarını asla commit etmeyin; `.gitignore` bu yerel dosyaları dışarıda tutacak kuralları içerir. Daha önce commit edilmiş bir sır varsa yalnızca `.gitignore` eklemek yeterli olmaz: anahtarı iptal edip yenileyin ve Git geçmişini ayrıca temizleyin.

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
