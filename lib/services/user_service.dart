import 'package:cloud_firestore/cloud_firestore.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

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
      });
    } catch (e) {
      throw 'Kullanıcı bilgileri kaydedilirken bir hata oluştu: $e';
    }
  }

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
}

