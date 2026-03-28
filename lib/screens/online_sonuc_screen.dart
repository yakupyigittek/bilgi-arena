import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/online_oyuncu_model.dart';
import '../services/online_oda_service.dart';
import '../theme/app_theme.dart';

/// Online yarışma sonuç ekranı — liderboard
class OnlineSonucScreen extends StatelessWidget {
  final String odaId;
  final String benimUid;

  const OnlineSonucScreen({
    super.key,
    required this.odaId,
    required this.benimUid,
  });

  @override
  Widget build(BuildContext context) {
    final odaService = OnlineOdaService();

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: StreamBuilder<List<OnlineOyuncuModel>>(
          stream: odaService.oyuncularStream(odaId),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final oyuncular = snap.data!;
            final benimData = oyuncular.firstWhere(
              (o) => o.uid == benimUid,
              orElse: () => OnlineOyuncuModel(uid: benimUid, ad: 'Ben'),
            );

            return Container(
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
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: Colors.amber,
                            size: 60,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Yarışma Bitti!',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Aldığın puan: ${benimData.puan}',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '✅ ${benimData.dogruSayisi} doğru   ❌ ${benimData.yanlisSayisi} yanlış',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.75),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Liderboard Listesi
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
                              child: Text(
                                'Sıralama',
                                style: GoogleFonts.poppins(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                itemCount: oyuncular.length,
                                separatorBuilder: (_, __) => const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final oyuncu = oyuncular[index];
                                  final isBen = oyuncu.uid == benimUid;
                                  return _SiralamaSatiri(
                                    sirano: index + 1,
                                    oyuncu: oyuncu,
                                    isBen: isBen,
                                  );
                                },
                              ),
                            ),

                            // Ana Sayfaya Dön
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              child: SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.home_rounded),
                                  label: Text(
                                    'Ana Sayfaya Dön',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).popUntil(
                                      (route) => route.isFirst,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    backgroundColor: AppTheme.vibrantPurple,
                                    foregroundColor: Colors.white,
                                  ),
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
            );
          },
        ),
      ),
    );
  }
}

class _SiralamaSatiri extends StatelessWidget {
  final int sirano;
  final OnlineOyuncuModel oyuncu;
  final bool isBen;

  const _SiralamaSatiri({
    required this.sirano,
    required this.oyuncu,
    required this.isBen,
  });

  @override
  Widget build(BuildContext context) {
    final medalColor = sirano == 1
        ? Colors.amber
        : sirano == 2
            ? Colors.grey[400]!
            : sirano == 3
                ? const Color(0xFFCD7F32) // Bronz
                : AppTheme.vibrantPurple.withOpacity(0.18);

    final medalTextColor = sirano <= 3 ? Colors.white : AppTheme.vibrantPurple;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isBen
            ? AppTheme.vibrantPurple.withOpacity(0.1)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBen ? AppTheme.vibrantPurple : Colors.transparent,
          width: isBen ? 2 : 0,
        ),
        boxShadow: [
          if (sirano == 1)
            BoxShadow(
              color: Colors.amber.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          // Madalya / Sıra
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: medalColor,
            ),
            child: Center(
              child: sirano <= 3
                  ? Icon(
                      sirano == 1 ? Icons.emoji_events : Icons.military_tech,
                      color: medalTextColor,
                      size: 20,
                    )
                  : Text(
                      '$sirano',
                      style: TextStyle(
                        color: medalTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      oyuncu.ad,
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
                    if (isBen) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.vibrantPurple,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Sen',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '${oyuncu.dogruSayisi} doğru · ${oyuncu.yanlisSayisi} yanlış',
                  style: GoogleFonts.poppins(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${oyuncu.puan}',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: sirano == 1 ? Colors.amber[700] : AppTheme.vibrantPurple,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            'puan',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
