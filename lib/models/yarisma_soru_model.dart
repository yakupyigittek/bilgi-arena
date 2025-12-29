/// Yarışma-Soru ilişki modeli
/// Firestore'daki 'yarisma_soru' koleksiyonundaki dökümanları temsil eder
/// Bir yarışmada hangi soruların olduğunu belirtir
class YarismaSoruModel {
  final int yarismaId;
  final int soruId;
  final int? siraNo; // Sorunun yarışmadaki sırası
  final String? documentId; // Firestore document ID

  YarismaSoruModel({
    required this.yarismaId,
    required this.soruId,
    this.siraNo,
    this.documentId,
  });

  /// Firestore'dan gelen Map'i YarismaSoruModel'e dönüştürür
  factory YarismaSoruModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return YarismaSoruModel(
      yarismaId: data['yarisma_id'] as int? ?? 0,
      soruId: data['soru_id'] as int? ?? 0,
      siraNo: data['sira_no'] as int?,
      documentId: docId,
    );
  }

  /// YarismaSoruModel'i Firestore'a kaydetmek için Map'e dönüştürür
  Map<String, dynamic> toFirestore() {
    return {
      'yarisma_id': yarismaId,
      'soru_id': soruId,
      if (siraNo != null) 'sira_no': siraNo,
    };
  }
}



