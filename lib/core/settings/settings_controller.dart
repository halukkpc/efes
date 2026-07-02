import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama ayarlarının durum tutucusu (get_it singleton).
///
/// Seçimler [SharedPreferences] ile diske yazılır → uygulama yeniden açılınca
/// korunur. [load] açılışta bir kez (runApp'ten önce) çağrılır; tema ve
/// yenileme sıklığı böylece ilk kareden doğru gelir.
class SettingsController extends ChangeNotifier {
  static const _kTheme = 'settings.themeModeIndex';
  static const _kRefresh = 'settings.refreshSeconds';

  SharedPreferences? _prefs;
  ThemeMode _themeMode = ThemeMode.dark;
  Duration _refreshInterval = const Duration(seconds: 15);

  ThemeMode get themeMode => _themeMode;
  Duration get refreshInterval => _refreshInterval;

  /// Kaydedilmiş ayarları yükler. Bir kez, açılışta çağrılır.
  Future<void> load() async {
    final prefs = _prefs = await SharedPreferences.getInstance();

    final themeIndex = prefs.getInt(_kTheme);
    if (themeIndex != null &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    }

    final seconds = prefs.getInt(_kRefresh);
    if (seconds != null && seconds > 0) {
      _refreshInterval = Duration(seconds: seconds);
    }
  }

  set themeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    _prefs?.setInt(_kTheme, mode.index);
    notifyListeners();
  }

  set refreshInterval(Duration interval) {
    if (interval == _refreshInterval) return;
    _refreshInterval = interval;
    _prefs?.setInt(_kRefresh, interval.inSeconds);
    notifyListeners();
  }
}
