import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/water_station.dart';
import 'custom_button.dart';

/// Нижняя карточка выбранного водомата на экране Карты.
class StationCard extends StatelessWidget {
  const StationCard({
    super.key,
    required this.station,
    required this.distanceMeters,
    required this.onBuildRoute,
    required this.onCheckIn,
    this.onClose,
  });

  final WaterStation station;
  final int distanceMeters;
  final VoidCallback onBuildRoute;
  final VoidCallback onCheckIn;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final statusColor = station.isActive
        ? AppColors.success
        : (station.isMaintenance ? AppColors.warning : AppColors.error);
    final statusLabel = station.isActive
        ? '${AppConstants.statusActive} · ${station.workHours}'
        : (station.isMaintenance
            ? AppConstants.statusMaintenance
            : AppConstants.statusOffline);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              // Фото водомата AKTAUVEND (с fallback на иконку)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 68,
                  height: 68,
                  child: Image.asset(
                    'assets/images/app/station_photo.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      decoration: const BoxDecoration(
                        gradient: AppTheme.primaryCardGradient,
                      ),
                      child: const Icon(
                        Icons.local_drink_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            station.name,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (onClose != null)
                          IconButton(
                            onPressed: onClose,
                            icon: const Icon(Icons.close_rounded, size: 20),
                            visualDensity: VisualDensity.compact,
                          ),
                      ],
                    ),
                    Text(
                      station.location,
                      style: textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: statusColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            statusLabel,
                            style: textTheme.bodySmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${station.pricePerLiter} ₸/л · ~$distanceMeters м',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: AppConstants.buildRoute,
                  icon: Icons.directions_rounded,
                  height: 48,
                  onPressed: onBuildRoute,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: CustomButton(
                  label: AppConstants.checkInAtStation,
                  icon: Icons.check_circle_outline_rounded,
                  color: AppColors.turquoise,
                  height: 48,
                  onPressed: station.isActive ? onCheckIn : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
