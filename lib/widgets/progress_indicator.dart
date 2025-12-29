import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Soru ilerleme göstergesi widget'ı
/// Modern progress bar ile soru ilerlemesini gösterir
class QuizProgressIndicator extends StatelessWidget {
  final int currentQuestion; // Mevcut soru numarası (1'den başlar)
  final int totalQuestions; // Toplam soru sayısı

  const QuizProgressIndicator({
    super.key,
    required this.currentQuestion,
    required this.totalQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final progress = totalQuestions > 0
        ? (currentQuestion / totalQuestions).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // Yuvarlak göstergeler (TRT Bil Bakalım tarzı)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              totalQuestions > 7 ? 7 : totalQuestions,
              (index) {
                final questionNumber = index + 1;
                final isCompleted = questionNumber < currentQuestion;
                final isCurrent = questionNumber == currentQuestion;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    width: isCurrent ? 36 : 28,
                    height: isCurrent ? 36 : 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCompleted || isCurrent
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                      border: Border.all(
                        color: Colors.white,
                        width: isCurrent ? 2 : 1,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: Colors.white.withOpacity(0.5),
                                blurRadius: 8,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check,
                              color: AppTheme.vibrantPurple,
                              size: 16,
                            )
                          : Text(
                              questionNumber.toString(),
                              style: TextStyle(
                                color: isCompleted || isCurrent
                                    ? AppTheme.vibrantPurple
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: isCurrent ? 16 : 14,
                              ),
                            ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (totalQuestions > 7) ...[
            const SizedBox(height: 8),
            Text(
              'Soru $currentQuestion / $totalQuestions',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ],
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}



