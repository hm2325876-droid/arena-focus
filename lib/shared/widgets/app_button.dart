import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

enum AppButtonStyle { primary, outlined, text }

class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final AppButtonStyle style;
  final VoidCallback? onPressed;
  final double height;
  final double width;
  final bool expanded;

  const AppButton({
    super.key,
    required this.label,
    this.icon,
    this.style = AppButtonStyle.primary,
    this.onPressed,
    this.height = 56,
    this.width = double.infinity,
    this.expanded = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: _textColor),
          const SizedBox(width: 8),
        ],
        Text(label, style: AppTextStyles.labelMd.copyWith(color: _textColor)),
      ],
    );

    final base = SizedBox(
      height: height,
      width: expanded ? double.infinity : width,
      child: _buildButton(child),
    );

    if (onPressed == null) {
      return Opacity(opacity: 0.5, child: base);
    }
    return base;
  }

  Color get _textColor {
    switch (style) {
      case AppButtonStyle.primary:
        return AppColors.onPrimary;
      case AppButtonStyle.outlined:
        return AppColors.onSurface;
      case AppButtonStyle.text:
        return AppColors.outline;
    }
  }

  Widget _buildButton(Widget child) {
    switch (style) {
      case AppButtonStyle.primary:
        return ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          child: child,
        );
      case AppButtonStyle.outlined:
        return OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.onSurface,
            side: const BorderSide(color: AppColors.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          child: child,
        );
      case AppButtonStyle.text:
        return TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.outline,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: child,
        );
    }
  }
}
