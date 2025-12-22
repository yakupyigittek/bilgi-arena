import 'package:flutter/material.dart';
import '../models/yarisma_model.dart';
import '../services/yarisma_service.dart';
import '../services/yarisma_katilim_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'quiz_screen.dart';

/// Yarışma detay ve başlat ekranı
/// Yarışma bilgilerini gösterir ve yarışmayı başlatır
class YarismaDetayScreen extends StatefulWidget {
  final YarismaModel yarisma;

  const YarismaDetayScreen({
    super.key,
    required this.yarisma,
  });

  @override
  State<YarismaDetayScreen> createState() => _YarismaDetayScreenState();
}

class _YarismaDetayScreenState extends State<YarismaDetayScreen> {
  final YarismaService _yarismaService = YarismaService();
  final YarismaKatilimService _katilimService = YarismaKatilimService();
  final AuthService _authService = AuthService();

  int _soruSayisi = 0;
  bool _isLoading = true;
  bool _isStarting = false;

  @override
  void initState() {
    super.initState();
    _loadYarismaDetay();
  }

  /// Yarışma detaylarını yükler (soru sayısı vb.)
  Future<void> _loadYarismaDetay() async {
    if (widget.yarisma.documentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Yarışma kimliği bulunamadı!'),
            backgroundColor: Colors.red),
      );
      setState(() => _isLoading = false);
      return;
    }
    try {
      final soruSayisi =
          await _yarismaService.getYarismaSoruSayisi(widget.yarisma.documentId!);
      if (mounted) {
        setState(() {
          _soruSayisi = soruSayisi;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Yarışmayı başlatır
  Future<void> _startYarisma() async {
    final user = _authService.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Giriş yapmanız gerekiyor'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (widget.yarisma.documentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Yarışma kimliği bulunamadı!'),
            backgroundColor: Colors.red),
      );
      return;
    }

    if (!widget.yarisma.isAktif) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu yarışma aktif değil'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isStarting = true;
    });

    try {
      // Katılım kaydını oluştur (documentId kullanarak)
      await _katilimService.kaydetKatilim(
        yarismaId: widget.yarisma.documentId!,
        kullaniciId: user.uid,
        baslangicZamani: DateTime.now(),
      );

      if (mounted) {
        // Quiz ekranına yönlendir
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => QuizScreen(
              yarisma: widget.yarisma,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isStarting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Yarışma başlatılırken hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDateTime(String isoString) {
    try {
      final dateTime = DateTime.parse(isoString);
      return '${dateTime.day}/${dateTime.month}/${dateTime.year} '
          '${dateTime.hour.toString().padLeft(2, '0')}:'
          '${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoString;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.yarisma.displayName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
              : Column(
                  children: [
                    const SizedBox(height: 20),
                    // Soru sayısı bilgisi
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.quiz,
                            color: Colors.white,
                            size: 32,
                          ),
                          const SizedBox(width: 16),
                          Text(
                            '$_soruSayisi Soru',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Ana içerik alanı
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF5F7FA),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(32),
                            topRight: Radius.circular(32),
                          ),
                        ),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Yarışma bilgileri kartı
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.vibrantPurple.withOpacity(0.1),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Yarışma Bilgileri',
                                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: const Color(0xFF1A1A2E),
                                          ),
                                    ),
                                    const SizedBox(height: 20),
                                    _buildModernInfoRow(
                                      context,
                                      Icons.access_time_rounded,
                                      'Başlangıç',
                                      _formatDateTime(widget.yarisma.baslangicZamani),
                                      AppTheme.electricBlue,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildModernInfoRow(
                                      context,
                                      Icons.event_rounded,
                                      'Bitiş',
                                      _formatDateTime(widget.yarisma.bitisZamani),
                                      AppTheme.sunsetOrange,
                                    ),
                                    const SizedBox(height: 16),
                                    _buildModernInfoRow(
                                      context,
                                      Icons.help_outline,
                                      'Soru Sayısı',
                                      '$_soruSayisi soru',
                                      AppTheme.vibrantPurple,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),
                              // Başlat butonu
                              Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  gradient: widget.yarisma.isAktif
                                      ? AppTheme.primaryGradient
                                      : LinearGradient(
                                          colors: [Colors.grey[400]!, Colors.grey[500]!],
                                        ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: widget.yarisma.isAktif
                                      ? [
                                          BoxShadow(
                                            color: AppTheme.vibrantPurple.withOpacity(0.4),
                                            blurRadius: 12,
                                            offset: const Offset(0, 6),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: ElevatedButton(
                                  onPressed: widget.yarisma.isAktif && !_isStarting ? _startYarisma : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.transparent,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _isStarting
                                      ? const CircularProgressIndicator(color: Colors.white)
                                      : Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.play_arrow, size: 28),
                                            const SizedBox(width: 12),
                                            Text(
                                              widget.yarisma.isAktif ? 'Yarışmayı Başlat' : 'Yarışma Aktif Değil',
                                              style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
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
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildModernInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A2E),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
