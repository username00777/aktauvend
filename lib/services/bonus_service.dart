import '../database/app_database.dart';
import '../models/bonus_transaction.dart';

/// Пакет обмена Aqua Coins (бизнес-правило 8).
class ExchangePackage {
  const ExchangePackage({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.cost,
    required this.iconName,
  });

  final String id;
  final String title;
  final String subtitle;
  final int cost;
  final String iconName;
}

/// Исключение при операциях с бонусами (например, нехватка Aqua Coins).
class BonusException implements Exception {
  const BonusException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Сервис управления балансом Aqua Coins, историей операций и обменом.
class BonusService {
  BonusService(this._database);

  final AppDatabase _database;

  /// Доступные пакеты обмена из бизнес-правила 8.
  static const List<ExchangePackage> exchangePackages = [
    ExchangePackage(
      id: 'discount_10',
      title: 'Скидка 10% на воду',
      subtitle: 'Промокод на следующую покупку в любом водомате AKTAUVEND',
      cost: 100,
      iconName: 'percent',
    ),
    ExchangePackage(
      id: 'free_20l',
      title: '20 литров воды бесплатно',
      subtitle: 'Эквивалент 100 ₸ — наберите чистую воду бесплатно 24/7',
      cost: 200,
      iconName: 'water_drop',
    ),
    ExchangePackage(
      id: 'exclusive_badge',
      title: 'Эксклюзивный значок в профиль',
      subtitle: 'Золотой статус защитника воды г. Актау',
      cost: 500,
      iconName: 'workspace_premium',
    ),
  ];

  /// Получить текущий баланс пользователя.
  Future<int> getBalance(int userId) async {
    final user = await _database.getUserById(userId);
    return user?.totalPoints ?? 0;
  }

  /// Получить историю бонусных операций пользователя.
  Future<List<BonusTransaction>> getHistory(int userId) {
    return _database.getBonusHistory(userId);
  }

  /// Атомарное начисление Aqua Coins в транзакции.
  Future<int> grantCoins({
    required int userId,
    required int amount,
    required String bonusType,
    required String description,
  }) async {
    if (amount <= 0) {
      throw const BonusException('Сумма начисления должна быть положительной.');
    }

    final db = await _database.database;
    final nowIso = DateTime.now().toIso8601String();

    return db.transaction<int>((txn) async {
      final rows = await txn.query(
        'users',
        columns: ['total_points'],
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const BonusException('Пользователь не найден.');
      }

      final currentBalance = (rows.first['total_points'] as int?) ?? 0;
      final newBalance = currentBalance + amount;

      await txn.update(
        'users',
        {'total_points': newBalance},
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.insert('bonuses', {
        'user_id': userId,
        'bonus_type': bonusType,
        'amount': amount,
        'description': description,
        'granted_at': nowIso,
      });

      return newBalance;
    });
  }

  /// Атомарное списание Aqua Coins (обмен).
  /// Запрещает отрицательный баланс (бизнес-правило 3).
  Future<int> exchangeCoins({
    required int userId,
    required int cost,
    required String description,
  }) async {
    if (cost <= 0) {
      throw const BonusException('Стоимость обмена должна быть больше нуля.');
    }

    final db = await _database.database;
    final nowIso = DateTime.now().toIso8601String();

    return db.transaction<int>((txn) async {
      final rows = await txn.query(
        'users',
        columns: ['total_points'],
        where: 'user_id = ?',
        whereArgs: [userId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw const BonusException('Пользователь не найден.');
      }

      final currentBalance = (rows.first['total_points'] as int?) ?? 0;
      if (currentBalance < cost) {
        throw const BonusException('Недостаточно Aqua Coins для обмена.');
      }

      final newBalance = currentBalance - cost;

      await txn.update(
        'users',
        {'total_points': newBalance},
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.insert('bonuses', {
        'user_id': userId,
        'bonus_type': 'exchange',
        'amount': -cost,
        'description': description,
        'granted_at': nowIso,
      });

      return newBalance;
    });
  }
}
