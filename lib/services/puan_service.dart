import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kullanici_cevap_model.dart';
import '../models/soru_model.dart';
import 'user_service.dart';

/// Puan hesaplama ve kaydetme işlemleri için servis sınıfı
/// Firestore'daki 'kullanici_cevap' koleksiyonuyla çalışır
class PuanService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final UserService _userService = UserService();

  /// Zorluk seviyesine göre puan hesaplar
  int hesaplaPuan(String zorluk) {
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

  /// Kullanıcının verdiği cevabı kaydeder ve puan hesaplar
  Future<void> kaydetCevap({
    required String yarismaId, // Artık String (Document ID)
    required String soruId,    // Artık String (Document ID)
    required String kullaniciId,
    required String cevap,
    required SoruModel soru,
  }) async {
    try {
      final dogruMu = soru.isDogruCevap(cevap);
      final puan = dogruMu ? soru.zorlukPuani : 0;

      final kullaniciCevap = KullaniciCevapModel(
        yarismaId: yarismaId,
        soruId: soruId,
        kullaniciId: kullaniciId,
        cevap: cevap,
        puan: puan,
        cevapZamani: DateTime.now(),
      );

      await _firestore
          .collection('kullanici_cevap')
          .add(kullaniciCevap.toFirestore());

      if (dogruMu) {
        await _userService.puanEkle(kullaniciId, puan);
      }
    } catch (e) {
      throw 'Cevap kaydedilirken bir hata oluştu: $e';
    }
  }

  /// Bir yarışmada kullanıcının toplam puanını hesaplar
  Future<int> getYarismaToplamPuan(
    String yarismaId, // Artık String (Document ID)
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('kullanici_cevap')
          .where('yarisma_id', isEqualTo: yarismaId)
          .where('kullanici_id', isEqualTo: kullaniciId)
          .get();

      int toplamPuan = 0;
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        toplamPuan += data['puan'] as int? ?? 0;
      }

      return toplamPuan;
    } catch (e) {
      throw 'Toplam puan hesaplanırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının bir yarışmada verdiği cevapları getirir
  Future<List<KullaniciCevapModel>> getKullaniciCevaplari(
    String yarismaId, // Artık String (Document ID)
    String kullaniciId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('kullanici_cevap')
          .where('yarisma_id', isEqualTo: yarismaId)
          .where('kullanici_id', isEqualTo: kullaniciId)
          .get();

      return querySnapshot.docs
          .map((doc) =>
              KullaniciCevapModel.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (e) {
      throw 'Kullanıcı cevapları getirilirken bir hata oluştu: $e';
    }
  }
}
