import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/online_oda_model.dart';
import '../models/online_oyuncu_model.dart';
import '../models/soru_model.dart';

/// Online oda işlemlerini yöneten servis.
/// Firestore koleksiyonu: 'online_odalar'
class OnlineOdaService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _odalarRef => _firestore.collection('online_odalar');

  // ─── Oda Oluşturma ────────────────────────────────────────────────────────

  /// Yeni bir online oda oluşturur ve oda ID'sini döner.
  Future<String> odaOlustur({
    required String sahibiUid,
    required String sahibiAd,
    required String yarismaId,
    required String yarismaAdi,
    required List<String> soruIdleri,
  }) async {
    final odaKodu = _rastgeleKodUret();

    final docRef = await _odalarRef.add({
      'oda_kodu': odaKodu,
      'sahibi_uid': sahibiUid,
      'sahibi_ad': sahibiAd,
      'yarisma_id': yarismaId,
      'yarisma_adi': yarismaAdi,
      'durum': 'bekleniyor',
      'oyuncular': [sahibiUid],
      'soru_idleri': soruIdleri,
      'olusturmaTarihi': FieldValue.serverTimestamp(),
    });

    // Odayı oluşturan kişiyi oyuncu_puanlari'na ekle
    await docRef.collection('oyuncu_puanlari').doc(sahibiUid).set({
      'ad': sahibiAd,
      'puan': 0,
      'dogru_sayisi': 0,
      'yanlis_sayisi': 0,
      'tamamladi': false,
      'cevaplar': {},
    });

    return docRef.id;
  }

  // ─── Odaya Katılma ────────────────────────────────────────────────────────

  /// Oda koduna göre odayı bulur ve oyuncuyu ekler.
  /// Hata fırlatırsa göster.
  Future<OnlineOdaModel> odayaKatil({
    required String odaKodu,
    required String kullaniciUid,
    required String kullaniciAd,
  }) async {
    // Kodu büyük harfe çevir
    final kodBuyuk = odaKodu.toUpperCase().trim();

    final querySnap = await _odalarRef
        .where('oda_kodu', isEqualTo: kodBuyuk)
        .where('durum', isEqualTo: 'bekleniyor')
        .limit(1)
        .get();

    if (querySnap.docs.isEmpty) {
      throw 'Bu kod ile aktif bir oda bulunamadı. Kodu kontrol edin.';
    }

    final doc = querySnap.docs.first;
    final oda = OnlineOdaModel.fromFirestore(
      doc.data() as Map<String, dynamic>,
      doc.id,
    );

    if (oda.dolu) {
      throw 'Bu oda dolu (maksimum 10 oyuncu).';
    }

    if (oda.oyuncular.contains(kullaniciUid)) {
      // Zaten katılmış, tekrar ekleme
      return oda;
    }

    // Oyuncu listesine ekle
    await doc.reference.update({
      'oyuncular': FieldValue.arrayUnion([kullaniciUid]),
    });

    // Oyuncu puanları alt koleksiyonuna ekle
    await doc.reference.collection('oyuncu_puanlari').doc(kullaniciUid).set({
      'ad': kullaniciAd,
      'puan': 0,
      'dogru_sayisi': 0,
      'yanlis_sayisi': 0,
      'tamamladi': false,
      'cevaplar': {},
    });

    return OnlineOdaModel.fromFirestore(
      (await doc.reference.get()).data() as Map<String, dynamic>,
      doc.id,
    );
  }

  // ─── Yarışmayı Başlatma ───────────────────────────────────────────────────

  /// Oda sahibi oyunu başlatır.
  Future<void> yarismayiBaslat(String odaId) async {
    await _odalarRef.doc(odaId).update({'durum': 'devam_ediyor'});
  }

  // ─── Cevap Kaydetme ───────────────────────────────────────────────────────

  /// Kullanıcının cevabını ve puanını kaydeder.
  Future<void> cevapKaydet({
    required String odaId,
    required String kullaniciUid,
    required String soruId,
    required String secilenSik, // "A", "B", "C", "D"
    required SoruModel soru,
  }) async {
    final dogruMu = soru.dogruCevap.toUpperCase() == secilenSik.toUpperCase();
    final kazanilanPuan = dogruMu ? 10 : 0;

    final oyuncuRef = _odalarRef
        .doc(odaId)
        .collection('oyuncu_puanlari')
        .doc(kullaniciUid);

    await _firestore.runTransaction((transaction) async {
      final snap = await transaction.get(oyuncuRef);
      if (!snap.exists) return;

      final data = snap.data() as Map<String, dynamic>;
      final mevcutCevaplar = Map<String, dynamic>.from(
        data['cevaplar'] as Map<String, dynamic>? ?? {},
      );

      // Aynı soruya zaten cevap verilmişse tekrar kaydetme
      if (mevcutCevaplar.containsKey(soruId)) return;

      mevcutCevaplar[soruId] = secilenSik;

      transaction.update(oyuncuRef, {
        'cevaplar': mevcutCevaplar,
        'puan': FieldValue.increment(kazanilanPuan),
        if (dogruMu) 'dogru_sayisi': FieldValue.increment(1),
        if (!dogruMu) 'yanlis_sayisi': FieldValue.increment(1),
      });
    });
  }

  // ─── Tamamlama ────────────────────────────────────────────────────────────

  /// Oyuncunun tüm soruları bitirdiğini işaretler.
  Future<void> oyuncuTamamladi({
    required String odaId,
    required String kullaniciUid,
  }) async {
    await _odalarRef
        .doc(odaId)
        .collection('oyuncu_puanlari')
        .doc(kullaniciUid)
        .update({'tamamladi': true});
  }

  /// Odayı "bitti" olarak işaretler.
  Future<void> odayiBitir(String odaId) async {
    await _odalarRef.doc(odaId).update({'durum': 'bitti'});
  }

  // ─── Stream'ler ───────────────────────────────────────────────────────────

  /// Oda durumunu gerçek zamanlı dinler.
  Stream<OnlineOdaModel?> odaStream(String odaId) {
    return _odalarRef.doc(odaId).snapshots().map((snap) {
      if (!snap.exists) return null;
      return OnlineOdaModel.fromFirestore(
        snap.data() as Map<String, dynamic>,
        snap.id,
      );
    });
  }

  /// Oyuncu puanlarını gerçek zamanlı dinler.
  Stream<List<OnlineOyuncuModel>> oyuncularStream(String odaId) {
    return _odalarRef
        .doc(odaId)
        .collection('oyuncu_puanlari')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => OnlineOyuncuModel.fromFirestore(
                  d.data(),
                  d.id,
                ))
            .toList()
          ..sort((a, b) => b.puan.compareTo(a.puan)));
  }

  // ─── Tek Seferlik Okuma ───────────────────────────────────────────────────

  Future<OnlineOdaModel?> getOda(String odaId) async {
    final snap = await _odalarRef.doc(odaId).get();
    if (!snap.exists) return null;
    return OnlineOdaModel.fromFirestore(
      snap.data() as Map<String, dynamic>,
      snap.id,
    );
  }

  Future<List<OnlineOyuncuModel>> getOyuncular(String odaId) async {
    final snap = await _odalarRef
        .doc(odaId)
        .collection('oyuncu_puanlari')
        .orderBy('puan', descending: true)
        .get();
    return snap.docs
        .map((d) => OnlineOyuncuModel.fromFirestore(d.data(), d.id))
        .toList();
  }

  // ─── Yardımcı ─────────────────────────────────────────────────────────────

  /// 6 haneli büyük harf + rakam kombinasyonu üretir.
  String _rastgeleKodUret() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // I,O,0,1 çıkarıldı
    final rnd = Random.secure();
    return List.generate(6, (_) => chars[rnd.nextInt(chars.length)]).join();
  }
}
