import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.borderColor,
    this.radius,
    this.onTap,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Color? borderColor;
  final double? radius;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = BorderRadius.circular((radius ?? 16).r);
    final decoration = BoxDecoration(
      color: color ?? scheme.surface,
      borderRadius: r,
      border: Border.all(color: borderColor ?? scheme.outlineVariant),
      boxShadow: Theme.of(context).brightness == Brightness.light
          ? [
              BoxShadow(
                color: const Color(0xFF172B4D).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
    );

    final content = Container(
      margin: margin,
      decoration: decoration,
      child: onTap == null
          ? Padding(padding: padding ?? EdgeInsets.all(14.w), child: child)
          : Material(
              color: Colors.transparent,
              borderRadius: r,
              child: InkWell(
                borderRadius: r,
                onTap: onTap,
                child: Padding(
                  padding: padding ?? EdgeInsets.all(14.w),
                  child: child,
                ),
              ),
            ),
    );
    return content;
  }
}
