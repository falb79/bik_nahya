import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The adhkar font size, chosen in settings.
class FontSizeService {
  static const defaultSize = 24.0;

  /// A value that widgets can listen to: when it changes, they redraw.
  static final size = ValueNotifier<double>(defaultSize);

  /// Reads the saved size once, when the app opens.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    size.value = prefs.getDouble('font_size') ?? defaultSize;
  }

  /// Changes the size everywhere now (the save comes when the slider stops).
  static void preview(double value) => size.value = value;

  static Future<void> save(double value) async {
    size.value = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('font_size', value);
  }
}
