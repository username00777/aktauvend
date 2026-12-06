import '../database/app_database.dart';
import '../models/user.dart';

/// Исключение аутентификации с понятным сообщением для пользователя.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Сервис регистрации, входа, демо-входа и сброса данных профиля.
class AuthService {
  AuthService(this._database);

  final AppDatabase _database;

  /// Регистрация нового пользователя с хешированием пароля SHA-256 + соль.
  Future<AppUser> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanName = username.trim();
    final cleanEmail = email.trim().toLowerCase();

    if (cleanName.length < 2) {
      throw const AuthException('Имя должно содержать минимум 2 символа.');
    }
    if (!cleanEmail.contains('@') || !cleanEmail.contains('.')) {
      throw const AuthException('Введите корректный e-mail.');
    }
    if (password.length < 6) {
      throw const AuthException('Пароль должен содержать минимум 6 символов.');
    }

    final existing = await _database.getUserByEmail(cleanEmail);
    if (existing != null) {
      throw const AuthException('Пользователь с таким e-mail уже существует.');
    }

    final db = await _database.database;
    final nowIso = DateTime.now().toIso8601String();
    final today = AppDatabase.todayDateString();
    final hash = AppDatabase.hashPassword(password);

    final userId = await db.transaction<int>((txn) async {
      final id = await txn.insert('users', {
        'username': cleanName,
        'email': cleanEmail,
        'password_hash': hash,
        'total_points': 0,
        'created_at': nowIso,
      });

      await txn.insert('game_progress', {
        'user_id': id,
        'level': 1,
        'current_xp': 0,
        'best_score': 0,
        'levels_completed': 0,
        'drops_collected': 0,
        'last_played': nowIso,
      });

      await _database.seedAchievementsForUser(txn, id);
      await _database.seedDailyTasksForUser(txn, id, today);
      return id;
    });

    final user = await _database.getUserById(userId);
    if (user == null) {
      throw const AuthException('Не удалось создать пользователя.');
    }
    return user;
  }

  /// Вход по e-mail и паролю.
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    final user = await _database.getUserByEmail(cleanEmail);
    if (user == null) {
      throw const AuthException('Пользователь не найден.');
    }

    final hash = AppDatabase.hashPassword(password);
    if (user.passwordHash != hash) {
      throw const AuthException('Неверный пароль.');
    }
    return user;
  }

  /// Быстрый вход под демо-пользователем Shakhan (#4827).
  Future<AppUser> loginAsDemo() async {
    final demoUser = await _database.getUserById(AppDatabase.demoUserId);
    if (demoUser != null) return demoUser;
    throw const AuthException('Демо-пользователь не найден в базе данных.');
  }

  /// Обновление имени пользователя.
  Future<AppUser> updateUsername(int userId, String newName) async {
    final clean = newName.trim();
    if (clean.length < 2) {
      throw const AuthException('Имя должно содержать минимум 2 символа.');
    }
    final db = await _database.database;
    await db.update(
      'users',
      {'username': clean},
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    final updated = await _database.getUserById(userId);
    if (updated == null) {
      throw const AuthException('Пользователь не найден.');
    }
    return updated;
  }

  /// Сброс прогресса, истории бонусов, достижений и заданий пользователя (CRUD Delete).
  Future<void> resetUserData(int userId) async {
    final db = await _database.database;
    final today = AppDatabase.todayDateString();
    final nowIso = DateTime.now().toIso8601String();

    await db.transaction((txn) async {
      await txn.delete('bonuses', where: 'user_id = ?', whereArgs: [userId]);
      await txn.delete(
        'level_results',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await txn.delete(
        'daily_tasks',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
      await txn.delete(
        'achievements',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.update(
        'users',
        {'total_points': 0},
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.update(
        'game_progress',
        {
          'level': 1,
          'current_xp': 0,
          'best_score': 0,
          'levels_completed': 0,
          'drops_collected': 0,
          'last_played': nowIso,
        },
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await _database.seedAchievementsForUser(txn, userId);
      await _database.seedDailyTasksForUser(txn, userId, today);
    });
  }
}
