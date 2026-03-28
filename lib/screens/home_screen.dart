import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_service.dart';
import '../services/yarisma_service.dart';
import '../services/user_service.dart';
import '../services/online_oda_service.dart';
import '../models/yarisma_model.dart';
import '../models/kullanici_model.dart';
import '../widgets/yarisma_card.dart';
import 'yarisma_detay_screen.dart';
import 'profil_screen.dart';
import 'leaderboard_screen.dart';
import 'online_lobi_screen.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _YarismaListesiWidget(),
          LeaderboardScreen(),
          ProfilScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) => setState(() => _currentIndex = index),
            backgroundColor: Theme.of(context).colorScheme.surface,
            indicatorColor: AppTheme.vibrantPurple.withOpacity(0.15),
            height: 72,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: Colors.grey[500]),
                selectedIcon: const Icon(Icons.home_rounded, color: AppTheme.vibrantPurple),
                label: 'Ana Sayfa',
              ),
              NavigationDestination(
                icon: Icon(Icons.emoji_events_outlined, color: Colors.grey[500]),
                selectedIcon: const Icon(Icons.emoji_events_rounded, color: AppTheme.vibrantPurple),
                label: 'Liderlik',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded, color: Colors.grey[500]),
                selectedIcon: const Icon(Icons.person_rounded, color: AppTheme.vibrantPurple),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Ana Sayfa İçeriği
// ─────────────────────────────────────────────────────────────────────────────

class _YarismaListesiWidget extends StatefulWidget {
  const _YarismaListesiWidget();

  @override
  State<_YarismaListesiWidget> createState() => _YarismaListesiWidgetState();
}

