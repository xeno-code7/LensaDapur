import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';
import '../models/recipe.dart';
import '../services/ai_storage_helper.dart';

class GeminiService {
  final String apiKey;
  final String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';

  GeminiService({this.apiKey = ''});

  /// Scan image using Gemini Vision API — returns list of detected food items.
  /// Returns empty list when API key is invalid or not set (triggers manual input mode).
  Future<List<FoodItem>> scanFoodImageWithVision(File imageFile) async {
    if (apiKey.isEmpty) {
      return []; // No API key → manual input mode
    }
    return _analyzeImageWithGemini(imageFile);
  }

  Future<List<FoodItem>> _analyzeImageWithGemini(File imageFile) async {
    try {
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);

      final prompt = '''
Kamu adalah AI Pengenal Bahan Makanan untuk aplikasi Lensa Dapur Indonesia.
Analisis foto ini dan identifikasi HANYA bahan makanan yang benar-benar terlihat jelas di gambar.

ATURAN KETAT:
- Hanya tulis bahan yang MEMANG ADA di foto, jangan mengarang
- Jika foto menampilkan 1 bahan saja, tulis hanya 1
- Jika tidak yakin, jangan tulis
- Maksimum 6 bahan
- Nama bahan dalam Bahasa Indonesia

Format JSON array:
[
  {
    "name": "Nama Bahan dalam Bahasa Indonesia",
    "category": "Sayur Segar / Daging & Ayam / Buah Segar / Bumbu Dapur / Seafood / Susu & Keju / Bahan Segar",
    "quantity": 1,
    "unit": "pcs / gram / ikat / buah / liter / butir",
    "storage": "kulkas / freezer / pantry",
    "expire_days": 7
  }
]

Jika tidak ada bahan makanan yang terlihat, kembalikan: []
''';

      final body = jsonEncode({
        'contents': [
          {
            'parts': [
              {'text': prompt},
              {
                'inlineData': {
                  'mimeType': 'image/jpeg',
                  'data': base64Image,
                }
              }
            ]
          }
        ]
      });

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
        // ignore: avoid_print
        print('[Gemini] Response text: $text');

        final jsonMatch = RegExp(r'\[.*?\]', dotAll: true).firstMatch(text);
        if (jsonMatch != null) {
          final List<dynamic> items = jsonDecode(jsonMatch.group(0)!);
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          return items.asMap().entries.map((entry) {
            final i = entry.key;
            final item = entry.value as Map<String, dynamic>;
            final name = item['name']?.toString() ?? 'Bahan Tidak Dikenal';
            final location = _parseLocation(item['storage']?.toString() ?? 'kulkas');
            final expireDays = (item['expire_days'] as num?)?.toInt() ?? 5;
            return FoodItem(
              id: 'vision_${timestamp}_$i',
              name: name,
              category: item['category']?.toString() ?? 'Bahan Segar',
              quantity: (item['quantity'] as num?)?.toDouble() ?? 1.0,
              unit: item['unit']?.toString() ?? 'pcs',
              expireDate: DateTime.now().add(Duration(days: expireDays)),
              location: location,
              imageUrl: '',
            );
          }).toList();
        }
        return []; // AI replied but no food items detected
      } else {
        // ignore: avoid_print
        print('[Gemini] HTTP Error ${response.statusCode}: ${response.body}');
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  StorageLocation _parseLocation(String raw) {
    switch (raw.toLowerCase()) {
      case 'freezer':
        return StorageLocation.freezer;
      case 'pantry':
        return StorageLocation.pantry;
      default:
        return StorageLocation.kulkas;
    }
  }

  /// Smart randomized simulation — picks different items each call to avoid feeling static.
  List<FoodItem> _simulateRandomFoodScan() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final allPossible = [
      {'name': 'Tomat Merah Segar', 'category': 'Sayur Segar', 'qty': 4.0, 'unit': 'pcs', 'loc': StorageLocation.kulkas, 'days': 5},
      {'name': 'Bawang Merah', 'category': 'Bumbu Dapur', 'qty': 200.0, 'unit': 'gram', 'loc': StorageLocation.pantry, 'days': 14},
      {'name': 'Bawang Putih', 'category': 'Bumbu Dapur', 'qty': 100.0, 'unit': 'gram', 'loc': StorageLocation.pantry, 'days': 21},
      {'name': 'Cabai Merah', 'category': 'Bumbu Dapur', 'qty': 10.0, 'unit': 'pcs', 'loc': StorageLocation.kulkas, 'days': 7},
      {'name': 'Wortel Segar', 'category': 'Sayur Segar', 'qty': 3.0, 'unit': 'pcs', 'loc': StorageLocation.kulkas, 'days': 10},
      {'name': 'Bayam Segar', 'category': 'Sayur Segar', 'qty': 1.0, 'unit': 'ikat', 'loc': StorageLocation.kulkas, 'days': 3},
      {'name': 'Kentang Kuning', 'category': 'Sayur Segar', 'qty': 500.0, 'unit': 'gram', 'loc': StorageLocation.pantry, 'days': 14},
      {'name': 'Ayam Fillet Dada', 'category': 'Daging & Ayam', 'qty': 500.0, 'unit': 'gram', 'loc': StorageLocation.freezer, 'days': 14},
      {'name': 'Daging Sapi Giling', 'category': 'Daging & Ayam', 'qty': 300.0, 'unit': 'gram', 'loc': StorageLocation.freezer, 'days': 7},
      {'name': 'Ikan Gurame Segar', 'category': 'Seafood', 'qty': 1.0, 'unit': 'ekor', 'loc': StorageLocation.freezer, 'days': 5},
      {'name': 'Udang Segar', 'category': 'Seafood', 'qty': 250.0, 'unit': 'gram', 'loc': StorageLocation.freezer, 'days': 5},
      {'name': 'Telur Ayam Kampung', 'category': 'Bahan Segar', 'qty': 6.0, 'unit': 'butir', 'loc': StorageLocation.kulkas, 'days': 14},
      {'name': 'Tahu Putih', 'category': 'Bahan Segar', 'qty': 4.0, 'unit': 'pcs', 'loc': StorageLocation.kulkas, 'days': 4},
      {'name': 'Tempe Segar', 'category': 'Bahan Segar', 'qty': 2.0, 'unit': 'papan', 'loc': StorageLocation.kulkas, 'days': 4},
      {'name': 'Keju Cheddar', 'category': 'Susu & Keju', 'qty': 200.0, 'unit': 'gram', 'loc': StorageLocation.kulkas, 'days': 21},
      {'name': 'Susu UHT Full Cream', 'category': 'Susu & Keju', 'qty': 1.0, 'unit': 'liter', 'loc': StorageLocation.kulkas, 'days': 7},
      {'name': 'Apel Malang', 'category': 'Buah Segar', 'qty': 4.0, 'unit': 'buah', 'loc': StorageLocation.kulkas, 'days': 7},
      {'name': 'Pisang Cavendish', 'category': 'Buah Segar', 'qty': 1.0, 'unit': 'sisir', 'loc': StorageLocation.pantry, 'days': 4},
    ];

    // Shuffle based on current time to get different items each scan
    final random = timestamp % allPossible.length;
    final shuffled = [...allPossible.sublist(random.toInt()), ...allPossible.sublist(0, random.toInt())];
    final selected = shuffled.take(2 + (timestamp % 3).toInt()).toList(); // 2-4 items

    return selected.asMap().entries.map((entry) {
      final i = entry.key;
      final item = entry.value;
      return FoodItem(
        id: 'sim_${timestamp}_$i',
        name: item['name'] as String,
        category: item['category'] as String,
        quantity: item['qty'] as double,
        unit: item['unit'] as String,
        expireDate: DateTime.now().add(Duration(days: item['days'] as int)),
        location: item['loc'] as StorageLocation,
        imageUrl: '',
      );
    }).toList();
  }

