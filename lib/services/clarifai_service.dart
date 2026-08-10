import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';
import 'ai_storage_helper.dart';

class ClarifaiService {
  final String apiKey;

  // Clarifai Public Food Recognition Model Endpoint
  static const String _clarifaiUrl =
      'https://api.clarifai.com/v2/models/food-item-recognition/outputs';

  ClarifaiService({required this.apiKey});

  /// Translates common English food concept names from Clarifai to Indonesian
  static final Map<String, String> _foodTranslationMap = {
    'tomato': 'Tomat Merah',
    'tomatoes': 'Tomat Merah',
    'spinach': 'Bayam Segar',
    'carrot': 'Wortel Segar',
    'carrots': 'Wortel Segar',
    'chicken': 'Dada Ayam Fillet',
    'poultry': 'Daging Ayam',
    'beef': 'Daging Sapi Slice',
    'meat': 'Daging Sapi',
    'milk': 'Susu UHT Full Cream',
    'cheese': 'Keju Cheddar',
    'egg': 'Telur Ayam',
    'eggs': 'Telur Ayam',
    'potato': 'Kentang',
    'potatoes': 'Kentang',
    'garlic': 'Bawang Putih',
    'onion': 'Bawang Merah',
    'onions': 'Bawang Merah',
    'chili': 'Cabai Merah',
    'chili pepper': 'Cabai Merah',
    'pepper': 'Lada / Merica',
    'rice': 'Beras Segar',
    'bread': 'Roti Tawar',
    'fish': 'Ikan Segar',
    'seafood': 'Seafood Segar',
    'shrimp': 'Udang Segar',
    'squid': 'Cumi-Cumi Segar',
    'cabbage': 'Kol / Kubis',
    'lettuce': 'Selada Segar',
    'cucumber': 'Timun Segar',
    'broccoli': 'Brokoli Segar',
    'mushroom': 'Jamur Segar',
    'mushrooms': 'Jamur Segar',
    'apple': 'Apel Segar',
    'banana': 'Pisang Segar',
    'orange': 'Jeruk Segar',
  };

  /// Scans food image using Clarifai Food Recognition AI
  Future<List<FoodItem>> scanFoodImage(File imageFile) async {
    if (apiKey.trim().isEmpty) {
      return [];
    }

    try {
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final response = await http.post(
        Uri.parse(_clarifaiUrl),
        headers: {
          'Authorization': 'Key ${apiKey.trim()}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'inputs': [
            {
              'data': {
                'image': {
                  'base64': base64Image,
                }
              }
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final outputs = data['outputs'] as List<dynamic>?;
        if (outputs != null && outputs.isNotEmpty) {
          final concepts = outputs[0]['data']['concepts'] as List<dynamic>? ?? [];
          
          List<FoodItem> detectedItems = [];
          final now = DateTime.now();

          for (var i = 0; i < concepts.length; i++) {
            final concept = concepts[i] as Map<String, dynamic>;
            final String rawName = (concept['name'] ?? '').toString().toLowerCase();
            final double confidence = (concept['value'] as num?)?.toDouble() ?? 0.0;

            // Only take food items with confidence >= 85% (max 6 items)
            if (confidence >= 0.85 && detectedItems.length < 6) {
              final indoName = _foodTranslationMap[rawName] ??
                  (rawName[0].toUpperCase() + rawName.substring(1));

              final suggestedLoc = AIStorageHelper.suggestLocation(indoName);
              final expireDays = AIStorageHelper.suggestExpiryDays(indoName, suggestedLoc);
              final category = AIStorageHelper.suggestCategory(indoName);

              detectedItems.add(
                FoodItem(
                  id: 'clarifai_${now.millisecondsSinceEpoch}_$i',
                  name: indoName,
                  category: category,
                  quantity: 1,
                  unit: category == 'Sayur' ? 'ikat' : (category == 'Daging' ? 'kg' : 'pcs'),
                  expireDate: now.add(Duration(days: expireDays)),
                  location: suggestedLoc,
                  imageUrl: '',
                ),
              );
            }
          }
          return detectedItems;
        }
      }
    } catch (e) {
      // Return empty list on network/API failure
    }
    return [];
  }
}
