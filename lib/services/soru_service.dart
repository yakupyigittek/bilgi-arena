import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/soru_model.dart';

/// Soru işlemleri için servis sınıfı
/// Firestore'daki 'soru' koleksiyonuyla çalışır
class SoruService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Birden fazla soru document ID'sine göre soruları getirir
  Future<List<SoruModel>> getSorularByIds(List<String> soruDocumentIds) async {
    try {
      if (soruDocumentIds.isEmpty) {
        return [];
      }

      List<SoruModel> tumSorular = [];
      // Firestore'da 'in' sorgusu maksimum 30 eleman alabilir.
      // Bu yüzden listeyi 30'arlı gruplara ayırarak sorgu atıyoruz.
      for (var i = 0; i < soruDocumentIds.length; i += 30) {
        final batchIds = soruDocumentIds
            .skip(i)
            .take(30)
            .toList();

        if (batchIds.isEmpty) continue;

        final querySnapshot = await _firestore
            .collection('soru')
            .where(FieldPath.documentId, whereIn: batchIds)
            .get();

        final sorular = querySnapshot.docs
            .map((doc) => SoruModel.fromFirestore(doc.data()!, doc.id))
            .toList();
        tumSorular.addAll(sorular);
      }
      return tumSorular;
    } catch (e) {
      throw 'Sorular getirilirken bir hata oluştu: $e';
    }
  }

  /// Belirli bir soru document ID'sine göre soruyu getirir
  Future<SoruModel?> getSoruByDocumentId(String documentId) async {
    try {
      final doc = await _firestore.collection('soru').doc(documentId).get();

      if (doc.exists) {
        return SoruModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Soru getirilirken bir hata oluştu: $e';
    }
  }
}

