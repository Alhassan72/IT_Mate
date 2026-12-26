import 'dart:async';
import 'package:flutter/services.dart';
import '../constants/app_constants.dart';

class ClipboardService {
  Timer? _clearTimer;

  Future<void> copyText(String value, {bool isSensitive = false}) async {
    _clearTimer?.cancel();
    await Clipboard.setData(ClipboardData(text: value));
    if (isSensitive) {
      _clearTimer = Timer(
        const Duration(seconds: AppConstants.clipboardClearSeconds),
        () async {
          final current = await Clipboard.getData(Clipboard.kTextPlain);
          if (current?.text == value) {
            await Clipboard.setData(const ClipboardData(text: ''));
          }
        },
      );
    }
  }

  void dispose() {
    _clearTimer?.cancel();
  }
}
