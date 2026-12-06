/// Строковые и числовые константы приложения AKTAUVEND.
/// Все тексты интерфейса вынесены сюда, чтобы избежать хардкода в виджетах.
class AppConstants {
  AppConstants._();

  // Бренд и общие тексты
  static const String appName = 'AKTAUVEND';
  static const String appSubtitle = 'Smart Water & Rewards Platform';
  static const String appMotto = 'Больше, чем просто вода';
  static const String companyName = 'ТОО «AKTAUVEND»';
  static const String cityName = 'Актау, Казахстан';
  static const String currencyName = 'Aqua Coins';

  // Бизнес-параметры воды
  static const int waterPricePerLiter = 5;
  static const String waterPriceChip = '💧 5 ₸/л';
  static const String waterPriceDialogTitle = 'Чистая питьевая вода 24/7';
  static const String waterPriceDialogBody =
      'Стоимость воды во всех водоматах AKTAUVEND — 5 ₸ за 1 литр.\n\n'
      'Пример: 20 л = 100 ₸.\n'
      'Аппараты работают круглосуточно (24/7) в микрорайонах г. Актау.';

  // Названия вкладок нижней навигации
  static const String tabHome = 'Главная';
  static const String tabMap = 'Карта';
  static const String tabPlay = 'Игра';
  static const String tabBonuses = 'Бонусы';
  static const String tabProfile = 'Профиль';

  // Экраны авторизации
  static const String loginTitle = 'Добро пожаловать';
  static const String loginSubtitle = 'Войдите, чтобы копить Aqua Coins и находить водоматы';
  static const String registerTitle = 'Регистрация';
  static const String registerSubtitle = 'Создайте аккаунт AKTAUVEND';
  static const String emailLabel = 'E-mail';
  static const String usernameLabel = 'Имя пользователя';
  static const String passwordLabel = 'Пароль';
  static const String loginButton = 'Войти';
  static const String registerButton = 'Зарегистрироваться';
  static const String demoLoginButton = 'Войти как демо-пользователь';
  static const String noAccountPrompt = 'Нет аккаунта? Зарегистрироваться';
  static const String hasAccountPrompt = 'Уже есть аккаунт? Войти';

  // Главная
  static const String dailyTasksTitle = 'Ежедневные задания';
  static const String promotionsTitle = 'Акции';
  static const String seeAll = 'Все';

  // Карта
  static const String mapSearchHint = 'Поиск водной станции…';
  static const String filterOnlyActive = 'Только работающие';
  static const String filterByDistance = 'По расстоянию';
  static const String buildRoute = 'Построить маршрут';
  static const String checkInAtStation = 'Я у водомата';
  static const String statusActive = 'Открыто';
  static const String statusMaintenance = 'На обслуживании';
  static const String statusOffline = 'Не работает';

  // Игра «Путь одной капли»
  static const String gameTitle = 'Путь одной капли';
  static const String playButton = 'Играть';
  static const String pauseTitle = 'Пауза';
  static const String resumeButton = 'Продолжить';
  static const String restartButton = 'Заново';
  static const String exitToMenuButton = 'Выйти в меню';
  static const String soundToggleLabel = 'Звук';
  static const String victoryTitle = 'Отличный результат!';
  static const String defeatTitle = 'Попробовать снова';
  static const String nextLevelButton = 'Следующий уровень';
  static const String toMenuButton = 'В меню';
  static const String dropsCollectedLabel = 'Собрано капель';
  static const String scoreLabel = 'Счёт';

  // Названия 4 уровней
  static const List<String> levelTitles = [
    'Вода — жизнь',
    'Чистый город',
    'Экология Актау',
    'Вместе к будущему',
  ];

  // Бонусы и обмен
  static const String historyTitle = 'История операций';
  static const String exchangeRulesTitle = 'Правила обмена';
  static const String exchangeScreenTitle = 'Обмен Aqua Coins';
  static const String exchangeConfirmTitle = 'Подтвердите обмен';
  static const String insufficientCoinsError = 'Недостаточно Aqua Coins для обмена';

  // Профиль
  static const String levelsCompletedLabel = 'Пройдено уровней';
  static const String achievementsTitle = 'Достижения';
  static const String settingsTitle = 'Настройки';
  static const String supportTitle = 'Поддержка';
  static const String aboutTitle = 'О приложении';
  static const String resetDataLabel = 'Сбросить данные профиля';
  static const String logoutLabel = 'Выйти из аккаунта';

  // Общие действия
  static const String okButton = 'Понятно';
  static const String cancelButton = 'Отмена';
  static const String confirmButton = 'Подтвердить';
  static const String stagePlaceholderHint =
      'Экран подготовлен в рамках Этапа 1 и будет наполнен на следующих этапах.';
}
