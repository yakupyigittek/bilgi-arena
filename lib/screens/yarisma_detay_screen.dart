import 'package:flutter/material.dart';
import '../models/yarisma_model.dart';
import '../services/yarisma_service.dart';
import '../services/yarisma_katilim_service.dart';
import '../services/auth_service.dart';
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
      appBar: AppBar(
        title: Text(widget.yarisma.displayName),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ... (diğer widget'lar aynı)
                          Text(widget.yarisma.displayName, style: Theme.of(context).textTheme.headlineSmall),
                          _buildInfoRow(context, Icons.help_outline, 'Toplam Soru', '$_soruSayisi soru'),
                          // ... (diğer widget'lar aynı)
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: widget.yarisma.isAktif && !_isStarting ? _startYarisma : null,
                      child: _isStarting
                          ? const CircularProgressIndicator()
                          : const Text('Yarışmayı Başlat'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Text(label),
        const Spacer(),
        Text(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    );
  }
}
