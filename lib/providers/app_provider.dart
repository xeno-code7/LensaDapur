import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';
import '../models/recipe.dart';
import '../models/waste_stats.dart';
import '../models/waste_log.dart';
import '../services/inventory_service.dart';
import '../services/shopping_service.dart';
import '../services/auth_service.dart';
import '../services/gemini_service.dart';
import '../services/notification_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}

class ShoppingItem {
  final String id;
  final String name;
  final String amount;
  bool isBought;

  ShoppingItem({
    required this.id,
    required this.name,
    required this.amount,
    this.isBought = false,
  });

  Map<String, dynamic> toFirestore(String userId) {
    return {
      'userId': userId,
      'name': name,
      'amount': amount,
      'isBought': isBought,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory ShoppingItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return ShoppingItem(
      id: doc.id,
      name: data['name'] ?? '',
      amount: data['amount'] ?? '',
      isBought: data['isBought'] ?? false,
    );
  }
}

class AppProvider with ChangeNotifier {
  final InventoryService _inventoryService = InventoryService();
  final ShoppingService _shoppingService = ShoppingService();
  StreamSubscription<List<FoodItem>>? _inventorySubscription;
  StreamSubscription<List<ShoppingItem>>? _shoppingSubscription;

  // Gemini API Key — read from .env or set via Settings screen
  String _customGeminiApiKey = '';

  String get geminiApiKey {
    try {
      final envKey = dotenv.env['GEMINI_API_KEY'];
      if (envKey != null && envKey.isNotEmpty) return envKey;
    } catch (_) {}
    return _customGeminiApiKey;
  }

  set geminiApiKey(String val) {
    _customGeminiApiKey = val;
    notifyListeners();
  }

  // Clarifai API Key — read from .env or set via Settings screen
  String _customClarifaiApiKey = '';

  String get clarifaiApiKey {
    try {
      final envKey = dotenv.env['CLARIFAI_API_KEY'];
      if (envKey != null && envKey.isNotEmpty) return envKey;
    } catch (_) {}
    return _customClarifaiApiKey;
  }

  set clarifaiApiKey(String val) {
    _customClarifaiApiKey = val;
    notifyListeners();
  }

  // Inventory Items (Empty by default for new accounts, synced via Firestore)
  List<FoodItem> _inventory = [];

  // Shopping List (Empty by default for new accounts, synced via Firestore)
  List<ShoppingItem> _shoppingList = [];

  // Saved/Bookmarked Recipe IDs
  final Set<String> _savedRecipeIds = {};

  // Loading state for AI infinite recipe scroll
  bool _isLoadingMoreRecipes = false;
  bool get isLoadingMoreRecipes => _isLoadingMoreRecipes;

  int _recipeSetBatchIndex = 0;

  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _userDocSubscription;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _wasteLogsSubscription;
  bool _hasSeededDefaultData = false;

  AppProvider() {
    _initFirebaseStreams();
  }

  void _initFirebaseStreams() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        // Reset state for new logged in session
        _inventory = [];
        _shoppingList = [];
        _wasteStats = WasteStats(
          moneySavedRupiah: 0,
          foodSavedKg: 0,
          co2SavedKg: 0,
          streakDays: 1,
          rescuedItemsCount: 0,
        );
        _wasteLogs.clear();
        _isProMember = false;

        // Inventory Stream (Reads real items from Cloud Firestore)
        _inventorySubscription?.cancel();
        _inventorySubscription = _inventoryService.getInventoryStream(user.uid).listen((firestoreItems) {
          _inventory = firestoreItems;
          NotificationService().checkAndNotifyExpiringItems(_inventory, warningDaysThreshold: _expiryWarningDays);
          notifyListeners();
        });

        // Shopping List Stream
        _shoppingSubscription?.cancel();
        _shoppingSubscription = _shoppingService.getShoppingListStream(user.uid).listen((firestoreList) {
          _shoppingList = firestoreList;
          notifyListeners();
        });

        // User Doc & WasteStats Listener
        _userDocSubscription?.cancel();
        _userDocSubscription = FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots().listen((docSnap) {
          if (docSnap.exists && docSnap.data() != null) {
            final data = docSnap.data()!;
            if (data['wasteStats'] != null) {
              _wasteStats = WasteStats.fromMap(Map<String, dynamic>.from(data['wasteStats']));
            } else {
              _wasteStats = WasteStats(
                moneySavedRupiah: 0,
                foodSavedKg: 0,
                co2SavedKg: 0,
                streakDays: 1,
                rescuedItemsCount: 0,
              );
            }
            _isProMember = data['isProMember'] == true;
            if (data['proExpiryDate'] != null) {
              _proExpiryDate = DateTime.tryParse(data['proExpiryDate'].toString());
            } else if (_isProMember && _proExpiryDate == null) {
              _proExpiryDate = DateTime.now().add(const Duration(days: 30));
            }
            _isAutoRenew = data['isAutoRenew'] != false;
            _checkProSubscriptionStatus();
          } else {
            _wasteStats = WasteStats(
              moneySavedRupiah: 0,
              foodSavedKg: 0,
              co2SavedKg: 0,
              streakDays: 1,
              rescuedItemsCount: 0,
            );
            _isProMember = false;
            _proExpiryDate = null;
            _isAutoRenew = true;
          }
          notifyListeners();
        });