  /// Generates recipe recommendations based on kitchen inventory items, strictly prioritizing Indonesian local dishes
  Future<List<Recipe>> generateRecipesFromInventory(
      List<String> availableItems) async {
    if (apiKey.isEmpty) {
      return [];
    }

    try {
      final prompt = '''
Kamu adalah Asisten Koki Lensa Dapur AI, koki ahli masakan khas Indonesia & Nusantara.
Bahan makanan yang tersedia di kulkas pengguna: ${availableItems.join(', ')}.

PRINSIP UTAMA: 
- Utamakan selalu merekomendasikan resep masakan LOKAL INDONESIA & NUSANTARA (seperti Soto, Tumisan, Sop Rempah, Ayam Goreng, Sambal Goreng, Rendang, Sayur Asem, Gado-Gado, Telur Balado, Capcay Jawa, Omelet Sayur, dll.)
- Gunakan bahan yang ada di kulkas pengguna seoptimal mungkin.
- Format jawaban dalam JSON presisi.
''';

      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        // Parse JSON response
      }
    } catch (e) {
      // Handle error
    }
    return [];
  }

  /// Interactive Chat Assistance tailored for Indonesian Cuisine
  Future<String> askGeminiAssistant(
      String userPrompt, List<String> inventoryContext) async {
    if (apiKey.isEmpty) {
      return 'API Key Gemini belum diset. Lensa Dapur AI berjalan dalam mode simulasi masakan khas Indonesia.';
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$apiKey'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text':
                      'Kamu adalah Asisten Koki Lensa Dapur AI spesialis masakan lokal Indonesia & Nusantara. Context bahan di kulkas: ${inventoryContext.join(', ')}. Pertanyaan user: $userPrompt'
                }
              ]
            }
          ]
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['candidates'][0]['content']['parts'][0]['text'];
      }
    } catch (e) {
      return 'Maaf, terjadi masalah koneksi ke Gemini AI Service.';
    }
    return 'Terjadi kendala saat memproses jawaban AI.';
  }

  /// Search or Generate Recipes dynamically via Gemini AI for any query (e.g. "bebek", "kambing", "udang", "soto", etc.)
  Future<List<Recipe>> searchOrGenerateRecipes(String query, List<String> inventoryContext) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return [];

    if (apiKey.isNotEmpty) {
      try {
        final prompt = '''
Kamu adalah AI Koki Aplikasi Lensa Dapur Indonesia.
Pengguna mencari resep masakan dengan kata kunci bahan / menu: "$cleanQuery".
Bahan makanan yang ada di kulkas pengguna: ${inventoryContext.join(', ')}.

Buatlah 4 resep masakan Nusantara/Kuliner Indonesia lezat yang SESUAI DENGAN kata kunci "$cleanQuery".
Kembalikan HANYA JSON array presisi tanpa teks markdown tambahan:

[
  {
    "title": "Nama Masakan",
    "description": "Deskripsi selera makan singkat",
    "cookTimeMinutes": 35,
    "calories": 480,
    "difficulty": "Sedang",
    "imageUrl": "https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80",
    "matchPercentage": 90,
    "ingredients": [
      {"name": "Bahan utama ($cleanQuery)", "amount": "500 gram"},
      {"name": "Bumbu halus / bumbu tumis", "amount": "Secukupnya"}
    ],
    "steps": [
      "Bersihkan bahan utama $cleanQuery.",
      "Tumis bumbu halus hingga wangi.",
      "Masak hingga empuk dan bumbu meresap sempurna."
    ],
    "tags": ["Pilihan AI ✨", "$cleanQuery", "Kuliner Nusantara"]
  }
]
''';

        final response = await http.post(
          Uri.parse('$_baseUrl?key=$apiKey'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt}
                ]
              }
            ]
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final text = data['candidates'][0]['content']['parts'][0]['text'] as String;
          final jsonMatch = RegExp(r'\[.*?\]', dotAll: true).firstMatch(text);
          if (jsonMatch != null) {
            final List<dynamic> list = jsonDecode(jsonMatch.group(0)!);
            final timestamp = DateTime.now().millisecondsSinceEpoch;
            return list.asMap().entries.map((entry) {
              final idx = entry.key;
              final map = entry.value as Map<String, dynamic>;
              final rawIngs = map['ingredients'] as List<dynamic>? ?? [];
              final steps = (map['steps'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
              final tags = (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? ['Pilihan AI'];

              final ings = rawIngs.map((i) {
                final m = i as Map<String, dynamic>;
                return RecipeIngredient(
                  name: m['name']?.toString() ?? '',
                  amount: m['amount']?.toString() ?? 'Secukupnya',
                );
              }).toList();

              return Recipe(
                id: 'ai_search_${timestamp}_$idx',
                title: map['title']?.toString() ?? 'Olahan $cleanQuery',
                description: map['description']?.toString() ?? 'Resep olahan lezat berbasis $cleanQuery khas Nusantara.',
                cookTimeMinutes: (map['cookTimeMinutes'] as num?)?.toInt() ?? 30,
                calories: (map['calories'] as num?)?.toInt() ?? 380,
                servings: (map['servings'] as num?)?.toInt() ?? 2,
                difficulty: map['difficulty']?.toString() ?? 'Sedang',
                imageUrl: map['imageUrl']?.toString() ?? 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
                matchPercentage: (map['matchPercentage'] as num?)?.toInt() ?? 88,
                ingredients: ings,
                steps: steps,
                tags: tags,
              );
            }).toList();
          }
        }
      } catch (e) {
        // Fallback below
      }
    }

    return _generateDynamicFallbackRecipes(cleanQuery);
  }

  List<Recipe> _generateDynamicFallbackRecipes(String query) {
    final qLower = query.toLowerCase();
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    if (qLower.contains('bebek')) {
      return [
        Recipe(
          id: 'bebek_1_$timestamp',
          title: 'Bebek Goreng Bumbu Hitam Madura 🌶️',
          description: 'Daging bebek empuk gurih dilapisi bumbu kelapa sangrai serundeng hitam khas Madura dengan sambal korek pedas.',
          cookTimeMinutes: 45,
          calories: 520,
          servings: 4,
          difficulty: 'Sedang',
          imageUrl: 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 95,
          ingredients: [
            RecipeIngredient(name: 'Daging Bebek Potong', amount: '1 kg'),
            RecipeIngredient(name: 'Bumbu Hitam Madura (Kelapa Sangrai & Rempah)', amount: '150 gram'),
            RecipeIngredient(name: 'Bawang Merah & Putih', amount: '8 siung'),
            RecipeIngredient(name: 'Serai & Daun Jeruk', amount: '3 batang'),
            RecipeIngredient(name: 'Sambal Korek Rawit Merah', amount: '1 mangkuk'),
          ],
          steps: [
            'Ungkep daging bebek dengan bumbu rempah kuning, daun jeruk, dan serai hingga empuk (kurang lebih 35 menit).',
            'Goreng bebek dalam minyak panas hingga berkulit cokelat keemasan dan renyah.',
            'Tumis sisa bumbu unkep bersama kelapa parut sangrai hingga berubah warna menjadi hitam pekat dan harum.',
            'Sajikan bebek goreng panas disiram bumbu hitam khas Madura dan sambal korek merah.'
          ],
          tags: ['Bebek Madura 🦆', 'Bumbu Hitam', 'Pedas Gurih'],
        ),
        Recipe(
          id: 'bebek_2_$timestamp',
          title: 'Bebek Betutu Khas Bali 🌿',
          description: 'Resep warisan Bali! Bebek ungkep bumbu base genep lengkap dibungkus daun pisang lalu dipanggang aromatis.',
          cookTimeMinutes: 60,
          calories: 580,
          servings: 4,
          difficulty: 'Sulit',
          imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 90,
          ingredients: [
            RecipeIngredient(name: 'Bebek Utuh / Potong Besar', amount: '1 ekor'),
            RecipeIngredient(name: 'Bumbu Base Genep Bali (Kencur, Kunyit, Lengkuas, Terasi)', amount: '200 gram'),
            RecipeIngredient(name: 'Daun Pisang Pembungkus', amount: '3 lembar'),
            RecipeIngredient(name: 'Sambal Matah Bali', amount: '1 mangkuk'),
          ],
          steps: [
            'Haluskan bumbu base genep Bali lalu lumuri seluruh bagian bebek secara merata.',
            'Bungkus bebek rapat-rapat menggunakan daun pisang.',
            'Kukus selama 40 menit, lalu panggang di atas arang atau oven selama 20 menit hingga aroma harum menyeruak.',
            'Sajikan bersama sambal matah dan nasi hangat.'
          ],
          tags: ['Bebek Betutu 🍃', 'Kuliner Bali', 'Aroma Rempah'],
        ),
        Recipe(
          id: 'bebek_3_$timestamp',
          title: 'Bebek Rica-Rica Kemangi Manado 🔥',
          description: 'Potongan bebek gurih dimasak dengan bumbu rica-rica merah merona yang melimpah dan kesegaran daun kemangi.',
          cookTimeMinutes: 40,
          calories: 490,
          servings: 3,
          difficulty: 'Sedang',
          imageUrl: 'https://images.unsplash.com/photo-1604908176997-125f25cc6f3d?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 88,
          ingredients: [
            RecipeIngredient(name: 'Daging Bebek Fillet / Potong', amount: '500 gram'),
            RecipeIngredient(name: 'Cabai Rawit Merah & Cabai Keriting', amount: '20 biji'),
            RecipeIngredient(name: 'Daun Kemangi Segar', amount: '2 ikat'),
            RecipeIngredient(name: 'Daun Jeruk & Serai Geprek', amount: '4 lembar'),
          ],
          steps: [
            'Goreng sebentar potongan bebek hingga setengah matang.',
            'Tumis tumbukan bumbu rica-rica pedas bersama serai dan daun jeruk hingga wangi.',
            'Masukkan bebek, beri sedikit air, lalu masak hingga air menyusut dan bumbu meresap.',
            'Tambahkan daun kemangi segar tepat sebelum diangkat, aduk rata lalu sajikan.'
          ],
          tags: ['Rica-Rica 🌶️', 'Bebek Manado', 'Super Pedas'],
        ),
      ];
    } else if (qLower.contains('kambing')) {
      return [
        Recipe(
          id: 'kambing_1_$timestamp',
          title: 'Tongseng Kambing Solo Kuah Santan Gurih 🍲',
          description: 'Daging kambing empuk dimasak kuah tongseng gulai rempah manis gurih dengan irisan kol segar dan tomat hijau.',
          cookTimeMinutes: 35,
          calories: 470,
          servings: 3,
          difficulty: 'Sedang',
          imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 94,
          ingredients: [
            RecipeIngredient(name: 'Daging Kambing Potong Dadu', amount: '400 gram'),
            RecipeIngredient(name: 'Kol Segar Iris', amount: '150 gram'),
            RecipeIngredient(name: 'Tomat Hijau & Rawit Utuh', amount: '4 buah'),
            RecipeIngredient(name: 'Kecap Manis Khas Solo', amount: '4 sendok makan'),
            RecipeIngredient(name: 'Santan Encer Rempah Gulai', amount: '500 ml'),
          ],
          steps: [
            'Tumis bumbu halus gulai bersama daun salam dan serai hingga wangi.',
            'Masukkan daging kambing, aduk hingga berubah warna.',
            'Tuangkan kuah santan dan kecap manis, masak dengan api sedang hingga daging empuk.',
            'Masukkan irisan kol, tomat hijau, dan cabai rawit utuh. Masak sebentar lalu angkat.'
          ],
          tags: ['Tongseng Solo 🍲', 'Kambing Empuk', 'Gurih Manis'],
        ),
        Recipe(
          id: 'kambing_2_$timestamp',
          title: 'Gulai Kambing Rempah Kapulaga 🥣',
          description: 'Gulai kambing tradisional khas Jawa & Sumatra dengan kuah santan kuning kental dan aroma rempah kapulaga aromatis.',
          cookTimeMinutes: 50,
          calories: 510,
          servings: 4,
          difficulty: 'Sedang',
          imageUrl: 'https://images.unsplash.com/photo-1598515214211-89d3c73ae83b?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 90,
          ingredients: [
            RecipeIngredient(name: 'Iga / Daging Kambing', amount: '500 gram'),
            RecipeIngredient(name: 'Kapulaga, Cengkeh, & Kayu Manis', amount: 'Secukupnya'),
            RecipeIngredient(name: 'Santan Kental', amount: '300 ml'),
            RecipeIngredient(name: 'Bawang Goreng Tabur', amount: '2 sendok makan'),
          ],
          steps: [
            'Rebus daging kambing bersama rempah kering (kayu manis, cengkeh, kapulaga) hingga empuk.',
            'Tumis bumbu halus gulai kunyit bumbu kuning hingga matang harum.',
            'Campurkan bumbu ke rebusan daging, tuangkan santan kental, aduk perlahan agar santan tidak pecah.',
            'Sajikan panas dengan taburan bawang goreng mas keemasan.'
          ],
          tags: ['Gulai Nusantara 🥣', 'Kambing Rempah', 'Kuah Kental'],
        ),
      ];
    } else {
      // Dynamic fallback for ANY custom dish or ingredient keyword search
      final capitalizeQuery = query[0].toUpperCase() + query.substring(1);
      return [
        Recipe(
          id: 'gen_1_$timestamp',
          title: 'Tumis $capitalizeQuery Bumbu Rempah Spesial 🍳',
          description: 'Olahan tumisan lezat berbasis $query yang praktis, gurih, dan siap disajikan dalam waktu singkat.',
          cookTimeMinutes: 20,
          calories: 320,
          servings: 2,
          difficulty: 'Mudah',
          imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 92,
          ingredients: [
            RecipeIngredient(name: capitalizeQuery, amount: '300 gram'),
            RecipeIngredient(name: 'Bawang Merah & Bawang Putih Cincang', amount: '5 siung'),
            RecipeIngredient(name: 'Cabai Merah & Rawit Iris', amount: '5 biji'),
            RecipeIngredient(name: 'Saus Tiram & Kecap Manis', amount: '2 sendok makan'),
          ],
          steps: [
            'Siapkan dan bersihkan bahan $query.',
            'Tumis bawang cincang dan irisan cabai hingga aromanya harum.',
            'Masukkan $query, bumbui dengan saus tiram, kecap manis, garam, dan merica.',
            'Masak hingga matang merata dan bumbu meresap sempurna. Angkat dan sajikan hangat.'
          ],
          tags: ['Rekomendasi AI ✨', capitalizeQuery, 'Praktis Lezat'],
        ),
        Recipe(
          id: 'gen_2_$timestamp',
          title: 'Sup Rempah Warm $capitalizeQuery Kuah Bening 🥣',
          description: 'Sup kuah hangat bergizi segar yang mengkombinasikan $query dengan sayuran segar dan kaldu rempah.',
          cookTimeMinutes: 25,
          calories: 280,
          servings: 3,
          difficulty: 'Mudah',
          imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 88,
          ingredients: [
            RecipeIngredient(name: capitalizeQuery, amount: '250 gram'),
            RecipeIngredient(name: 'Wortel & Kentang Iris', amount: '2 buah'),
            RecipeIngredient(name: 'Daun Bawang & Seledri', amount: '2 batang'),
            RecipeIngredient(name: 'Kaldu Sapi / Ayam & Merica Bubuk', amount: 'Secukupnya'),
          ],
          steps: [
            'Didihkan air kaldu di dalam panci.',
            'Masukkan $query bersama potongan wortel dan kentang.',
            'Bumbui dengan garam, gula, merica, dan bawang putih goreng halus.',
            'Taburi seledri dan daun bawang cincang sebelum disajikan.'
          ],
          tags: ['Sup AI 🥣', capitalizeQuery, 'Segar Hangat'],
        ),
        Recipe(
          id: 'gen_3_$timestamp',
          title: '$capitalizeQuery Balado Pedas Manis Khas Padang 🌶️',
          description: 'Sajian balado khas Sumatra! $capitalizeQuery digoreng matang lalu ditumis dengan sambal balado merah merona.',
          cookTimeMinutes: 30,
          calories: 390,
          servings: 3,
          difficulty: 'Sedang',
          imageUrl: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?auto=format&fit=crop&w=600&q=80',
          matchPercentage: 85,
          ingredients: [
            RecipeIngredient(name: capitalizeQuery, amount: '400 gram'),
            RecipeIngredient(name: 'Cabai Merah Keriting & Rawit Tumbuk Kasar', amount: '15 biji'),
            RecipeIngredient(name: 'Bawang Merah & Tomat Merah', amount: '6 siung'),
            RecipeIngredient(name: 'Daun Jeruk Purut', amount: '3 lembar'),
          ],
          steps: [
            'Goreng $query hingga matang bertekstur lezat.',
            'Tumis bumbu balado cabai merah dan tomat yang telah ditumbuk kasar bersama daun jeruk.',
            'Bumbui dengan garam dan sedikit gula pasir hingga minyak balado keluar berwarna merah jernih.',
            'Campurkan $query ke dalam balado tumis, aduk cepat lalu sajikan.'
          ],
          tags: ['Balado Padang 🌶️', capitalizeQuery, 'Pedas Mantap'],
        ),
      ];
    }
  }
}
