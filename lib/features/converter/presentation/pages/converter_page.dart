import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../shared/mock/mock_data.dart';
import '../widgets/converter_field.dart';
import '../widgets/converter_swap_button.dart';

class ConverterPage extends StatelessWidget {
  const ConverterPage({super.key});

  static final _timeFmt = DateFormat('HH:mm');

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    // Gram altın satış fiyatı ve güncelleme zamanı — mock'tan
    final gramQuote = quoteFor('gram_altin');
    final gramSell = gramQuote.sell; // ₺4.187,40
    final updatedAt = gramQuote.updatedAt;

    // Statik çevirici değerleri: 10,5 gram → TL
    const double inputGram = 10.5;
    final outputTry = formatTRY(inputGram * gramSell);
    const inputGramStr = '10,5'; // tr_TR ondalık

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: AppSpacing.s4,
        title: Text(
          AppStrings.converterAppBarTitle,
          style: AppTypography.screenTitle(scheme.onSurface),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Üst kart — Gram Altın
            ConverterField(
              label: AppStrings.converterFromLabel,
              value: inputGramStr,
              assetName: AppStrings.converterUnitGram,
              isGold: true,
              unitOrSymbol: AppStrings.converterUnitGram,
            ),
            const SizedBox(height: 9),
            // Swap butonu — merkezde
            Center(child: ConverterSwapButton(onTap: () {})),
            const SizedBox(height: 9),
            // Alt kart — Türk Lirası
            ConverterField(
              label: AppStrings.converterToLabel,
              value: outputTry,
              assetName: AppStrings.converterUnitTry,
              isGold: false,
              unitOrSymbol: AppStrings.converterUnitTry,
            ),
            const SizedBox(height: 14),
            // Kur açıklama satırı
            Text(
              '1 ${AppStrings.converterUnitGram} = ${formatTRY(gramSell)} · ${_timeFmt.format(updatedAt)}',
              style: AppTypography.caption(
                colors.textSecondary,
              ).copyWith(fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
