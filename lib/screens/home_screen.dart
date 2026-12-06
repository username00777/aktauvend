import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../services/app_state.dart';
import '../widgets/coin_balance_card.dart';
import '../widgets/price_chip.dart';
import '../widgets/promo_banner.dart';
import '../widgets/task_tile.dart';

/// Вкладка 1 — ГЛАВНАЯ: шапка, карточка баланса, чип 5 ₸/л, задания и акции.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
            // Шапка: логотип-капля + AKTAUVEND + уведомления
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: AppColors.cardSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    'assets/images/app/logo_aktauvend.png',
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Icon(
                      Icons.water_drop_rounded,
                      color: AppColors.primaryBlue,
                      size: 26,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                      Text(
                        AppConstants.appMotto,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 48,
                  height: 48,
                  child: Material(
                    color: AppColors.cardSurface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Все водоматы AKTAUVEND в Актау работают 24/7!',
                            ),
                          ),
                        );
                      },
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.darkText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Большая карточка баланса Aqua Coins → переход в «Бонусы»
            CoinBalanceCard(
              balance: state.balance,
              onTap: () => state.setTabIndex(3),
            ),
            const SizedBox(height: 14),

            // Чип цены «💧 5 ₸/л»
            const Align(
              alignment: Alignment.centerLeft,
              child: PriceChip(),
            ),
            const SizedBox(height: 22),

            // Блок «Ежедневные задания»
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppConstants.dailyTasksTitle,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextButton(
                  onPressed: () => state.setTabIndex(2),
                  child: const Text(AppConstants.seeAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...state.dailyTasks.map(
              (task) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskTile(
                  task: task,
                  onTap: () {
                    if (task.taskName.contains('станцию')) {
                      state.setTabIndex(1);
                    } else {
                      state.setTabIndex(2);
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Блок «Акции»
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppConstants.promotionsTitle,
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextButton(
                  onPressed: () => state.setTabIndex(3),
                  child: const Text(AppConstants.seeAll),
                ),
              ],
            ),
            const SizedBox(height: 8),
            PromoBannerCarousel(
              promotions: state.promotions,
              onTapPromo: (_) => state.setTabIndex(3),
            ),
          ],
        ),
      ),
    );
  }
}
