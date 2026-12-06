import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_common_ffi.dart';

import '../models/achievement.dart';
import '../models/bonus_transaction.dart';
import '../models/daily_task.dart';
import '../models/game_progress.dart';
import '../models/promotion.dart';
import '../models/user.dart';
import '../models/water_station.dart';

/// Локальная база данных SQLite приложения AKTAUVEND.
/// Поддерживает мобильные платформы (Android/iOS) и десктоп/тесты через sqflite_common_ffi.
class AppDatabase {
  AppDatabase._({this.inMemory = false});

  static final AppDatabase instance = AppDatabase._();

  /// Фабрика для создания изолированной in-memory БД в unit-тестах.
  factory AppDatabase.forTesting() => AppDatabase._(inMemory: true);

  final bool inMemory;
  Database? _db;

  static const String _dbName = 'aktauvend.db';
  static const int _dbVersion = 1;
  static const String passwordSalt = 'AKTAUVEND_WATER_2026_SALT';
  static const int demoUserId = 4827;
  static const String demoEmail = 'shakhan@aktauvend.kz';

  /// SHA-256 хеш пароля с солью (бизнес-правило 9).
  static String hashPassword(String password) {
    final bytes = utf8.encode('$passwordSalt::$password');
    return sha256.convert(bytes).toString();
  }

