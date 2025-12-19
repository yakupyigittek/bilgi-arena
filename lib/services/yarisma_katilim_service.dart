import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_service.dart';

/// Yarışma katılım işlemleri için servis sınıfı
/// Firestore'daki 'yarisma_katilim' koleksiyonuyla çalışır
class YarismaKatilimService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = UserService();

  /// Kullanıcının bir yarışmaya katılımını kaydeder
  Future<void> kaydetKatilim({
    required String yarismaId, // Artık String
    required String kullaniciId,
    DateTime? baslangicZamani,
  }) async {
    try {
      final mevcutKatilim = await getKatilim(yarismaId, kullaniciId);

      if (mevcutKatilim == null) {
        await _firestore.collection('yarisma_katilim').add({
          'yarisma_id': yarismaId,
          'kullanici_id': kullaniciId,
          'baslangic_zamani': baslangicZamani ?? FieldValue.serverTimestamp(),
          'durum': 'devam_ediyor',
        });
        await _userService.katilimSayisiArtir(kullaniciId);
      }
    } catch (e) {
      throw 'Katılım kaydedilirken bir hata oluştu: $e';
    }
  }

  /// Yarışma tamamlandığında katılım kaydını günceller
  Future<void> tamamlaKatilim({
    required String yarismaId, // Artık String
    required String kullaniciId,
    required int toplamPuan,
    DateTime? bitisZamani,
  }) async {
    try {
      final katilim = await getKatilim(yarismaId, kullaniciId);

      if (katilim != null) {
        await _firestore
            .collection('yarisma_katilim')
            .doc(katilim['document_id'] as String)
            .update({
          'durum': 'tamamlandi',
          'bitis_zamani': bitisZamani ?? FieldValue.serverTimestamp(),
          'toplam_puan': toplamPuan,
        });
      }
    } catch (e) {
      throw 'Katılım tamamlanırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının bir yarışmaya katılıp katılmadığını kontrol eder
  Future<Map<String, dynamic>?> getKatilim(
    String yarismaId, // Artık String
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_katilim')
          .where('yarisma_id', isEqualTo: yarismaId)
          .where('kullanici_id', isEqualTo: kullaniciId)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        return {
          ...doc.data(),
          'document_id': doc.id,
        };
      }
      return null;
    } catch (e) {
      throw 'Katılım bilgisi alınırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının katıldığı tüm yarışmaları getirir
  Future<List<Map<String, dynamic>>> getKullaniciYarismalari(
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_katilim')
          .where('kullanici_id', isEqualTo: kullaniciId)
          .get();

      return querySnapshot.docs
          .map((doc) => {
                ...doc.data(),
                'document_id': doc.id,
              })
          .toList();
    } catch (e) {
      throw 'Kullanıcı yarışmaları alınırken bir hata oluştu: $e';
    }
  }
}
