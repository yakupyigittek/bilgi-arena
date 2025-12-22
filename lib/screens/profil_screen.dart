import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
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

  KullaniciModel? _kullanici;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadKullaniciBilgileri();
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
      
      if (user != null) {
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
            _errorMessage = null; // Fallback veri gösterildiği için hata mesajı gösterme
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Bilgiler yüklenirken hata: $e';
          });
        }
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
                              padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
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
                                  const SizedBox(height: 32),
                                  // Avatar ve kullanıcı bilgileri
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 4,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 20,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ProfilAvatar(
                                      basHarfler: _kullanici!.basHarfler,
                                      size: 100,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    _kullanici!.tamAd,
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _kullanici!.email,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: Colors.white.withOpacity(0.9),
                                        ),
                                  ),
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

