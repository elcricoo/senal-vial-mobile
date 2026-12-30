import 'package:flutter/material.dart';
import '../../app/config.dart';
import '../../app/theme.dart';

/// Distintivo visual de la marca "Señal Vial" para login y encabezados.
class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({
    super.key,
    this.size = 76,
    this.showSubtitle = true,
  });

  final double size;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.secondarySlate,
            borderRadius: BorderRadius.circular(size * 0.24),
            border: Border.all(color: AppColors.primaryAmber, width: 3),
            boxShadow: [
              BoxShadow(
                color: AppColors.secondarySlate.withValues(alpha: 0.16),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Icon(
            Icons.traffic_rounded,
            size: size * 0.56,
            color: AppColors.primaryAmber,
          ),
        ),
        const SizedBox(height: 14),
        const Text(
          'SEÑAL VIAL',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w900,
            color: AppColors.secondarySlate,
            letterSpacing: 1.4,
          ),
        ),
        if (showSubtitle) ...[
          const SizedBox(height: 4),
          const Text(
            AppConfig.appTagline,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}
