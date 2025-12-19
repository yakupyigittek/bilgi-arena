import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/yarisma_model.dart';

/// Yarışma işlemleri için servis sınıfı
/// Firestore'daki 'yarisma' ve 'yarisma_soru' koleksiyonlarıyla çalışır
class YarismaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Aktif yarışmaları getirir
  Stream<List<YarismaModel>> getAktifYarismalar() {
    return _firestore
        .collection('yarisma')
        .where('durum', isEqualTo: 'aktif')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => YarismaModel.fromFirestore(
                doc.data(),
                doc.id,
              ))
          .toList();
    });
  }

  /// Belirli bir yarışmanın detaylarını getirir
  Future<YarismaModel?> getYarismaDetay(String yarismaDocumentId) async {
    try {
      final doc = await _firestore
          .collection('yarisma')
          .doc(yarismaDocumentId)
          .get();

      if (doc.exists) {
        return YarismaModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Yarışma detayları alınırken bir hata oluştu: $e';
    }
  }

  /// Bir yarışmadaki soru sayısını getirir
  /// yarisma_soru koleksiyonunda yarisma_id'si eşleşen dökümanları sayar.
  Future<int> getYarismaSoruSayisi(String yarismaDocumentId) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_soru')
          .where('yarisma_id', isEqualTo: yarismaDocumentId)
          .get();

      return querySnapshot.docs.length;
    } catch (e) {
      throw 'Yarışma soru sayısı alınırken bir hata oluştu: $e';
    }
  }

  /// Bir yarışmanın tüm soru ID'lerini sıralı olarak getirir.
  /// ID'ler String (Document ID) olarak döndürülür.
  Future<List<String>> getYarismaSoruIdleri(String yarismaDocumentId) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_soru')
          .where('yarisma_id', isEqualTo: yarismaDocumentId)
          .orderBy('soru_sirasi', descending: false)
          .get();

      final soruIdleri = querySnapshot.docs
          .map((doc) => doc.data()['soru_id'] as String)
          .toList();
          
      return soruIdleri;
    } catch (e) {
      // Hata durumunda veya sıralama alanı yoksa sırasız getirmeyi dene
      try {
        final querySnapshot = await _firestore
            .collection('yarisma_soru')
            .where('yarisma_id', isEqualTo: yarismaDocumentId)
            .get();

        final soruIdleri = querySnapshot.docs
            .map((doc) => doc.data()['soru_id'] as String)
            .toList();
        return soruIdleri;
      } catch (e2) {
        throw 'Yarışma soruları alınırken bir hata oluştu: $e2';
      }
    }
  }
}
