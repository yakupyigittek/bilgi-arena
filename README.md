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

| Giriş | Yarışma |
|:---:|:---:|
| <img src="screenshots/Screenshot_1797549706.png" alt="Bilgi Arena giriş ekranı" width="280"> | <img src="screenshots/Screenshot_1797549860.png" alt="Bilgi Arena yarışma ekranı" width="280"> |

> Not: Diğer ekran görüntülerinde kullanıcı e-posta adresleri ve oda kodu göründüğü için herkese açık README galerisine eklenmedi.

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

> Bu depodaki Firebase yapılandırma dosyaları mevcut Firebase projesine aittir. Kendi Firebase projenizle çalıştırırken yapılandırmaları yenileyin; servis hesap anahtarlarını veya özel kimlik bilgilerini depoya eklemeyin.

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
