import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';

/// Liderlik tablosu ekranı
/// Genel ve kategori bazlı liderlik tablolarını gösterir
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  final LeaderboardService _leaderboardService = LeaderboardService();
  final AuthService _authService = AuthService();

  late TabController _tabController;
  List<LeaderboardEntry> _genelLiderlik = [];
  List<LeaderboardEntry> _kategoriLiderlik = [];
  List<Map<String, dynamic>> _kategoriler = [];
  String? _seciliKategoriId;
  bool _isLoading = true;
  String? _errorMessage;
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
    });

    try {
      final genelLiderlik = await _leaderboardService.getGenelLiderlikTablosu();
      final kategoriler = await _leaderboardService.getKategoriler();

      setState(() {
        _genelLiderlik = genelLiderlik;
        _kategoriler = kategoriler;
        if (_kategoriler.isNotEmpty && _seciliKategoriId == null) {
          _seciliKategoriId = _kategoriler.first['id'] as String?;
        }
        _isLoading = false;
      });

      // Kategori seçiliyse kategori liderlik tablosunu yükle
      if (_seciliKategoriId != null) {
        await _loadKategoriLiderlik();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Veriler yüklenirken hata: $e';
      });
    }
  }

  Future<void> _loadKategoriLiderlik() async {
    if (_seciliKategoriId == null) return;

    try {
      final kategoriLiderlik = await _leaderboardService.getKategoriLiderlikTablosu(_seciliKategoriId!);
      setState(() {
        _kategoriLiderlik = kategoriLiderlik;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Kategori liderlik tablosu yüklenirken hata: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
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
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Liderlik Tablosu',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    // Tab bar
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Colors.white,
                        ),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        overlayColor: WidgetStateProperty.all(Colors.transparent),
                        dividerColor: Colors.transparent,
                        tabs: const [
                          Tab(child: Center(child: Text('Genel'))),
                          Tab(child: Center(child: Text('Kategori'))),
                        ],
                        labelColor: AppTheme.vibrantPurple,
                        unselectedLabelColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: AppTheme.vibrantPurple))
                : _errorMessage != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: AppTheme.softRed),
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(color: AppTheme.softRed),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: const Text('Tekrar Dene'),
                            ),
                          ],
                        ),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: [
                          _buildGenelLiderlikTab(),
                          _buildKategoriLiderlikTab(),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenelLiderlikTab() {
    if (_genelLiderlik.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Henüz liderlik tablosu oluşmadı',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _genelLiderlik.length,
      itemBuilder: (context, index) {
        final entry = _genelLiderlik[index];
        final isCurrentUser = entry.kullaniciId == _currentUserId;

        return _buildLeaderboardCard(entry, isCurrentUser);
      },
    );
  }

  Widget _buildKategoriLiderlikTab() {
    return Column(
      children: [
        // Kategori seçici
        if (_kategoriler.isNotEmpty)
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: DropdownButton<String>(
              value: _seciliKategoriId,
              isExpanded: true,
              underline: const SizedBox(),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
              iconEnabledColor: Theme.of(context).colorScheme.onSurface,
              dropdownColor: Theme.of(context).colorScheme.surface,
              items: _kategoriler.map((kategori) {
                return DropdownMenuItem<String>(
                  value: kategori['id'] as String?,
                  child: Text(
                    kategori['kategori_adi'] as String? ?? kategori['ad'] as String? ?? 'Bilinmeyen',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _seciliKategoriId = value;
                  _kategoriLiderlik = [];
                });
                _loadKategoriLiderlik();
              },
            ),
          ),
        // Kategori liderlik tablosu
        Expanded(
          child: _kategoriLiderlik.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.emoji_events_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Bu kategoride henüz puan toplanmadı',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _kategoriLiderlik.length,
                  itemBuilder: (context, index) {
                    final entry = _kategoriLiderlik[index];
                    final isCurrentUser = entry.kullaniciId == _currentUserId;

                    return _buildLeaderboardCard(entry, isCurrentUser);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardCard(
    LeaderboardEntry entry,
    bool isCurrentUser,
  ) {
    final scheme = Theme.of(context).colorScheme;
    Color cardColor = Theme.of(context).cardColor;
    if (isCurrentUser) {
      cardColor = AppTheme.vibrantPurple.withOpacity(0.1);
    } else if (entry.sira == 1) {
      cardColor = AppTheme.sunsetOrange.withOpacity(0.12);
    } else if (entry.sira == 2) {
      cardColor = scheme.surfaceVariant;
    } else if (entry.sira == 3) {
      cardColor = scheme.surfaceVariant.withOpacity(0.9);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isCurrentUser
            ? Border.all(color: AppTheme.vibrantPurple, width: 2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Sıra
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: _getSiraColor(entry.sira),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${entry.sira}',
                style: TextStyle(
                  color: entry.sira <= 3 ? Colors.white : AppTheme.vibrantPurple,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Kullanıcı bilgileri
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      entry.tamAd,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isCurrentUser ? AppTheme.vibrantPurple : Colors.black87,
                      ),
                    ),
                    if (isCurrentUser) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.vibrantPurple,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          'Sen',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  entry.email,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Puan
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.puan}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppTheme.vibrantPurple,
                ),
              ),
              Text(
                'puan',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getSiraColor(int sira) {
    switch (sira) {
      case 1:
        return AppTheme.sunsetOrange; // Altın
      case 2:
        return Colors.grey[400]!; // Gümüş
      case 3:
        return Colors.brown[300]!; // Bronz
      default:
        return Colors.grey[100]!;
    }
  }
}

