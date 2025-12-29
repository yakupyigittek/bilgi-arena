import 'dart:async';
import 'package:flutter/material.dart';
import '../models/yarisma_model.dart';
import '../models/soru_model.dart';
import '../services/yarisma_service.dart';
import '../services/soru_service.dart';
import '../services/puan_service.dart';
import '../services/yarisma_katilim_service.dart';
import '../services/auth_service.dart';
import '../widgets/progress_indicator.dart';
import '../widgets/answer_button.dart';
import '../widgets/timer_widget.dart';
import '../theme/app_theme.dart';

class QuizScreen extends StatefulWidget {
  final YarismaModel yarisma;
  final bool devamEdenYarisma; // Devam eden yarışma mı?
  final int? baslangicIndex; // Başlangıç index'i (devam eden yarışma için)

  const QuizScreen({
    super.key,
    required this.yarisma,
    this.devamEdenYarisma = false,
    this.baslangicIndex,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  final YarismaService _yarismaService = YarismaService();
  final SoruService _soruService = SoruService();
  final PuanService _puanService = PuanService();
  final YarismaKatilimService _katilimService = YarismaKatilimService();
  final AuthService _authService = AuthService();

  List<SoruModel> _sorular = [];
  int _currentQuestionIndex = 0;
  String? _selectedAnswer;
  bool _showResult = false;
  bool _isLoading = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadSorular();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  Future<bool> _onWillPop() async {
    // Geri butonuna basıldığında ilerlemeyi kaydet
    await _saveProgress();
    return true;
  }

  Future<void> _saveProgress() async {
    final user = _authService.currentUser;
    final yarismaDocId = widget.yarisma.documentId;
    if (user == null || yarismaDocId == null || _sorular.isEmpty) return;

    try {
      // Cevaplanan soru ID'lerini topla
      final cevaplananSoruIdleri = <String>[];
      final cevaplar = await _puanService.getKullaniciCevaplari(yarismaDocId, user.uid);
      for (var cevap in cevaplar) {
        if (cevap.soruId.isNotEmpty) {
          cevaplananSoruIdleri.add(cevap.soruId);
        }
      }

      await _katilimService.guncelleSonSoruIndex(
        yarismaId: yarismaDocId,
        kullaniciId: user.uid,
        sonSoruIndex: _currentQuestionIndex,
        cevaplananSoruIdleri: cevaplananSoruIdleri,
      );
    } catch (e) {
      // Hata durumunda sessizce devam et
      print('İlerleme kaydedilirken hata: $e');
    }
  }

  Future<void> _loadSorular() async {
    if (widget.yarisma.documentId == null) {
      _showErrorAndPop('Yarışma kimliği geçersiz!');
      return;
    }

    try {
      final user = _authService.currentUser;
      if (user == null) {
        _showErrorAndPop('Kullanıcı bulunamadı!');
        return;
      }

      List<String> soruIdleri;

      // Devam eden yarışma kontrolü
      if (widget.devamEdenYarisma) {
        final katilim = await _katilimService.getKatilim(widget.yarisma.documentId!, user.uid);
        if (katilim != null) {
          // Katılımda kayıtlı soru seti varsa onu kullan
          final kayitliSoruList = (katilim['soru_id_list'] as List<dynamic>?)?.map((e) => e.toString()).toList();
          List<String> soruIdleri;

          if (kayitliSoruList != null && kayitliSoruList.isNotEmpty) {
            soruIdleri = kayitliSoruList;
          } else if (widget.yarisma.kategoriId != null && widget.yarisma.kategoriId!.isNotEmpty) {
            soruIdleri = await _yarismaService.getRastgeleSoruIdleri(
              kategoriId: widget.yarisma.kategoriId!,
              soruSayisi: 10,
            );
          } else {
            soruIdleri = await _yarismaService.getYarismaSoruIdleri(widget.yarisma.documentId!);
          }

          final sorular = await _soruService.getSorularByIds(soruIdleri);
          final soruMap = {for (var s in sorular) s.documentId: s};
          final siraliSorular = soruIdleri
              .map((id) => soruMap[id])
              .where((s) => s != null)
              .cast<SoruModel>()
              .toList();

          final sonSoruIndex = katilim['son_soru_index'] as int? ?? 0;
          if (mounted) {
            setState(() {
              _sorular = siraliSorular;
              _currentQuestionIndex = (widget.baslangicIndex ?? sonSoruIndex).clamp(0, siraliSorular.length - 1);
              _isLoading = false;
            });
          }
          return;
        }
      }

      // Yeni yarışma veya devam eden yarışma bulunamadı
      // Eğer yarışmada kategori_id varsa, o kategoriden rastgele 10 soru seç
      if (widget.yarisma.kategoriId != null && widget.yarisma.kategoriId!.isNotEmpty) {
        soruIdleri = await _yarismaService.getRastgeleSoruIdleri(
          kategoriId: widget.yarisma.kategoriId!,
          soruSayisi: 10,
        );
      } else {
        // Eski yöntem: yarisma_soru koleksiyonundan soru ID'lerini al
        soruIdleri = await _yarismaService.getYarismaSoruIdleri(widget.yarisma.documentId!);
      }

      if (soruIdleri.isEmpty) {
        if (mounted) {
          setState(() => _isLoading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Bu yarışmada soru bulunamadı'), backgroundColor: Colors.orange),
          );
          Navigator.of(context).pop();
        }
        return;
      }

      final sorular = await _soruService.getSorularByIds(soruIdleri);
      final soruMap = {for (var s in sorular) s.documentId: s};
      final siraliSorular = soruIdleri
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

  void _showErrorAndPop(String message) {
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
      Navigator.of(context).pop();
    }
  }

  void _onAnswerSelected(String answer) {
    if (_showResult || _isSubmitting) return;
    setState(() {
      _selectedAnswer = answer;
      _showResult = true;
    });
    _saveAnswer(answer);
  }

  Future<void> _saveAnswer(String answer) async {
    final user = _authService.currentUser;
    final yarismaDocId = widget.yarisma.documentId;
    if (user == null || yarismaDocId == null || _sorular.isEmpty) return;

    final currentSoru = _sorular[_currentQuestionIndex];
    if (currentSoru.documentId == null) return;

    try {
      await _puanService.kaydetCevap(
        yarismaId: yarismaDocId, // Document ID kullan
        soruId: currentSoru.documentId!, // Document ID kullan
        kullaniciId: user.uid,
        cevap: answer,
        soru: currentSoru,
      );

      // İlerlemeyi kaydet
      await _saveProgress();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cevap kaydedilirken hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _nextQuestion() async {
    if (_currentQuestionIndex < _sorular.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _selectedAnswer = null;
        _showResult = false;
      });
      // Soru değiştiğinde ilerlemeyi anında kaydet
      await _saveProgress();
    } else {
      await _completeQuiz();
    }
  }

  Future<void> _completeQuiz() async {
    final user = _authService.currentUser;
    final yarismaDocId = widget.yarisma.documentId;
    if (user == null || yarismaDocId == null) return;

    setState(() => _isSubmitting = true);

    try {
      final toplamPuan = await _puanService.getYarismaToplamPuan(yarismaDocId, user.uid);
      await _katilimService.tamamlaKatilim(
        yarismaId: yarismaDocId,
        kullaniciId: user.uid,
        toplamPuan: toplamPuan,
        bitisZamani: DateTime.now(),
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yarışma tamamlandı! Toplam puan: $toplamPuan'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSubmitting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yarışma tamamlanırken hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  void dispose() {
    // Ekran kapatılırken mevcut ilerlemeyi kaydet
    _saveProgress();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(appBar: AppBar(), body: const Center(child: CircularProgressIndicator()));
    }
    if (_sorular.isEmpty) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Bu yarışmaya ait soru bulunamadı.')));
    }
    // ... (Mevcut build metodu buradan itibaren aynı kalabilir)
    final currentSoru = _sorular[_currentQuestionIndex];
    final isLastQuestion = _currentQuestionIndex == _sorular.length - 1;

    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) {
          // Geri butonuna basıldığında ilerlemeyi kaydet
          _saveProgress();
        }
      },
      child: Scaffold(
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
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: TimerWidget(
                  duration: const Duration(minutes: 10),
                  onTimeUp: () {
                    if (!_isSubmitting) _completeQuiz();
                  },
                ),
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.vibrantPurple,
              AppTheme.electricBlue,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 16),
              // Progress indicator
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: QuizProgressIndicator(
                  currentQuestion: _currentQuestionIndex + 1,
                  totalQuestions: _sorular.length,
                ),
              ),
              const SizedBox(height: 24),
              // Soru kartı ve cevaplar
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(32),
                      topRight: Radius.circular(32),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Soru kartı
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.vibrantPurple.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Text(
                            currentSoru.soruMetni,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.onSurface,
                                  height: 1.4,
                                ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        // Cevap seçenekleri
                        ...List.generate(currentSoru.secenekler.length, (index) {
                          final optionLabel = String.fromCharCode(65 + index);
                          final optionText = currentSoru.secenekler[index];
                          return AnswerButton(
                            optionLabel: optionLabel,
                            optionText: optionText,
                            isSelected: _selectedAnswer == optionLabel,
                            isCorrect: currentSoru.dogruCevap.toUpperCase() == optionLabel.toUpperCase(),
                            showResult: _showResult,
                            onTap: () => _onAnswerSelected(optionLabel),
                          );
                        }),
                        const SizedBox(height: 24),
                        // Altta boşluk; alt barda buton var
                        const SizedBox(height: 80),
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
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: ElevatedButton(
              onPressed: (_showResult && !_isSubmitting)
                  ? _nextQuestion
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                backgroundColor: (_showResult && !_isSubmitting)
                    ? AppTheme.vibrantPurple
                    : Colors.grey,
                foregroundColor: Colors.white,
              ),
              child: _isSubmitting
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white))
                  : Text(isLastQuestion ? 'Tamamla' : 'Sonraki Soru',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
