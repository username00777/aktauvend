import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants.dart';
import 'core/routes.dart';
import 'core/theme.dart';
import 'services/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Полностью офлайн-режим: запрещаем загрузку шрифтов из сети (используется fallback).
  GoogleFonts.config.allowRuntimeFetching = false;

  runApp(const AktauvendApp());
}

/// Корневой виджет мобильного приложения AKTAUVEND.
class AktauvendApp extends StatelessWidget {
  const AktauvendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
