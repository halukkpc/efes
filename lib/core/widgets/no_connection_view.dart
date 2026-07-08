import 'package:flutter/material.dart';

import '../constants/app_icons.dart';
import '../constants/app_strings.dart';
import '../theme/app_theme.dart';

/// İnternet bağlantısı olmadığında gösterilen tekrar kullanılabilir tam-ekran
/// durum görünümü. Fiyatlar/Portföy/Çevirici gibi ağ bağımlı her tab'da
/// çağrılabilir.
///
/// Apple HIG estetiği: dikey ortalı, bol beyaz alan, muted ikon + net başlık +
/// ikincil açıklama + dolgun yuvarlak "Tekrar Dene" butonu. Renkler tema
/// extension'ından gelir (dark/light uyumlu).
///
/// [onRetry] butona basınca çağrılır. Buton kendi kısa loading state'ini yönetir
/// ve bu süre boyunca çift dokunmayı engeller — çağıran tarafın ayrıca bir
/// bekleme durumu yönetmesi gerekmez.
class NoConnectionView extends StatelessWidget {
  final VoidCallback onRetry;

  const NoConnectionView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Muted, soft dolgulu daire içinde ikon.
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: colors.controlSurface,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                AppIcons.noConnection,
                size: 40,
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s6),
            Text(
              AppStrings.noConnectionTitle,
              textAlign: TextAlign.center,
              style: AppTypography.sectionTitle(
                scheme.onSurface,
              ).copyWith(fontSize: 21, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              AppStrings.noConnectionMessage,
              textAlign: TextAlign.center,
              style: AppTypography.body(colors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.s8),
            _RetryButton(onRetry: onRetry),
          ],
        ),
      ),
    );
  }
}

/// Dolgun, yuvarlak "Tekrar Dene" butonu — içeriğe göre ortalanmış (tam genişlik
/// değil). Basınca kısa bir loading state gösterir ve bu süre boyunca yeni
/// dokunmaları yutar (çift-dokunma koruması).
class _RetryButton extends StatefulWidget {
  final VoidCallback onRetry;

  const _RetryButton({required this.onRetry});

  @override
  State<_RetryButton> createState() => _RetryButtonState();
}

class _RetryButtonState extends State<_RetryButton> {
  bool _isRetrying = false;

  Future<void> _handleTap() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    widget.onRetry();
    // Kısa görsel geri bildirim + çift-dokunma penceresi. Bağlantı geri gelirse
    // bu görünüm zaten kaldırılır; gelmezse buton yeniden basılabilir hale döner.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Opacity(
      // Basılıyken hafif opacity feedback.
      opacity: _isRetrying ? 0.6 : 1,
      child: FilledButton(
        onPressed: _isRetrying ? null : _handleTap,
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary,
          disabledForegroundColor: scheme.onPrimary,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s8,
            vertical: AppSpacing.s3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
        ),
        child: _isRetrying
            ? SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(scheme.onPrimary),
                ),
              )
            : Text(
                AppStrings.noConnectionRetry,
                style: AppTypography.button(scheme.onPrimary),
              ),
      ),
    );
  }
}
