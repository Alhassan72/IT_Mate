import 'dart:io';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class FullScreenImageViewer extends StatelessWidget {
  const FullScreenImageViewer({super.key, required this.imagePath});
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final file = File(imagePath);
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Center(
        child: file.existsSync()
            ? InteractiveViewer(
                minScale: 0.8,
                maxScale: 5.0,
                child: Image.file(file, fit: BoxFit.contain),
              )
            : const Text(
                'تعذر العثور على ملف الصورة',
                style: TextStyle(color: Colors.white70),
              ),
      ),
    );
  }
}
