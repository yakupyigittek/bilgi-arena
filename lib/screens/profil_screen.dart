import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../models/kullanici_model.dart';
import '../widgets/profil_avatar.dart';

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
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Çıkış Yap',
            onPressed: _signOut,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: Colors.red[700]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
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
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Profil kartı
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  // Avatar
                                  ProfilAvatar(
                                    basHarfler: _kullanici!.basHarfler,
                                    size: 100,
                                  ),
                                  const SizedBox(height: 16),
                                  // Kullanıcı adı
                                  Text(
                                    _kullanici!.tamAd,
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  // Email
                                  Text(
                                    _kullanici!.email,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          // İstatistikler
                          Row(
                            children: [
                              Expanded(
                                child: _buildStatCard(
                                  context,
                                  'Toplam Puan',
                                  '${_kullanici!.toplamPuan}',
                                  Icons.star,
                                  Colors.amber,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildStatCard(
                                  context,
                                  'Katılım',
                                  '${_kullanici!.katilimSayisi}',
                                  Icons.quiz,
                                  Colors.blue,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Bilgi kartları
                          _buildInfoCard(
                            context,
                            Icons.person,
                            'Kullanıcı ID',
                            _kullanici!.uid,
                          ),
                          const SizedBox(height: 16),
                          _buildInfoCard(
                            context,
                            Icons.email,
                            'Email',
                            _kullanici!.email,
                          ),
                          if (_kullanici!.olusturmaTarihi != null) ...[
                            const SizedBox(height: 16),
                            _buildInfoCard(
                              context,
                              Icons.calendar_today,
                              'Kayıt Tarihi',
                              _formatDate(_kullanici!.olusturmaTarihi!),
                            ),
                          ],
                        ],
                      ),
                    ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

