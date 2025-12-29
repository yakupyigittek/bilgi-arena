import 'dart:async';
import 'package:flutter/material.dart';

/// Geri sayım timer widget'ı
/// Yarışma süresini gösterir ve geri sayım yapar
class TimerWidget extends StatefulWidget {
  final DateTime? endTime; // Bitiş zamanı
  final Duration? duration; // Süre (endTime yoksa)
  final VoidCallback? onTimeUp; // Süre bittiğinde çağrılacak callback

  const TimerWidget({
    super.key,
    this.endTime,
    this.duration,
    this.onTimeUp,
  });

  @override
  State<TimerWidget> createState() => _TimerWidgetState();
}

class _TimerWidgetState extends State<TimerWidget> {
  Timer? _timer;
  Duration _remainingTime = Duration.zero;
  bool _isTimeUp = false;

  @override
  void initState() {
    super.initState();
    _initializeTimer();
  }

  void _initializeTimer() {
    if (widget.endTime != null) {
      _updateRemainingTime();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          _updateRemainingTime();
        } else {
          timer.cancel();
        }
      });
    } else if (widget.duration != null) {
      _remainingTime = widget.duration!;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            if (_remainingTime.inSeconds > 0) {
              _remainingTime = Duration(seconds: _remainingTime.inSeconds - 1);
            } else {
              _isTimeUp = true;
              timer.cancel();
              widget.onTimeUp?.call();
            }
          });
        } else {
          timer.cancel();
        }
      });
    }
  }

  void _updateRemainingTime() {
    final now = DateTime.now();
    final difference = widget.endTime!.difference(now);

    setState(() {
      if (difference.isNegative || difference.inSeconds == 0) {
        _remainingTime = Duration.zero;
        _isTimeUp = true;
        _timer?.cancel();
        widget.onTimeUp?.call();
      } else {
        _remainingTime = difference;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isTimeUp) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_off, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          const Text(
            'Süre Doldu',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      );
    }

    final isUrgent = _remainingTime.inMinutes < 2;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.timer,
          color: isUrgent ? Colors.orange : Colors.white,
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          _formatDuration(_remainingTime),
          style: TextStyle(
            color: isUrgent ? Colors.orange : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            fontFeatures: const [
              FontFeature.tabularFigures(),
            ],
          ),
        ),
      ],
    );
  }
}



