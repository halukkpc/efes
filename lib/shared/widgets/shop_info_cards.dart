import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/shop_info.dart';
import '../../core/theme/app_theme.dart';

/// Kart başlarındaki ikon/logo boyutu — Konum, Telefon, WhatsApp, Instagram,
/// Çalışma saatleri satırlarının HEPSİ bunu kullanır (tek sabit, sürüklenme
/// olmasın diye) ve alt navigasyondaki ikonlarla (bkz. AppBottomNav._iconSize)
/// birebir aynı değeri taşır. Trailing/aksesuar ikonları (ok, yön oku) kasıtlı
/// olarak daha küçük kalır — farklı bir görsel rol (asıl içerik değil).
const double _kLeadingIconSize = 26;

/// Efes Kuyumculuk mağaza bilgisi kart grubu — konum (Haritada Aç), telefon,
/// WhatsApp, Instagram ve haftalık çalışma saatleri ("şu anda açık/kapalı").
///
/// Hem İletişim hem Hakkında sayfası bunu kullanır (tek kaynak). Kaydırma
/// yapmaz; çağıran bir ListView/Column içine koyar. Harita gömülü değil —
/// mağaza konumu için ayrı bir sekme (bkz. MapPage) vardır; buradaki konum
/// kartındaki "Haritada Aç" ise sistem harita uygulamasında yol tarifi için
/// [ShopInfo.mapsUri]'yi harici açar.
class ShopInfoCards extends StatelessWidget {
  const ShopInfoCards({super.key});

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) _showError(context);
    } catch (_) {
      if (context.mounted) _showError(context);
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.contactLaunchError)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MapCard(onTap: () => _launch(context, ShopInfo.mapsUri)),
        const SizedBox(height: AppSpacing.s3),
        _InfoTile(
          icon: AppIcons.phone,
          label: AppStrings.contactPhoneLabel,
          value: ShopInfo.phoneDisplay,
          onTap: () => _launch(context, ShopInfo.phoneUri),
        ),
        const SizedBox(height: AppSpacing.s3),
        _InfoTile(
          icon: AppIcons.whatsapp,
          imagePath: 'assets/images/whatsapp_icon.png',
          label: AppStrings.contactWhatsappLabel,
          value: ShopInfo.whatsappDisplay,
          onTap: () => _launch(context, ShopInfo.whatsappUri),
        ),
        const SizedBox(height: AppSpacing.s3),
        _InfoTile(
          icon: AppIcons.instagram,
          imagePath: 'assets/images/instagram_icon.png',
          label: AppStrings.contactInstagramLabel,
          value: ShopInfo.instagramDisplay,
          onTap: () => _launch(context, ShopInfo.instagramUri),
        ),
        const SizedBox(height: AppSpacing.s3),
        const _HoursCard(),
      ],
    );
  }
}

/// Konum kartı — ikon + mağaza adı + adres + "Haritada Aç". Tümü tıklanır.
/// Kartın kendisi haritayı GÖMMEZ; tam ekran interaktif harita için ayrı bir
/// sekme (MapPage) vardır. Buradaki "Haritada Aç" harici sistem harita
/// uygulamasını yol tarifi için açar ([ShopInfo.mapsUri]).
class _MapCard extends StatelessWidget {
  final VoidCallback onTap;

  const _MapCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return _CardShell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.asset(
                'assets/images/maps_icon.webp',
                width: _kLeadingIconSize,
                height: _kLeadingIconSize,
                errorBuilder: (_, _, _) => Icon(
                  AppIcons.mapPin,
                  size: _kLeadingIconSize,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ShopInfo.name,
                      style: AppTypography.sectionTitle(scheme.onSurface),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ShopInfo.address,
                      style: AppTypography.body(colors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Icon(AppIcons.directions, size: 16, color: colors.accent),
              const SizedBox(width: 6),
              Text(
                AppStrings.contactDirections,
                style: AppTypography.body(
                  colors.accent,
                ).copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Tıklanır bilgi satırı (telefon / WhatsApp / Instagram) — ikon · etiket +
/// değer · ok.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String? imagePath;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _InfoTile({
    required this.icon,
    this.imagePath,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return _CardShell(
      onTap: onTap,
      child: Row(
        children: [
          if (imagePath != null)
            // Renkli marka logosu (WhatsApp/Instagram) — tint UYGULANMAZ,
            // yoksa logo tek renk bloğa döner. Orijinal renkleriyle gösterilir.
            // errorBuilder: asset henüz eklenmemişse (ör. whatsapp_icon.webp
            // kullanıcı tarafından yerleştirilene kadar) çökmek yerine ikon
            // setindeki karşılığına düşer.
            Image.asset(
              imagePath!,
              width: _kLeadingIconSize,
              height: _kLeadingIconSize,
              errorBuilder: (_, _, _) =>
                  Icon(icon, size: _kLeadingIconSize, color: colors.accent),
            )
          else
            Icon(icon, size: _kLeadingIconSize, color: colors.accent),
          const SizedBox(width: AppSpacing.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption(colors.textSecondary)),
                const SizedBox(height: 2),
                Text(value, style: AppTypography.body(scheme.onSurface)),
              ],
            ),
          ),
          Icon(AppIcons.chevronRight, size: 18, color: colors.textSecondary),
        ],
      ),
    );
  }
}

/// Çalışma saatleri kartı — başlık + canlı durum rozeti + haftalık liste
/// (bugün vurgulu).
class _HoursCard extends StatelessWidget {
  const _HoursCard();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final isOpen = ShopInfo.isOpenNow(now);

    return _CardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                AppIcons.clock,
                size: _kLeadingIconSize,
                color: colors.accent,
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  AppStrings.contactHoursLabel,
                  style: AppTypography.body(
                    scheme.onSurface,
                  ).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              _StatusPill(isOpen: isOpen),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          for (final h in ShopInfo.hours)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      h.label,
                      style:
                          AppTypography.body(
                            h.weekday == now.weekday
                                ? scheme.onSurface
                                : colors.textSecondary,
                          ).copyWith(
                            fontWeight: h.weekday == now.weekday
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                    ),
                  ),
                  Text(
                    h.rangeText,
                    style:
                        AppTypography.body(
                          h.isClosed
                              ? colors.textSecondary
                              : (h.weekday == now.weekday
                                    ? scheme.onSurface
                                    : colors.textSecondary),
                        ).copyWith(
                          fontWeight: h.weekday == now.weekday
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Şu anda açık" (yeşil) / "Şu anda kapalı" (kırmızı) rozeti.
class _StatusPill extends StatelessWidget {
  final bool isOpen;

  const _StatusPill({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final color = isOpen ? colors.up : colors.down;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        isOpen ? AppStrings.contactOpenNow : AppStrings.contactClosedNow,
        style: AppTypography.caption(
          color,
        ).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

/// Ortak kart kabuğu — surface + kenarlık + radius, opsiyonel tıklama.
class _CardShell extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;

  const _CardShell({required this.child, this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: colors.divider, width: 1),
          ),
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: child,
        ),
      ),
    );
  }
}
