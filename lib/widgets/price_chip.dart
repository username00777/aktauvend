import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Информационный чип «💧 5 ₸/л» с диалогом о тарифе и режиме 24/7.
class PriceChip extends StatelessWidget {
  const PriceChip({super.key});

  void _showPriceDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.water_drop_rounded, color: AppColors.primaryBlue),
            SizedBox(width: 8),
            Expanded(child: Text(AppConstants.waterPriceDialogTitle)),
          ],
        ),
        content: const Text(AppConstants.waterPriceDialogBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppConstants.okButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showPriceDialog(context),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppConstants.waterPriceChip,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.turquoise,
            ),
          ],
        ),
      ),
    );
  }
}
