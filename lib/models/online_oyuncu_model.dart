/// Online oyuncu modeli
/// 'online_odalar/{odaId}/oyuncu_puanlari/{uid}' alt koleksiyonunu temsil eder.
class OnlineOyuncuModel {
  final String uid;
  final String ad;
  final int puan;
  final int dogruSayisi;
  final int yanlisSayisi;
  final bool tamamladi;
  final Map<String, String> cevaplar; // soruId -> seçilen şık (A/B/C/D)

  const OnlineOyuncuModel({
    required this.uid,
    required this.ad,
    this.puan = 0,
    this.dogruSayisi = 0,
    this.yanlisSayisi = 0,
    this.tamamladi = false,
    Map<String, String>? cevaplar,
  }) : cevaplar = cevaplar ?? const {};

  factory OnlineOyuncuModel.fromFirestore(
    Map<String, dynamic> data,
    String docId,
  ) {
    return OnlineOyuncuModel(
      uid: docId,
      ad: data['ad'] as String? ?? 'Oyuncu',
      puan: data['puan'] as int? ?? 0,
      dogruSayisi: data['dogru_sayisi'] as int? ?? 0,
      yanlisSayisi: data['yanlis_sayisi'] as int? ?? 0,
      tamamladi: data['tamamladi'] as bool? ?? false,
      cevaplar: Map<String, String>.from(
        (data['cevaplar'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, v.toString()),
        ),
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'ad': ad,
      'puan': puan,
      'dogru_sayisi': dogruSayisi,
      'yanlis_sayisi': yanlisSayisi,
      'tamamladi': tamamladi,
      'cevaplar': cevaplar,
    };
  }

  OnlineOyuncuModel copyWith({
    String? ad,
    int? puan,
    int? dogruSayisi,
    int? yanlisSayisi,
    bool? tamamladi,
    Map<String, String>? cevaplar,
  }) {
    return OnlineOyuncuModel(
      uid: uid,
      ad: ad ?? this.ad,
      puan: puan ?? this.puan,
      dogruSayisi: dogruSayisi ?? this.dogruSayisi,
      yanlisSayisi: yanlisSayisi ?? this.yanlisSayisi,
      tamamladi: tamamladi ?? this.tamamladi,
      cevaplar: cevaplar ?? this.cevaplar,
    );
  }
}
