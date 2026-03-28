import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../services/leaderboard_service.dart';
import '../services/theme_service.dart';
import '../models/kullanici_model.dart';
import '../widgets/profil_avatar.dart';
import '../theme/app_theme.dart';

/// Profil ekranı
/// Kullanıcı bilgilerini, toplam puanı ve katılım sayısını gösterir
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();
  final LeaderboardService _leaderboardService = LeaderboardService();

  KullaniciModel? _kullanici;
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, String> _kategoriIsimleri = {}; // kategoriId -> kategoriAdi

  @override
  void initState() {
    super.initState();
    _loadKategoriler();
    _loadKullaniciBilgileri();
  }

  /// Kategorileri yükler — hata olursa sessizce geçer
  Future<void> _loadKategoriler() async {
    try {
      final kategoriler = await _leaderboardService.getKategoriler();
      final kategoriIsimleri = <String, String>{};
      for (var kategori in kategoriler) {
        final id = kategori['id'] as String?;
        final ad = kategori['kategori_adi'] as String? ??
            kategori['ad'] as String? ??
            kategori['isim'] as String?;
        if (id != null && ad != null) {
          kategoriIsimleri[id] = ad;
        }
      }
      if (mounted) {
        setState(() {
          _kategoriIsimleri = kategoriIsimleri;
        });
      }
    } catch (e) {
      // 'kategori' koleksiyonuna erişim yoksa sessizce geç
      // Profil ekranında kategori adları gösterilmeyecek, ID görünür
    }
  }

  /// Kullanıcı bilgilerini yükler
  Future<void> _loadKullaniciBilgileri() async {
    final user = _authService.currentUser;
    if (user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Kullanıcı bulunamadı';
        });
      }
      return;
    }

    try {
      final kullanici = await _userService.getKullaniciModel(user.uid);
      
      if (kullanici == null) {
        // Firestore'da kullanıcı verisi yoksa, Firebase Auth'dan fallback bilgileri al
        print('Firestore\'da kullanıcı verisi bulunamadı, Firebase Auth\'dan fallback bilgileri alınıyor...');
        
        // displayName'den ad/soyad çıkar veya email'den türet
        String ad = 'Kullanıcı';
        String soyad = '';
        
        if (user.displayName != null && user.displayName!.isNotEmpty) {
          final nameParts = user.displayName!.split(' ');
          if (nameParts.isNotEmpty) {
            ad = nameParts.first;
            if (nameParts.length > 1) {
              soyad = nameParts.sublist(1).join(' ');
            }
          }
        } else if (user.email != null) {
          // Email'den kullanıcı adı türet (örn: test@example.com -> test)
          final emailParts = user.email!.split('@');
          if (emailParts.isNotEmpty) {
            ad = emailParts.first;
          }
        }

        if (mounted) {
          setState(() {
            _kullanici = KullaniciModel(
              uid: user.uid,
              email: user.email ?? '',
              ad: ad,
              soyad: soyad,
              toplamPuan: 0,
              katilimSayisi: 0,
            );
            _isLoading = false;
          });
        }
      } else {
        // Firestore'da veri varsa onu kullan
        if (mounted) {
          setState(() {
            _kullanici = kullanici;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      // Hata durumunda da fallback bilgileri göster
      print('Kullanıcı bilgileri yüklenirken hata: $e');
      
      String ad = 'Kullanıcı';
      String soyad = '';

      if (user.displayName != null && user.displayName!.isNotEmpty) {
        final nameParts = user.displayName!.split(' ');
        if (nameParts.isNotEmpty) {
          ad = nameParts.first;
          if (nameParts.length > 1) {
            soyad = nameParts.sublist(1).join(' ');
          }
        }
      } else if (user.email != null) {
        final emailParts = user.email!.split('@');
        if (emailParts.isNotEmpty) {
          ad = emailParts.first;
        }
      }

      if (mounted) {
        setState(() {
          _kullanici = KullaniciModel(
            uid: user.uid,
            email: user.email ?? '',
            ad: ad,
            soyad: soyad,
            toplamPuan: 0,
            katilimSayisi: 0,
          );
          _isLoading = false;
          _errorMessage = null;
        });
      }
    }
  }

  /// Çıkış yap
  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çıkış Yap'),
        content: const Text('Çıkış yapmak istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _authService.signOut();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Çıkış yapılırken hata: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.vibrantPurple))
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.softRed.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppTheme.softRed,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            color: AppTheme.softRed,
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _loadKullaniciBilgileri,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                )
              : _kullanici == null
                  ? const Center(
                      child: Text('Kullanıcı bilgileri bulunamadı'),
                    )
                  : Column(
                      children: [
                        // Gradyanlı Header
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
                              padding: const EdgeInsets.fromLTRB(24, 10, 24, 20),
                              child: Column(
                                children: [
                                  // Başlık ve çıkış butonu
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Profilim',
                                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.logout, color: Colors.white),
                                          tooltip: 'Çıkış Yap',
                                          onPressed: _signOut,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  // Avatar ve kullanıcı bilgileri — yatay düzen
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(3),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: Colors.white,
                                            width: 3,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(0.2),
                                              blurRadius: 12,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: ProfilAvatar(
                                          basHarfler: _kullanici!.basHarfler,
                                          size: 64,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _kullanici!.tamAd,
                                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              _kullanici!.email,
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                    color: Colors.white.withOpacity(0.85),
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  // Karanlık Mod anahtarı
                                  Builder(builder: (context) {
                                    final themeService = context.watch<ThemeService>();
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: Colors.white.withOpacity(0.25)),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.dark_mode, color: Colors.white),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              'Karanlık Mod',
                                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                            ),
                                          ),
                                          Switch(
                                            value: themeService.isDark,
                                            onChanged: (v) => context.read<ThemeService>().toggleDark(v),
                                            activeThumbColor: Colors.white,
                                            activeTrackColor: Colors.white.withValues(alpha: 0.4),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // İstatistikler
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildModernStatCard(
                                        context,
                                        'Toplam Puan',
                                        '${_kullanici!.toplamPuan}',
                                        Icons.emoji_events,
                                        AppTheme.sunsetOrange,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildModernStatCard(
                                        context,
                                        'Katılım',
                                        '${_kullanici!.katilimSayisi}',
                                        Icons.quiz,
                                        AppTheme.electricBlue,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                // Kategori bazlı puanlar
                                if (_kullanici!.kategoriPuanlari.isNotEmpty) ...[
                                  Text(
                                    'Kategori Bazlı Puanlar',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.onSurface,
                                        ),
                                  ),
                                  const SizedBox(height: 16),
                                  ..._kullanici!.kategoriPuanlari.entries.map((entry) {
                                    final kategoriAdi = _kategoriIsimleri.containsKey(entry.key)
                                        ? _kategoriIsimleri[entry.key]!
                                        : 'Kategori ${entry.key.substring(0, entry.key.length.clamp(0, 6))}';
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).cardColor,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.vibrantPurple.withOpacity(0.1),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: AppTheme.electricBlue.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: Icon(
                                              Icons.category,
                                              color: AppTheme.electricBlue,
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 16),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  kategoriAdi,
                                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                        fontWeight: FontWeight.w600,
                                                        color: Theme.of(context).colorScheme.onSurface,
                                                      ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  '${entry.value} puan',
                                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                        color: AppTheme.vibrantPurple,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }

  Widget _buildModernStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color,
            color.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 32, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}


