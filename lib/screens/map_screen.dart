import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../models/water_station.dart';
import '../services/app_state.dart';
import '../widgets/station_card.dart';

/// Вкладка 2 — КАРТА ВОДОМАТОВ: полностью офлайн-карта г. Актау на CustomPainter.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _onlyActive = false;
  bool _sortByDistance = false;
  WaterStation? _selectedStation;

  // Условная позиция пользователя в центре Актау (нормализованные координаты карты)
  static const double _userMapX = 0.50;
  static const double _userMapY = 0.48;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Оценка расстояния в метрах по координатам карты (для демо-прототипа).
  int _distanceMeters(WaterStation s) {
    final dx = (s.mapX - _userMapX) * 2600;
    final dy = (s.mapY - _userMapY) * 2600;
    return math.sqrt(dx * dx + dy * dy).round().clamp(60, 5000);
  }

  List<WaterStation> _filteredStations(List<WaterStation> all) {
    final query = _searchController.text.trim().toLowerCase();
    var list = all.where((s) {
      if (_onlyActive && !s.isActive) return false;
      if (query.isEmpty) return true;
      return s.name.toLowerCase().contains(query) ||
          s.location.toLowerCase().contains(query);
    }).toList();

    if (_sortByDistance) {
      list.sort((a, b) => _distanceMeters(a).compareTo(_distanceMeters(b)));
    }
    return list;
  }

  Future<void> _showRouteDialog(WaterStation station) async {
    final dist = _distanceMeters(station);
    final walkMinutes = (dist / 75).ceil().clamp(1, 60);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Row(
          children: [
            const Icon(Icons.directions_walk_rounded,
                color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            Expanded(child: Text(station.name)),
          ],
        ),
        content: Text(
          'Адрес: ${station.location}\n'
          'Расстояние: ~$dist м\n'
          'Пешком: ~$walkMinutes мин\n'
          'Тариф: ${station.pricePerLiter} ₸/л (${station.workHours})',
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final uri = Uri.parse(
                'https://www.google.com/maps/search/?api=1&query=${station.latitude},${station.longitude}',
              );
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text('Внешние карты'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppConstants.okButton),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckIn() async {
    final earned = await context.read<AppState>().checkInAtWaterStation();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earned > 0
              ? 'Отлично! Вы отметились у водомата и получили +$earned Aqua Coins!'
              : 'Вы уже выполнили ежедневное задание по посещению водомата сегодня.',
        ),
        backgroundColor: earned > 0 ? AppColors.success : AppColors.primaryBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final stations = _filteredStations(state.stations);

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          // 1. Полотно офлайн-карты Актау + маркеры
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = constraints.maxHeight;
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, height),
                      painter: _AktauMapPainter(),
                    ),

                    // Точка «Вы здесь»
                    Positioned(
                      left: width * _userMapX - 16,
                      top: height * _userMapY - 16,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.22),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Container(
                            width: 14,
                            height: 14,
                            decoration: BoxDecoration(
                              color: AppColors.primaryBlue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Маркеры-капли водоматов
                    ...stations.map((station) {
                      final isSelected =
                          _selectedStation?.stationId == station.stationId;
                      final markerColor = station.isActive
                          ? (isSelected
                              ? AppColors.coinOrange
                              : AppColors.primaryBlue)
                          : AppColors.disabledGrey;

                      return Positioned(
                        left: width * station.mapX - 24,
                        top: height * station.mapY - 40,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _selectedStation = station),
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: AnimatedScale(
                              scale: isSelected ? 1.22 : 1.0,
                              duration: const Duration(milliseconds: 180),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: markerColor,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: markerColor.withOpacity(0.45),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.water_drop_rounded,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: markerColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
          ),

          // 2. Поиск и фильтры сверху
          Positioned(
            top: 12,
            left: 16,
            right: 16,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.cardShadow,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: AppConstants.mapSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: const Text(AppConstants.filterOnlyActive),
                      selected: _onlyActive,
                      onSelected: (v) => setState(() => _onlyActive = v),
                      selectedColor: AppColors.turquoise.withOpacity(0.25),
                      backgroundColor: AppColors.cardSurface,
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text(AppConstants.filterByDistance),
                      selected: _sortByDistance,
                      onSelected: (v) => setState(() => _sortByDistance = v),
                      selectedColor: AppColors.primaryBlue.withOpacity(0.20),
                      backgroundColor: AppColors.cardSurface,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 3. Кнопки «Моё местоположение» и «Компас» справа
          Positioned(
            right: 16,
            top: 146,
            child: Column(
              children: [
                _MapActionButton(
                  icon: Icons.my_location_rounded,
                  tooltip: 'Моё местоположение',
                  onTap: () {
                    setState(() => _selectedStation = null);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Вы находитесь в центре г. Актау (демо).'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _MapActionButton(
                  icon: Icons.explore_rounded,
                  tooltip: 'Компас',
                  onTap: () {
                    if (stations.isNotEmpty) {
                      final nearest = List<WaterStation>.from(stations)
                        ..sort(
                          (a, b) =>
                              _distanceMeters(a).compareTo(_distanceMeters(b)),
                        );
                      setState(() => _selectedStation = nearest.first);
                    }
                  },
                ),
              ],
            ),
          ),

          // 4. Нижняя карточка выбранного водомата
          if (_selectedStation != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: 84,
              child: StationCard(
                station: _selectedStation!,
                distanceMeters: _distanceMeters(_selectedStation!),
                onBuildRoute: () => _showRouteDialog(_selectedStation!),
                onCheckIn: _handleCheckIn,
                onClose: () => setState(() => _selectedStation = null),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: AppColors.cardSurface,
          shape: const CircleBorder(),
          elevation: 4,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Icon(icon, color: AppColors.primaryBlue),
          ),
        ),
      ),
    );
  }
}

/// CustomPainter стилизованной офлайн-карты г. Актау:
/// Каспийское море слева, светлая суша справа, набережная и сетка микрорайонов.
class _AktauMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 1. Фон суши
    final landPaint = Paint()..color = const Color(0xFFF3F8FC);
    canvas.drawRect(Offset.zero & size, landPaint);

    // 2. Каспийское море слева
    final seaPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * 0.28, 0)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.26,
        size.width * 0.26,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.19,
        size.height * 0.76,
        size.width * 0.32,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    final seaPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF4FC3F7), Color(0xFF0288D1)],
      ).createShader(Rect.fromLTWH(0, 0, size.width * 0.38, size.height));
    canvas.drawPath(seaPath, seaPaint);

    // 3. Волны на море
    final wavePaint = Paint()
      ..color = Colors.white.withOpacity(0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (int i = 0; i < 6; i++) {
      final y = size.height * (0.14 + i * 0.14);
      final wave = Path()
        ..moveTo(16, y)
        ..quadraticBezierTo(44, y - 8, 72, y)
        ..quadraticBezierTo(96, y + 8, 118, y);
      canvas.drawPath(wave, wavePaint);
    }

    // 4. Береговая линия (набережная)
    final coastPaint = Paint()
      ..color = const Color(0xFFFFE082)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    final coastPath = Path()
      ..moveTo(size.width * 0.28, 0)
      ..quadraticBezierTo(
        size.width * 0.36,
        size.height * 0.26,
        size.width * 0.26,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.19,
        size.height * 0.76,
        size.width * 0.32,
        size.height,
      );
    canvas.drawPath(coastPath, coastPaint);

    // 5. Условные кварталы / микрорайоны
    final blockPaint = Paint()..color = const Color(0xFFE3EEF8);
    final blockRects = [
      Rect.fromLTWH(size.width * 0.38, size.height * 0.22, 68, 52),
      Rect.fromLTWH(size.width * 0.58, size.height * 0.20, 76, 56),
      Rect.fromLTWH(size.width * 0.40, size.height * 0.38, 72, 56),
      Rect.fromLTWH(size.width * 0.60, size.height * 0.40, 82, 60),
      Rect.fromLTWH(size.width * 0.36, size.height * 0.58, 74, 54),
      Rect.fromLTWH(size.width * 0.56, size.height * 0.62, 80, 56),
    ];
    for (final rect in blockRects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        blockPaint,
      );
    }

    // 6. Улицы г. Актау
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final ratio in [0.24, 0.40, 0.56, 0.72]) {
      canvas.drawLine(
        Offset(size.width * 0.30, size.height * ratio),
        Offset(size.width, size.height * ratio),
        roadPaint,
      );
    }
    for (final ratio in [0.46, 0.64, 0.82]) {
      canvas.drawLine(
        Offset(size.width * ratio, 0),
        Offset(size.width * ratio, size.height),
        roadPaint,
      );
    }

    // Подпись «Каспийское море»
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Каспийское\nморе',
        style: TextStyle(
          color: Colors.white.withOpacity(0.88),
          fontWeight: FontWeight.w800,
          fontSize: 13,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(14, size.height * 0.44));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
