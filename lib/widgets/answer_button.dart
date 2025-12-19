import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getButtonColor(BuildContext context) {
    if (widget.showResult) {
      if (widget.isCorrect) {
        return Colors.green;
      } else if (widget.isSelected && !widget.isCorrect) {
        return Colors.red;
      }
    }
    if (widget.isSelected) {
      return Theme.of(context).colorScheme.primaryContainer;
    }
    return Theme.of(context).colorScheme.surfaceVariant;
  }

  Color _getTextColor(BuildContext context) {
    if (widget.showResult) {
      if (widget.isCorrect || (widget.isSelected && !widget.isCorrect)) {
        return Colors.white;
      }
    }
    if (widget.isSelected) {
      return Theme.of(context).colorScheme.onPrimaryContainer;
    }
    return Theme.of(context).colorScheme.onSurfaceVariant;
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
        scale: _scaleAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: _getButtonColor(context),
            borderRadius: BorderRadius.circular(12),
            border: widget.isSelected
                ? Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  )
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Seçenek etiketi (A, B, C, D)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: widget.showResult && widget.isCorrect
                            ? Colors.white.withOpacity(0.3)
                            : Colors.transparent,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _getTextColor(context),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          widget.optionLabel,
                          style: TextStyle(
                            color: _getTextColor(context),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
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
                              color: _getTextColor(context),
                              fontWeight: widget.isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                            ),
                      ),
                    ),
                    // Seçili veya doğru cevap ikonu
                    if (widget.isSelected || (widget.showResult && widget.isCorrect))
                      Icon(
                        widget.showResult && widget.isCorrect
                            ? Icons.check_circle
                            : widget.isSelected
                                ? Icons.radio_button_checked
                                : null,
                        color: _getTextColor(context),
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


