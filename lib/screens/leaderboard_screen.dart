import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/leaderboard_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  final LeaderboardService _leaderboardService = LeaderboardService();
  final AuthService _authService = AuthService();

  late TabController _tabController;
  List<LeaderboardEntry> _genelLiderlik = [];
  List<LeaderboardEntry> _kategoriLiderlik = [];
  List<Map<String, dynamic>> _kategoriler = [];
  String? _seciliKategoriId;
  bool _isLoading = true;
  String? _errorMessage;
  String? _kategoriErrorMessage;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _currentUserId = _authService.currentUser?.uid;
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _kategoriErrorMessage = null;
    });

    try {
      final genelLiderlik = await _leaderboardService.getGenelLiderlikTablosu();
      if (!mounted) return;
      setState(() {
        _genelLiderlik = genelLiderlik;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Veriler yüklenirken hata oluştu.\nDetay: $e';
      });
    }

    // Kategorileri ayrı yükle - hata olursa genel tabloyu bozmaz
    try {
      final kategoriler = await _leaderboardService.getKategoriler();
      if (mounted) {
        setState(() {
          _kategoriler = kategoriler;
          if (_kategoriler.isNotEmpty && _seciliKategoriId == null) {
            _seciliKategoriId = _kategoriler.first['id'] as String?;
          }
        });
        if (_seciliKategoriId != null) await _loadKategoriLiderlik();
      }
    } catch (_) {
      if (mounted) setState(() => _kategoriler = []);
    }
  }

  Future<void> _loadKategoriLiderlik() async {
    if (_seciliKategoriId == null) return;
    if (mounted) {
      setState(() {
        _kategoriErrorMessage = null;
      });
    }
    try {
      final result = await _leaderboardService.getKategoriLiderlikTablosu(_seciliKategoriId!);
      if (!mounted) return;
      setState(() {
        _kategoriLiderlik = result;
        _kategoriErrorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _kategoriLiderlik = [];
        _kategoriErrorMessage = 'Kategori yüklenemedi.\nDetay: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(children: [
        // ── Header (gradient + TabBar) ───────────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(32),
              bottomRight: Radius.circular(32),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
                child: Row(children: [
                  const Icon(Icons.emoji_events_rounded, color: Color(0xFFFFD700), size: 28),
                  const SizedBox(width: 10),
                  Text('Liderlik Tablosu',
                      style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                ]),
              ),
              // TabBar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicator: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.white),
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    overlayColor: WidgetStateProperty.all(Colors.transparent),
                    dividerColor: Colors.transparent,
                    labelColor: AppTheme.vibrantPurple,
                    unselectedLabelColor: Colors.white,
                    labelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13),
                    unselectedLabelStyle: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13),
                    tabs: const [
                      Tab(text: '🌍  Genel'),
                      Tab(text: '📚  Kategori'),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),

        // ── İçerik ──────────────────────────────────────────────────────────
        Expanded(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator(color: AppTheme.vibrantPurple))
              : _errorMessage != null
                  ? _buildError()
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildGenelTab(),
                        _buildKategoriTab(),
                      ],
                    ),
        ),
      ]),
    );
  }

  // ── Genel Tab ────────────────────────────────────────────────────────────────
  Widget _buildGenelTab() {
    if (_genelLiderlik.isEmpty) return _buildBosList();

    final top3 = _genelLiderlik.take(3).toList();
    final rest = _genelLiderlik.skip(3).toList();

    return ListView(
      padding: const EdgeInsets.only(bottom: 100),
      children: [
        // Podium
        _buildPodium(top3),
        // 4. ve sonrası
        if (rest.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Column(
              children: rest.asMap().entries.map((e) {
                return _buildListCard(e.value, e.value.kullaniciId == _currentUserId);
              }).toList(),
            ),
          ),
      ],
    );
  }

  // ── Podium ──────────────────────────────────────────────────────────────────
  Widget _buildPodium(List<LeaderboardEntry> top3) {
    final first = top3.isNotEmpty ? top3[0] : null;
    final second = top3.length > 1 ? top3[1] : null;
    final third = top3.length > 2 ? top3[2] : null;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7B5CF5), Color(0xFF5B8BFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(color: AppTheme.vibrantPurple.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Column(children: [
        Text('Bu Haftanın Şampiyonları 🏆',
            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          // 2. sıra
          Expanded(child: _PodiumKart(entry: second, sira: 2, yukseklik: 100)),
          // 1. sıra (ortada ve yüksek)
          Expanded(child: _PodiumKart(entry: first, sira: 1, yukseklik: 130)),
          // 3. sıra
          Expanded(child: _PodiumKart(entry: third, sira: 3, yukseklik: 80)),
        ]),
      ]),
    );
  }

  // ── Liste Kartı (4. ve sonrası) ─────────────────────────────────────────────
  Widget _buildListCard(LeaderboardEntry entry, bool isMe) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isMe
            ? AppTheme.vibrantPurple.withOpacity(0.08)
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isMe ? Border.all(color: AppTheme.vibrantPurple, width: 1.5) : null,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(children: [
        // Sıra numarası
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isMe ? AppTheme.vibrantPurple : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text('${entry.sira}',
                style: GoogleFonts.poppins(
                  color: isMe ? Colors.white : Colors.grey[600],
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                )),
          ),
        ),
        const SizedBox(width: 12),
        // Avatar
        CircleAvatar(
          radius: 18,
          backgroundColor: AppTheme.vibrantPurple.withOpacity(0.15),
          child: Text(
            entry.tamAd.isNotEmpty ? entry.tamAd[0].toUpperCase() : '?',
            style: GoogleFonts.poppins(color: AppTheme.vibrantPurple, fontWeight: FontWeight.bold, fontSize: 14),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Flexible(
              child: Text(
                entry.tamAd,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isMe) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(color: AppTheme.vibrantPurple, borderRadius: BorderRadius.circular(8)),
                child: Text('Sen', style: GoogleFonts.poppins(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
              ),
            ],
          ]),
          Text(entry.email, style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 11), overflow: TextOverflow.ellipsis),
        ])),
        // Puan
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${entry.puan}',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 17, color: AppTheme.vibrantPurple)),
          Text('puan', style: GoogleFonts.poppins(color: Colors.grey[500], fontSize: 10)),
        ]),
      ]),
    );
  }

  // ── Kategori Tab ─────────────────────────────────────────────────────────────
  Widget _buildKategoriTab() {
    final Widget kategoriIcerik;

    if (_kategoriErrorMessage != null) {
      kategoriIcerik = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: AppTheme.softRed),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                _kategoriErrorMessage!,
                style: TextStyle(color: AppTheme.softRed),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadKategoriLiderlik,
              child: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    } else if (_kategoriler.isNotEmpty) {
      kategoriIcerik = _kategoriLiderlik.isEmpty
          ? _buildBosList()
          : ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                _buildPodium(_kategoriLiderlik.take(3).toList()),
                if (_kategoriLiderlik.length > 3)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Column(
                      children: _kategoriLiderlik.skip(3).map((e) {
                        return _buildListCard(e, e.kullaniciId == _currentUserId);
                      }).toList(),
                    ),
                  ),
              ],
            );
    } else {
      kategoriIcerik = _buildBosList();
    }

    return Column(children: [
      if (_kategoriler.isNotEmpty)
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
          ),
          child: DropdownButton<String>(
            value: _seciliKategoriId,
            isExpanded: true,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppTheme.vibrantPurple),
            style: GoogleFonts.poppins(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500),
            dropdownColor: Theme.of(context).colorScheme.surface,
            items: _kategoriler.map((k) {
              return DropdownMenuItem<String>(
                value: k['id'] as String?,
                child: Text(k['kategori_adi'] as String? ?? k['ad'] as String? ?? 'Kategori'),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _seciliKategoriId = val;
                _kategoriLiderlik = [];
              });
              _loadKategoriLiderlik();
            },
          ),
        ),
      Expanded(child: kategoriIcerik),
    ]);
  }

  Widget _buildBosList() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppTheme.vibrantPurple.withOpacity(0.3), blurRadius: 20)],
        ),
        child: const Icon(Icons.emoji_events_outlined, size: 48, color: Colors.white),
      ),
      const SizedBox(height: 16),
      Text('Henüz puan oluşmadı', style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 15)),
      const SizedBox(height: 8),
      Text('İlk sen ol!', style: GoogleFonts.poppins(color: AppTheme.vibrantPurple, fontWeight: FontWeight.w600)),
    ]));
  }

  Widget _buildError() {
    return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Icon(Icons.error_outline, size: 48, color: AppTheme.softRed),
      const SizedBox(height: 12),
      Text(_errorMessage!, style: TextStyle(color: AppTheme.softRed), textAlign: TextAlign.center),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: _loadData, child: const Text('Tekrar Dene')),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Podium Kart Bileşeni
