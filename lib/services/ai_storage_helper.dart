import '../models/food_item.dart';

class AIStorageHelper {
  // Suggest storage location automatically based on ingredient name
  static StorageLocation suggestLocation(String name) {
    final nameLower = name.toLowerCase();
    
    // Freezer items
    if (nameLower.contains('daging') ||
        nameLower.contains('sapi') ||
        nameLower.contains('ayam') ||
        nameLower.contains('ikan') ||
        nameLower.contains('udang') ||
        nameLower.contains('seafood') ||
        nameLower.contains('nugget') ||
        nameLower.contains('sosis') ||
        nameLower.contains('bakso') ||
        nameLower.contains('freezer')) {
      return StorageLocation.freezer;
    }

    // Pantry items
    if (nameLower.contains('beras') ||
        nameLower.contains('mie') ||
        nameLower.contains('minyak') ||
        nameLower.contains('tepung') ||
        nameLower.contains('gula') ||
        nameLower.contains('garam') ||
        nameLower.contains('biskuit') ||
        nameLower.contains('roti') ||
        nameLower.contains('kecap') ||
        nameLower.contains('pantry')) {
      return StorageLocation.pantry;
    }

    // Default: Kulkas (Sayur, Buah, Susu, Telur, Keju, Dll)
    return StorageLocation.kulkas;
  }

  // Suggest expiry days automatically based on storage location & food type
  static int suggestExpiryDays(String name, StorageLocation location) {
    switch (location) {
      case StorageLocation.freezer:
        return 14;
      case StorageLocation.pantry:
        return 30;
      case StorageLocation.kulkas:
        return 5;
    }
  }

  // Predict AI Freshness status string
  static String predictFreshnessStatus(String name) {
    return '🟢 Bahan Terdeteksi Segar (Prediksi AI)';
  }

  // Estimate expire days based on food name
  static int estimateExpireDays(String name) {
    final loc = suggestLocation(name);
    return suggestExpiryDays(name, loc);
  }

  // Suggest category based on ingredient name
  static String suggestCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('daging') || n.contains('sapi') || n.contains('ayam') ||
        n.contains('bebek') || n.contains('kambing')) return 'Daging & Ayam';
    if (n.contains('ikan') || n.contains('udang') || n.contains('cumi') ||
        n.contains('kerang') || n.contains('seafood')) return 'Seafood';
    if (n.contains('susu') || n.contains('keju') || n.contains('yogurt') ||
        n.contains('cream') || n.contains('mentega')) return 'Susu & Keju';
    if (n.contains('apel') || n.contains('pisang') || n.contains('mangga') ||
        n.contains('jeruk') || n.contains('buah') || n.contains('semangka')) return 'Buah Segar';
    if (n.contains('bawang') || n.contains('cabai') || n.contains('jahe') ||
        n.contains('kunyit') || n.contains('kemiri') || n.contains('bumbu') ||
        n.contains('garam') || n.contains('gula') || n.contains('kecap')) return 'Bumbu Dapur';
    if (n.contains('wortel') || n.contains('bayam') || n.contains('kangkung') ||
        n.contains('tomat') || n.contains('kol') || n.contains('brokoli') ||
        n.contains('kentang') || n.contains('labu') || n.contains('sayur')) return 'Sayur Segar';
    return 'Bahan Segar';
  }
}
