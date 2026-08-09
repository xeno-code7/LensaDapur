class WasteStats {
  double moneySavedRupiah;
  double foodSavedKg;
  double co2SavedKg;
  int streakDays;
  int rescuedItemsCount;

  WasteStats({
    required this.moneySavedRupiah,
    required this.foodSavedKg,
    required this.co2SavedKg,
    required this.streakDays,
    required this.rescuedItemsCount,
  });

  WasteStats copyWith({
    double? moneySavedRupiah,
    double? foodSavedKg,
    double? co2SavedKg,
    int? streakDays,
    int? rescuedItemsCount,
  }) {
    return WasteStats(
      moneySavedRupiah: moneySavedRupiah ?? this.moneySavedRupiah,
      foodSavedKg: foodSavedKg ?? this.foodSavedKg,
      co2SavedKg: co2SavedKg ?? this.co2SavedKg,
      streakDays: streakDays ?? this.streakDays,
      rescuedItemsCount: rescuedItemsCount ?? this.rescuedItemsCount,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'moneySavedRupiah': moneySavedRupiah,
      'foodSavedKg': foodSavedKg,
      'co2SavedKg': co2SavedKg,
      'streakDays': streakDays,
      'rescuedItemsCount': rescuedItemsCount,
    };
  }

  factory WasteStats.fromMap(Map<String, dynamic> map) {
    return WasteStats(
      moneySavedRupiah: (map['moneySavedRupiah'] as num?)?.toDouble() ?? 0.0,
      foodSavedKg: (map['foodSavedKg'] as num?)?.toDouble() ?? 0.0,
      co2SavedKg: (map['co2SavedKg'] as num?)?.toDouble() ?? 0.0,
      streakDays: map['streakDays'] ?? 1,
      rescuedItemsCount: map['rescuedItemsCount'] ?? 0,
    );
  }
}
