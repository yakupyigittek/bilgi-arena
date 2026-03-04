import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:math';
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

  /// Belirli bir kategoriden rastgele N adet soru ID'si getirir
  /// [kategoriId]: Kategori Document ID
  /// [soruSayisi]: Kaç adet soru seçileceği (varsayılan 10)
  Future<List<String>> getRastgeleSoruIdleri({
    required String kategoriId,
    int soruSayisi = 10,
  }) async {
    try {
      // Kategorideki tüm soruları getir
      final querySnapshot = await _firestore
          .collection('soru')
          .where('kategori_id', isEqualTo: kategoriId)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw 'Bu kategoride soru bulunamadı';
      }

      // Tüm soru ID'lerini al
      final tumSoruIdleri = querySnapshot.docs
          .map((doc) => doc.id)
          .toList();

      // Eğer istenen soru sayısı mevcut sorulardan fazlaysa, tümünü döndür
      if (tumSoruIdleri.length <= soruSayisi) {
        // Sırayı karıştır ve döndür
        tumSoruIdleri.shuffle(Random());
        return tumSoruIdleri;
      }

      // Rastgele seçim yap
      final random = Random();
      final seciliSoruIdleri = <String>[];
      final mevcutIdler = List<String>.from(tumSoruIdleri);

      for (int i = 0; i < soruSayisi; i++) {
        final randomIndex = random.nextInt(mevcutIdler.length);
        seciliSoruIdleri.add(mevcutIdler[randomIndex]);
        mevcutIdler.removeAt(randomIndex);
      }

      return seciliSoruIdleri;
    } catch (e) {
      throw 'Rastgele sorular seçilirken bir hata oluştu: $e';
    }
  }

  /// Bir yarışmaya katılan toplam kullanıcı sayısını gerçek zamanlı döndürür
  Stream<int> getKatilimciSayisiStream(String yarismaDocumentId) {
    return _firestore
        .collection('yarisma_katilim')
        .where('yarisma_id', isEqualTo: yarismaDocumentId)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }
}
