import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/online_oda_model.dart';
import '../models/online_oyuncu_model.dart';
import '../services/online_oda_service.dart';
import '../theme/app_theme.dart';
import 'online_quiz_screen.dart';

/// Online yarışma lobi ekranı.
/// Hem oda sahibi hem de katılımcılar bu ekranı görür.
class OnlineLobiScreen extends StatefulWidget {
  final String odaId;
  final bool isSahip; // true → oda sahibi, false → katılımcı

  const OnlineLobiScreen({
    super.key,
    required this.odaId,
    required this.isSahip,
  });

  @override
  State<OnlineLobiScreen> createState() => _OnlineLobiScreenState();
}

class _OnlineLobiScreenState extends State<OnlineLobiScreen> {
  final OnlineOdaService _odaService = OnlineOdaService();
  bool _isBaslatiliyor = false;

  Future<void> _yarismayiBaslat() async {
    setState(() => _isBaslatiliyor = true);
    try {
      await _odaService.yarismayiBaslat(widget.odaId);
      // Stream izliyor — otomatik geçiş yapacak
    } catch (e) {
      if (mounted) {
        setState(() => _isBaslatiliyor = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _odayiTerkEt() async {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<OnlineOdaModel?>(
      stream: _odaService.odaStream(widget.odaId),
      builder: (context, odaSnap) {
        final oda = odaSnap.data;

        // Oyun başladıysa quiz ekranına geç
        if (oda != null && oda.devamEdiyorMu) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => OnlineQuizScreen(odaId: widget.odaId),
                ),
              );
            }
          });
        }

        return PopScope(
          canPop: !widget.isSahip,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop && widget.isSahip) {
              _onaySorarak_cikis(context);
            }
          },
          child: Scaffold(
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.vibrantPurple, AppTheme.electricBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            onPressed: _odayiTerkEt,
                          ),
                          Expanded(
                            child: Text(
                              'Online Oda',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Oda Kodu Kartı
                    if (oda != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: _OdaKoduKarty(
                          odaKodu: oda.odaKodu,
                          yarismaAdi: oda.yarismaAdi,
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Oyuncu Listesi
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(32),
                            topRight: Radius.circular(32),
                          ),
                        ),
                        child: Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
                              child: Row(
                                children: [
                                  const Icon(Icons.people, color: AppTheme.vibrantPurple),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Oyuncular',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Spacer(),
                                  StreamBuilder<List<OnlineOyuncuModel>>(
                                    stream: _odaService.oyuncularStream(widget.odaId),
                                    builder: (context, snap) {
                                      final count = snap.data?.length ?? 0;
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppTheme.vibrantPurple.withOpacity(0.12),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '$count / 10',
                                          style: GoogleFonts.poppins(
                                            color: AppTheme.vibrantPurple,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: StreamBuilder<List<OnlineOyuncuModel>>(
                                stream: _odaService.oyuncularStream(widget.odaId),
                                builder: (context, snap) {
                                  if (!snap.hasData) {
                                    return const Center(child: CircularProgressIndicator());
                                  }
                                  final oyuncular = snap.data!;
                                  return ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                    itemCount: oyuncular.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                                    itemBuilder: (context, index) {
                                      final oyuncu = oyuncular[index];
                                      final isSahip = oda?.sahibiUid == oyuncu.uid;
                                      return _OyuncuTile(
                                        oyuncu: oyuncu,
                                        isSahip: isSahip,
                                      );
                                    },
                                  );
                                },
                              ),
                            ),

                            // Başlat / Bekleniyor Butonu
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              child: widget.isSahip
                                  ? StreamBuilder<List<OnlineOyuncuModel>>(
                                      stream: _odaService.oyuncularStream(widget.odaId),
                                      builder: (context, snap) {
                                        final count = snap.data?.length ?? 0;
                                        return SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            icon: _isBaslatiliyor
                                                ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child: CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                : const Icon(Icons.play_arrow_rounded),
                                            label: Text(
                                              count < 2
                                                  ? 'En az 2 oyuncu gerekli'
                                                  : 'Yarışmayı Başlat ($count kişi)',
                                              style: GoogleFonts.poppins(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            onPressed: (count >= 2 && !_isBaslatiliyor)
                                                ? _yarismayiBaslat
                                                : null,
                                            style: ElevatedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 16),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(16),
                                              ),
                                              backgroundColor: AppTheme.freshGreen,
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        );
                                      },
                                    )
                                  : Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                      decoration: BoxDecoration(
                                        color: AppTheme.vibrantPurple.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppTheme.vibrantPurple.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(
                                              color: AppTheme.vibrantPurple,
                                              strokeWidth: 2,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Oda sahibi başlatmayı bekliyor...',
                                            style: GoogleFonts.poppins(
                                              color: AppTheme.vibrantPurple,
                                              fontWeight: FontWeight.w500,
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
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _onaySorarak_cikis(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Odayı Terk Et', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Text(
          'Odayı terk ederseniz diğer oyuncular katılamaz. Çıkmak istiyor musunuz?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pop();
            },
            child: Text('Terk Et', style: TextStyle(color: Colors.red[700])),
          ),
        ],
      ),
    );
  }
}

// ─── Alt Widgetlar ─────────────────────────────────────────────────────────

class _OdaKoduKarty extends StatelessWidget {
  final String odaKodu;
  final String yarismaAdi;

  const _OdaKoduKarty({required this.odaKodu, required this.yarismaAdi});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            yarismaAdi,
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.85),
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'ODA KODU',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.7),
              fontSize: 12,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                odaKodu,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: odaKodu));
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.copy, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Arkadaşlarınla bu kodu paylaş',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.65),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _OyuncuTile extends StatelessWidget {
  final OnlineOyuncuModel oyuncu;
  final bool isSahip;

  const _OyuncuTile({required this.oyuncu, required this.isSahip});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isSahip
              ? AppTheme.vibrantPurple.withOpacity(0.5)
              : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.vibrantPurple.withOpacity(0.15),
            child: Text(
              oyuncu.ad.isNotEmpty ? oyuncu.ad[0].toUpperCase() : '?',
              style: const TextStyle(
                color: AppTheme.vibrantPurple,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              oyuncu.ad,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
            ),
          ),
          if (isSahip)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.vibrantPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Sahip',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
