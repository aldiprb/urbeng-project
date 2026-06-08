import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

enum AppButtonVariant {
  primary,
  outlined,
  text,
  surface,
  danger,
}

enum AppButtonSize {
  small,
  medium,
  large,
}

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.isLoading = false,
    this.isExpanded = true,
    this.icon,
    this.borderRadius,
    this.padding,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final bool isExpanded;
  final Widget? icon;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;

  bool get _isDisabled => onPressed == null || isLoading;

  @override
  Widget build(BuildContext context) {
    final buttonChild = _ButtonContent(
      label: label,
      isLoading: isLoading,
      foregroundColor: _foregroundColor(context),
      icon: icon,
      size: size,
    );

    final minimumSize = Size(
      isExpanded ? double.infinity : 0,
      _heightForSize(size),
    );
    final resolvedPadding = padding ?? _paddingForSize(size);
    final radius = borderRadius ?? _borderRadiusForSize(size);
    final onTap = _isDisabled ? null : onPressed;

    switch (variant) {
      case AppButtonVariant.primary:
        return ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.primarySoft,
            disabledForegroundColor: AppColors.white,
            minimumSize: minimumSize,
            padding: resolvedPadding,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: buttonChild,
        );
      case AppButtonVariant.outlined:
        return OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.textPrimary,
            minimumSize: minimumSize,
            padding: resolvedPadding,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: buttonChild,
        );
      case AppButtonVariant.text:
        return TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            minimumSize: minimumSize,
            padding: resolvedPadding,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: buttonChild,
        );
      case AppButtonVariant.surface:
        return ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.surfaceRaised,
            foregroundColor: AppColors.textPrimary,
            disabledBackgroundColor: AppColors.surfaceSoft,
            disabledForegroundColor: AppColors.textMuted,
            minimumSize: minimumSize,
            padding: resolvedPadding,
            elevation: 0,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: buttonChild,
        );
      case AppButtonVariant.danger:
        return ElevatedButton(
          onPressed: onTap,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.error,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: const Color(0xFF7F1D1D),
            disabledForegroundColor: AppColors.white,
            minimumSize: minimumSize,
            padding: resolvedPadding,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(radius),
            ),
          ),
          child: buttonChild,
        );
    }
  }

  Color _foregroundColor(BuildContext context) {
    switch (variant) {
      case AppButtonVariant.primary:
      case AppButtonVariant.danger:
        return AppColors.white;
      case AppButtonVariant.outlined:
      case AppButtonVariant.surface:
        return AppColors.textPrimary;
      case AppButtonVariant.text:
        return AppColors.primary;
    }
  }

  double _heightForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 44;
      case AppButtonSize.medium:
        return 50;
      case AppButtonSize.large:
        return 54;
    }
  }

  double _borderRadiusForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 16;
      case AppButtonSize.large:
        return 18;
    }
  }

  EdgeInsetsGeometry _paddingForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 14, vertical: 12);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 18, vertical: 14);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    }
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    required this.isLoading,
    required this.foregroundColor,
    required this.size,
    this.icon,
  });

  final String label;
  final bool isLoading;
  final Color foregroundColor;
  final AppButtonSize size;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.labelLarge?.copyWith(
          color: foregroundColor,
          fontSize: _fontSizeForSize(size),
          fontWeight: FontWeight.w700,
        );

    final content = <Widget>[
      if (isLoading) ...[
        SizedBox(
          width: _indicatorSizeForSize(size),
          height: _indicatorSizeForSize(size),
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
          ),
        ),
      ] else if (icon != null) ...[
        IconTheme(
          data: IconThemeData(
            color: foregroundColor,
            size: _iconSizeForSize(size),
          ),
          child: icon!,
        ),
      ],
      if (isLoading || icon != null) const SizedBox(width: 10),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: textStyle,
        ),
      ),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: content,
    );
  }

  double _fontSizeForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 13;
      case AppButtonSize.medium:
        return 14;
      case AppButtonSize.large:
        return 15;
    }
  }

  double _iconSizeForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 18;
      case AppButtonSize.large:
        return 20;
    }
  }

  double _indicatorSizeForSize(AppButtonSize size) {
    switch (size) {
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 16;
      case AppButtonSize.large:
        return 18;
    }
  }
}
