/// Yarışma veri modeli
/// Firestore'daki 'yarisma' koleksiyonundaki dökümanları temsil eder
class YarismaModel {
  final int yarismaId;
  final String baslangicZamani; // ISO format string
  final String bitisZamani; // ISO format string
  final String durum; // "aktif" | "pasif"
  final String? _yarismaAdi; // Yarışma adı (Firestore'dan)
  final String? documentId; // Firestore document ID
  final String? kategoriId; // Kategori ID (Firestore'dan)

  YarismaModel({
    required this.yarismaId,
    required this.baslangicZamani,
    required this.bitisZamani,
    required this.durum,
    String? yarismaAdi,
    this.documentId,
    this.kategoriId,
  }) : _yarismaAdi = yarismaAdi;

  /// Firestore'dan gelen Map'i YarismaModel'e dönüştürür
  factory YarismaModel.fromFirestore(Map<String, dynamic> data, String docId) {
    // Yarışma adını farklı alan adlarından kontrol et
    String? yarismaAdi;
    if (data['yarisma_adi'] != null) {
      yarismaAdi = data['yarisma_adi'] as String?;
    } else if (data['baslik'] != null) {
      yarismaAdi = data['baslik'] as String?;
    } else if (data['ad'] != null) {
      yarismaAdi = data['ad'] as String?;
    } else if (data['title'] != null) {
      yarismaAdi = data['title'] as String?;
    }

    return YarismaModel(
      yarismaId: data['yarisma_id'] as int? ?? 0,
      baslangicZamani: data['baslangic_zamani'] as String? ?? '',
      bitisZamani: data['bitis_zamani'] as String? ?? '',
      durum: data['durum'] as String? ?? 'pasif',
      yarismaAdi: yarismaAdi,
      documentId: docId,
      kategoriId: data['kategori_id'] as String?,
    );
  }

  /// YarismaModel'i Firestore'a kaydetmek için Map'e dönüştürür
  Map<String, dynamic> toFirestore() {
    return {
      'yarisma_id': yarismaId,
      'baslangic_zamani': baslangicZamani,
      'bitis_zamani': bitisZamani,
      'durum': durum,
      if (_yarismaAdi != null) 'yarisma_adi': _yarismaAdi,
      if (kategoriId != null) 'kategori_id': kategoriId,
    };
  }

  /// Yarışmanın aktif olup olmadığını kontrol eder
  bool get isAktif => durum == 'aktif';

  /// Yarışma adını döndürür (yarismaAdi varsa onu, yoksa "Yarışma #ID" döndürür)
  String get displayName {
    if (_yarismaAdi != null && _yarismaAdi.isNotEmpty) {
      return _yarismaAdi;
    }
    return 'Yarışma #$yarismaId';
  }

  /// Geriye uyumluluk için (deprecated - displayName kullanın)
  @Deprecated('Use displayName instead')
  String get yarismaAdi => displayName;
}

