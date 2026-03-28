import 'package:cloud_firestore/cloud_firestore.dart';

/// Online oda modeli
/// Firestore'daki 'online_odalar' koleksiyonundaki belgeleri temsil eder.
class OnlineOdaModel {
  final String odaId;
  final String odaKodu; // 6 haneli alfanümerik kod, örn: "A1B2C3"
  final String sahibiUid;
  final String sahibiAd;
  final String yarismaId; // Firestore yarisma document ID
  final String yarismaAdi;
  final String durum; // "bekleniyor" | "devam_ediyor" | "bitti"
  final List<String> oyuncular; // UID listesi (maks 10)
  final List<String> soruIdleri; // Oyun başında belirlenen soru seti
  final DateTime? olusturmaTarihi;

  const OnlineOdaModel({
    required this.odaId,
    required this.odaKodu,
    required this.sahibiUid,
    required this.sahibiAd,
    required this.yarismaId,
    required this.yarismaAdi,
    required this.durum,
    required this.oyuncular,
    required this.soruIdleri,
    this.olusturmaTarihi,
  });

  factory OnlineOdaModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    DateTime? olusturmaTarihi;
    if (data['olusturmaTarihi'] != null) {
      final ts = data['olusturmaTarihi'];
      if (ts is Timestamp) {
        olusturmaTarihi = ts.toDate();
      }
    }

    return OnlineOdaModel(
      odaId: docId,
      odaKodu: data['oda_kodu'] as String? ?? '',
      sahibiUid: data['sahibi_uid'] as String? ?? '',
      sahibiAd: data['sahibi_ad'] as String? ?? '',
      yarismaId: data['yarisma_id'] as String? ?? '',
      yarismaAdi: data['yarisma_adi'] as String? ?? '',
      durum: data['durum'] as String? ?? 'bekleniyor',
      oyuncular: List<String>.from(data['oyuncular'] as List<dynamic>? ?? []),
      soruIdleri: List<String>.from(data['soru_idleri'] as List<dynamic>? ?? []),
      olusturmaTarihi: olusturmaTarihi,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'oda_kodu': odaKodu,
      'sahibi_uid': sahibiUid,
      'sahibi_ad': sahibiAd,
      'yarisma_id': yarismaId,
      'yarisma_adi': yarismaAdi,
      'durum': durum,
      'oyuncular': oyuncular,
      'soru_idleri': soruIdleri,
      'olusturmaTarihi': FieldValue.serverTimestamp(),
    };
  }

  bool get dolu => oyuncular.length >= 10;
  bool get bekleniyorMu => durum == 'bekleniyor';
  bool get devamEdiyorMu => durum == 'devam_ediyor';
  bool get bittiMi => durum == 'bitti';
}