class _YarismaListesiWidgetState extends State<_YarismaListesiWidget>
    with TickerProviderStateMixin {
  late AnimationController _headerAnimC;
  late Animation<double> _headerFade;
  late AnimationController _cardsAnimC;

  @override
  void initState() {
    super.initState();
    _headerAnimC = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _headerFade = CurvedAnimation(parent: _headerAnimC, curve: Curves.easeOut);
    _cardsAnimC = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _headerAnimC.forward().then((_) => _cardsAnimC.forward());
  }

  @override
  void dispose() {
    _headerAnimC.dispose();
    _cardsAnimC.dispose();
    super.dispose();
  }

  // ── Oda Oluştur ─────────────────────────────────────────────────────────────
  Future<void> _odaOlustur(BuildContext context, YarismaModel yarisma) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    try {
      List<String> soruIdleri;
      final yarismaService = YarismaService();
      if (yarisma.kategoriId != null && yarisma.kategoriId!.isNotEmpty) {
        soruIdleri = await yarismaService.getRastgeleSoruIdleri(
          kategoriId: yarisma.kategoriId!,
          soruSayisi: 10,
        );
      } else {
        soruIdleri = await yarismaService.getYarismaSoruIdleri(yarisma.documentId!);
      }

      if (soruIdleri.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bu yarışmada soru bulunamadı.'), backgroundColor: Colors.orange),
          );
        }
        return;
      }

      final kullanici = await UserService().getKullaniciModel(user.uid);
      final ad = kullanici?.tamAd ?? (user.displayName ?? 'Kullanıcı');

      final odaId = await OnlineOdaService().odaOlustur(
        sahibiUid: user.uid,
        sahibiAd: ad,
        yarismaId: yarisma.documentId ?? '',
        yarismaAdi: yarisma.displayName,
        soruIdleri: soruIdleri,
      );

      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OnlineLobiScreen(odaId: odaId, isSahip: true)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ── Koda Katıl ──────────────────────────────────────────────────────────────
  Future<void> _odaKodunaKatil(BuildContext context) async {
    final user = AuthService().currentUser;
    if (user == null) return;

    final kodController = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(children: [
          const Icon(Icons.wifi_tethering_rounded, color: AppTheme.electricBlue),
          const SizedBox(width: 8),
          Text('Odaya Katıl', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Oda sahibinin paylaştığı 6 haneli kodu girin.',
                style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13)),
            const SizedBox(height: 16),
            TextField(
              controller: kodController,
              textCapitalization: TextCapitalization.characters,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 6),
              maxLength: 6,
              decoration: InputDecoration(
                hintText: 'A1B2C3',
                hintStyle: GoogleFonts.poppins(color: Colors.grey[300], letterSpacing: 4),
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('İptal', style: GoogleFonts.poppins(color: Colors.grey[600])),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(kodController.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.electricBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text('Katıl', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );

    if (result == null || result.trim().isEmpty) return;

    try {
      final kullanici = await UserService().getKullaniciModel(user.uid);
      final ad = kullanici?.tamAd ?? (user.displayName ?? 'Kullanıcı');
      final oda = await OnlineOdaService().odayaKatil(
        odaKodu: result.trim(),
        kullaniciUid: user.uid,
        kullaniciAd: ad,
      );
      if (context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => OnlineLobiScreen(odaId: oda.odaId, isSahip: false)),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  // ── Yarışma Seç ─────────────────────────────────────────────────────────────
  Future<void> _yarismaSecVeOdaOlustur(BuildContext context) async {
    final yarismalarSnap = await YarismaService().getAktifYarismalar().first;
    if (!context.mounted) return;

    if (yarismalarSnap.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Aktif yarışma bulunamadı.'), backgroundColor: Colors.orange),
      );
      return;
    }

    final secilen = await showModalBottomSheet<YarismaModel>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.5,
        maxChildSize: 0.85,
        builder: (context, controller) => Column(children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text('Yarışma Seç', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: ListView.separated(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: yarismalarSnap.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final y = yarismalarSnap[index];
                return ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  tileColor: AppTheme.vibrantPurple.withOpacity(0.06),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(gradient: AppTheme.primaryGradient, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.quiz, color: Colors.white, size: 22),
                  ),
                  title: Text(y.displayName, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                  subtitle: Text('Aktif yarışma', style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600])),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: AppTheme.vibrantPurple),
                  onTap: () => Navigator.of(ctx).pop(y),
                );
              },
            ),
          ),
        ]),
      ),
    );

    if (secilen != null && context.mounted) await _odaOlustur(context, secilen);
  }

  // ── Build ────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final userService = UserService();
    final yarismaService = YarismaService();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return StreamBuilder<List<YarismaModel>>(
      stream: yarismaService.getAktifYarismalar(),
      builder: (context, snapshot) {
        final yarismalar = snapshot.data ?? [];

        return CustomScrollView(
          // ClampingScrollPhysics → header aşağı gelmiyor
          physics: const ClampingScrollPhysics(),
          slivers: [
            // ── Gradient SliverAppBar (pinned = her zaman görünür) ─────────
            SliverAppBar(
              expandedHeight: 210,
              collapsedHeight: 72,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: FadeTransition(
                  opacity: _headerFade,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: AppTheme.primaryGradient,
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(32),
                        bottomRight: Radius.circular(32),
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Başlık satırı
                            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                              Text('Bilgi Arena',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  )),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.notifications_outlined, color: Colors.white),
                              ),
                            ]),
                            const SizedBox(height: 16),
                            // Kullanıcı + Puan
                            FutureBuilder<KullaniciModel?>(
                              future: user != null ? userService.getKullaniciModel(user.uid) : null,
                              builder: (context, snap) {
                                final kullanici = snap.data;
                                final puan = kullanici?.toplamPuan ?? 0;
                                return Row(children: [
                                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('Merhaba 👋', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                                    Text(
                                      kullanici?.tamAd.isNotEmpty == true ? kullanici!.tamAd : (user?.email?.split('@').first ?? 'Kullanıcı'),
                                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ])),
                                  // Puan rozeti
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.22),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: Colors.white.withOpacity(0.3)),
                                    ),
                                    child: Row(children: [
                                      const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 20),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$puan puan',
                                        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14),
                                      ),
                                    ]),
                                  ),
                                ]);
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Oyun Modları ─────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: AnimatedBuilder(
                animation: _cardsAnimC,
                builder: (context, child) => Opacity(
                  opacity: _cardsAnimC.value.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - _cardsAnimC.value)),
                    child: child,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _SectionTitle(title: 'Oyun Modları', icon: Icons.gamepad_rounded),
                    const SizedBox(height: 12),
                    Row(children: [
                      Expanded(
                        child: _GameModeCard(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF6B4CE6), Color(0xFF9C6BFF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          icon: Icons.groups_rounded,
                          label: 'Online Oyna',
                          description: 'Arkadaşlarınla yarış',
                          onTap: () => _showOnlineModal(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _GameModeCard(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF4E9FFF), Color(0xFF00C8FF)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          icon: Icons.person_rounded,
                          label: 'Bireysel',
                          description: 'Kendi hızında öğren',
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Aktif yarışmalardan birini seçerek başlayabilirsiniz.'),
                                duration: Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),

            // ── Aktif Yarışmalar Başlığı ─────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
                child: _SectionTitle(title: 'Aktif Yarışmalar', icon: Icons.bolt_rounded),
              ),
            ),

            // ── Yarışma Listesi ──────────────────────────────────────────────
            if (snapshot.connectionState == ConnectionState.waiting)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator(color: AppTheme.vibrantPurple)),
                ),
              )
            else if (snapshot.hasError)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(children: [
                    Icon(Icons.error_outline, size: 48, color: AppTheme.softRed),
                    const SizedBox(height: 12),
                    Text('Bir hata oluştu', style: TextStyle(color: AppTheme.softRed, fontSize: 16), textAlign: TextAlign.center),
                  ]),
                ),
              )
            else if (yarismalar.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(32, 24, 32, 40),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [BoxShadow(color: AppTheme.vibrantPurple.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 8))],
                      ),
                      child: const Icon(Icons.quiz_outlined, size: 52, color: Colors.white),
                    ),
                    const SizedBox(height: 16),
                    Text('Henüz yarışma bulunmuyor', style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 15, fontWeight: FontWeight.w500)),
                  ]),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final yarisma = yarismalar[index];
                      return AnimatedBuilder(
                        animation: _cardsAnimC,
                        builder: (context, child) {
                          final delay = (index * 0.15).clamp(0.0, 0.6);
                          final progress = ((_cardsAnimC.value - delay) / (1 - delay)).clamp(0.0, 1.0);
                          return Opacity(
                            opacity: progress,
                            child: Transform.translate(offset: Offset(0, 30 * (1 - progress)), child: child),
                          );
                        },
                        child: YarismaCard(
                          yarisma: yarisma,
                          onTap: () => Navigator.of(context).push(
                            PageRouteBuilder(
                              pageBuilder: (_, __, ___) => YarismaDetayScreen(yarisma: yarisma),
                              transitionsBuilder: (_, animation, __, child) {
                                final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                                    .chain(CurveTween(curve: Curves.easeInOutCubic));
                                return SlideTransition(position: animation.drive(tween), child: child);
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: yarismalar.length,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  // ── Online Modal ─────────────────────────────────────────────────────────────
  void _showOnlineModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 24)],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2))),
          Text('Online Oyna', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Bir oda oluştur veya mevcut bir odaya katıl', style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 13)),
          const SizedBox(height: 24),
          _OnlineSecenek(
            icon: Icons.add_circle_rounded,
            color: AppTheme.vibrantPurple,
            title: 'Oda Oluştur',
            subtitle: 'Arkadaşlarını davet et, kendi odanı aç',
            onTap: () {
              Navigator.pop(ctx);
              _yarismaSecVeOdaOlustur(context);
            },
          ),
          const SizedBox(height: 12),
          _OnlineSecenek(
            icon: Icons.wifi_tethering_rounded,
            color: AppTheme.electricBlue,
            title: 'Odaya Katıl',
            subtitle: 'Oda kodu ile bir yarışmaya gir',
            onTap: () {
              Navigator.pop(ctx);
              _odaKodunaKatil(context);
            },
          ),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Bileşenler
// ─────────────────────────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: Colors.white, size: 16),
      ),
      const SizedBox(width: 10),
      Text(title, style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.bold)),
    ]);
  }
}

class _GameModeCard extends StatelessWidget {
  final LinearGradient gradient;
  final IconData icon;
  final String label;
  final String description;
  final VoidCallback onTap;

  const _GameModeCard({
    required this.gradient,
    required this.icon,
    required this.label,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradient.colors.first.withOpacity(0.35),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.25), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 14),
          Text(label, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 3),
          Text(description, style: GoogleFonts.poppins(color: Colors.white70, fontSize: 11)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('Oyna', style: GoogleFonts.poppins(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 12),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _OnlineSecenek extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _OnlineSecenek({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.07),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [color, color.withOpacity(0.75)]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: color.withOpacity(0.35), blurRadius: 8, offset: const Offset(0, 4))],
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(subtitle, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500])),
            ])),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
          ]),
        ),
      ),
    );
  }
}