        // WasteLogs Stream
        _wasteLogsSubscription?.cancel();
        _wasteLogsSubscription = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('wasteLogs')
            .orderBy('date', descending: true)
            .snapshots()
            .listen((snap) {
          _wasteLogs.clear();
          if (snap.docs.isNotEmpty) {
            _wasteLogs.addAll(snap.docs.map((d) => WasteLog.fromFirestore(d)));
          }
          notifyListeners();
        });
      } else {
        _inventory = [];
        _shoppingList = [];
        _wasteStats = WasteStats(
          moneySavedRupiah: 0,
          foodSavedKg: 0,
          co2SavedKg: 0,
          streakDays: 1,
          rescuedItemsCount: 0,
        );
        _wasteLogs.clear();
        _isProMember = false;
        _userDocSubscription?.cancel();
        _wasteLogsSubscription?.cancel();
        _inventorySubscription?.cancel();
        _shoppingSubscription?.cancel();
        notifyListeners();
      }
    });
  }

  Future<void> _seedDefaultInventory(String userId) async {
    final defaultSeedItems = [
      FoodItem(
        id: 'inv_1_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Daging Sapi Slice',
        category: 'Daging',
        quantity: 500,
        unit: 'gram',
        expireDate: DateTime.now().add(const Duration(days: 4)),
        location: StorageLocation.kulkas,
        imageUrl: 'https://images.unsplash.com/photo-1588168333986-5078d3ae3976?auto=format&fit=crop&w=400&q=80',
      ),
      FoodItem(
        id: 'inv_2_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Wortel Impor Segar',
        category: 'Sayur',
        quantity: 1,
        unit: 'kg',
        expireDate: DateTime.now().add(const Duration(days: 6)),
        location: StorageLocation.kulkas,
        imageUrl: 'https://images.unsplash.com/photo-1598170845058-12ef4a457c1a?auto=format&fit=crop&w=400&q=80',
      ),
      FoodItem(
        id: 'inv_3_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Susu UHT Full Cream',
        category: 'Susu & Olahan',
        quantity: 2,
        unit: 'liter',
        expireDate: DateTime.now().add(const Duration(days: 12)),
        location: StorageLocation.kulkas,
        imageUrl: 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=400&q=80',
      ),
      FoodItem(
        id: 'inv_4_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Dada Ayam Fillet',
        category: 'Daging',
        quantity: 1,
        unit: 'kg',
        expireDate: DateTime.now().add(const Duration(days: 14)),
        location: StorageLocation.freezer,
        imageUrl: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?auto=format&fit=crop&w=400&q=80',
      ),
      FoodItem(
        id: 'inv_5_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Roti Tawar Kupas',
        category: 'Bahan Segar',
        quantity: 1,
        unit: 'pack',
        expireDate: DateTime.now().add(const Duration(days: 2)),
        location: StorageLocation.pantry,
        imageUrl: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=400&q=80',
      ),
    ];

    for (var item in defaultSeedItems) {
      await _inventoryService.addFoodItem(userId, item);
    }
  }

  // Refresh ONLY synchronizes database inventory without changing current recipe list!
  Future<void> refreshData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final items = await _inventoryService.getInventoryStream(user.uid).first;
        _inventory = items;
        final shopList = await _shoppingService.getShoppingListStream(user.uid).first;
        _shoppingList = shopList;
        notifyListeners();
      } catch (e) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _inventorySubscription?.cancel();
    _shoppingSubscription?.cancel();
    _userDocSubscription?.cancel();
    _wasteLogsSubscription?.cancel();
    super.dispose();
  }

  // 5 Diverse Nusantara Recipe Pools for Dynamic AI Refresh
  final List<List<Recipe>> _recipePools = [
    // Pool 1: Tumisan & Sop Bening
    [
      Recipe(
        id: 'r1',
        title: 'Tumis Daging Sapi Bayam Bumbu Nusantara',
        description: 'Olahan daging sapi slice empuk dengan tumisan bayam segar bumbu bawang gurih khas Jawa.',
        cookTimeMinutes: 15,
        difficulty: 'Mudah',
        matchPercentage: 100,
        calories: 340,
        servings: 2,
        imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Daging Sapi Slice', amount: '250 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bayam Segar', amount: '1 ikat', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bawang Putih & Merah', amount: '4 siung', isAvailableInInventory: true),
          RecipeIngredient(name: 'Saus Tiram / Kecap Manis', amount: '2 sdm', isAvailableInInventory: true),
        ],
        steps: [
          'Iris tipis daging sapi slice dan marinasi dengan saus tiram & kecap manis selama 5 menit.',
          'Tumis bawang merah & bawang putih cincang hingga harum khas tumisan Nusantara.',
          'Masukkan daging sapi, masak hingga berubah warna dan empuk.',
          'Tambahkan bayam segar, aduk cepat selama 2 menit lalu angkat dan sajikan hangat.',
        ],
        tags: ['Masakan Nusantara 🇮🇩', '100% Bahan Tersedia', 'Tinggi Protein'],
      ),
      Recipe(
        id: 'r2',
        title: 'Sop Ayam Bening Bumbu Rempah & Wortel',
        description: 'Sup bening hangat menenangkan bumbu kaldu rempah asli Indonesia dengan potongan wortel manis.',
        cookTimeMinutes: 25,
        difficulty: 'Sedang',
        matchPercentage: 75,
        calories: 280,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Ayam Fillet Dada', amount: '300 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Wortel Impor / Lokal', amount: '2 pcs', isAvailableInInventory: true),
          RecipeIngredient(name: 'Susu UHT / Santan Encer', amount: '250 ml', isAvailableInInventory: true),
          RecipeIngredient(name: 'Keju Mozzarella / Olahan', amount: '100 gram', isAvailableInInventory: false),
          RecipeIngredient(name: 'Bawang Goreng & Seledri', amount: 'secukupnya', isAvailableInInventory: false),
        ],
        steps: [
          'Rebus daging ayam fillet bersama pala dan kapulaga hingga kaldu bening harum.',
          'Potong dadu wortel dan ayam yang sudah empuk.',
          'Tuangkan susu UHT / santan encer untuk gurih alami khas sop rumahan.',
          'Taburi bawang goreng dan seledri sebelum dihidangkan.',
        ],
        tags: ['Kuliner Rumahan 🍲', 'Perlu Beli Bahan 🛒', 'Hangat & Sehat'],
      ),
      Recipe(
        id: 'r3',
        title: 'Dadar Telur Kampung Bayam Pedas Gurih',
        description: 'Sarapan praktis khas Warteg tinggi gizi gabungan telur kampung, cabai, dan bayam segar.',
        cookTimeMinutes: 10,
        difficulty: 'Sangat Mudah',
        matchPercentage: 100,
        calories: 210,
        servings: 1,
        imageUrl: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Telur Ayam Kampung', amount: '2 butir', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bayam Segar', amount: '1/2 ikat', isAvailableInInventory: true),
          RecipeIngredient(name: 'Garam, Merica & Cabai', amount: 'secukupnya', isAvailableInInventory: true),
        ],
        steps: [
          'Kocok telur kampung bersama iris cabai, garam, dan merica.',
          'Cincang halus bayam segar dan campur ke dalam kocokan telur.',
          'Dadar di wajan dengan minyak panas sedang hingga warna kuning keemasan.',
        ],
        tags: ['Sarapan Nusantara 🍳', 'Praktis 10 Menit', '100% Bahan Tersedia'],
      ),
    ],

    // Pool 2: Soto & Rendang
    [
      Recipe(
        id: 'r_p2_1',
        title: 'Soto Ayam Lamongan Kuah Koya Gurih',
        description: 'Soto ayam khas Jawa Timur dengan kuah kuning kaya rempah khas koya gurih renyah.',
        cookTimeMinutes: 30,
        difficulty: 'Sedang',
        matchPercentage: 85,
        calories: 360,
        servings: 4,
        imageUrl: 'https://images.unsplash.com/photo-1541832676-9b763b0239ab?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Ayam Fillet Dada', amount: '400 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Telur Ayam Kampung', amount: '2 butir', isAvailableInInventory: true),
          RecipeIngredient(name: 'Kunyit & Bawang Putih', amount: 'secukupnya', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bihun & Taoge', amount: '100 gram', isAvailableInInventory: false),
        ],
        steps: [
          'Rebus dada ayam bersama bumbu soto kuning hingga empuk dan suwir-suwir.',
          'Haluskan kerupuk udang dan bawang putih goreng untuk taburan koya.',
          'Tata bihun, taoge, dan suwiran ayam lalu siram kuah soto panas.',
        ],
        tags: ['Soto Nusantara 🍲', 'Khas Lamongan', 'Koya Gurih'],
      ),
      Recipe(
        id: 'r_p2_2',
        title: 'Rendang Daging Sapi Bumbu Minang',
        description: 'Daging sapi olahan santan rempah kaya rasa rempah khas Padang Sumatra Barat.',
        cookTimeMinutes: 45,
        difficulty: 'Spesial',
        matchPercentage: 60,
        calories: 480,
        servings: 5,
        imageUrl: 'https://images.unsplash.com/photo-1604382354936-07c5d9983bd3?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Daging Sapi Slice', amount: '500 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Santan Kental', amount: '500 ml', isAvailableInInventory: false),
          RecipeIngredient(name: 'Cabai & Lengkuas', amount: 'secukupnya', isAvailableInInventory: true),
        ],
        steps: [
          'Ungkep daging sapi bersama bumbu minang dan santan encer.',
          'Aduk perlahan hingga santan berminyak kecokelatan kental menjadi rendang.',
        ],
        tags: ['Kuliner Padang 🍛', 'Rendang Sapi', 'Menu Utama'],
      ),
      Recipe(
        id: 'r_p2_3',
        title: 'Sayur Bening Bayam Jagung Manis',
        description: 'Menu sayur bening sehat segar dengan potongan jagung manis dan temu kunci.',
        cookTimeMinutes: 12,
        difficulty: 'Sangat Mudah',
        matchPercentage: 90,
        calories: 140,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Bayam Segar', amount: '1 ikat', isAvailableInInventory: true),
          RecipeIngredient(name: 'Jagung Manis', amount: '1 buah', isAvailableInInventory: false),
          RecipeIngredient(name: 'Bawang Merah & Temu Kunci', amount: 'secukupnya', isAvailableInInventory: true),
        ],
        steps: [
          'Didihkan air bersama irisan bawang merah dan temu kunci.',
          'Rebus potongan jagung manis hingga empuk.',
          'Masukkan bayam segar, masak 2 menit lalu matikan api.',
        ],
        tags: ['Sayur Segar 🥗', 'Sehat Sehari-hari', 'Segar Dingin'],
      ),
    ],

    // Pool 3: Ayam Serundeng & Gado-Gado
    [
      Recipe(
        id: 'r_p3_1',
        title: 'Ayam Goreng Lengkuas Gurih Serundeng',
        description: 'Ayam ungkep bumbu kuning lengkuas khas Sunda dengan taburan serundeng renyah wangi.',
        cookTimeMinutes: 30,
        difficulty: 'Sedang',
        matchPercentage: 80,
        calories: 410,
        servings: 4,
        imageUrl: 'https://images.unsplash.com/photo-1626082927389-6cd097cdc6ec?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Ayam Fillet Dada', amount: '500 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bawang Putih & Kunyit', amount: 'secukupnya', isAvailableInInventory: true),
          RecipeIngredient(name: 'Parutan Lengkuas', amount: '150 gram', isAvailableInInventory: false),
          RecipeIngredient(name: 'Daun Salam & Serai', amount: '2 lembar', isAvailableInInventory: false),
        ],
        steps: [
          'Haluskan bumbu kuning dan tumis bersama daun salam, serai, & parutan lengkuas.',
          'Ungkep daging ayam hingga air menyusut dan bumbu meresap sempurna.',
          'Goreng ayam hingga warna cokelat keemasan.',
          'Goreng sisa parutan lengkuas hingga renyah lalu taburkan di atas ayam.',
        ],
        tags: ['Ungkep Nusantara 🍗', 'Ayam Lengkuas', 'Favorit Keluarga'],
      ),
      Recipe(
        id: 'r_p3_2',
        title: 'Gado-Gado Siram Bumbu Kacang Jawa',
        description: 'Salad sayuran rebus khas Jawa disiram bumbu kacang tanah halus gurih manis.',
        cookTimeMinutes: 20,
        difficulty: 'Mudah',
        matchPercentage: 75,
        calories: 310,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Telur Ayam Kampung', amount: '2 butir', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bayam & Kentang', amount: '1 ikat', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bumbu Kacang Tanah', amount: '200 gram', isAvailableInInventory: false),
        ],
        steps: [
          'Rebus bayam, kentang dadu, dan telur ayam hingga matang.',
          'Seduh bumbu kacang dengan air hangat hingga kental.',
          'Tata sayuran dan rebusan telur di piring lalu siram bumbu kacang lezat.',
        ],
        tags: ['Kuliner Jawa 🥗', 'Gado-Gado', 'Bumbu Kacang'],
      ),
    ],

    // Pool 4: Rawon & Balado
    [
      Recipe(
        id: 'r_p4_1',
        title: 'Rawon Daging Sapi Bumbu Kluwek Jawa',
        description: 'Sup daging sapi kuah hitam kluwek kaya rempah legendaris dari Jawa Timur.',
        cookTimeMinutes: 40,
        difficulty: 'Spesial',
        matchPercentage: 70,
        calories: 420,
        servings: 4,
        imageUrl: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Daging Sapi Slice', amount: '400 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Bumbu Kluwek Hitam', amount: '3 buah', isAvailableInInventory: false),
          RecipeIngredient(name: 'Taoge Pendek & Sambal', amount: 'secukupnya', isAvailableInInventory: false),
        ],
        steps: [
          'Tumis bumbu halus kluwek hitam bersama daun jeruk dan serai.',
          'Rebus daging sapi hingga empuk dan kuah hitam pekat berkaldu.',
          'Sajikan hangat dengan taoge pendek dan sambal terasi.',
        ],
        tags: ['Kuliner Jatim 🍲', 'Rawon Sapi', 'Legendaris'],
      ),
      Recipe(
        id: 'r_p4_2',
        title: 'Sambal Goreng Ati Ampela Balado',
        description: 'Lauk pedas manis balado cabai merah bumbu rempah kelapa.',
        cookTimeMinutes: 20,
        difficulty: 'Sedang',
        matchPercentage: 65,
        calories: 330,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Kentang Dadu', amount: '2 pcs', isAvailableInInventory: true),
          RecipeIngredient(name: 'Cabai Merah & Bawang', amount: 'secukupnya', isAvailableInInventory: true),
          RecipeIngredient(name: 'Ati Ampela Ayam', amount: '250 gram', isAvailableInInventory: false),
        ],
        steps: [
          'Goreng kentang dadu hingga berkulit emas.',
          'Tumis bumbu balado merah hingga wangi lalu campurkan kentang dan ati ampela.',
        ],
        tags: ['Balado Pedas 🌶️', 'Sambal Goreng', 'Menu Lauk'],
      ),
    ],

    // Pool 5: Sop Buntut & Pepes
    [
      Recipe(
        id: 'r_p5_1',
        title: 'Sop Buntut Sapi Kuah Rempah Wangi',
        description: 'Sup buntut sapi empuk dengan kuah bening rempah pala dan cengkeh khas Indonesia.',
        cookTimeMinutes: 50,
        difficulty: 'Spesial',
        matchPercentage: 60,
        calories: 510,
        servings: 4,
        imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Daging Sapi / Buntut', amount: '500 gram', isAvailableInInventory: true),
          RecipeIngredient(name: 'Wortel & Kentang', amount: '2 pcs', isAvailableInInventory: true),
          RecipeIngredient(name: 'Pala, Kayu Manis & Cengkeh', amount: 'secukupnya', isAvailableInInventory: false),
        ],
        steps: [
          'Presto atau rebus buntut sapi hingga empuk bersama bumbu rempah bening.',
          'Masukkan wortel dan kentang dadu, masak hingga matang.',
        ],
        tags: ['Sop Rempah 🍲', 'Kuliner Mewah', 'Sop Buntut'],
      ),
      Recipe(
        id: 'r_p5_2',
        title: 'Pepes Tahu Kemangi Kukus Harum',
        description: 'Tahu hancur bumbu kuning dibungkus daun pisang dan dikukus harum aroma kemangi.',
        cookTimeMinutes: 20,
        difficulty: 'Mudah',
        matchPercentage: 80,
        calories: 190,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Tahu Putih Segar', amount: '1 papan', isAvailableInInventory: true),
          RecipeIngredient(name: 'Daun Kemangi & Cabai', amount: '1 ikat', isAvailableInInventory: false),
          RecipeIngredient(name: 'Telur Ayam Kampung', amount: '1 butir', isAvailableInInventory: true),
        ],
        steps: [
          'Haluskan tahu putih dan campur dengan kocokan telur serta bumbu kuning.',
          'Bungkus dengan daun pisang, beri daun kemangi segar, lalu kukus 20 menit.',
        ],
        tags: ['Pepes Nusantara 🍃', 'Tahu Kemangi', 'Sehat Kukus'],
      ),
    ],
  ];

  static int get _dailyPoolIndex {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays;
    return dayOfYear % 5;
  }

  late List<Recipe> _activeRecipes = List.from(_recipePools[_dailyPoolIndex]);

  // Waste Stats (Starts at 0 for fresh testing)
  WasteStats _wasteStats = WasteStats(
    moneySavedRupiah: 0,
    foodSavedKg: 0,
    co2SavedKg: 0,
    streakDays: 1,
    rescuedItemsCount: 0,
  );

  // Dynamic Waste History Logs (Starts empty for fresh testing)
  final List<WasteLog> _wasteLogs = [];

  // AI Chat History
  final List<ChatMessage> _chatMessages = [
    ChatMessage(
      text: 'Halo! Saya Lensa Dapur AI (Powered by Google Gemini). Bingung masak sisa bahan di kulkas atau butuh bantuan resep?',
      isUser: false,
      timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
  ];

  // Recognized Scan Results
  final List<FoodItem> _scannedTempItems = [
    FoodItem(
      id: 'scan_1',
      name: 'Tomat Merah Segar',
      category: 'Sayur',
      quantity: 5,
      unit: 'pcs',
      expireDate: DateTime.now().add(const Duration(days: 5)),
      location: StorageLocation.kulkas,
      imageUrl: 'https://images.unsplash.com/photo-1592924357228-91a4daadcfea?auto=format&fit=crop&w=400&q=80',
    ),
    FoodItem(
      id: 'scan_2',
      name: 'Keju Cheddar Block',
      category: 'Susu & Olahan',
      quantity: 1,
      unit: 'pack',
      expireDate: DateTime.now().add(const Duration(days: 14)),
      location: StorageLocation.kulkas,
      imageUrl: 'https://images.unsplash.com/photo-1618160702438-9b02ab6515c9?auto=format&fit=crop&w=400&q=80',
    ),
  ];

  // Pro Subscription State & Limits
  bool _isProMember = false;
  DateTime? _proExpiryDate;
  bool _isAutoRenew = true;

  // Free Tier Limits
  static const int freeInventoryLimit = 15;
  static const int freeDailyChatLimit = 5;
  static const int freeDailySearchLimit = 4;

  // Usage Tracking
  int _dailyChatCount = 0;
  int _dailySearchCount = 0;
  DateTime _lastUsageDate = DateTime.now();

  bool get isProMember {
    _checkProSubscriptionStatus();
    return _isProMember;
  }
  DateTime? get proExpiryDate => _proExpiryDate;
  bool get isAutoRenew => _isAutoRenew;

  int get dailyChatCount => _dailyChatCount;
  int get dailySearchCount => _dailySearchCount;

  bool get canAddInventory => _isProMember || _inventory.length < freeInventoryLimit;
  bool get canSendAIChat {
    _resetDailyLimitsIfNeeded();
    return _isProMember || _dailyChatCount < freeDailyChatLimit;
  }
  bool get canSearchAIRecipe {
    _resetDailyLimitsIfNeeded();
    return _isProMember || _dailySearchCount < freeDailySearchLimit;
  }

  void _resetDailyLimitsIfNeeded() {
    final now = DateTime.now();
    if (now.day != _lastUsageDate.day || now.month != _lastUsageDate.month || now.year != _lastUsageDate.year) {
      _dailyChatCount = 0;
      _dailySearchCount = 0;
      _lastUsageDate = now;
    }
  }

  void _checkProSubscriptionStatus() {
    if (_isProMember && _proExpiryDate != null) {
      if (DateTime.now().isAfter(_proExpiryDate!)) {
        if (!_isAutoRenew) {
          // Subscription expired and auto-renew was cancelled by user
          _isProMember = false;
          _updateProStatusInFirestore(false, null, false);
        } else {
          // Extend subscription automatically for testing/renewal
          _proExpiryDate = DateTime.now().add(const Duration(days: 30));
          _updateProStatusInFirestore(true, _proExpiryDate, true);
        }
      }
    }
  }

  Future<void> upgradeToPro() async {
    await setProMemberStatus(true);
  }

  Future<void> setProMemberStatus(bool isPro, {int durationDays = 30}) async {
    _isProMember = isPro;
    _isAutoRenew = isPro;
    _proExpiryDate = isPro ? DateTime.now().add(Duration(days: durationDays)) : null;
    notifyListeners();

    await _updateProStatusInFirestore(_isProMember, _proExpiryDate, _isAutoRenew);
  }

  Future<void> cancelProAutoRenewal() async {
    _isAutoRenew = false;
    notifyListeners();

    await _updateProStatusInFirestore(_isProMember, _proExpiryDate, false);
  }

  Future<void> renewProSubscription({int durationDays = 30}) async {
    _isProMember = true;
    _isAutoRenew = true;
    _proExpiryDate = DateTime.now().add(Duration(days: durationDays));
    notifyListeners();

    await _updateProStatusInFirestore(true, _proExpiryDate, true);
  }

  Future<void> _updateProStatusInFirestore(bool isPro, DateTime? expiry, bool autoRenew) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'isProMember': isPro,
          'proExpiryDate': expiry?.toIso8601String(),
          'isAutoRenew': autoRenew,
        }, SetOptions(merge: true));
      } catch (_) {}
    }
  }

  // AI Search Recipe State
  bool _isSearchingAI = false;
  bool get isSearchingAI => _isSearchingAI;
  List<Recipe> _aiSearchResults = [];
  List<Recipe> get aiSearchResults => _aiSearchResults.map((r) => _matchRecipeWithInventory(r)).toList();
  String _activeSearchQuery = '';
  String get activeSearchQuery => _activeSearchQuery;

  // Getters
  List<FoodItem> get inventory => _inventory;
  List<Recipe> get recipes => _getRecipesWithDynamicMatch();
  WasteStats get wasteStats => _wasteStats;
  List<WasteLog> get wasteLogs => List.unmodifiable(_wasteLogs);
  List<ChatMessage> get chatMessages => _chatMessages;
  List<FoodItem> get scannedTempItems => _scannedTempItems;
  List<ShoppingItem> get shoppingList => _shoppingList;

  Future<void> searchRecipesWithAI(String query) async {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) {
      _activeSearchQuery = '';
      _aiSearchResults = [];
      _isSearchingAI = false;
      notifyListeners();
      return;
    }

    if (!canSearchAIRecipe) {
      // Free limit reached
      _isSearchingAI = false;
      notifyListeners();
      return;
    }

    if (_activeSearchQuery == clean && !_isSearchingAI) return;

    _activeSearchQuery = clean;
    _isSearchingAI = true;
    if (!_isProMember) {
      _dailySearchCount++;
    }
    notifyListeners();

    try {
      final gemini = GeminiService(apiKey: geminiApiKey);
      final inventoryNames = _inventory.map((e) => e.name).toList();
      final results = await gemini.searchOrGenerateRecipes(clean, inventoryNames);
      _aiSearchResults = results;
    } catch (e) {
      _aiSearchResults = [];
    } finally {
      _isSearchingAI = false;
      notifyListeners();
    }
  }

  void clearAISearch() {
    _activeSearchQuery = '';
    _aiSearchResults = [];
    _isSearchingAI = false;
    notifyListeners();
  }

  void recordFoodSaved({
    required String foodName,
    required String actionDesc,
    required double moneySaved,
    double weightKg = 0.35,
  }) {
    _wasteStats.moneySavedRupiah += moneySaved;
    _wasteStats.foodSavedKg = double.parse((_wasteStats.foodSavedKg + weightKg).toStringAsFixed(1));
    _wasteStats.co2SavedKg = double.parse((_wasteStats.co2SavedKg + (weightKg * 2.3)).toStringAsFixed(1));
    _wasteStats.rescuedItemsCount += 1;

    final newLog = WasteLog(
      id: 'w_${DateTime.now().millisecondsSinceEpoch}',
      foodName: foodName,
      actionDescription: actionDesc,
      moneySaved: moneySaved,
      date: DateTime.now(),
    );

    _wasteLogs.insert(0, newLog);

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'wasteStats': _wasteStats.toMap(),
      }, SetOptions(merge: true));

      FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('wasteLogs')
          .doc(newLog.id)
          .set(newLog.toFirestore());
    }

    notifyListeners();
  }

  void markInventoryItemAsUsed(String id) {
    final itemIndex = _inventory.indexWhere((item) => item.id == id);
    if (itemIndex != -1) {
      final item = _inventory[itemIndex];
      double estimatedVal = 20000.0;
      final nameLower = item.name.toLowerCase();
      if (nameLower.contains('daging') || nameLower.contains('ikan') || nameLower.contains('ayam') || nameLower.contains('beef')) {
        estimatedVal = 45000.0;
      } else if (nameLower.contains('susu') || nameLower.contains('keju') || nameLower.contains('butter')) {
        estimatedVal = 25000.0;
      } else if (nameLower.contains('sayur') || nameLower.contains('bayam') || nameLower.contains('wortel') || nameLower.contains('tomat')) {
        estimatedVal = 15000.0;
      }

      recordFoodSaved(
        foodName: item.name,
        actionDesc: 'Hari ini • Diselamatkan dari ${item.location.name.toUpperCase()}',
        moneySaved: estimatedVal,
        weightKg: 0.3,
      );
      removeFoodItem(id);
    }
  }

  List<Recipe> get savedRecipes => recipes.where((r) => _savedRecipeIds.contains(r.id)).toList();

  bool isRecipeSaved(String recipeId) => _savedRecipeIds.contains(recipeId);

  void toggleSaveRecipe(String recipeId) {
    if (_savedRecipeIds.contains(recipeId)) {
      _savedRecipeIds.remove(recipeId);
    } else {
      _savedRecipeIds.add(recipeId);
    }
    notifyListeners();
  }

  Recipe _matchRecipeWithInventory(Recipe recipe) {
    final inventoryNames = _inventory.map((i) => i.name.toLowerCase()).toList();
    int availableCount = 0;

    final updatedIngredients = recipe.ingredients.map((ing) {
      final ingNameClean = ing.name.toLowerCase();
      final isAvailable = inventoryNames.any((invName) =>
          invName.contains(ingNameClean) ||
          ingNameClean.contains(invName) ||
          _isKeyWordMatch(invName, ingNameClean));

      if (isAvailable) availableCount++;
      return RecipeIngredient(
        name: ing.name,
        amount: ing.amount,
        isAvailableInInventory: isAvailable,
      );
    }).toList();

    final matchPercent = (recipe.ingredients.isNotEmpty)
        ? ((availableCount / recipe.ingredients.length) * 100).round()
        : 100;

    return Recipe(
      id: recipe.id,
      title: recipe.title,
      description: recipe.description,
      cookTimeMinutes: recipe.cookTimeMinutes,
      difficulty: recipe.difficulty,
      matchPercentage: matchPercent,
      calories: recipe.calories,
      servings: recipe.servings,
      imageUrl: recipe.imageUrl,
      ingredients: updatedIngredients,
      steps: recipe.steps,
      tags: recipe.tags,
    );
  }

  // Dynamic Matching against real-time Inventory
  List<Recipe> _getRecipesWithDynamicMatch() {
    return _activeRecipes.map((recipe) => _matchRecipeWithInventory(recipe)).toList();
  }

  bool _isKeyWordMatch(String invName, String ingName) {
    final keywords = ['daging', 'ayam', 'bayam', 'telur', 'susu', 'wortel', 'tomat', 'keju', 'bawang', 'kentang', 'tahu', 'tempe'];
    for (var kw in keywords) {
      if (invName.contains(kw) && ingName.contains(kw)) return true;
    }
    return false;
  }

  // Regenerate / Refresh AI Recipe Pool to display brand new recommendations across 5 pools
  void regenerateRecipes() {
    _recipeSetBatchIndex = (_recipeSetBatchIndex + 1) % _recipePools.length;
    _activeRecipes = List.from(_recipePools[_recipeSetBatchIndex]);
    notifyListeners();
  }

  // Infinite Scroll / Load More Recipes via AI
  Future<void> loadMoreRecipes() async {
    if (_isLoadingMoreRecipes) return;

    _isLoadingMoreRecipes = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    final nextId = 'r_${_activeRecipes.length + 1}';
    final extraRecipes = [
      Recipe(
        id: nextId,
        title: 'Sayur Asem Jakarta Kuah Bening Segar',
        description: 'Sayuran asam gurih manis khas Betawi dengan jagung manis dan kacang tanah.',
        cookTimeMinutes: 20,
        difficulty: 'Mudah',
        matchPercentage: 70,
        calories: 180,
        servings: 4,
        imageUrl: 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Jagung Manis', amount: '1 buah', isAvailableInInventory: false),
          RecipeIngredient(name: 'Labu Siam', amount: '1 pcs', isAvailableInInventory: false),
          RecipeIngredient(name: 'Asam Jawa & Bumbu', amount: 'secukupnya', isAvailableInInventory: true),
        ],
        steps: [
          'Didihkan air lalu masukkan bumbu halus dan asam jawa.',
          'Masukkan jagung manis dan melinjo hingga setengah empuk.',
          'Tambahkan labu siam dan kacang panjang, masak hingga matang.',
        ],
        tags: ['Sayur Segar 🥗', 'Menu Sehat', 'Resep Betawi'],
      ),
      Recipe(
        id: '${nextId}_b',
        title: 'Tahu & Tempe Bacem Manis Gurih',
        description: 'Olahan khas Yogyakarta dengan air kelapa dan gula jawa legit meresap.',
        cookTimeMinutes: 25,
        difficulty: 'Mudah',
        matchPercentage: 85,
        calories: 230,
        servings: 3,
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=600&q=80',
        ingredients: [
          RecipeIngredient(name: 'Tahu Putih & Tempe', amount: '1 papan', isAvailableInInventory: true),
          RecipeIngredient(name: 'Gula Jawa & Air Kelapa', amount: '200 gram', isAvailableInInventory: false),
          RecipeIngredient(name: 'Ketumbar & Bawang', amount: 'secukupnya', isAvailableInInventory: true),
        ],
        steps: [
          'Rebus tahu & tempe bersama air kelapa, gula jawa, dan bumbu halus hingga air habis.',
          'Goreng sebentar dalam minyak panas hingga berwarna cokelat legit.',
        ],
        tags: ['Kuliner Jogja 🏺', 'Lauk Manis', 'Serba Tahu Tempe'],
      ),
    ];

    _activeRecipes.addAll(extraRecipes);
    _isLoadingMoreRecipes = false;
    notifyListeners();
  }

  List<FoodItem> get expiringSoonItems =>
      _inventory.where((item) => item.isExpiringSoon || item.isExpired).toList();

  List<FoodItem> getItemsByLocation(StorageLocation location) {
    return _inventory.where((item) => item.location == location).toList();
  }

  // Actions
  int _expiryWarningDays = 3; // Default 3 hari sebelum kadaluarsa
  int get expiryWarningDays => _expiryWarningDays;

  void setExpiryWarningDays(int days) {
    _expiryWarningDays = days;
    NotificationService().checkAndNotifyExpiringItems(_inventory, warningDaysThreshold: _expiryWarningDays);
    notifyListeners();
  }

  void addFoodItem(FoodItem item) {
    _inventory.insert(0, item);
    NotificationService().checkAndNotifyExpiringItems(_inventory, warningDaysThreshold: _expiryWarningDays);
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _inventoryService.addFoodItem(user.uid, item);
    }
  }

  void updateFoodItem(FoodItem updatedItem) {
    final index = _inventory.indexWhere((i) => i.id == updatedItem.id);
    if (index != -1) {
      _inventory[index] = updatedItem;
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _inventoryService.updateFoodItem(user.uid, updatedItem.id, updatedItem);
      }
    }
  }

  void removeFoodItem(String id) {
    _inventory.removeWhere((item) => item.id == id);
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _inventoryService.removeFoodItem(id);
    }
  }

  // Smart Quantity Deduction Engine: deducts exact amounts (e.g. 500 gram from 1000 gram)
  void deductRecipeIngredientsFromInventory(Recipe recipe) {
    int itemsDeducted = 0;
    List<String> deductedNames = [];

    for (var ing in recipe.ingredients) {
      final ingNameClean = ing.name.toLowerCase();
      final matchIndex = _inventory.indexWhere((inv) {
        final invNameClean = inv.name.toLowerCase();
        return invNameClean.contains(ingNameClean) ||
            ingNameClean.contains(invNameClean) ||
            _isKeyWordMatch(invNameClean, ingNameClean);
      });

      if (matchIndex != -1) {
        final existingItem = _inventory[matchIndex];
        itemsDeducted++;
        if (!deductedNames.contains(existingItem.name)) {
          deductedNames.add(existingItem.name);
        }
        final requiredAmount = _parseIngredientAmount(ing.amount);

        // Convert units if needed (kg to gram)
        double requiredQtyConverted = requiredAmount;
        if (ing.amount.toLowerCase().contains('kg') && existingItem.unit.toLowerCase().contains('gram')) {
          requiredQtyConverted = requiredAmount * 1000.0;
        } else if (ing.amount.toLowerCase().contains('gram') && existingItem.unit.toLowerCase().contains('kg')) {
          requiredQtyConverted = requiredAmount / 1000.0;
        }

        final remainingQty = existingItem.quantity - requiredQtyConverted;

        if (remainingQty > 0.05) {
          // Update item with remaining quantity in Firestore & Local
          final updatedItem = FoodItem(
            id: existingItem.id,
            name: existingItem.name,
            category: existingItem.category,
            quantity: double.parse(remainingQty.toStringAsFixed(1)),
            unit: existingItem.unit,
            expireDate: existingItem.expireDate,
            addedDate: existingItem.addedDate,
            location: existingItem.location,
            imageUrl: existingItem.imageUrl,
          );
          updateFoodItem(updatedItem);
        } else {
          // Ingredient completely used up -> remove from Firestore & Local
          removeFoodItem(existingItem.id);
        }
      }
    }

    if (itemsDeducted > 0) {
      recordFoodSaved(
        foodName: deductedNames.isNotEmpty ? deductedNames.join(', ') : recipe.title,
        actionDesc: 'Hari ini • Dimasak jadi ${recipe.title}',
        moneySaved: (itemsDeducted * 15000.0),
        weightKg: itemsDeducted * 0.35,
      );
    }
  }

  double _parseIngredientAmount(String amountStr) {
    final regExp = RegExp(r'(\d+(?:\.\d+)?)');
    final match = regExp.firstMatch(amountStr);
    if (match != null) {
      return double.tryParse(match.group(1)!) ?? 1.0;
    }
    return 1.0;
  }

  void addToShoppingList(String name, String amount) {
    final cleanName = name.trim().toLowerCase();
    // Prevent duplicate entries of the same item name in shopping list
    final exists = _shoppingList.any((i) => i.name.trim().toLowerCase() == cleanName);
    if (exists) return;

    final newItem = ShoppingItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      amount: amount,
    );
    _shoppingList.add(newItem);
    notifyListeners();

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _shoppingService.addShoppingItem(user.uid, name.trim(), amount);
    }
  }

  void toggleShoppingItem(int index) {
    if (index >= 0 && index < _shoppingList.length) {
      final item = _shoppingList[index];
      item.isBought = !item.isBought;
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _shoppingService.toggleShoppingItem(item.id, item.isBought);
      }
    }
  }

  void markShoppingItemAsBoughtAndMoveToInventory(int index) {
    if (index >= 0 && index < _shoppingList.length) {
      final shoppingItem = _shoppingList[index];
      final newFoodItem = FoodItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: shoppingItem.name,
        category: 'Bahan Segar',
        quantity: 1.0,
        unit: shoppingItem.amount.isNotEmpty ? shoppingItem.amount : 'pcs',
        expireDate: DateTime.now().add(const Duration(days: 5)),
        location: StorageLocation.kulkas,
        imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80',
      );

      // Add to inventory (Firestore + Local)
      addFoodItem(newFoodItem);

      // Remove from shopping list (Firestore + Local)
      removeShoppingItem(index);
    }
  }

  void convertAllShoppingItemsToInventory() {
    final List<ShoppingItem> copy = List.from(_shoppingList);
    for (var i = copy.length - 1; i >= 0; i--) {
      markShoppingItemAsBoughtAndMoveToInventory(i);
    }
  }

  void removeShoppingItem(int index) {
    if (index >= 0 && index < _shoppingList.length) {
      final item = _shoppingList[index];
      _shoppingList.removeAt(index);
      notifyListeners();

      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        _shoppingService.deleteShoppingItem(item.id);
      }
    }
  }

  // Buy Recipe Bundling Package: inserts ingredients to inventory & saves recipe to bookmarked collection!
  void buyRecipeBundlingPackage({
    required String packageName,
    required List<FoodItem> items,
    required String recipeId,
  }) {
    // 1. Add all items to inventory (Firestore + Local)
    for (var item in items) {
      addFoodItem(item);
    }

    // 2. Save recipe to bookmarked collection
    if (!_savedRecipeIds.contains(recipeId)) {
      _savedRecipeIds.add(recipeId);
    }

    notifyListeners();
  }

  void addMissingIngredientsToShopping(List<RecipeIngredient> missingItems) {
    for (var item in missingItems) {
      addToShoppingList(item.name, item.amount);
    }
  }

  void confirmScannedItems() {
    for (var item in _scannedTempItems) {
      addFoodItem(item);
    }
    _scannedTempItems.clear();
    notifyListeners();
  }

  void sendChatMessage(String text) {
    if (!canSendAIChat) return;
    if (!_isProMember) {
      _dailyChatCount++;
    }
    addChatMessage(text, isUser: true);
  }

  void addChatMessage(String text, {required bool isUser}) {
    _chatMessages.add(ChatMessage(
      text: text,
      isUser: isUser,
      timestamp: DateTime.now(),
    ));
    notifyListeners();
  }
}