// ─────────────────────────────────────────────────────────────────────────────

class _PodiumKart extends StatelessWidget {
  final LeaderboardEntry? entry;
  final int sira;
  final double yukseklik;

  const _PodiumKart({required this.entry, required this.sira, required this.yukseklik});

  @override
  Widget build(BuildContext context) {
    if (entry == null) return const SizedBox.shrink();

    final Color podiumColor;
    final Color medalColor;
    final String medal;
    final double avatarRadius = sira == 1 ? 34 : 28;

    switch (sira) {
      case 1:
        podiumColor = const Color(0xFFFFD700);
        medalColor = const Color(0xFFFFD700);
        medal = '👑';
        break;
      case 2:
        podiumColor = const Color(0xFFC0C0C0);
        medalColor = const Color(0xFFC0C0C0);
        medal = '🥈';
        break;
      default:
        podiumColor = const Color(0xFFCD7F32);
        medalColor = const Color(0xFFCD7F32);
        medal = '🥉';
    }

    return Column(mainAxisSize: MainAxisSize.min, children: [
      // Madalya emojisi
      Text(medal, style: const TextStyle(fontSize: 18)),
      const SizedBox(height: 4),
      // Avatar
      Stack(alignment: Alignment.topRight, children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: podiumColor, width: 3),
            boxShadow: [BoxShadow(color: podiumColor.withOpacity(0.4), blurRadius: 8, spreadRadius: 1)],
          ),
          child: CircleAvatar(
            radius: avatarRadius,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              entry!.tamAd.isNotEmpty ? entry!.tamAd[0].toUpperCase() : '?',
              style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: sira == 1 ? 22 : 18),
            ),
          ),
        ),
      ]),
      const SizedBox(height: 8),
      Text(
        entry!.tamAd.split(' ').first,
        style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.w600, fontSize: sira == 1 ? 13 : 12),
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      Text(
        '${entry!.puan} puan',
        style: GoogleFonts.poppins(color: Colors.white70, fontSize: 10),
      ),
      const SizedBox(height: 10),
      // Podyum tabanı
      Container(
        height: yukseklik,
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(12), topRight: Radius.circular(12)),
        ),
        child: Center(
          child: Text(
            '$sira',
            style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.4),
              fontSize: 36,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    ]);
  }
}
