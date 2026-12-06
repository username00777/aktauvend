import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../services/bonus_service.dart';
import '../widgets/custom_button.dart';

/// Экран обмена Aqua Coins на скидки, бесплатную воду или эксклюзивный значок.
class ExchangeScreen extends StatelessWidget {
  const ExchangeScreen({super.key});

  IconData _iconForPackage(String iconName) {
    switch (iconName) {
      case 'percent':
        return Icons.local_offer_rounded;
      case 'water_drop':
        return Icons.water_drop_rounded;
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  Future<void> _confirmAndExchange(
    BuildContext context,
    ExchangePackage pkg,
  ) async {
    final state = context.read<AppState>();
    if (state.balance < pkg.cost) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppConstants.insufficientCoinsError),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(AppConstants.exchangeConfirmTitle),
        content: Text(
          'Списать ${pkg.cost} ${AppConstants.currencyName} за «${pkg.title}»?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text(AppConstants.cancelButton),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text(AppConstants.confirmButton),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    final ok = await state.exchangePackage(pkg);
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Обмен выполнен! Вы получили: ${pkg.title}'
              : (state.errorMessage ?? AppConstants.insufficientCoinsError),
        ),
        backgroundColor: ok ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.exchangeScreenTitle),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppTheme.cardShadow,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Доступный баланс:',
                    style: textTheme.titleMedium,
                  ),
                  Text(
                    '${state.balance} ${AppConstants.currencyName}',
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.primaryBlue,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            ...BonusService.exchangePackages.map((pkg) {
              final canAfford = state.balance >= pkg.cost;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              _iconForPackage(pkg.iconName),
                              color: AppColors.primaryBlue,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  pkg.title,
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  pkg.subtitle,
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      CustomButton(
                        label: 'Обменять за ${pkg.cost} Aqua Coins',
                        color: canAfford
                            ? AppColors.primaryBlue
                            : AppColors.disabledGrey,
                        height: 48,
                        onPressed: () => _confirmAndExchange(context, pkg),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
