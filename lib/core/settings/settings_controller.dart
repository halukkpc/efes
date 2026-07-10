import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulama ayarlarının durum tutucusu (get_it singleton).
///
/// Seçimler [SharedPreferences] ile diske yazılır → uygulama yeniden açılınca
/// korunur. [load] açılışta bir kez (runApp'ten önce) çağrılır; tema böylece
/// ilk kareden doğru gelir.
///
/// Yenileme sıklığı artık ayar DEĞİL — Ayarlar sayfası kaldırıldı, aralık
/// PricesBloc'ta 2 sn'ye sabitlendi (altinapi Starter limiti 30 istek/dk).
/// Eski sürümlerin diske yazdığı `settings.refreshSeconds` değeri bilinçli
/// olarak OKUNMAZ; kalıntı bir 15/30/60 tercihi yeni sabiti ezemesin diye.
class SettingsController extends ChangeNotifier {
  static const _kTheme = 'settings.themeModeIndex';

  SharedPreferences? _prefs;
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;

  /// Kaydedilmiş ayarları yükler. Bir kez, açılışta çağrılır.
  Future<void> load() async {
    final prefs = _prefs = await SharedPreferences.getInstance();

    final themeIndex = prefs.getInt(_kTheme);
    if (themeIndex != null &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeIndex];
    }
  }

  set themeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    _prefs?.setInt(_kTheme, mode.index);
    notifyListeners();
  }
}
