import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/soru_model.dart';
import '../models/online_oyuncu_model.dart';
import '../services/online_oda_service.dart';
import '../services/soru_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'online_sonuc_screen.dart';

/// Serbest tempolu online quiz ekranı.
/// Her oyuncu kendi hızında soruları çözer; puanlar anlık Firestore'da güncellenir.
class OnlineQuizScreen extends StatefulWidget {
  final String odaId;

  const OnlineQuizScreen({super.key, required this.odaId});

  @override
  State<OnlineQuizScreen> createState() => _OnlineQuizScreenState();
}

class _OnlineQuizScreenState extends State<OnlineQuizScreen> {
  final OnlineOdaService _odaService = OnlineOdaService();
  final SoruService _soruService = SoruService();
  final AuthService _authService = AuthService();

  List<SoruModel> _sorular = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _tamamlandi = false;

  @override
  void initState() {
    super.initState();
    _sorulariYukle();
  }

  Future<void> _sorulariYukle() async {
    try {
      final oda = await _odaService.getOda(widget.odaId);
      if (oda == null || oda.soruIdleri.isEmpty) {
        _showErrorAndPop('Oda veya sorular bulunamadı.');
        return;
      }

      final sorular = await _soruService.getSorularByIds(oda.soruIdleri);
      final soruMap = {for (var s in sorular) s.documentId: s};
      final siraliSorular = oda.soruIdleri
          .map((id) => soruMap[id])
          .where((s) => s != null)
          .cast<SoruModel>()
          .toList();

      if (mounted) {
        setState(() {
          _sorular = siraliSorular;
          _isLoading = false;
        });
      }
    } catch (e) {
      _showErrorAndPop('Sorular yüklenirken hata: $e');
    }
  }

