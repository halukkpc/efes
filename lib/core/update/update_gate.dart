import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_strings.dart';
import '../di/service_locator.dart';
import 'update_service.dart';

/// Güncelleme kapısı. [child]'ı olduğu gibi gösterir; açılışta bir kez sürüm
/// kontrolü yapar. İki bağımsız mekanizma var ve **sırası önemli**:
///
/// 1. **Zorunlu** (sunucu tabanlı): mevcut sürüm worker'ın bildirdiği
///    `minAppVersion`'ın altındaysa **kapatılamayan** dialog (tek çıkış:
///    güncellemek). Bozuk bir sürümü sahadan çekmek için acil durum kolu.
/// 2. **Yumuşak** (Play In-App Update): yalnızca zorunlu güncelleme
///    GEREKMİYORSA çalışır. Play yeni sürüm bildirirse esnek (flexible)
///    indirmeyi başlatır; kullanıcı uygulamayı kullanmaya devam eder, indirme
///    bitince yeniden başlatma şeridi çıkar ve ertelenebilir.
///
/// İkisi de **fail-open**: sürüm okunamaz / servis kayıtlı değil / network yok
/// / uygulama Play dışından kurulmuş ise sessizce geçilir. Uygulama hiçbir
/// koşulda kilitlenmez (widget testleri ve offline açılış bu sayede etkilenmez).
class UpdateGate extends StatefulWidget {
  final Widget child;

  const UpdateGate({super.key, required this.child});

  /// Google Play mağaza sayfası — Android'de "Güncelle" bunu dışarıda açar.
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.logiko.efes';

  /// App Store sayfası — iOS'ta "Güncelle" bunu açar.
  /// TODO: Uygulama App Store Connect'te oluşturulunca Apple'ın verdiği
  /// sayısal ID ile değiştirilecek (şu anki değer yer tutucu).
  static const appStoreUrl = 'https://apps.apple.com/tr/app/id0000000000';

  /// Çalışılan platformun mağaza sayfası.
  static String get storeUrl =>
      defaultTargetPlatform == TargetPlatform.iOS ? appStoreUrl : playStoreUrl;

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
      if (!mounted) return;
      if (decision.updateRequired) {
        // Zorunlu güncelleme varsa yumuşak uyarıya HİÇ geçme: kullanıcı zaten
        // kapatılamayan dialogda kilitli, arkasında indirme başlatmak anlamsız.
        await _showBlockingDialog();
        return;
      }
    } catch (_) {
      // Fail-open: zorunlu kontrol patlarsa uygulamayı kilitleme. Yumuşak
      // güncellemeye yine de devam et — o da kendi içinde fail-open.
    }
    await _checkFlexibleUpdate();
  }

  /// Play'in bildirdiği yeni sürümü arka planda indirir; biterse yeniden
  /// başlatma şeridi gösterir.
  ///
  /// **Fail-open:** uygulama Play dışından kurulduysa (debug, sideload, doğrudan
  /// APK) [InAppUpdate.checkForUpdate] hata fırlatır — bu normaldir, sessizce
  /// geçilir.
  ///
  /// **Yalnızca Android:** `in_app_update` Play'e özgü; iOS'ta karşılığı yok
  /// (App Store zorla indirme başlatmaya izin vermez). iOS'ta rutin hatırlatma
  /// yok, yalnızca `minAppVersion` tabanlı zorunlu kapı çalışır.
  Future<void> _checkFlexibleUpdate() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;
      if (!info.flexibleUpdateAllowed) return;

      // Play'in kendi onay sayfası burada çıkar; kullanıcı reddederse exception
      // gelir ve aşağıdaki catch sessizce yutar.
      await InAppUpdate.startFlexibleUpdate();
      if (!mounted) return;
      _showRestartBanner();
    } catch (_) {
      // Play dışı kurulum / kullanıcı reddetti / ağ yok — hiçbiri hata değil.
    }
  }

  /// İndirme bitti; kurulum yeniden başlatma istiyor. Kalıcı şerit, ama
  /// kapatılabilir — kullanıcıyı zorlamıyoruz (zorunlu kapı ondan sorumlu).
  void _showRestartBanner() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(AppStrings.updateReadyBody),
        duration: const Duration(minutes: 1),
        action: SnackBarAction(
          label: AppStrings.updateReadyButton,
          onPressed: () {
            // completeFlexibleUpdate uygulamayı yeniden başlatır; patlarsa
            // yapılacak bir şey yok, kullanıcı Play'den güncelleyebilir.
            InAppUpdate.completeFlexibleUpdate().catchError((_) {});
          },
        ),
      ),
    );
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
        Uri.parse(UpdateGate.storeUrl),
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
