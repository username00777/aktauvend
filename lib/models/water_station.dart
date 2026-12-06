/// Модель водомата (станции по продаже питьевой воды) AKTAUVEND.
class WaterStation {
  const WaterStation({
    required this.stationId,
    required this.name,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.capacity,
    required this.status,
    required this.workHours,
    required this.pricePerLiter,
    required this.mapX,
    required this.mapY,
  });

  final int stationId;
  final String name;
  final String location;
  final double latitude;
  final double longitude;
  final int capacity;
  final String status; // 'active' | 'maintenance' | 'offline'
  final String workHours;
  final int pricePerLiter;
  final double mapX; // нормализованная координата X (0.0..1.0) на офлайн-карте
  final double mapY; // нормализованная координата Y (0.0..1.0) на офлайн-карте

  bool get isActive => status == 'active';
  bool get isMaintenance => status == 'maintenance';

  factory WaterStation.fromMap(Map<String, Object?> map) {
    return WaterStation(
      stationId: map['station_id'] as int,
      name: map['name'] as String,
      location: map['location'] as String,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      capacity: (map['capacity'] as int?) ?? 1000,
      status: (map['status'] as String?) ?? 'active',
      workHours: (map['work_hours'] as String?) ?? '24/7',
      pricePerLiter: (map['price_per_liter'] as int?) ?? 5,
      mapX: (map['map_x'] as num).toDouble(),
      mapY: (map['map_y'] as num).toDouble(),
    );
  }

  Map<String, Object?> toMap() {
    return {
      'station_id': stationId,
      'name': name,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'capacity': capacity,
      'status': status,
      'work_hours': workHours,
      'price_per_liter': pricePerLiter,
      'map_x': mapX,
      'map_y': mapY,
    };
  }
}
