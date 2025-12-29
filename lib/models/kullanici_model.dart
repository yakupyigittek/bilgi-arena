/// Kullanıcı veri modeli
/// Firestore'daki 'kullanici' koleksiyonundaki dökümanları temsil eder
class KullaniciModel {
  final String uid;
  final String email;
  final String ad;
  final String soyad;
  final int toplamPuan;
  final int katilimSayisi;
  final DateTime? olusturmaTarihi;
  final String? documentId; // Firestore document ID
  final Map<String, int> kategoriPuanlari; // Kategori ID -> Puan mapping

  KullaniciModel({
    required this.uid,
    required this.email,
    required this.ad,
    required this.soyad,
    this.toplamPuan = 0,
    this.katilimSayisi = 0,
    this.olusturmaTarihi,
    this.documentId,
    Map<String, int>? kategoriPuanlari,
  }) : kategoriPuanlari = kategoriPuanlari ?? {};

  /// Firestore'dan gelen Map'i KullaniciModel'e dönüştürür
  factory KullaniciModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    // Timestamp'i DateTime'a çevir
    DateTime? olusturmaTarihi;
    if (data['olusturmaTarihi'] != null) {
      if (data['olusturmaTarihi'] is DateTime) {
        olusturmaTarihi = data['olusturmaTarihi'] as DateTime;
      } else {
        // Firestore Timestamp ise
        final timestamp = data['olusturmaTarihi'];
        if (timestamp != null) {
          olusturmaTarihi = (timestamp as dynamic).toDate();
        }
      }
    }

    // Kategori puanlarını parse et
    Map<String, int> kategoriPuanlari = {};
    if (data['kategori_puanlari'] != null) {
      final kategoriPuanlariMap = data['kategori_puanlari'] as Map<String, dynamic>?;
      if (kategoriPuanlariMap != null) {
        kategoriPuanlari = kategoriPuanlariMap.map(
          (key, value) => MapEntry(key, (value as num).toInt()),
        );
      }
    }

    return KullaniciModel(
      uid: data['uid'] as String? ?? docId,
      email: data['email'] as String? ?? '',
      ad: data['ad'] as String? ?? '',
      soyad: data['soyad'] as String? ?? '',
      toplamPuan: data['toplam_puan'] as int? ?? 0,
      katilimSayisi: data['katilim_sayisi'] as int? ?? 0,
      olusturmaTarihi: olusturmaTarihi,
      documentId: docId,
      kategoriPuanlari: kategoriPuanlari,
    );
  }

  /// KullaniciModel'i Firestore'a kaydetmek için Map'e dönüştürür
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'ad': ad,
      'soyad': soyad,
      'toplam_puan': toplamPuan,
      'katilim_sayisi': katilimSayisi,
      'olusturmaTarihi': olusturmaTarihi ?? DateTime.now(),
      'kategori_puanlari': kategoriPuanlari,
    };
  }

  /// Kullanıcının tam adını döndürür
  String get tamAd => '$ad $soyad';

  /// Kullanıcının baş harflerini döndürür (avatar için)
  String get basHarfler {
    final adBas = ad.isNotEmpty ? ad[0].toUpperCase() : '';
    final soyadBas = soyad.isNotEmpty ? soyad[0].toUpperCase() : '';
    return '$adBas$soyadBas';
  }

  /// Belirli bir kategoriden toplanan puanı döndürür
  int getKategoriPuan(String kategoriId) {
    return kategoriPuanlari[kategoriId] ?? 0;
  }
}



