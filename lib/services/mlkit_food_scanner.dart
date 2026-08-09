import 'dart:io';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../models/food_item.dart';
import '../services/ai_storage_helper.dart';

/// On-device food detection using Google ML Kit Image Labeling.
/// Works completely offline — no API key required.
class MLKitFoodScanner {
  // Maps common ML Kit English labels → Indonesian food names
  static const Map<String, String> _labelToIndonesian = {
    // Vegetables
    'Carrot': 'Wortel',
    'Tomato': 'Tomat Merah',
    'Potato': 'Kentang',
    'Onion': 'Bawang Merah',
    'Garlic': 'Bawang Putih',
    'Spinach': 'Bayam Segar',
    'Cabbage': 'Kol Segar',
    'Broccoli': 'Brokoli Segar',
    'Cucumber': 'Mentimun',
    'Corn': 'Jagung Manis',
    'Eggplant': 'Terong Ungu',
    'Bell pepper': 'Paprika Merah',
    'Chili pepper': 'Cabai Merah',
    'Chilli': 'Cabai Rawit',
    'Ginger': 'Jahe Segar',
    'Leek': 'Daun Bawang',
    'Mushroom': 'Jamur Tiram',
    'Green bean': 'Kacang Panjang',
    'Pumpkin': 'Labu Kuning',
    'Squash': 'Labu Siam',
    'Lettuce': 'Selada Segar',
    'Celery': 'Seledri Segar',
    'Tofu': 'Tahu Putih',
    'Tempeh': 'Tempe Segar',

    // Fruits
    'Apple': 'Apel Segar',
    'Banana': 'Pisang Cavendish',
    'Orange': 'Jeruk Manis',
    'Mango': 'Mangga Segar',
    'Papaya': 'Pepaya Segar',
    'Watermelon': 'Semangka Merah',
    'Grape': 'Anggur Hijau',
    'Pineapple': 'Nanas Segar',
    'Avocado': 'Alpukat Segar',
    'Strawberry': 'Stroberi Segar',

    // Meat & Poultry
    'Chicken': 'Ayam Segar',
    'Chicken meat': 'Ayam Fillet',
    'Beef': 'Daging Sapi',
    'Pork': 'Daging Babi',
    'Meat': 'Daging Segar',
    'Sausage': 'Sosis',
    'Egg': 'Telur Ayam',
    'Egg white': 'Telur Ayam',

    // Seafood
    'Fish': 'Ikan Segar',
    'Shrimp': 'Udang Segar',
    'Salmon': 'Ikan Salmon',
    'Tuna': 'Ikan Tuna',
    'Crab': 'Kepiting Segar',
    'Squid': 'Cumi-cumi',

    // Dairy
    'Milk': 'Susu Segar',
    'Cheese': 'Keju Cheddar',
    'Butter': 'Mentega',
    'Yogurt': 'Yogurt Plain',

    // Dry / Pantry
    'Rice': 'Beras Putih',
    'Noodle': 'Mie Kering',
    'Bread': 'Roti Tawar',
    'Flour': 'Tepung Terigu',
    'Sugar': 'Gula Pasir',
    'Oil': 'Minyak Goreng',
    'Soy sauce': 'Kecap Manis',
  };

  // Broader fallback categories if specific label not matched
  static const Map<String, String> _categoryKeywords = {
    'vegetable': 'Sayur Segar',
    'fruit': 'Buah Segar',
    'meat': 'Daging & Ayam',
    'seafood': 'Seafood',
    'fish': 'Seafood',
    'dairy': 'Susu & Keju',
    'egg': 'Bahan Segar',
    'food': 'Bahan Segar',
    'ingredient': 'Bahan Segar',
    'produce': 'Sayur Segar',
  };

