import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_strings.dart';
import '../di/service_locator.dart';
import 'update_service.dart';

/// Zorunlu-güncelleme kapısı. [child]'ı olduğu gibi gösterir; açılışta bir kez
/// sürüm kontrolü yapar ve mevcut sürüm sunucunun bildirdiği en düşük sürümün
/// altındaysa **kapatılamayan** bir dialog gösterir (tek çıkış: güncellemek).
///
/// Tüm kontrol **fail-open**'dır: sürüm okunamaz / servis kayıtlı değil /
/// network yok ise sessizce geçilir, uygulama asla kilitlenmez (widget testleri
/// ve offline açılış bu sayede etkilenmez).
class UpdateGate extends StatefulWidget {
  final Widget child;

  const UpdateGate({super.key, required this.child});

  /// Google Play mağaza sayfası — "Güncelle" bunu dışarıda açar.
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.logiko.efes';

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (_checked) return;
    _checked = true;
    try {
      final info = await PackageInfo.fromPlatform();
      final decision = await sl<UpdateService>().check(info.version);
      if (!mounted || !decision.updateRequired) return;
      await _showBlockingDialog();
    } catch (_) {
      // Fail-open: sürüm kontrolü hiçbir koşulda uygulamayı kilitlemez.
    }
  }

  Future<void> _showBlockingDialog() => showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => PopScope(
      canPop: false,
      child: AlertDialog(
        title: const Text(AppStrings.updateRequiredTitle),
        content: const Text(AppStrings.updateRequiredBody),
        actions: [
          FilledButton(
            onPressed: () => _launchStore(dialogContext),
            child: const Text(AppStrings.updateRequiredButton),
          ),
        ],
      ),
    ),
  );

  /// Mağazayı açar; dialog KAPANMAZ (kullanıcı güncellemeden devam edemesin).
  Future<void> _launchStore(BuildContext dialogContext) async {
    try {
      final ok = await launchUrl(
        Uri.parse(UpdateGate.playStoreUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!ok && dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text(AppStrings.updateLaunchError)),
        );
      }
    } catch (_) {
      if (dialogContext.mounted) {
        ScaffoldMessenger.of(dialogContext).showSnackBar(
          const SnackBar(content: Text(AppStrings.updateLaunchError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
