import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';

class AppMonoText extends StatelessWidget {
  const AppMonoText(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.maxLines = 1,
    this.overflow = TextOverflow.ellipsis,
  });

  final String text;
  final TextStyle? style;
  final Color? color;
  final int maxLines;
  final TextOverflow overflow;

  @override
  Widget build(BuildContext context) {
    final effective = (style ?? AppTextStyles.monoMd).copyWith(
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: overflow,
        style: effective,
      ),
    );
  }
}
