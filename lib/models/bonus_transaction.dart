/// Модель бонусной операции (начисление или списание Aqua Coins).
class BonusTransaction {
  const BonusTransaction({
    required this.bonusId,
    required this.userId,
    required this.bonusType,
    required this.amount,
    required this.description,
    required this.grantedAt,
  });

  final int bonusId;
  final int userId;
  final String bonusType; // 'game_level'|'daily_task'|'promo'|'visit'|'exchange'
  final int amount; // отрицательное значение для списания
  final String description;
  final String grantedAt;

  bool get isDebit => amount < 0;

  factory BonusTransaction.fromMap(Map<String, Object?> map) {
    return BonusTransaction(
      bonusId: map['bonus_id'] as int,
      userId: map['user_id'] as int,
      bonusType: map['bonus_type'] as String,
      amount: map['amount'] as int,
      description: (map['description'] as String?) ?? '',
      grantedAt: (map['granted_at'] as String?) ?? '',
    );
  }

  Map<String, Object?> toMap() {
    return {
      'bonus_id': bonusId,
      'user_id': userId,
      'bonus_type': bonusType,
      'amount': amount,
      'description': description,
      'granted_at': grantedAt,
    };
  }
}
