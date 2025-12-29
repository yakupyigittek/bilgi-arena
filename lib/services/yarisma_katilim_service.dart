import 'package:cloud_firestore/cloud_firestore.dart';
import 'user_service.dart';

/// Yarışma katılım işlemleri için servis sınıfı
/// Firestore'daki 'yarisma_katilim' koleksiyonuyla çalışır
class YarismaKatilimService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = UserService();

  /// Belirli yarışma-kullanıcı için sadece devam eden katılımı getirir
  Future<Map<String, dynamic>?> getDevamEdenKatilim(
    String yarismaId,
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_katilim')
          .where('yarisma_id', isEqualTo: yarismaId)
          .where('kullanici_id', isEqualTo: kullaniciId)
          .where('durum', isEqualTo: 'devam_ediyor')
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
      throw 'Devam eden katılım alınırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının bir yarışmaya katılımını kaydeder
  Future<void> kaydetKatilim({
    required String yarismaId, // Artık String
    required String kullaniciId,
    DateTime? baslangicZamani,
    List<String>? soruIdList, // Seçilen soru seti (sıra korunur)
  }) async {
    try {
      // Devam eden kayıt varsa yenisini oluşturma
      final mevcutDevam = await getDevamEdenKatilim(yarismaId, kullaniciId);
      if (mevcutDevam != null) return;

      await _firestore.collection('yarisma_katilim').add({
        'yarisma_id': yarismaId,
        'kullanici_id': kullaniciId,
        'baslangic_zamani': baslangicZamani ?? FieldValue.serverTimestamp(),
        'durum': 'devam_ediyor',
        'son_soru_index': 0,
        'cevaplanan_soru_idleri': <String>[],
        if (soruIdList != null) 'soru_id_list': soruIdList,
      });
      await _userService.katilimSayisiArtir(kullaniciId);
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

  /// Yarışma devam ederken son soru index'ini günceller
  Future<void> guncelleSonSoruIndex({
    required String yarismaId,
    required String kullaniciId,
    required int sonSoruIndex,
    required List<String> cevaplananSoruIdleri,
  }) async {
    try {
      final katilim = await getKatilim(yarismaId, kullaniciId);
      if (katilim != null) {
        await _firestore
            .collection('yarisma_katilim')
            .doc(katilim['document_id'] as String)
            .update({
          'son_soru_index': sonSoruIndex,
          'cevaplanan_soru_idleri': cevaplananSoruIdleri,
        });
      }
    } catch (e) {
      throw 'Son soru index güncellenirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının devam eden yarışmalarını getirir
  Future<List<Map<String, dynamic>>> getDevamEdenYarismalar(
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('yarisma_katilim')
          .where('kullanici_id', isEqualTo: kullaniciId)
          .where('durum', isEqualTo: 'devam_ediyor')
          .get();

      return querySnapshot.docs
          .map((doc) => {
                ...doc.data(),
                'document_id': doc.id,
              })
          .toList();
    } catch (e) {
      throw 'Devam eden yarışmalar alınırken bir hata oluştu: $e';
    }
  }

  /// Aktif (devam_ediyor) katılımı iptal eder (belgeyi siler ya da durumunu iptal yapar)
  Future<void> iptalEtDevamEdenKatilim({
    required String yarismaId,
    required String kullaniciId,
  }) async {
    try {
      final devam = await getDevamEdenKatilim(yarismaId, kullaniciId);
      if (devam != null) {
        await _firestore.collection('yarisma_katilim').doc(devam['document_id'] as String).delete();
      }
    } catch (e) {
      throw 'Devam eden katılım iptal edilirken bir hata oluştu: $e';
    }
  }
}
