/// Soru veri modeli
/// Firestore'daki 'soru' koleksiyonundaki dökümanları temsil eder
class SoruModel {
  final int soruId;
  final String soruMetni;
  final List<String> secenekler; // A, B, C, D seçenekleri
  final String dogruCevap; // "A", "B", "C" veya "D"
  final String zorluk; // "kolay", "orta", "zor"
  final String? documentId; // Firestore document ID
  final String? kategoriId; // Kategori document ID

  SoruModel({
    required this.soruId,
    required this.soruMetni,
    required this.secenekler,
    required this.dogruCevap,
    required this.zorluk,
    this.documentId,
    this.kategoriId,
  });

  /// Firestore'dan gelen Map'i SoruModel'e dönüştürür
  factory SoruModel.fromFirestore(Map<String, dynamic> data, String docId) {
    // Debug: Firestore'dan gelen veriyi logla
    print('SoruModel.fromFirestore - Document ID: $docId');
    print('SoruModel.fromFirestore - Data keys: ${data.keys.toList()}');
    print('SoruModel.fromFirestore - Full data: $data');

    // Soru metnini farklı alan adlarından kontrol et
    String? soruMetni;
    if (data['soru_metni'] != null && (data['soru_metni'] as String).isNotEmpty) {
      soruMetni = data['soru_metni'] as String?;
    } else if (data['soru'] != null && (data['soru'] as String).isNotEmpty) {
      soruMetni = data['soru'] as String?;
    } else if (data['metin'] != null && (data['metin'] as String).isNotEmpty) {
      soruMetni = data['metin'] as String?;
    } else if (data['soru_text'] != null && (data['soru_text'] as String).isNotEmpty) {
      soruMetni = data['soru_text'] as String?;
    } else if (data['text'] != null && (data['text'] as String).isNotEmpty) {
      soruMetni = data['text'] as String?;
    }

    if (soruMetni == null || soruMetni.isEmpty) {
      print('UYARI: Soru metni bulunamadı! Document ID: $docId');
      print('Mevcut alanlar: ${data.keys.toList()}');
      soruMetni = 'Soru metni bulunamadı';
    } else {
      print('Soru metni bulundu: ${soruMetni.substring(0, soruMetni.length > 50 ? 50 : soruMetni.length)}...');
    }

    // secenekler listesi olarak geliyorsa direkt al, yoksa Map'ten çıkar
    List<String> seceneklerList = [];
    if (data['secenekler'] is List) {
      seceneklerList = (data['secenekler'] as List)
          .map((e) => e.toString())
          .toList();
      print('Seçenekler (List): $seceneklerList');
    } else if (data['secenekler'] is Map) {
      // Eğer Map formatında geliyorsa (A: "cevap", B: "cevap" şeklinde)
      final seceneklerMap = data['secenekler'] as Map<String, dynamic>;
      seceneklerList = ['A', 'B', 'C', 'D']
          .map((key) => seceneklerMap[key]?.toString() ?? '')
          .toList();
      print('Seçenekler (Map): $seceneklerList');
    } else {
      print('UYARI: Seçenekler bulunamadı veya beklenmeyen format!');
    }

    final soruId = data['soru_id'] as int? ?? 0;
    final dogruCevap = data['dogru_cevap'] as String? ?? '';
    final zorluk = data['zorluk'] as String? ?? 'orta';
    final kategoriId = data['kategori_id'] as String?;

    return SoruModel(
      soruId: soruId,
      soruMetni: soruMetni,
      secenekler: seceneklerList,
      dogruCevap: dogruCevap,
      zorluk: zorluk,
      documentId: docId,
      kategoriId: kategoriId,
    );
  }

  /// SoruModel'i Firestore'a kaydetmek için Map'e dönüştürür
  Map<String, dynamic> toFirestore() {
    return {
      'soru_id': soruId,
      'soru_metni': soruMetni,
      'secenekler': secenekler,
      'dogru_cevap': dogruCevap,
      'zorluk': zorluk,
    };
  }

  /// Verilen cevabın doğru olup olmadığını kontrol eder
  bool isDogruCevap(String cevap) {
    return cevap.toUpperCase() == dogruCevap.toUpperCase();
  }

  /// Zorluk seviyesine göre puan döndürür
  int get zorlukPuani {
    switch (zorluk.toLowerCase()) {
      case 'kolay':
        return 10;
      case 'orta':
        return 20;
      case 'zor':
        return 30;
      default:
        return 10;
    }
  }
}

