import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Крупная «игровая» кнопка AKTAUVEND с нижней объёмной тенью.
class CustomButton extends StatefulWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.color = AppColors.primaryBlue,
    this.shadowColor,
    this.textColor = Colors.white,
    this.isLoading = false,
    this.height = 54,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color color;
  final Color? shadowColor;
  final Color textColor;
  final bool isLoading;
  final double height;

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null && !widget.isLoading;
    final bgColor = enabled ? widget.color : AppColors.disabledGrey;
    final bottomShadow = widget.shadowColor ??
        Color.lerp(bgColor, Colors.black, 0.28) ??
        AppColors.darkText;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onPressed?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 90),
        height: widget.height,
        transform: Matrix4.translationValues(0, _pressed ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: bottomShadow,
              offset: Offset(0, _pressed ? 1.5 : 5),
              blurRadius: 0,
            ),
            BoxShadow(
              color: bgColor.withOpacity(0.28),
              offset: const Offset(0, 8),
              blurRadius: 14,
            ),
          ],
        ),
        child: Center(
          child: widget.isLoading
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    valueColor: AlwaysStoppedAnimation<Color>(widget.textColor),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, color: widget.textColor, size: 22),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      widget.label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: widget.textColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
