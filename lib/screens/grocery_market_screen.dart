import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'shopping_list_screen.dart';
import 'saved_recipes_screen.dart';

class GroceryMarketScreen extends StatefulWidget {
  const GroceryMarketScreen({super.key});

  @override
  State<GroceryMarketScreen> createState() => _GroceryMarketScreenState();
}

class _GroceryMarketScreenState extends State<GroceryMarketScreen> {
  String _selectedCategory = 'Semua';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Semua', 'icon': Icons.grid_view_rounded, 'color': AppColors.primary},
    {'label': 'Paket Bundling', 'icon': Icons.card_giftcard_rounded, 'color': Colors.orange},
    {'label': 'Sayur Segar', 'icon': Icons.eco_rounded, 'color': Colors.green},
    {'label': 'Daging & Ayam', 'icon': Icons.set_meal_rounded, 'color': Colors.red},
    {'label': 'Buah Segar', 'icon': Icons.apple_rounded, 'color': Colors.amber},
    {'label': 'Susu & Keju', 'icon': Icons.local_drink_rounded, 'color': Colors.blue},
    {'label': 'Bumbu Dapur', 'icon': Icons.local_fire_department_rounded, 'color': Colors.brown},
  ];

  final List<Map<String, dynamic>> _bundlingPackages = [
    {
      'id': 'bundle_1',
      'recipeId': 'r1',
      'title': 'Paket Beef Tumis Bayam Complete',
      'desc': 'Daging Sapi Slice (250g) + Bayam Segar (1 ikat) + Saus Tiram',
      'priceStr': 'Rp 48.500',
      'priceVal': 48500.0,
      'partner': 'Shopee Supermarket',
      'imgUrl': 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=400&q=80',
      'items': [
        FoodItem(
          id: 'bundle_item_1',
          name: 'Daging Sapi Slice',
          category: 'Daging & Ayam',
          quantity: 250,
          unit: 'gram',
          expireDate: DateTime.now().add(const Duration(days: 14)),
          location: StorageLocation.freezer,
          imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=400&q=80',
        ),
        FoodItem(
          id: 'bundle_item_2',
          name: 'Bayam Segar',
          category: 'Sayur Segar',
          quantity: 1,
          unit: 'ikat',
          expireDate: DateTime.now().add(const Duration(days: 5)),
          location: StorageLocation.kulkas,
          imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80',
        ),
      ],
    },
    {
      'id': 'bundle_2',
      'recipeId': 'r2',
      'title': 'Paket Sop Ayam Bening Complete',
      'desc': 'Ayam Fillet (300g) + Wortel (2 pcs) + Susu UHT (250ml)',
      'priceStr': 'Rp 52.000',
      'priceVal': 52000.0,
      'partner': 'Sayurbox',
      'imgUrl': 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=400&q=80',
      'items': [
        FoodItem(
          id: 'bundle_item_3',
          name: 'Ayam Fillet Dada',
          category: 'Daging & Ayam',
          quantity: 300,
          unit: 'gram',
          expireDate: DateTime.now().add(const Duration(days: 14)),
          location: StorageLocation.freezer,
          imageUrl: 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=400&q=80',
        ),
        FoodItem(
          id: 'bundle_item_4',
          name: 'Wortel Impor / Lokal',
          category: 'Sayur Segar',
          quantity: 2,
          unit: 'pcs',
          expireDate: DateTime.now().add(const Duration(days: 7)),
          location: StorageLocation.kulkas,
          imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80',
        ),
      ],
    },
    {
      'id': 'bundle_3',
      'recipeId': 'r_p2_1',
      'title': 'Paket Soto Ayam Lamongan Complete',
      'desc': 'Dada Ayam (400g) + Telur Kampung (2 butir) + Bumbu Soto',
      'priceStr': 'Rp 45.000',
      'priceVal': 45000.0,
      'partner': 'Astro Express',
      'imgUrl': 'https://images.unsplash.com/photo-1541832676-9b763b0239ab?auto=format&fit=crop&w=400&q=80',
      'items': [
        FoodItem(
          id: 'bundle_item_5',
          name: 'Ayam Fillet Dada',
          category: 'Daging & Ayam',
          quantity: 400,
          unit: 'gram',
          expireDate: DateTime.now().add(const Duration(days: 14)),
          location: StorageLocation.freezer,
          imageUrl: 'https://images.unsplash.com/photo-1541832676-9b763b0239ab?auto=format&fit=crop&w=400&q=80',
        ),
        FoodItem(
          id: 'bundle_item_6',
          name: 'Telur Ayam Kampung',
          category: 'Bahan Segar',
          quantity: 2,
          unit: 'butir',
          expireDate: DateTime.now().add(const Duration(days: 10)),
          location: StorageLocation.kulkas,
          imageUrl: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=400&q=80',
        ),
      ],
    },
  ];

  final List<Map<String, dynamic>> _singleProducts = [
    {'name': 'Daging Sapi Slice (250g)', 'category': 'Daging & Ayam', 'price': 'Rp 38.000', 'priceVal': 38000.0, 'img': 'https://images.unsplash.com/photo-1544025162-d76694265947?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Bayam Segar (1 ikat)', 'category': 'Sayur Segar', 'price': 'Rp 6.500', 'priceVal': 6500.0, 'img': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Ayam Fillet Dada (500g)', 'category': 'Daging & Ayam', 'price': 'Rp 32.000', 'priceVal': 32000.0, 'img': 'https://images.unsplash.com/photo-1547592166-23ac45744acd?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Telur Ayam Kampung (6 butir)', 'category': 'Bumbu Dapur', 'price': 'Rp 18.000', 'priceVal': 18000.0, 'img': 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Wortel Manis Segar (500g)', 'category': 'Sayur Segar', 'price': 'Rp 9.000', 'priceVal': 9000.0, 'img': 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Apel Malang Manis (1 kg)', 'category': 'Buah Segar', 'price': 'Rp 24.000', 'priceVal': 24000.0, 'img': 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=400&q=80'},
    {'name': 'Susu UHT Full Cream (1 L)', 'category': 'Susu & Keju', 'price': 'Rp 19.500', 'priceVal': 19500.0, 'img': 'https://images.unsplash.com/photo-1563636619-e9143da7973b?auto=format&fit=crop&w=400&q=80'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleBuyBundling(Map<String, dynamic> bundle) {
    final provider = Provider.of<AppProvider>(context, listen: false);
    final packageName = bundle['title'] as String;
    final items = bundle['items'] as List<FoodItem>;
    final recipeId = bundle['recipeId'] as String;

    provider.buyRecipeBundlingPackage(
      packageName: packageName,
      items: items,
      recipeId: recipeId,
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.fresh, size: 28),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Transaksi Paket Berhasil! 🎉',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Selamat! Pembelian "$packageName" telah diproses oleh Mitra.', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('✔️ Seluruh bahan otomatis masuk Inventaris Kulkas', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                  SizedBox(height: 4),
                  Text('✔️ Resep masakan otomatis tersimpan di Layar Favorit', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SavedRecipesScreen()),
              );
            },
            child: const Text('Lihat Resep Tersimpan', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final shoppingList = provider.shoppingList;

    // Filter Bundling Packages
    final filteredBundles = _bundlingPackages.where((bundle) {
      final matchesCat = _selectedCategory == 'Semua' || _selectedCategory == 'Paket Bundling';
      final matchesSearch = bundle['title'].toString().toLowerCase().contains(_searchQuery) ||
          bundle['desc'].toString().toLowerCase().contains(_searchQuery);
      return matchesCat && matchesSearch;
    }).toList();

    // Filter Single Products
    final filteredProducts = _singleProducts.where((prod) {
      final matchesCat = _selectedCategory == 'Semua' || prod['category'] == _selectedCategory;
      final matchesSearch = prod['name'].toString().toLowerCase().contains(_searchQuery);
      return matchesCat && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_rounded, color: AppColors.primary, size: 24),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pasar Segar & Mitra 🛒',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.shopping_cart_outlined, color: AppColors.primary, size: 26),
                if (shoppingList.isNotEmpty)
                  Positioned(
                    right: 0,
                    top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                      child: Text(
                        '${shoppingList.length}',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
              ],
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Bar Pasar Segar
            TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari bahan segar atau paket resep...',
                prefixIcon: const Icon(Icons.search_rounded, color: Colors.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                fillColor: Colors.white,
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),

            const SizedBox(height: 16),

            // Banner Integrasi Mitra (Shopee Supermarket, Sayurbox, Astro)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEE4D2D), Color(0xFFFF7337)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEE4D2D).withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Mitra Terverifikasi Lensa Dapur',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.flash_on_rounded, color: Colors.yellowAccent, size: 24),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Belanja Segar Instant 15-30 Menit 🚀',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Terhubung langsung dengan Shopee Supermarket, Sayurbox, & Astro.',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Interactive Category Filter Bar
            const Text(
              'Kategori Bahan Segar 🥕🥩',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat['label'];
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat['label']),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isSelected ? AppColors.primary : Colors.grey.shade300,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(cat['icon'], size: 16, color: isSelected ? Colors.white : cat['color']),
                          const SizedBox(width: 6),
                          Text(
                            cat['label'],
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Bundling Resep Segar Section
            if (filteredBundles.isNotEmpty) ...[
              const Text(
                'Paket Bundling Bahan Resep 📦',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Beli paket bundling: Bahan otomatis masuk Kulkas & Resep tersimpan di Favorit!',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredBundles.length,
                itemBuilder: (context, index) {
                  final bundle = filteredBundles[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.network(
                            bundle['imgUrl'],
                            width: 80,
                            height: 80,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(width: 80, height: 80, color: Colors.grey.shade300),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(bundle['partner'], style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFEE4D2D))),
                              Text(bundle['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text(bundle['desc'], style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      bundle['priceStr'],
                                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 14),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  ElevatedButton.icon(
                                    onPressed: () => _handleBuyBundling(bundle),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    ),
                                    icon: const Icon(Icons.shopping_cart_checkout_rounded, size: 14),
                                    label: const Text('Beli Paket 📦', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],

            // Single Products Section
            if (filteredProducts.isNotEmpty) ...[
              const Text(
                'Katalog E-Commerce Bahan Segar 🛒',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: filteredProducts.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.72,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemBuilder: (context, index) {
                  final prod = filteredProducts[index];
                  return Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 6),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            prod['img'],
                            height: 90,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(height: 90, color: Colors.grey.shade300),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(prod['category'], style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold)),
                        Text(prod['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(prod['price'], style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary, fontSize: 12)),
                            IconButton(
                              icon: const Icon(Icons.add_shopping_cart_rounded, color: AppColors.primary, size: 20),
                              onPressed: () {
                                provider.addToShoppingList(prod['name'], '1 pcs');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('🛒 "${prod['name']}" ditambahkan ke Catatan Belanja!'),
                                    backgroundColor: AppColors.primary,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
