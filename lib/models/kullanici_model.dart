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

  KullaniciModel({
    required this.uid,
    required this.email,
    required this.ad,
    required this.soyad,
    this.toplamPuan = 0,
    this.katilimSayisi = 0,
    this.olusturmaTarihi,
    this.documentId,
  });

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

    return KullaniciModel(
      uid: data['uid'] as String? ?? docId,
      email: data['email'] as String? ?? '',
      ad: data['ad'] as String? ?? '',
      soyad: data['soyad'] as String? ?? '',
      toplamPuan: data['toplam_puan'] as int? ?? 0,
      katilimSayisi: data['katilim_sayisi'] as int? ?? 0,
      olusturmaTarihi: olusturmaTarihi,
      documentId: docId,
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
}