  void _showErrorAndPop(String msg) {
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
      Navigator.of(context).pop();
    }
  }

  void _cevapSec(String sik) async {
    if (_showResult || _isSubmitting) return;
    final user = _authService.currentUser;
    if (user == null) return;

    setState(() {
      _selectedAnswer = sik;
      _showResult = true;
    });

    final currentSoru = _sorular[_currentIndex];
    if (currentSoru.documentId == null) return;

    try {
      await _odaService.cevapKaydet(
        odaId: widget.odaId,
        kullaniciUid: user.uid,
        soruId: currentSoru.documentId!,
        secilenSik: sik,
        soru: currentSoru,
      );
    } catch (e) {
      // Cevap kayıt hatası — devam et
    }
  }

  Future<void> _sonrakiSoru() async {
    if (_currentIndex < _sorular.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedAnswer = null;
        _showResult = false;
      });
    } else {
      await _yarismayiTamamla();
    }
  }

  Future<void> _yarismayiTamamla() async {
    if (_tamamlandi) return;
    final user = _authService.currentUser;
    if (user == null) return;

    setState(() {
      _isSubmitting = true;
      _tamamlandi = true;
    });

    try {
      await _odaService.oyuncuTamamladi(
        odaId: widget.odaId,
        kullaniciUid: user.uid,
      );

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => OnlineSonucScreen(
              odaId: widget.odaId,
              benimUid: user.uid,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _tamamlandi = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_sorular.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Soru bulunamadı.')),
      );
    }

    final soru = _sorular[_currentIndex];
    final isLast = _currentIndex == _sorular.length - 1;

    return PopScope(
      canPop: false,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(
            'Online Yarışma',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            // Anlık liderboard
            StreamBuilder<List<OnlineOyuncuModel>>(
              stream: _odaService.oyuncularStream(widget.odaId),
              builder: (context, snap) {
                final oyuncular = snap.data ?? [];
                return GestureDetector(
                  onTap: () => _miniLiderboardGoster(context, oyuncular),
                  child: Container(
                    margin: const EdgeInsets.only(right: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.people, color: Colors.white, size: 16),
                        const SizedBox(width: 6),
                        Text(
                          '${oyuncular.length}',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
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
                const SizedBox(height: 8),
                // İlerleme çubuğu
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Soru ${_currentIndex + 1} / ${_sorular.length}',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: (_currentIndex + 1) / _sorular.length,
                          backgroundColor: Colors.white.withOpacity(0.3),
                          valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Soru ve cevaplar
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Soru metni
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.vibrantPurple.withOpacity(0.1),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              soru.soruMetni,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    height: 1.4,
                                  ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Cevap seçenekleri
                          ...List.generate(soru.secenekler.length, (i) {
                            final label = String.fromCharCode(65 + i);
                            final text = soru.secenekler[i];
                            final isSelected = _selectedAnswer == label;
                            final isCorrect = soru.dogruCevap.toUpperCase() == label;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _CevapButonu(
                                  label: label,
                                  text: text,
                                  isSelected: isSelected,
                                  isCorrect: isCorrect,
                                  showResult: _showResult,
                                  onTap: () => _cevapSec(label),
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: ElevatedButton(
              onPressed: (_showResult && !_isSubmitting) ? _sonrakiSoru : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor:
                    (_showResult && !_isSubmitting) ? AppTheme.vibrantPurple : Colors.grey,
                foregroundColor: Colors.white,
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : Text(
                      isLast ? 'Bitir' : 'Sonraki Soru',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _miniLiderboardGoster(BuildContext context, List<OnlineOyuncuModel> oyuncular) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Anlık Sıralama',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...oyuncular.asMap().entries.map((entry) {
              final i = entry.key;
              final o = entry.value;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: i == 0
                      ? Colors.amber
                      : i == 1
                          ? Colors.grey[400]
                          : i == 2
                              ? Colors.brown[300]
                              : AppTheme.vibrantPurple.withOpacity(0.2),
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      color: i < 3 ? Colors.white : AppTheme.vibrantPurple,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(o.ad, style: GoogleFonts.poppins(fontWeight: FontWeight.w500)),
                trailing: Text(
                  '${o.puan} puan',
                  style: GoogleFonts.poppins(
                    color: AppTheme.vibrantPurple,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: o.tamamladi
                    ? Text('Tamamladı ✓',
                        style: GoogleFonts.poppins(
                          color: Colors.green,
                          fontSize: 12,
                        ))
                    : null,
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _CevapButonu extends StatelessWidget {
  final String label;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool showResult;
  final VoidCallback onTap;

  const _CevapButonu({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.showResult,
    required this.onTap,
  });

  Color _bgColor(BuildContext context) {
    if (showResult) {
      if (isCorrect) return AppTheme.freshGreen;
      if (isSelected) return AppTheme.softRed;
    }
    if (isSelected) return AppTheme.electricBlue;
    return Theme.of(context).cardColor;
  }

  Color _textColor(BuildContext context) {
    if (showResult && (isCorrect || isSelected)) return Colors.white;
    if (isSelected) return Colors.white;
    return Theme.of(context).colorScheme.onSurface;
  }

  @override
  Widget build(BuildContext context) {
    final tc = _textColor(context);
    return GestureDetector(
      onTap: showResult ? null : onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: _bgColor(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: showResult && isCorrect
                ? AppTheme.freshGreen
                : showResult && isSelected
                    ? AppTheme.softRed
                    : isSelected
                        ? AppTheme.electricBlue
                        : Theme.of(context).colorScheme.onSurface.withOpacity(0.15),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: tc, width: 1.5),
                  color: isSelected || (showResult && isCorrect)
                      ? Colors.white.withOpacity(0.2)
                      : Colors.transparent,
                ),
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: tc,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: TextStyle(
                    color: tc,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 14,
                    height: 1.2,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showResult && isCorrect)
                const Icon(Icons.check_circle, color: Colors.white, size: 20)
              else if (showResult && isSelected && !isCorrect)
                const Icon(Icons.cancel, color: Colors.white, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
