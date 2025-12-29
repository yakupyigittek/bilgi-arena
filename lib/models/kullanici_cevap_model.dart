/// Kullanıcı cevap veri modeli
/// Firestore'daki 'kullanici_cevap' koleksiyonundaki dökümanları temsil eder
class KullaniciCevapModel {
  final String yarismaId; // Artık String (Document ID)
  final String soruId;    // Artık String (Document ID)
  final String kullaniciId;
  final String cevap; // "A", "B", "C" veya "D"
  final int puan; // Soru zorluğuna göre hesaplanan puan
  final DateTime? cevapZamani;
  final String? documentId; // Firestore document ID
  final String? kategoriId; // Sorunun ait olduğu kategori ID'si

  KullaniciCevapModel({
    required this.yarismaId,
    required this.soruId,
    required this.kullaniciId,
    required this.cevap,
    required this.puan,
    this.cevapZamani,
    this.documentId,
    this.kategoriId,
  });

  /// Firestore'dan gelen Map'i KullaniciCevapModel'e dönüştürür
  factory KullaniciCevapModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    // Timestamp'i DateTime'a çevir
    DateTime? cevapZamani;
    if (data['cevap_zamani'] != null) {
      if (data['cevap_zamani'] is DateTime) {
        cevapZamani = data['cevap_zamani'] as DateTime;
      } else {
        // Firestore Timestamp ise
        final timestamp = data['cevap_zamani'];
        if (timestamp != null) {
          cevapZamani = (timestamp as dynamic).toDate();
        }
      }
    }

    return KullaniciCevapModel(
      yarismaId: data['yarisma_id'] as String? ?? '',
      soruId: data['soru_id'] as String? ?? '',
      kullaniciId: data['kullanici_id'] as String? ?? '',
      cevap: data['cevap'] as String? ?? '',
      puan: data['puan'] as int? ?? 0,
      cevapZamani: cevapZamani,
      documentId: docId,
      kategoriId: data['kategori_id'] as String?,
    );
  }

  /// KullaniciCevapModel'i Firestore'a kaydetmek için Map'e dönüştürür
  Map<String, dynamic> toFirestore() {
    return {
      'yarisma_id': yarismaId,
      'soru_id': soruId,
      'kullanici_id': kullaniciId,
      'cevap': cevap,
      'puan': puan,
      'cevap_zamani': cevapZamani ?? DateTime.now(),
      if (kategoriId != null) 'kategori_id': kategoriId,
    };
  }
}

