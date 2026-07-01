import 'package:flutter/material.dart';

/// Uygulama ayarlarının hafif durum tutucusu (get_it singleton).
///
/// v1: bellek içi — yeniden açılışta varsayılana döner. Kalıcılık (drift/
/// shared_preferences) sonraki adımda eklenebilir. Tema live uygulanır;
/// yenileme sıklığı [PriceRepository.startAutoRefresh] ile canlı yeniden başlar.
class SettingsController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  Duration _refreshInterval = const Duration(seconds: 15);

  ThemeMode get themeMode => _themeMode;
  Duration get refreshInterval => _refreshInterval;

  set themeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();
  }

  set refreshInterval(Duration interval) {
    if (interval == _refreshInterval) return;
    _refreshInterval = interval;
    notifyListeners();
  }
}
