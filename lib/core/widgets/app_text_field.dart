import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../theme/app_text_styles.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.maxLines = 1,
    this.minLines,
    this.isLtr = false,
    this.isMono = false,
    this.isPassword = false,
    this.keyboardType,
    this.helperText,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? Function(String?)? validator;
  final int? maxLines;
  final int? minLines;
  final bool isLtr;
  final bool isMono;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? helperText;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.isPassword;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fill = Theme.of(context).brightness == Brightness.light
        ? const Color(0xFFF3F5F8)
        : const Color(0xFF273549);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.labelLg.copyWith(color: scheme.onSurface),
        ),
        SizedBox(height: 6.h),
        Directionality(
          textDirection: widget.isLtr || widget.isMono
              ? TextDirection.ltr
              : Directionality.of(context),
          child: TextFormField(
            controller: widget.controller,
            validator: widget.validator,
            maxLines: widget.isPassword ? 1 : widget.maxLines,
            minLines: widget.minLines,
            obscureText: _obscure,
            keyboardType: widget.keyboardType,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            onChanged: widget.onChanged,
            style: widget.isMono
                ? AppTextStyles.monoMd.copyWith(color: scheme.onSurface)
                : AppTextStyles.bodyMd.copyWith(color: scheme.onSurface),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTextStyles.bodyMd.copyWith(
                color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
              filled: true,
              fillColor: fill,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 12.h,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: scheme.outlineVariant),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(color: scheme.secondary, width: 1.5),
              ),
              suffixIcon: widget.isPassword
                  ? IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20.sp,
                        color: scheme.onSurfaceVariant,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    )
                  : null,
            ),
          ),
        ),
        if (widget.helperText != null) ...[
          SizedBox(height: 4.h),
          Text(
            widget.helperText!,
            style: AppTextStyles.labelSm.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
