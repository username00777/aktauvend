import 'package:aktauvend/database/app_database.dart';
import 'package:aktauvend/services/achievement_service.dart';
import 'package:aktauvend/services/auth_service.dart';
import 'package:aktauvend/services/bonus_service.dart';
import 'package:aktauvend/services/game_service.dart';
import 'package:aktauvend/services/task_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late AuthService authService;
  late BonusService bonusService;
  late TaskService taskService;
  late AchievementService achievementService;
  late GameService gameService;

  setUp(() async {
    db = AppDatabase.forTesting();
    await db.database;
    authService = AuthService(db);
    bonusService = BonusService(db);
    taskService = TaskService(db);
    achievementService = AchievementService(db);
    gameService = GameService(db, taskService, achievementService);
  });

  tearDown(() async {
    await db.close();
  });

  test('1. Регистрация и вход с хешированием пароля SHA-256', () async {
    final created = await authService.register(
      username: 'Айбек',
      email: 'aibek@aktau.kz',
      password: 'secret123',
    );

    expect(created.username, 'Айбек');
    expect(created.email, 'aibek@aktau.kz');
    expect(created.passwordHash, isNot('secret123'));
    expect(created.passwordHash.length, 64);

    final loggedIn = await authService.login(
      email: 'aibek@aktau.kz',
      password: 'secret123',
    );
    expect(loggedIn.userId, created.userId);

    expect(
      () => authService.login(email: 'aibek@aktau.kz', password: 'wrong'),
      throwsA(isA<AuthException>()),
    );
  });

  test('2. Атомарное начисление Aqua Coins и запись в историю', () async {
    final user = await authService.register(
      username: 'Дина',
      email: 'dina@aktau.kz',
      password: 'password1',
    );

    final newBalance = await bonusService.grantCoins(
      userId: user.userId,
      amount: 75,
      bonusType: 'promo',
      description: 'Промо-начисление',
    );

    expect(newBalance, 75);
    expect(await bonusService.getBalance(user.userId), 75);

    final history = await bonusService.getHistory(user.userId);
    expect(history.length, 1);
    expect(history.first.amount, 75);
    expect(history.first.description, 'Промо-начисление');
  });

  test('3. Запрет отрицательного баланса при обмене Aqua Coins', () async {
    final user = await authService.register(
      username: 'Тимур',
      email: 'timur@aktau.kz',
      password: 'password1',
    );

    await bonusService.grantCoins(
      userId: user.userId,
      amount: 120,
      bonusType: 'promo',
      description: 'Стартовый бонус',
    );

    // Попытка списать больше баланса должна выбрасывать BonusException
    await expectLater(
      () => bonusService.exchangeCoins(
        userId: user.userId,
        cost: 200,
        description: '20 литров воды бесплатно',
      ),
      throwsA(isA<BonusException>()),
    );

    // Баланс остался нетронутым
    expect(await bonusService.getBalance(user.userId), 120);

    // Корректный обмен на 100 Aqua Coins
    final afterExchange = await bonusService.exchangeCoins(
      userId: user.userId,
      cost: 100,
      description: 'Скидка 10% на воду',
    );
    expect(afterExchange, 20);
  });

  test('4. Сброс ежедневных заданий при смене даты', () async {
    final user = await authService.register(
      username: 'Алия',
      email: 'aliya@aktau.kz',
      password: 'password1',
    );

    final day1 = DateTime(2026, 12, 6);
    final day2 = DateTime(2026, 12, 7);

    final tasksDay1 =
        await taskService.getOrRefreshDailyTasks(user.userId, now: day1);
    expect(tasksDay1.length, 3);

    final earned = await taskService.markStationVisited(user.userId, now: day1);
    expect(earned, 20);

    // На следующий день задания обновляются и снова активны
    final tasksDay2 =
        await taskService.getOrRefreshDailyTasks(user.userId, now: day2);
    expect(tasksDay2.length, 3);
    expect(tasksDay2.every((t) => !t.isCompleted), isTrue);
    expect(tasksDay2.first.taskDate, '2026-12-07');
  });

  test('5. Разблокировка достижений после прохождения уровней', () async {
    final user = await authService.register(
      username: 'Ерлан',
      email: 'erlan@aktau.kz',
      password: 'password1',
    );

    final summary = await gameService.completeLevel(
      userId: user.userId,
      levelId: 1,
      score: 450,
      dropsCollected: 25,
      deaths: 0,
    );

    // За первый уровень должно открыться достижение «Новичок»
    expect(
      summary.unlockedAchievements.any((a) => a.title == 'Новичок'),
      isTrue,
    );

    final allAchievements =
        await achievementService.getAchievements(user.userId);
    final rookie = allAchievements.firstWhere((a) => a.title == 'Новичок');
    expect(rookie.isUnlocked, isTrue);
  });

  test('6. Сохранение игрового прогресса и начисление наград в транзакции',
      () async {
    final user = await authService.register(
      username: 'Мадина',
      email: 'madina@aktau.kz',
      password: 'password1',
    );

    final summary = await gameService.completeLevel(
      userId: user.userId,
      levelId: 1,
      score: 520,
      dropsCollected: 12,
      deaths: 0,
    );

    // Правило 7: 20 (база ур. 1) + 12 (капли) + 10 (без поражений) = 42
    expect(summary.levelCoinsEarned, 42);
    // Плюс ежедневное задание «Играйте в игру» (+30)
    expect(summary.taskCoinsEarned, 30);
    expect(summary.newBalance, 72);

    final savedProgress = await gameService.getProgress(user.userId);
    expect(savedProgress, isNotNull);
    expect(savedProgress!.level, 2); // открылся уровень 2
    expect(savedProgress.bestScore, 520);
    expect(savedProgress.levelsCompleted, 1);
    expect(savedProgress.dropsCollected, 12);
  });
}