  /// Analyze image file and return list of detected FoodItems
  static Future<List<FoodItem>> detectFoodFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.40),
    );

    List<FoodItem> results = [];

    try {
      final labels = await labeler.processImage(inputImage);
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      // Debug: print all raw labels from ML Kit
      for (final label in labels) {
        // ignore: avoid_print
        print('[MLKit] Label: "${label.label}" confidence: ${(label.confidence * 100).toStringAsFixed(1)}%');
      }

      // Filter only food-related labels
      final foodLabels = labels.where((label) {
        final text = label.label.toLowerCase();
        return _isFoodRelated(text) && label.confidence >= 0.40;
      }).toList();

      // Debug: print food labels after filter
      // ignore: avoid_print
      print('[MLKit] Food labels after filter: ${foodLabels.map((l) => l.label).join(", ")}');

      // Limit to top 4 results
      final topLabels = foodLabels.take(4).toList();

      for (int i = 0; i < topLabels.length; i++) {
        final label = topLabels[i];
        final indonesianName = _toIndonesian(label.label);
        if (indonesianName == null) continue;

        final location = AIStorageHelper.suggestLocation(indonesianName);
        final expireDays = AIStorageHelper.estimateExpireDays(indonesianName);
        final category = AIStorageHelper.suggestCategory(indonesianName);

        results.add(FoodItem(
          id: 'mlkit_${timestamp}_$i',
          name: indonesianName,
          category: category,
          quantity: _defaultQty(label.label),
          unit: _defaultUnit(label.label),
          expireDate: DateTime.now().add(Duration(days: expireDays)),
          location: location,
          imageUrl: '',
        ));
      }
    } catch (e) {
      // Return empty on error — caller handles fallback
    } finally {
      labeler.close();
    }

    return results;
  }

  static bool _isFoodRelated(String labelLower) {
    final foodKeywords = [
      'vegetable', 'fruit', 'meat', 'fish', 'seafood', 'dairy', 'egg', 'food',
      'ingredient', 'produce', 'carrot', 'tomato', 'potato', 'onion', 'garlic',
      'spinach', 'cabbage', 'broccoli', 'cucumber', 'corn', 'eggplant', 'pepper',
      'chili', 'ginger', 'mushroom', 'bean', 'pumpkin', 'squash', 'lettuce',
      'celery', 'tofu', 'tempeh', 'apple', 'banana', 'orange', 'mango', 'papaya',
      'watermelon', 'grape', 'pineapple', 'avocado', 'strawberry', 'chicken',
      'beef', 'pork', 'sausage', 'milk', 'cheese', 'butter', 'yogurt', 'rice',
      'noodle', 'bread', 'flour', 'sugar', 'shrimp', 'salmon', 'tuna', 'crab',
      'squid', 'leek', 'herb', 'spice', 'sauce', 'oil',
    ];
    return foodKeywords.any((kw) => labelLower.contains(kw));
  }

  static String? _toIndonesian(String label) {
    // Direct match
    for (final entry in _labelToIndonesian.entries) {
      if (label.toLowerCase().contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    // Category match fallback
    for (final entry in _categoryKeywords.entries) {
      if (label.toLowerCase().contains(entry.key)) {
        return null; // Skip generic labels
      }
    }
    return null;
  }

  static double _defaultQty(String label) {
    final l = label.toLowerCase();
    if (l.contains('spinach') || l.contains('leek')) return 1;
    if (l.contains('egg')) return 6;
    if (l.contains('milk')) return 1;
    if (l.contains('chicken') || l.contains('beef') || l.contains('meat') ||
        l.contains('fish') || l.contains('shrimp')) return 500;
    if (l.contains('rice') || l.contains('flour') || l.contains('sugar')) return 1000;
    return 3;
  }

  static String _defaultUnit(String label) {
    final l = label.toLowerCase();
    if (l.contains('egg')) return 'butir';
    if (l.contains('milk')) return 'liter';
    if (l.contains('spinach') || l.contains('leek')) return 'ikat';
    if (l.contains('chicken') || l.contains('beef') || l.contains('meat') ||
        l.contains('fish') || l.contains('shrimp') || l.contains('rice') ||
        l.contains('flour') || l.contains('sugar')) return 'gram';
    return 'pcs';
  }
}
