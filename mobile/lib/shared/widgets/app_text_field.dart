import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.label,
    this.hintText,
    this.helperText,
    this.initialValue,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.isObscure = false,
    this.showObscureToggle = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onChanged,
    this.onTap,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.autovalidateMode,
    this.contentPadding,
  }) : assert(
          controller == null || initialValue == null,
          'controller dan initialValue tidak boleh dipakai bersamaan.',
        );

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? label;
  final String? hintText;
  final String? helperText;
  final String? initialValue;
  final String? Function(String? value)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool isObscure;
  final bool showObscureToggle;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final ValueChanged<String>? onFieldSubmitted;
  final List<TextInputFormatter>? inputFormatters;
  final AutovalidateMode? autovalidateMode;
  final EdgeInsetsGeometry? contentPadding;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isObscure;
  }

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isObscure != widget.isObscure && !widget.showObscureToggle) {
      _obscureText = widget.isObscure;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasLabel = (widget.label ?? '').trim().isNotEmpty;
    final hasHelper = (widget.helperText ?? '').trim().isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasLabel) ...[
          Text(
            widget.label!.trim(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
        ],
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          initialValue: widget.initialValue,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          autofocus: widget.autofocus,
          obscureText: _obscureText,
          maxLines: _resolvedMaxLines,
          minLines: widget.minLines,
          maxLength: widget.maxLength,
          autovalidateMode: widget.autovalidateMode,
          inputFormatters: widget.inputFormatters,
          cursorColor: AppColors.primary,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: widget.enabled
                ? AppColors.textPrimary
                : AppColors.textSecondary,
          ),
          decoration: _buildDecoration(theme),
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onFieldSubmitted,
        ),
        if (hasHelper) ...[
          const SizedBox(height: 8),
          Text(
            widget.helperText!.trim(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.textMuted,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  int? get _resolvedMaxLines {
    if (_obscureText) {
      return 1;
    }

    return widget.maxLines;
  }

  bool get _canToggleObscure => widget.isObscure || widget.showObscureToggle;

  InputDecoration _buildDecoration(ThemeData theme) {
    return InputDecoration(
      hintText: widget.hintText,
      counterText: '',
      filled: true,
      fillColor: widget.enabled ? AppColors.surfaceRaised : AppColors.surface,
      contentPadding: widget.contentPadding,
      prefixIcon: widget.prefixIcon == null
          ? null
          : IconTheme(
              data: const IconThemeData(
                color: AppColors.textSecondary,
                size: 20,
              ),
              child: widget.prefixIcon!,
            ),
      suffixIcon: _buildSuffixIcon(),
      hintStyle: theme.textTheme.bodyMedium?.copyWith(
        color: AppColors.textMuted,
      ),
    );
  }

  Widget? _buildSuffixIcon() {
    if (_canToggleObscure) {
      return IconButton(
        onPressed: widget.enabled
            ? () {
                setState(() {
                  _obscureText = !_obscureText;
                });
              }
            : null,
        splashRadius: 18,
        icon: Icon(
          _obscureText ? Icons.visibility_off_rounded : Icons.visibility_rounded,
          color: AppColors.textSecondary,
          size: 20,
        ),
      );
    }

    if (widget.suffixIcon == null) {
      return null;
    }

    return IconTheme(
      data: const IconThemeData(
        color: AppColors.textSecondary,
        size: 20,
      ),
      child: widget.suffixIcon!,
    );
  }
}
