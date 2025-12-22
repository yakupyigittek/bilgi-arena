# Rastgele Soru Seçimi Kullanım Kılavuzu

## 🎯 Özellik

Artık yarışmalarda belirli bir kategoriden rastgele 10 soru seçilebilir. Örneğin: Yazılım kategorisinde 25 soru varsa, her yarışma başlatıldığında bu 25 sorudan rastgele 10 tanesi seçilir.

## 📋 Firestore Ayarları

### 1. Yarışma Koleksiyonuna `kategori_id` Ekleyin

Firebase Console'da **yarisma** koleksiyonunuzu açın ve her yarışma dökümanına `kategori_id` alanı ekleyin:

```json
{
  "yarisma_id": 0,
  "baslik": "Yazılım",
  "baslangic_zamani": "2025-01-01T00:00:00.000Z",
  "bitis_zamani": "2026-01-01T00:00:00.000Z",
  "durum": "aktif",
  "kategori_id": "LJ9nKeMW68dVRtAQkaiw"  // ← YENİ ALAN
}
```

**Kategori ID Nasıl Bulunur?**
1. Firebase Console → Firestore Database
2. `kategori` koleksiyonunu açın
3. "Yazılım" kategorisinin Document ID'sini kopyalayın
4. Bu ID'yi yarışmanın `kategori_id` alanına yazın

### 2. Örnek Yazılım Kategorisi ID'si

Sizin durumunuzda:
```
kategori_id: "LJ9nKeMW68dVRtAQkaiw"
```

## 🚀 Nasıl Çalışır?

### Kod Akışı

1. **Kullanıcı yarışmayı başlatır** (`yarisma_detay_screen.dart`)
2. **Quiz ekranı açılır** (`quiz_screen.dart`)
3. **Soru yükleme fonksiyonu çalışır:**
   ```dart
   if (widget.yarisma.kategoriId != null) {
     // Yeni yöntem: Kategori bazlı rastgele seçim
     soruIdleri = await _yarismaService.getRastgeleSoruIdleri(
       kategoriId: widget.yarisma.kategoriId!,
       soruSayisi: 10,  // 10 soru seçilir
     );
   } else {
     // Eski yöntem: yarisma_soru koleksiyonundan
     soruIdleri = await _yarismaService.getYarismaSoruIdleri(...);
   }
   ```

### Rastgele Seçim Algoritması

`yarisma_service.dart` içindeki `getRastgeleSoruIdleri()` fonksiyonu:

1. **Kategori ID'sine göre tüm soruları çeker:**
   ```dart
   .collection('soru')
   .where('kategori_id', isEqualTo: kategoriId)
   .get();
   ```

2. **25 sorudan rastgele 10 tanesini seçer:**
   ```dart
   final random = Random();
   for (int i = 0; i < 10; i++) {
     final randomIndex = random.nextInt(mevcutIdler.length);
     seciliSoruIdleri.add(mevcutIdler[randomIndex]);
     mevcutIdler.removeAt(randomIndex);  // Tekrar seçilmesin
   }
   ```

3. **Seçilen 10 soru ID'sini döndürür**

## 📊 Veri Yapısı

### Soru Koleksiyonu (`soru`)

```
soru/
  ├─ soru_id_1/
  │   ├─ soru_metni: "Java'da hangi..."
  │   ├─ kategori_id: "LJ9nKeMW68dVRtAQkaiw"
  │   ├─ secenekler: {...}
  │   ├─ dogru_cevap: "B"
  │   └─ puan: 5
  │
  ├─ soru_id_2/
  │   ├─ kategori_id: "LJ9nKeMW68dVRtAQkaiw"
  │   └─ ...
  ...
  └─ soru_id_25/
```

### Yarışma Koleksiyonu (`yarisma`)

```
yarisma/
  └─ yarisma_doc_id/
      ├─ yarisma_id: 0
      ├─ baslik: "Yazılım"
      ├─ durum: "aktif"
      └─ kategori_id: "LJ9nKeMW68dVRtAQkaiw"  ← Önemli!
```

## ✅ Test Senaryosu

### Manuel Test:

1. **Firebase Console'da yarışmaya `kategori_id` ekleyin:**
   ```
   kategori_id: LJ9nKeMW68dVRtAQkaiw
   ```

2. **Uygulamayı çalıştırın:**
   ```bash
   flutter run
   ```

3. **Yarışmayı başlatın:**
   - Ana sayfadan "Yazılım" yarışmasına tıklayın
   - "Başlat" butonuna basın

4. **Sorular rastgele mi kontrol edin:**
   - Her başlatmada farklı sorular gelmeli
   - Toplam 10 soru olmalı
   - Her soru "Yazılım" kategorisinden olmalı

### Beklenen Sonuç:

```
Yarışma 1. Başlatma:
├─ Soru 1: "Python'da decorator..."
├─ Soru 2: "Git'te branch..."
├─ ...
└─ Soru 10: "Docker container..."

Yarışma 2. Başlatma (farklı sorular):
├─ Soru 1: "JWT nedir..."
├─ Soru 2: "NoSQL avantajı..."
├─ ...
└─ Soru 10: "Async/Await..."
```

## 🔧 Özelleştirme

### Soru Sayısını Değiştirme

`quiz_screen.dart` dosyasında:

```dart
soruIdleri = await _yarismaService.getRastgeleSoruIdleri(
  kategoriId: widget.yarisma.kategoriId!,
  soruSayisi: 15,  // 10 → 15 yapın
);
```

### Farklı Kategoriler İçin

Her yarışmaya farklı kategori ID atayın:

```
Yazılım Yarışması:
  kategori_id: "LJ9nKeMW68dVRtAQkaiw"

Matematik Yarışması:
  kategori_id: "matematik_kategori_id"

Tarih Yarışması:
  kategori_id: "tarih_kategori_id"
```

## 🐛 Sorun Giderme

### "Bu kategoride soru bulunamadı" Hatası

**Sebep:** Kategori ID yanlış veya o kategoride soru yok.

**Çözüm:**
1. Firebase Console'da `soru` koleksiyonunu kontrol edin
2. `kategori_id: "LJ9nKeMW68dVRtAQkaiw"` olan soruların olduğunu doğrulayın
3. En az 10 soru olmalı

### Aynı Sorular Tekrar Geliyor

**Sebep:** `kategori_id` alanı boş veya `null`.

**Çözüm:**
1. Yarışma dökümanına `kategori_id` alanını ekleyin
2. Uygulamayı yeniden başlatın

### Bazı Sorular Gösterilmiyor

**Sebep:** Sorularda `kategori_id` alanı eksik.

**Çözüm:**
Firebase Console'da tüm sorulara `kategori_id` ekleyin:
```
kategori_id: "LJ9nKeMW68dVRtAQkaiw"
```

## 📝 Notlar

- ✅ Her yarışma başlatıldığında farklı sorular gelir
- ✅ Aynı sorunun tekrar gelmesi engellenir
- ✅ 25 sorudan az varsa (örn. 8), tümü gösterilir
- ✅ Eski yarışmalar (kategori_id olmayan) eskisi gibi çalışır
- ✅ Geriye uyumlu tasarım

## 🎉 Sonuç

Artık yazılım kategorinizdeki 25 sorudan her yarışmada rastgele 10 soru seçilecek! Bu özellik:

- ✅ Kullanıcı deneyimini iyileştirir
- ✅ Her seferinde farklı sorular sunar
- ✅ Yarışmaları daha dinamik yapar
- ✅ Hile yapılmasını zorlaştırır

İyi yarışmalar! 🚀

