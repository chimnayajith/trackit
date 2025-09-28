import 'package:flutter/foundation.dart';
import 'package:no_screenshot/no_screenshot.dart';

class ScreenshotPrevention {
  static final NoScreenshot _noScreenshot = NoScreenshot.instance;

  /// Disable screenshots (prevent screen capture)
  static Future<void> disableScreenshots() async {
    try {
      bool result = await _noScreenshot.screenshotOff();
      debugPrint('Screenshots Disabled: $result');
    } catch (e) {
      debugPrint('Error disabling screenshots: $e');
    }
  }

  /// Enable screenshots (allow screen capture)
  static Future<void> enableScreenshots() async {
    try {
      bool result = await _noScreenshot.screenshotOn();
      debugPrint('Screenshots Enabled: $result');
    } catch (e) {
      debugPrint('Error enabling screenshots: $e');
    }
  }
}
