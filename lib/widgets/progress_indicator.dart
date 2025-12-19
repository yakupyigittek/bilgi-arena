import 'package:flutter/material.dart';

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

    return Column(
      children: [
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Soru sayısı bilgisi
        Text(
          'Soru $currentQuestion / $totalQuestions',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}


