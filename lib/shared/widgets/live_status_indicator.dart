import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';

/// AppBar altındaki "canlı" durum göstergesi.
/// 6×6 yeşil nokta + 12×12 halo çemberi + "Son güncelleme HH:mm:ss" metni.
///
/// [lastUpdate] her değiştiğinde (yeni veri geldiğinde) halo bir kez dışa
/// doğru genişleyip solar — "nabız" hissi verir, kullanıcı ekranın gerçekten
/// canlı olduğunu görür.
class LiveStatusIndicator extends StatefulWidget {
  final DateTime lastUpdate;

  const LiveStatusIndicator({super.key, required this.lastUpdate});

  @override
  State<LiveStatusIndicator> createState() => _LiveStatusIndicatorState();
}

class _LiveStatusIndicatorState extends State<LiveStatusIndicator>
    with SingleTickerProviderStateMixin {
  static final _timeFmt = DateFormat('HH:mm:ss');

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  // Halo 1.0→2.2 büyürken aynı anda 1.0→0'a soluyor — dışa doğru genişleyip
  // kaybolan bir "ping" halkası.
  late final Animation<double> _scale = Tween<double>(
    begin: 1.0,
    end: 2.2,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut));
  late final Animation<double> _fade = Tween<double>(
    begin: 1.0,
    end: 0.0,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeOut));

  @override
  void didUpdateWidget(LiveStatusIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.lastUpdate != oldWidget.lastUpdate) {
      _pulse.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final timeStr = _timeFmt.format(widget.lastUpdate);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Sabit 6×6 dolu nokta + üzerine binen, veri gelince "ping" atan halo.
        SizedBox(
          width: 12,
          height: 12,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) => Transform.scale(
                  scale: _scale.value,
                  child: Opacity(
                    opacity: _fade.value,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: colors.up.withValues(alpha: 0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: colors.up,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        Text(
          '${AppStrings.liveStatusPrefix} $timeStr',
          style: AppTypography.caption(colors.textSecondary),
        ),
      ],
    );
  }
}
