import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/yarisma_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Quiz tamamlandığında gösterilen sonuç ekranı.
/// Puan, doğru/yanlış sayısı ve bu yarışmaya özel katılımcı sıralamasını gösterir.
class YarismaSonucScreen extends StatefulWidget {
  final YarismaModel yarisma;
  final int toplamPuan;
  final int dogruSayisi;
  final int yanlisSayisi;
  final int toplamSoru;

  const YarismaSonucScreen({
    super.key,
    required this.yarisma,
    required this.toplamPuan,
    required this.dogruSayisi,
    required this.yanlisSayisi,
    required this.toplamSoru,
  });

  @override
  State<YarismaSonucScreen> createState() => _YarismaSonucScreenState();
}

class _YarismaSonucScreenState extends State<YarismaSonucScreen>
    with SingleTickerProviderStateMixin {
  final AuthService _authService = AuthService();
  late AnimationController _animCtrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _scaleAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.elasticOut);
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  String get _basariMesaji {
    final oran = widget.dogruSayisi / (widget.toplamSoru == 0 ? 1 : widget.toplamSoru);
    if (oran >= 0.9) return '🏆 Mükemmel!';
    if (oran >= 0.7) return '🎉 Harika!';
    if (oran >= 0.5) return '👍 İyi İş!';
    return '💪 Daha İyi Yapabilirsin!';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = _authService.currentUser?.uid;

    return Scaffold(
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.home_rounded),
              label: const Text(
                'Ana Sayfaya Dön',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.vibrantPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: () {
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Üst kısım — skor kartı
              Expanded(
                flex: 5,
                child: Center(
                  child: ScaleTransition(
                    scale: _scaleAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _basariMesaji,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.yarisma.displayName,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.85),
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Puan çemberi
                        Container(
                          width: 140,
                          height: 140,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.15),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.5), width: 3),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${widget.toplamPuan}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 42,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'Puan',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Doğru / Yanlış / Boş satırı
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildMiniStat(
                                '${widget.dogruSayisi}', 'Doğru', AppTheme.freshGreen),
                            const SizedBox(width: 20),
                            _buildMiniStat(
                                '${widget.yanlisSayisi}', 'Yanlış', AppTheme.softRed),
                            const SizedBox(width: 20),
                            _buildMiniStat(
                                '${widget.toplamSoru - widget.dogruSayisi - widget.yanlisSayisi}',
                                'Boş',
                                Colors.grey),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Alt kısım — sıralama tablosu
              Expanded(
                flex: 6,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                        child: Row(
                          children: [
                            const Icon(Icons.emoji_events,
                                color: AppTheme.vibrantPurple),
                            const SizedBox(width: 8),
                            Text(
                              'Bu Yarışma Sıralaması',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: widget.yarisma.documentId == null
                            ? const Center(child: Text('Sıralama yüklenemiyor'))
                            : StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance
                                    .collection('yarisma_katilim')
                                    .where('yarisma_id',
                                        isEqualTo: widget.yarisma.documentId)
                                    .where('durum', isEqualTo: 'tamamlandi')
                                    .orderBy('toplam_puan', descending: true)
                                    .limit(20)
                                    .snapshots(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    return const Center(
                                        child: CircularProgressIndicator(
                                            color: AppTheme.vibrantPurple));
                                  }
                                  if (!snapshot.hasData ||
                                      snapshot.data!.docs.isEmpty) {
                                    return const Center(
                                        child: Text('Henüz tamamlayan yok'));
                                  }
                                  final docs = snapshot.data!.docs;
                                  return ListView.builder(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 4),
                                    itemCount: docs.length,
                                    itemBuilder: (context, index) {
                                      final data = docs[index].data()
                                          as Map<String, dynamic>;
                                      final uid =
                                          data['kullanici_id'] as String? ?? '';
                                      final puan =
                                          data['toplam_puan'] as int? ?? 0;
                                      final isMe = uid == currentUserId;
                                      return _SiralamaSatiri(
                                        sira: index + 1,
                                        kullaniciId: uid,
                                        puan: puan,
                                        isMe: isMe,
                                      );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat(String value, String label, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          ),
          child: Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 20)),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.85), fontSize: 12)),
      ],
    );
  }
}

/// Sıralama listesindeki her bir satır
/// Kullanıcı adını Firestore'dan çeker
class _SiralamaSatiri extends StatelessWidget {
  final int sira;
  final String kullaniciId;
  final int puan;
  final bool isMe;

  const _SiralamaSatiri({
    required this.sira,
    required this.kullaniciId,
    required this.puan,
    required this.isMe,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('kullanici')
          .doc(kullaniciId)
          .get(),
      builder: (context, snap) {
        String ad = 'Kullanıcı';
        if (snap.hasData && snap.data!.exists) {
          final d = snap.data!.data() as Map<String, dynamic>;
          ad = '${d['ad'] ?? ''} ${d['soyad'] ?? ''}'.trim();
          if (ad.isEmpty) ad = d['email'] as String? ?? 'Kullanıcı';
        }

        Color siralariRenk = Colors.grey;
        if (sira == 1) siralariRenk = const Color(0xFFFFD700);
        if (sira == 2) siralariRenk = const Color(0xFFC0C0C0);
        if (sira == 3) siralariRenk = const Color(0xFFCD7F32);

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: isMe
                ? AppTheme.vibrantPurple.withOpacity(0.12)
                : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: isMe
                ? Border.all(color: AppTheme.vibrantPurple.withOpacity(0.5), width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              // Sıra numarası
              SizedBox(
                width: 32,
                child: Text(
                  sira <= 3 ? ['🥇', '🥈', '🥉'][sira - 1] : '$sira.',
                  style: TextStyle(
                      fontSize: sira <= 3 ? 20 : 14,
                      fontWeight: FontWeight.bold,
                      color: siralariRenk),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 10),
              // Avatar baş harfleri
              CircleAvatar(
                radius: 18,
                backgroundColor: AppTheme.vibrantPurple.withOpacity(0.15),
                child: Text(
                  ad.isNotEmpty ? ad[0].toUpperCase() : '?',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.vibrantPurple),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  isMe ? '$ad (Sen)' : ad,
                  style: TextStyle(
                    fontWeight: isMe ? FontWeight.bold : FontWeight.w500,
                    color: isMe
                        ? AppTheme.vibrantPurple
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$puan puan',
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.vibrantPurple),
              ),
            ],
          ),
        );
      },
    );
  }
}