  /// Текущая дата в формате YYYY-MM-DD.
  static String todayDateString([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  /// Получение открытого экземпляра БД.
  Future<Database> get database async {
    if (_db != null && _db!.isOpen) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    if (!kIsWeb &&
        (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    if (inMemory) {
      return databaseFactory.openDatabase(
        inMemoryDatabasePath,
        options: OpenDatabaseOptions(
          version: _dbVersion,
          onConfigure: _onConfigure,
          onCreate: _onCreate,
        ),
      );
    }

    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
    );
  }

  Future<void> _onConfigure(Database db) async {
    // Включаем проверку внешних ключей SQLite.
    await db.execute('PRAGMA foreign_keys = ON');
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        total_points INTEGER DEFAULT 0,
        created_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE water_stations (
        station_id INTEGER PRIMARY KEY,
        name TEXT,
        location TEXT,
        latitude REAL,
        longitude REAL,
        capacity INTEGER,
        status TEXT,
        work_hours TEXT,
        price_per_liter INTEGER DEFAULT 5,
        map_x REAL,
        map_y REAL
      )
    ''');

    await db.execute('''
      CREATE TABLE bonuses (
        bonus_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        bonus_type TEXT NOT NULL,
        amount INTEGER NOT NULL,
        description TEXT,
        granted_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE game_progress (
        progress_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER UNIQUE NOT NULL,
        level INTEGER DEFAULT 1,
        current_xp INTEGER DEFAULT 0,
        best_score INTEGER DEFAULT 0,
        levels_completed INTEGER DEFAULT 0,
        drops_collected INTEGER DEFAULT 0,
        last_played TEXT,
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE level_results (
        result_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        level_id INTEGER NOT NULL,
        score INTEGER NOT NULL,
        drops INTEGER NOT NULL,
        coins_earned INTEGER NOT NULL,
        played_at TEXT,
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE achievements (
        achievement_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        points_worth INTEGER DEFAULT 0,
        icon TEXT,
        unlocked_at TEXT NULL,
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_tasks (
        task_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        task_name TEXT NOT NULL,
        goal_count INTEGER DEFAULT 1,
        current_count INTEGER DEFAULT 0,
        status TEXT DEFAULT 'active',
        points INTEGER DEFAULT 0,
        task_date TEXT,
        FOREIGN KEY (user_id) REFERENCES users (user_id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE promotions (
        promo_id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subtitle TEXT,
        bonus_percent INTEGER DEFAULT 0,
        active INTEGER DEFAULT 1
      )
    ''');

    await _seedInitialData(db);
  }

  /// Начальное заполнение демо-данными при первом запуске.
  Future<void> _seedInitialData(Database db) async {
    final nowIso = DateTime.now().toIso8601String();
    final today = todayDateString();

    // 1. 8 водоматов в микрорайонах Актау (один со статусом maintenance)
    final stations = <Map<String, Object?>>[
      {
        'station_id': 12,
        'name': 'Станция №12',
        'location': '13 микрорайон, 17',
        'latitude': 43.6532,
        'longitude': 51.1575,
        'capacity': 2000,
        'status': 'active',
        'work_hours': '08:00–22:00',
        'price_per_liter': 5,
        'map_x': 0.52,
        'map_y': 0.34,
      },
      {
        'station_id': 1,
        'name': 'Станция №1 (демо)',
        'location': '4 микрорайон, 28 (у набережной)',
        'latitude': 43.6415,
        'longitude': 51.1480,
        'capacity': 2500,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.38,
        'map_y': 0.62,
      },
      {
        'station_id': 2,
        'name': 'Станция №2 (демо)',
        'location': '7 микрорайон, 11',
        'latitude': 43.6470,
        'longitude': 51.1510,
        'capacity': 1800,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.45,
        'map_y': 0.50,
      },
      {
        'station_id': 3,
        'name': 'Станция №3 (демо)',
        'location': '9 микрорайон, 4',
        'latitude': 43.6495,
        'longitude': 51.1542,
        'capacity': 2000,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.48,
        'map_y': 0.42,
      },
      {
        'station_id': 4,
        'name': 'Станция №4 (демо)',
        'location': '11 микрорайон, 22',
        'latitude': 43.6555,
        'longitude': 51.1610,
        'capacity': 2200,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.63,
        'map_y': 0.30,
      },
      {
        'station_id': 5,
        'name': 'Станция №5 (демо)',
        'location': '14 микрорайон, 35',
        'latitude': 43.6380,
        'longitude': 51.1590,
        'capacity': 1500,
        'status': 'maintenance',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.58,
        'map_y': 0.72,
      },
      {
        'station_id': 6,
        'name': 'Станция №6 (демо)',
        'location': '17 микрорайон, 6 (ЖК Каспий)',
        'latitude': 43.6612,
        'longitude': 51.1685,
        'capacity': 3000,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.76,
        'map_y': 0.22,
      },
      {
        'station_id': 7,
        'name': 'Станция №7 (демо)',
        'location': '27 микрорайон, 19',
        'latitude': 43.6580,
        'longitude': 51.1740,
        'capacity': 2000,
        'status': 'active',
        'work_hours': '24/7',
        'price_per_liter': 5,
        'map_x': 0.80,
        'map_y': 0.48,
      },
    ];

    for (final s in stations) {
      await db.insert('water_stations', s);
    }

    // 2. 4 промо-акции
    final promos = <Map<String, Object?>>[
      {
        'title': '+50% на пополнение Aqua Coins',
        'subtitle': 'Получайте больше бонусов за активность в этом месяце',
        'bonus_percent': 50,
        'active': 1,
      },
      {
        'title': '20 литров воды бесплатно',
        'subtitle': 'Обменяйте 200 Aqua Coins на чистую питьевую воду',
        'bonus_percent': 100,
        'active': 1,
      },
      {
        'title': 'Утренние капли 24/7',
        'subtitle': 'Цена всегда 5 ₸ за литр во всех микрорайонах Актау',
        'bonus_percent': 10,
        'active': 1,
      },
      {
        'title': 'Пройди уровень без потерь',
        'subtitle': 'Дополнительные +10 Aqua Coins за идеальный забег',
        'bonus_percent': 25,
        'active': 1,
      },
    ];
    for (final promo in promos) {
      await db.insert('promotions', promo);
    }

    // 3. Демо-пользователь Shakhan (ID #4827)
    await db.insert('users', {
      'user_id': demoUserId,
      'username': 'Shakhan',
      'email': demoEmail,
      'password_hash': hashPassword('demo1234'),
      'total_points': 1250,
      'created_at': nowIso,
    });

    // 4. Игровой прогресс демо-пользователя
    await db.insert('game_progress', {
      'user_id': demoUserId,
      'level': 1,
      'current_xp': 420,
      'best_score': 890,
      'levels_completed': 12,
      'drops_collected': 248,
      'last_played': nowIso,
    });

    // 5. Начальные бонусные операции демо-пользователя
    final demoBonuses = <Map<String, Object?>>[
      {
        'user_id': demoUserId,
        'bonus_type': 'promo',
        'amount': 100,
        'description': 'Приветственный бонус AKTAUVEND',
        'granted_at': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
      },
      {
        'user_id': demoUserId,
        'bonus_type': 'game_level',
        'amount': 45,
        'description': 'Уровень 1 «Вода — жизнь»',
        'granted_at': DateTime.now()
            .subtract(const Duration(days: 1, hours: 3))
            .toIso8601String(),
      },
      {
        'user_id': demoUserId,
        'bonus_type': 'visit',
        'amount': 20,
        'description': 'Посещение Станции №12',
        'granted_at': DateTime.now()
            .subtract(const Duration(hours: 5))
            .toIso8601String(),
      },
    ];
    for (final b in demoBonuses) {
      await db.insert('bonuses', b);
    }

    // 6. Достижения для демо-пользователя
    await seedAchievementsForUser(
      db,
      demoUserId,
      unlockInitialForDemo: true,
    );

    // 7. Ежедневные задания на сегодня
    await seedDailyTasksForUser(db, demoUserId, today);
  }

  /// Создаёт стандартный набор из 4 достижений для пользователя.
  Future<void> seedAchievementsForUser(
    DatabaseExecutor db,
    int userId, {
    bool unlockInitialForDemo = false,
  }) async {
    final nowIso = DateTime.now().toIso8601String();
    final templates = <Map<String, Object?>>[
      {
        'user_id': userId,
        'title': 'Новичок',
        'description': 'Пройдите первый уровень игры «Путь одной капли»',
        'points_worth': 25,
        'icon': 'water_drop',
        'unlocked_at': unlockInitialForDemo ? nowIso : null,
      },
      {
        'user_id': userId,
        'title': 'Эколог',
        'description': 'Соберите 100 капель воды в игре',
        'points_worth': 50,
        'icon': 'eco',
        'unlocked_at': unlockInitialForDemo ? nowIso : null,
      },
      {
        'user_id': userId,
        'title': 'Игрок',
        'description': 'Пройдите 5 уровней суммарно',
        'points_worth': 75,
        'icon': 'sports_esports',
        'unlocked_at': unlockInitialForDemo ? nowIso : null,
      },
      {
        'user_id': userId,
        'title': 'Заботливый город',
        'description': 'Пройдите уровень 3 «Экология Актау»',
        'points_worth': 100,
        'icon': 'location_city',
        'unlocked_at': null,
      },
    ];

    for (final a in templates) {
      await db.insert('achievements', a);
    }
  }

  /// Создаёт 3 ежедневных задания на указанную дату.
  Future<void> seedDailyTasksForUser(
    DatabaseExecutor db,
    int userId,
    String taskDate,
  ) async {
    final tasks = <Map<String, Object?>>[
      {
        'user_id': userId,
        'task_name': 'Посетите водную станцию',
        'goal_count': 1,
        'current_count': 0,
        'status': 'active',
        'points': 20,
        'task_date': taskDate,
      },
      {
        'user_id': userId,
        'task_name': 'Играйте в игру «Путь одной капли»',
        'goal_count': 1,
        'current_count': 0,
        'status': 'active',
        'points': 30,
        'task_date': taskDate,
      },
      {
        'user_id': userId,
        'task_name': 'Соберите 20 капель в игре',
        'goal_count': 20,
        'current_count': 0,
        'status': 'active',
        'points': 20,
        'task_date': taskDate,
      },
    ];

    for (final t in tasks) {
      await db.insert('daily_tasks', t);
    }
  }

  // ==================== CRUD МЕТОДЫ ====================

  Future<List<WaterStation>> getWaterStations() async {
    final db = await database;
    final rows = await db.query('water_stations', orderBy: 'station_id ASC');
    return rows.map(WaterStation.fromMap).toList();
  }

  Future<List<Promotion>> getActivePromotions() async {
    final db = await database;
    final rows = await db.query(
      'promotions',
      where: 'active = ?',
      whereArgs: [1],
      orderBy: 'promo_id ASC',
    );
    return rows.map(Promotion.fromMap).toList();
  }

  Future<AppUser?> getUserById(int userId) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<AppUser?> getUserByEmail(String email) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return AppUser.fromMap(rows.first);
  }

  Future<GameProgress?> getGameProgress(int userId) async {
    final db = await database;
    final rows = await db.query(
      'game_progress',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return GameProgress.fromMap(rows.first);
  }

  Future<List<BonusTransaction>> getBonusHistory(int userId) async {
    final db = await database;
    final rows = await db.query(
      'bonuses',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'bonus_id DESC',
    );
    return rows.map(BonusTransaction.fromMap).toList();
  }

  Future<List<Achievement>> getAchievements(int userId) async {
    final db = await database;
    final rows = await db.query(
      'achievements',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'achievement_id ASC',
    );
    return rows.map(Achievement.fromMap).toList();
  }

  Future<List<DailyTask>> getDailyTasks(int userId, String taskDate) async {
    final db = await database;
    final rows = await db.query(
      'daily_tasks',
      where: 'user_id = ? AND task_date = ?',
      whereArgs: [userId, taskDate],
      orderBy: 'task_id ASC',
    );
    return rows.map(DailyTask.fromMap).toList();
  }

  /// Закрытие соединения с БД (полезно в тестах).
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }
}
