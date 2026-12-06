import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../models/bonus_transaction.dart';
import '../services/app_state.dart';
import '../widgets/coin_balance_card.dart';

/// Вкладка 4 — БОНУСЫ: баланс, карточка «Правила обмена» и история операций.
class BonusesScreen extends StatelessWidget {
  const BonusesScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'game_level':
        return Icons.sports_esports_rounded;
      case 'daily_task':
        return Icons.task_alt_rounded;
      case 'visit':
        return Icons.location_on_rounded;
      case 'exchange':
        return Icons.card_giftcard_rounded;
      default:
        return Icons.stars_rounded;
    }
  }

  String _formatDate(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$d.$m.${dt.year} · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: state.refreshUserData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
          children: [
            Text(
              AppConstants.tabBonuses,
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            CoinBalanceCard(
              balance: state.balance,
              compact: true,
            ),
            const SizedBox(height: 16),

            // Карточка «Правила обмена» → переход на ExchangeScreen
            GestureDetector(
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.exchange),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: AppTheme.cardShadow,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: AppColors.coinYellow.withOpacity(0.24),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.coinOrange,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.exchangeRulesTitle,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Скидка 10%, 20 л воды бесплатно и значок профиля',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primaryBlue,
                      size: 28,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            Text(
              AppConstants.historyTitle,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),

            if (state.bonusHistory.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'История операций пока пуста. Пройдите уровень в игре «Путь одной капли»!',
                  textAlign: TextAlign.center,
                ),
              )
            else
              ...state.bonusHistory.map(
                (BonusTransaction item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: item.isDebit
                                ? AppColors.error.withOpacity(0.12)
                                : AppColors.primaryBlue.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _iconForType(item.bonusType),
                            color: item.isDebit
                                ? AppColors.error
                                : AppColors.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.description,
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatDate(item.grantedAt),
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: item.isDebit
                                ? AppColors.error.withOpacity(0.14)
                                : AppColors.coinYellow.withOpacity(0.28),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            item.isDebit ? '${item.amount}' : '+${item.amount}',
                            style: textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              color: item.isDebit
                                  ? AppColors.error
                                  : AppColors.darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
