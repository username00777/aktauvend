/// Модель промо-акции AKTAUVEND.
class Promotion {
  const Promotion({
    required this.promoId,
    required this.title,
    required this.subtitle,
    required this.bonusPercent,
    required this.active,
  });

  final int promoId;
  final String title;
  final String subtitle;
  final int bonusPercent;
  final bool active;

  factory Promotion.fromMap(Map<String, Object?> map) {
    return Promotion(
      promoId: map['promo_id'] as int,
      title: map['title'] as String,
      subtitle: (map['subtitle'] as String?) ?? '',
      bonusPercent: (map['bonus_percent'] as int?) ?? 0,
      active: ((map['active'] as int?) ?? 1) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'promo_id': promoId,
      'title': title,
      'subtitle': subtitle,
      'bonus_percent': bonusPercent,
      'active': active ? 1 : 0,
    };
  }
}
