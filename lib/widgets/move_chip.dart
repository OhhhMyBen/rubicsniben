import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class MoveChip extends StatelessWidget {
  final String move;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback? onTap;

  const MoveChip({
    super.key,
    required this.move,
    this.isActive = false,
    this.isCompleted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor;
    final Color borderColor;
    final Color textColor;

    if (isActive) {
      bgColor = AppTheme.accent;
      borderColor = const Color(0xFF60A5FA);
      textColor = Colors.white;
    } else if (isCompleted) {
      bgColor = AppTheme.accent.withValues(alpha: 0.16);
      borderColor = AppTheme.accent.withValues(alpha: 0.45);
      textColor = AppTheme.isDark(context)
          ? const Color(0xFF93C5FD)
          : AppTheme.accent;
    } else {
      bgColor = AppTheme.elevatedOf(context);
      borderColor = AppTheme.borderOf(context);
      textColor = AppTheme.textPrimaryOf(context);
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: isActive ? 1.5 : 1),
          ),
          child: Text(
            move,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ),
      ),
    );
  }
}
