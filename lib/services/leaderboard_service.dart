import 'package:cloud_firestore/cloud_firestore.dart';

/// Liderlik tablosu girdisi modeli
class LeaderboardEntry {
  final String kullaniciId;
  final String ad;
  final String soyad;
  final String email;
  final int puan;
  final int sira;

  LeaderboardEntry({
    required this.kullaniciId,
    required this.ad,
    required this.soyad,
    required this.email,
    required this.puan,
    required this.sira,
  });

  String get tamAd => '$ad $soyad';
}

/// Liderlik tablosu işlemleri için servis sınıfı
/// Firestore'daki 'kullanici' koleksiyonuyla çalışır
class LeaderboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  int _readInt(dynamic value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  /// Genel liderlik tablosunu getirir (tüm kullanıcıların toplam puanlarına göre)
  Future<List<LeaderboardEntry>> getGenelLiderlikTablosu({int limit = 100}) async {
    try {
      // orderBy kaldırıldı — composite index gerektirmiyor
      final querySnapshot = await _firestore
          .collection('kullanici')
          .limit(limit)
          .get();

      final entries = <LeaderboardEntry>[];

      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        entries.add(LeaderboardEntry(
          kullaniciId: doc.id,
          ad: data['ad']?.toString() ?? '',
          soyad: data['soyad']?.toString() ?? '',
          email: data['email']?.toString() ?? '',
          puan: _readInt(data['toplam_puan']),
          sira: 0, // Aşağıda atanacak
        ));
      }

      // Client-side sıralama
      entries.sort((a, b) => b.puan.compareTo(a.puan));
      for (int i = 0; i < entries.length; i++) {
        entries[i] = LeaderboardEntry(
          kullaniciId: entries[i].kullaniciId,
          ad: entries[i].ad,
          soyad: entries[i].soyad,
          email: entries[i].email,
          puan: entries[i].puan,
          sira: i + 1,
        );
      }

      return entries;
    } catch (e) {
      throw 'Genel liderlik tablosu getirilirken bir hata oluştu: $e';
    }
  }

  /// Kategori bazlı liderlik tablosunu getirir
  Future<List<LeaderboardEntry>> getKategoriLiderlikTablosu(
    String kategoriId, {
    int limit = 100,
  }) async {
    try {
      // Tüm kullanıcıları getir
      final querySnapshot = await _firestore.collection('kullanici').get();

      final entries = <LeaderboardEntry>[];
      final kullaniciPuanlari = <String, int>{};

      // Her kullanıcının bu kategoriden topladığı puanı hesapla
      for (var doc in querySnapshot.docs) {
        final data = doc.data();
        final kategoriPuanlari = data['kategori_puanlari'] as Map<String, dynamic>? ?? {};
        final kategoriPuan = _readInt(kategoriPuanlari[kategoriId]);

        if (kategoriPuan > 0) {
          kullaniciPuanlari[doc.id] = kategoriPuan;
        }
      }

      // Puanlara göre sırala
      final sortedEntries = kullaniciPuanlari.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      // Limit'e göre filtrele
      final limitedEntries = sortedEntries.take(limit).toList();

      // Kullanıcı bilgilerini al ve LeaderboardEntry oluştur
      int sira = 1;
      for (var entry in limitedEntries) {
        final kullaniciDoc = await _firestore.collection('kullanici').doc(entry.key).get();
        if (kullaniciDoc.exists) {
          final kullaniciData = kullaniciDoc.data()!;
          entries.add(LeaderboardEntry(
            kullaniciId: entry.key,
            ad: kullaniciData['ad']?.toString() ?? '',
            soyad: kullaniciData['soyad']?.toString() ?? '',
            email: kullaniciData['email']?.toString() ?? '',
            puan: entry.value,
            sira: sira++,
          ));
        }
      }

      return entries;
    } catch (e) {
      throw 'Kategori liderlik tablosu getirilirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının genel sırasını getirir
  Future<int> getKullaniciGenelSira(String kullaniciId) async {
    try {
      final kullaniciDoc = await _firestore.collection('kullanici').doc(kullaniciId).get();
      if (!kullaniciDoc.exists) {
        return -1; // Kullanıcı bulunamadı
      }

      final kullaniciPuan = _readInt(kullaniciDoc.data()?['toplam_puan']);

      // Bu puandan daha yüksek puana sahip kullanıcı sayısını say
      final querySnapshot = await _firestore
          .collection('kullanici')
          .where('toplam_puan', isGreaterThan: kullaniciPuan)
          .get();

      return querySnapshot.docs.length + 1;
    } catch (e) {
      throw 'Kullanıcı sırası getirilirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının kategori bazlı sırasını getirir
  Future<int> getKullaniciKategoriSira(String kullaniciId, String kategoriId) async {
    try {
      final kullaniciDoc = await _firestore.collection('kullanici').doc(kullaniciId).get();
      if (!kullaniciDoc.exists) {
        return -1; // Kullanıcı bulunamadı
      }

      final kategoriPuanlari = kullaniciDoc.data()?['kategori_puanlari'] as Map<String, dynamic>? ?? {};
      final kullaniciKategoriPuan = _readInt(kategoriPuanlari[kategoriId]);

      if (kullaniciKategoriPuan == 0) {
        return -1; // Bu kategoriden puan yok
      }

      // Tüm kullanıcıları getir ve bu kategoriden daha yüksek puana sahip olanları say
      final querySnapshot = await _firestore.collection('kullanici').get();
      int dahaYuksekPuanSayisi = 0;

      for (var doc in querySnapshot.docs) {
        final kategoriPuanlari = doc.data()['kategori_puanlari'] as Map<String, dynamic>? ?? {};
        final kategoriPuan = _readInt(kategoriPuanlari[kategoriId]);
        if (kategoriPuan > kullaniciKategoriPuan) {
          dahaYuksekPuanSayisi++;
        }
      }

      return dahaYuksekPuanSayisi + 1;
    } catch (e) {
      throw 'Kullanıcı kategori sırası getirilirken bir hata oluştu: $e';
    }
  }

  /// Tüm kategorileri getirir
  Future<List<Map<String, dynamic>>> getKategoriler() async {
    try {
      final querySnapshot = await _firestore.collection('kategori').get();
      return querySnapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data(),
              })
          .toList();
    } catch (e) {
      throw 'Kategoriler getirilirken bir hata oluştu: $e';
    }
  }
}

