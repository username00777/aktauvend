import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Большая карточка баланса Aqua Coins с плавной «накруткой» счётчика
/// и мягкой пульсацией золотой монеты-капли.
class CoinBalanceCard extends StatefulWidget {
  const CoinBalanceCard({
    super.key,
    required this.balance,
    this.onTap,
    this.compact = false,
  });

  final int balance;
  final VoidCallback? onTap;
  final bool compact;

  @override
  State<CoinBalanceCard> createState() => _CoinBalanceCardState();
}

class _CoinBalanceCardState extends State<CoinBalanceCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseScale = Tween<double>(begin: 0.96, end: 1.07).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: widget.compact ? 16 : 22,
        ),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryCardGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlue.withOpacity(0.28),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            ScaleTransition(
              scale: _pulseScale,
              child: Container(
                width: widget.compact ? 52 : 62,
                height: widget.compact ? 52 : 62,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFFFE07D), AppColors.coinYellow, AppColors.coinOrange],
                  ),
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.coinYellow.withOpacity(0.45),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: widget.balance.toDouble()),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.easeOutCubic,
                    builder: (_, value, __) {
                      return Text(
                        value.round().toString(),
                        style: textTheme.headlineLarge?.copyWith(
                          color: Colors.white,
                          fontSize: widget.compact ? 30 : 36,
                          fontWeight: FontWeight.w900,
                          height: 1.05,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppConstants.currencyName,
                    style: textTheme.titleMedium?.copyWith(
                      color: Colors.white.withOpacity(0.92),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            if (widget.onTap != null)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.20),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
