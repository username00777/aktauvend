import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/routes.dart';
import '../core/theme.dart';
import '../game/aqua_game.dart';
import '../game/game_audio.dart';
import '../game/hud.dart';
import '../services/app_state.dart';
import 'level_result_screen.dart';

/// Экран запуска 2D-игры «Путь одной капли» с паузой и сохранением результата в БД.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.levelId});

  final int levelId;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late final GameAudio _audio;
  late final AquaGame _game;
  bool _isPaused = false;
  bool _isProcessingResult = false;

  @override
  void initState() {
    super.initState();
    // Включаем альбомную ориентацию для удобного геймплея 2D-платформера
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    final soundEnabled = context.read<AppState>().soundEnabled;
    _audio = GameAudio(enabled: soundEnabled);
    _game = AquaGame(
      levelId: widget.levelId,
      audio: _audio,
      onGameFinished: _handleGameFinished,
    );
  }

  @override
  void dispose() {
    // Возвращаем стандартную портретную ориентацию при выходе из уровня
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]);
    _audio.dispose();
    super.dispose();
  }

  void _openPauseMenu() {
    if (_isProcessingResult) return;
    _game.clearInputs();
    _game.pauseEngine();
    setState(() => _isPaused = true);
  }

  void _resumeGame() {
    setState(() => _isPaused = false);
    _game.resumeEngine();
  }

  Future<void> _handleGameFinished(GameRunResult result) async {
    if (_isProcessingResult || !mounted) return;
    _isProcessingResult = true;

    final appState = context.read<AppState>();
    int coinsEarned = 0;
    List<String> unlockedTitles = [];

    if (result.victory) {
      final summary = await appState.completeGameLevel(
        levelId: result.levelId,
        score: result.score,
        dropsCollected: result.dropsCollected,
        deaths: result.deaths,
      );
      if (summary != null) {
        coinsEarned = summary.totalCoinsEarned;
        unlockedTitles =
            summary.unlockedAchievements.map((a) => a.title).toList();
      }
    }

    if (!mounted) return;

    if (unlockedTitles.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Новое достижение: ${unlockedTitles.join(', ')}!',
          ),
          backgroundColor: AppColors.coinOrange,
        ),
      );
    }

    Navigator.of(context).pushReplacementNamed(
      AppRoutes.levelResult,
      arguments: LevelResultArgs(
        levelId: result.levelId,
        victory: result.victory,
        score: result.score,
        dropsCollected: result.dropsCollected,
        deaths: result.deaths,
        coinsEarned: coinsEarned,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_isPaused) {
          Navigator.of(context).pop();
        } else {
          _openPauseMenu();
        }
      },
      child: Scaffold(
        body: Stack(
          children: [
            GameWidget<AquaGame>(game: _game),
            GameHudOverlay(
              game: _game,
              onPausePressed: _openPauseMenu,
            ),

            // Меню паузы
            if (_isPaused)
              Positioned.fill(
                child: Container(
                  color: AppColors.darkText.withOpacity(0.55),
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Container(
                        width: 310,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppTheme.cardShadow,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppConstants.pauseTitle,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 10),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text(AppConstants.soundToggleLabel),
                              value: appState.soundEnabled,
                              onChanged: (v) {
                                appState.toggleSound(v);
                                _audio.setEnabled(v);
                              },
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _resumeGame,
                                child: const Text(AppConstants.resumeButton),
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() => _isPaused = false);
                                  _game.restartLevel();
                                },
                                child: const Text(AppConstants.restartButton),
                              ),
                            ),
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text(
                                AppConstants.exitToMenuButton,
                                style: TextStyle(color: AppColors.error),
                              ),
                            ),
                          ],
                        ),
                      ),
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
