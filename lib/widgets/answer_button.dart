import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Soru seçenek butonu widget'ı
/// A, B, C, D seçeneklerini gösterir ve dokunma geri bildirimi sağlar
class AnswerButton extends StatefulWidget {
  final String optionLabel; // "A", "B", "C" veya "D"
  final String optionText; // Seçenek metni
  final bool isSelected; // Seçili mi?
  final bool isCorrect; // Doğru cevap mı? (gösterildiğinde)
  final bool showResult; // Sonucu göster (yeşil/kırmızı)
  final VoidCallback? onTap;

  const AnswerButton({
    super.key,
    required this.optionLabel,
    required this.optionText,
    this.isSelected = false,
    this.isCorrect = false,
    this.showResult = false,
    this.onTap,
  });

  @override
  State<AnswerButton> createState() => _AnswerButtonState();
}

class _AnswerButtonState extends State<AnswerButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.elasticOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AnswerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showResult && !oldWidget.showResult) {
      if (widget.isCorrect || widget.isSelected) {
        _animationController.forward().then((_) => _animationController.reverse());
      }
    }
  }

  Color _getButtonColor() {
    if (widget.showResult) {
      if (widget.isCorrect) {
        return AppTheme.freshGreen;
      } else if (widget.isSelected && !widget.isCorrect) {
        return AppTheme.softRed;
      }
    }
    if (widget.isSelected) {
      return AppTheme.electricBlue;
    }
    return Theme.of(context).colorScheme.surface;
  }

  Color _getTextColor() {
    if (widget.showResult) {
      if (widget.isCorrect || (widget.isSelected && !widget.isCorrect)) {
        return Colors.white;
      }
    }
    if (widget.isSelected) {
      return Colors.white;
    }
    return Theme.of(context).colorScheme.onSurface;
  }

  Color _getBorderColor() {
    if (widget.showResult) {
      if (widget.isCorrect) {
        return AppTheme.freshGreen;
      } else if (widget.isSelected && !widget.isCorrect) {
        return AppTheme.softRed;
      }
    }
    if (widget.isSelected) {
      return AppTheme.electricBlue;
    }
    return Theme.of(context).colorScheme.onSurface.withOpacity(0.3);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _animationController.forward(),
      onTapUp: (_) {
        _animationController.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _animationController.reverse(),
      child: ScaleTransition(
        scale: widget.showResult ? _bounceAnimation : _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: _getButtonColor(),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _getBorderColor(),
              width: 2,
            ),
            boxShadow: [
              if (widget.isSelected || widget.showResult)
                BoxShadow(
                  color: _getButtonColor().withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    // Seçenek etiketi (A, B, C, D)
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: widget.showResult && widget.isCorrect
                            ? Colors.white.withOpacity(0.25)
                            : widget.isSelected
                                ? Colors.white.withOpacity(0.25)
                                : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _getTextColor(),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          widget.optionLabel,
                          style: TextStyle(
                            color: _getTextColor(),
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Seçenek metni
                    Expanded(
                      child: Text(
                        widget.optionText,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: _getTextColor(),
                              fontWeight: widget.isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              fontSize: 16,
                            ),
                      ),
                    ),
                    // Seçili veya doğru cevap ikonu
                    if (widget.showResult && widget.isCorrect)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 24,
                        ),
                      )
                    else if (widget.showResult && widget.isSelected && !widget.isCorrect)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.cancel,
                          color: Colors.white,
                          size: 24,
                        ),
                      )
                    else if (widget.isSelected)
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.radio_button_checked,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

