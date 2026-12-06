import 'package:flutter/foundation.dart';

import '../database/app_database.dart';
import '../models/achievement.dart';
import '../models/bonus_transaction.dart';
import '../models/daily_task.dart';
import '../models/game_progress.dart';
import '../models/promotion.dart';
import '../models/user.dart';
import '../models/water_station.dart';
import 'achievement_service.dart';
import 'auth_service.dart';
import 'bonus_service.dart';
import 'game_service.dart';
import 'task_service.dart';

/// Глобальное состояние приложения AKTAUVEND (Provider / ChangeNotifier).
/// Синхронизирует данные SQLite между вкладками Главная, Карта, Игра, Бонусы и Профиль.
class AppState extends ChangeNotifier {
  AppState({AppDatabase? database})
      : _database = database ?? AppDatabase.instance {
    _authService = AuthService(_database);
    _bonusService = BonusService(_database);
    _taskService = TaskService(_database);
    _achievementService = AchievementService(_database);
    _gameService = GameService(
      _database,
      _taskService,
      _achievementService,
    );
  }

  final AppDatabase _database;
  late final AuthService _authService;
  late final BonusService _bonusService;
  late final TaskService _taskService;
  late final AchievementService _achievementService;
  late final GameService _gameService;

  AppUser? _currentUser;
  GameProgress? _gameProgress;
  List<WaterStation> _stations = [];
  List<Promotion> _promotions = [];
  List<DailyTask> _dailyTasks = [];
  List<BonusTransaction> _bonusHistory = [];
  List<Achievement> _achievements = [];
  bool _isLoading = false;
  bool _soundEnabled = true;
  String? _errorMessage;
  int _selectedTabIndex = 0;

  // Геттеры состояния
  AppUser? get currentUser => _currentUser;
  GameProgress? get gameProgress => _gameProgress;
  List<WaterStation> get stations => _stations;
  List<Promotion> get promotions => _promotions;
  List<DailyTask> get dailyTasks => _dailyTasks;
  List<BonusTransaction> get bonusHistory => _bonusHistory;
  List<Achievement> get achievements => _achievements;
  bool get isLoading => _isLoading;
  bool get soundEnabled => _soundEnabled;
  String? get errorMessage => _errorMessage;
  int get selectedTabIndex => _selectedTabIndex;
  int get balance => _currentUser?.totalPoints ?? 0;

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void toggleSound(bool enabled) {
    _soundEnabled = enabled;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Инициализация БД и общих справочников (станции и акции).
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      await _database.database;
      _stations = await _database.getWaterStations();
      _promotions = await _database.getActivePromotions();
    } catch (e) {
      _errorMessage = 'Ошибка инициализации базы данных: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Вход по e-mail и паролю.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _authService.login(email: email, password: password);
      await refreshUserData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Регистрация нового пользователя.
  Future<bool> register(String username, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _authService.register(
        username: username,
        email: email,
        password: password,
      );
      await refreshUserData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Быстрый вход под демо-пользователем Shakhan (#4827).
  Future<bool> loginAsDemo() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _currentUser = await _authService.loginAsDemo();
      await refreshUserData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Перечитывает все данные текущего пользователя из SQLite.
  Future<void> refreshUserData() async {
    final user = _currentUser;
    if (user == null) return;

    try {
      _currentUser = await _database.getUserById(user.userId);
      _gameProgress = await _gameService.getProgress(user.userId);
      _dailyTasks = await _taskService.getOrRefreshDailyTasks(user.userId);
      _bonusHistory = await _bonusService.getHistory(user.userId);
      _achievements = await _achievementService.getAchievements(user.userId);
      _stations = await _database.getWaterStations();
      _promotions = await _database.getActivePromotions();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Не удалось обновить данные: $e';
      notifyListeners();
    }
  }

  /// Обмен Aqua Coins на пакет вознаграждения.
  Future<bool> exchangePackage(ExchangePackage pkg) async {
    final user = _currentUser;
    if (user == null) return false;

    try {
      await _bonusService.exchangeCoins(
        userId: user.userId,
        cost: pkg.cost,
        description: 'Обмен: ${pkg.title}',
      );
      await refreshUserData();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Отметка посещения водомата (кнопка «Я у водомата»).
  Future<int> checkInAtWaterStation() async {
    final user = _currentUser;
    if (user == null) return 0;

    try {
      final earned = await _taskService.markStationVisited(user.userId);
      await refreshUserData();
      return earned;
    } catch (e) {
      _errorMessage = 'Ошибка отметки посещения: $e';
      notifyListeners();
      return 0;
    }
  }

  /// Завершение уровня игры и атомарное сохранение наград.
  Future<LevelCompletionSummary?> completeGameLevel({
    required int levelId,
    required int score,
    required int dropsCollected,
    required int deaths,
  }) async {
    final user = _currentUser;
    if (user == null) return null;

    try {
      final summary = await _gameService.completeLevel(
        userId: user.userId,
        levelId: levelId,
        score: score,
        dropsCollected: dropsCollected,
        deaths: deaths,
      );
      await refreshUserData();
      return summary;
    } catch (e) {
      _errorMessage = 'Ошибка сохранения прогресса: $e';
      notifyListeners();
      return null;
    }
  }

  /// Сброс всех данных профиля.
  Future<void> resetProfileData() async {
    final user = _currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();
    try {
      await _authService.resetUserData(user.userId);
      await refreshUserData();
    } catch (e) {
      _errorMessage = 'Ошибка сброса данных: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Выход из аккаунта.
  void logout() {
    _currentUser = null;
    _gameProgress = null;
    _dailyTasks = [];
    _bonusHistory = [];
    _achievements = [];
    _selectedTabIndex = 0;
    notifyListeners();
  }
}
