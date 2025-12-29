import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/kullanici_model.dart';

/// Kullanıcı işlemleri için servis sınıfı
/// Firestore'daki 'kullanici' koleksiyonuyla çalışır
class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Kullanıcı bilgilerini kaydeder
  /// İlk kayıt için toplam_puan ve katilim_sayisi 0 olarak başlatılır
  Future<void> saveUserData({
    required String uid,
    required String email,
    required String ad,
    required String soyad,
  }) async {
    try {
      await _firestore.collection('kullanici').doc(uid).set({
        'email': email,
        'ad': ad,
        'soyad': soyad,
        'olusturmaTarihi': FieldValue.serverTimestamp(),
        'uid': uid,
        'toplam_puan': 0,
        'katilim_sayisi': 0,
        'kategori_puanlari': <String, int>{},
      });
    } catch (e) {
      throw 'Kullanıcı bilgileri kaydedilirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcı bilgilerini getirir
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      final doc = await _firestore.collection('kullanici').doc(uid).get();
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      throw 'Kullanıcı bilgileri alınırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcı modelini getirir
  Future<KullaniciModel?> getKullaniciModel(String uid) async {
    try {
      final doc = await _firestore.collection('kullanici').doc(uid).get();
      if (doc.exists) {
        return KullaniciModel.fromFirestore(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      throw 'Kullanıcı bilgileri alınırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının toplam puanına ekleme yapar
  Future<void> puanEkle(String uid, int puan) async {
    try {
      await _firestore.collection('kullanici').doc(uid).update({
        'toplam_puan': FieldValue.increment(puan),
      });
    } catch (e) {
      throw 'Puan eklenirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının katılım sayısını artırır
  Future<void> katilimSayisiArtir(String uid) async {
    try {
      await _firestore.collection('kullanici').doc(uid).update({
        'katilim_sayisi': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'Katılım sayısı artırılırken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının toplam puanını günceller
  Future<void> toplamPuanGuncelle(String uid, int yeniToplamPuan) async {
    try {
      await _firestore.collection('kullanici').doc(uid).update({
        'toplam_puan': yeniToplamPuan,
      });
    } catch (e) {
      throw 'Toplam puan güncellenirken bir hata oluştu: $e';
    }
  }

  /// Belirli bir kategori için kullanıcının puanına ekleme yapar
  Future<void> kategoriPuanEkle(String uid, String kategoriId, int puan) async {
    try {
      final kullaniciDoc = _firestore.collection('kullanici').doc(uid);
      final kullaniciData = await kullaniciDoc.get();
      
      if (kullaniciData.exists) {
        final mevcutKategoriPuanlari = kullaniciData.data()?['kategori_puanlari'] as Map<String, dynamic>? ?? {};
        final yeniKategoriPuanlari = Map<String, dynamic>.from(mevcutKategoriPuanlari);
        final mevcutPuan = (yeniKategoriPuanlari[kategoriId] as int?) ?? 0;
        yeniKategoriPuanlari[kategoriId] = mevcutPuan + puan;
        
        await kullaniciDoc.update({
          'kategori_puanlari': yeniKategoriPuanlari,
        });
      } else {
        // Kullanıcı belgesi yoksa oluştur
        await kullaniciDoc.set({
          'kategori_puanlari': {kategoriId: puan},
        }, SetOptions(merge: true));
      }
    } catch (e) {
      throw 'Kategori puanı eklenirken bir hata oluştu: $e';
    }
  }

  /// Kullanıcının kategori bazlı puanlarını getirir
  Future<Map<String, int>> getKategoriPuanlari(String uid) async {
    try {
      final kullanici = await getKullaniciModel(uid);
      return kullanici?.kategoriPuanlari ?? {};
    } catch (e) {
      throw 'Kategori puanları getirilirken bir hata oluştu: $e';
    }
  }
}


