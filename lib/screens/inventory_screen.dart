import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/app_provider.dart';
import '../services/ai_storage_helper.dart';
import '../theme/app_theme.dart';
import 'scan_camera_screen.dart';
import 'premium_upgrade_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _showAddItemDialog() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (!provider.canAddInventory) {
      _showUpgradeLimitModal(context);
      return;
    }

    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final categoryController = TextEditingController(text: 'Bahan Segar');
    final unitController = TextEditingController(text: 'pcs');
    StorageLocation aiLoc = StorageLocation.kulkas;
    int expDays = 5;
    DateTime buyDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Tambah Bahan Makanan Manual 🥬',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      onChanged: (val) {
                        setModalState(() {
                          aiLoc = AIStorageHelper.suggestLocation(val);
                          expDays = AIStorageHelper.suggestExpiryDays(val, aiLoc);
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: 'Nama Bahan (misal: Daging Sapi, Bayam, Minyak)',
                        hintText: 'Ketik nama bahan...',
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Jumlah'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: unitController,
                            decoration: const InputDecoration(labelText: 'Satuan (pcs, kg, gram)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // AI Storage Suggestion (Fixed Badge by AI)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Saran Penyimpanan AI: ${aiLoc.name.toUpperCase()} (Diproses AI)',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.onPrimaryContainer),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // AI Suggested Expiry (Editable by User)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Saran Kadaluarsa AI: H+$expDays Hari (Bisa Diedit)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                        Slider(
                          value: expDays.toDouble(),
                          min: 1,
                          max: 60,
                          divisions: 59,
                          activeColor: AppColors.primary,
                          onChanged: (val) => setModalState(() => expDays = val.toInt()),
                        ),
                      ],
                    ),

                  // Tanggal Beli (Editable by User)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                    title: Text(
                      'Tanggal Beli: ${buyDate.day}/${buyDate.month}/${buyDate.year}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    subtitle: const Text('Klik untuk ubah tanggal beli', style: TextStyle(fontSize: 11)),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: buyDate,
                        firstDate: DateTime(2025),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setModalState(() => buyDate = picked);
                      }
                    },
                  ),

                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.trim().isNotEmpty) {
                          final newItem = FoodItem(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            name: nameController.text.trim(),
                            category: categoryController.text.trim(),
                            quantity: double.tryParse(qtyController.text) ?? 1.0,
                            unit: unitController.text.trim(),
                            expireDate: DateTime.now().add(Duration(days: expDays)),
                            addedDate: buyDate,
                            location: aiLoc,
                            imageUrl: 'https://images.unsplash.com/photo-1540420773420-3366772f4999?auto=format&fit=crop&w=400&q=80',
                          );
                          Provider.of<AppProvider>(context, listen: false).addFoodItem(newItem);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('✨ "${newItem.name}" disarankan AI disimpan di ${newItem.location.name.toUpperCase()} & berhasil tersimpan!'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      child: const Text('Simpan Ke Inventaris Database', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  void _showEditItemDialog(FoodItem item) {
    final nameController = TextEditingController(text: item.name);
    final qtyController = TextEditingController(text: item.quantity.toString());
    final unitController = TextEditingController(text: item.unit);
    final categoryController = TextEditingController(text: item.category);
    StorageLocation selectedLoc = item.location;
    int expDays = item.daysUntilExpiry > 0 ? item.daysUntilExpiry : 5;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Edit Stok Bahan Makanan ✏️',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nama Bahan'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(labelText: 'Jumlah'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: unitController,
                            decoration: const InputDecoration(labelText: 'Satuan'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<StorageLocation>(
                            initialValue: selectedLoc,
                            decoration: const InputDecoration(labelText: 'Lokasi Simpan'),
                            items: const [
                              DropdownMenuItem(value: StorageLocation.kulkas, child: Text('Kulkas')),
                              DropdownMenuItem(value: StorageLocation.freezer, child: Text('Freezer')),
                              DropdownMenuItem(value: StorageLocation.pantry, child: Text('Pantry')),
                            ],
                            onChanged: (val) {
                              if (val != null) setModalState(() => selectedLoc = val);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kadaluarsa: H+$expDays Hari', style: const TextStyle(fontWeight: FontWeight.w600)),
                        Slider(
                          value: expDays.toDouble(),
                          min: 1,
                          max: 30,
                          divisions: 29,
                          activeColor: AppColors.primary,
                          onChanged: (val) => setModalState(() => expDays = val.toInt()),
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.trim().isNotEmpty) {
                          final updated = FoodItem(
                            id: item.id,
                            name: nameController.text.trim(),
                            category: categoryController.text.trim(),
                            quantity: double.tryParse(qtyController.text) ?? item.quantity,
                            unit: unitController.text.trim(),
                            expireDate: DateTime.now().add(Duration(days: expDays)),
                            addedDate: item.addedDate,
                            location: selectedLoc,
                            imageUrl: item.imageUrl,
                          );
                          Provider.of<AppProvider>(context, listen: false).updateFoodItem(updated);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('✨ Stok bahan makanan berhasil diperbarui!'),
                              backgroundColor: AppColors.primary,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                      child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final allItems = provider.inventory;
    final isPro = provider.isProMember;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Inventaris Dapur', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.primary),
            tooltip: 'Sinkronkan Database',
            onPressed: () async {
              await provider.refreshData();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🔄 Stok Inventaris berhasil disinkronkan dengan Database!'),
                    backgroundColor: AppColors.primary,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
          ElevatedButton.icon(
            onPressed: _showAddItemDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryContainer,
              foregroundColor: AppColors.primary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanCameraScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Kulkas ❄️'),
            Tab(text: 'Freezer 🧊'),
            Tab(text: 'Pantry 🥖'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Capacity Indicator Bar (Free vs Pro)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isPro ? const Color(0xFFFFF8E7) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isPro ? const Color(0xFFFFD700) : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isPro ? Icons.workspace_premium_rounded : Icons.inventory_2_outlined,
                    color: isPro ? Colors.orange : AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isPro
                                  ? 'Kulkas Unlimited Active 👑'
                                  : allItems.length > 15
                                      ? '⚠️ Kapasitas Terlampaui: ${allItems.length} / 15 Bahan'
                                      : 'Kapasitas Kulkas Gratis: ${allItems.length} / 15 Bahan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isPro
                                    ? Colors.deepOrange
                                    : allItems.length > 15
                                        ? Colors.red.shade800
                                        : Colors.black87,
                              ),
                            ),
                            if (!isPro)
                              Text(
                                '${((allItems.length / 15) * 100).clamp(0, 100).toInt()}%',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey),
                              ),
                          ],
                        ),
                        if (!isPro) ...[
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: (allItems.length / 15).clamp(0.0, 1.0),
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                allItems.length >= 15 ? Colors.red : AppColors.primary,
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Search Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari bahan makanan (misal: Telur, Bayam)...',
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
              ),
            ),
          ),

          // Tab Bar Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildItemList(context, allItems),
                _buildItemList(context, provider.getItemsByLocation(StorageLocation.kulkas)),
                _buildItemList(context, provider.getItemsByLocation(StorageLocation.freezer)),
                _buildItemList(context, provider.getItemsByLocation(StorageLocation.pantry)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemList(BuildContext context, List<FoodItem> items) {
    final filtered = items.where((item) => item.name.toLowerCase().contains(_searchQuery)).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text(
              'Tidak ada bahan makanan',
              style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final item = filtered[index];
        Color statusColor = AppColors.fresh;
        if (item.isExpired) {
          statusColor = AppColors.expired;
        } else if (item.isExpiringSoon) {
          statusColor = AppColors.expiringSoon;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.imageUrl ?? '',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 50,
                    height: 50,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.kitchen_rounded, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.quantity} ${item.unit} • ${item.category}',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_rounded, size: 10, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Dibeli: ${item.formattedAddedDate}',
                            style: TextStyle(fontSize: 10, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        item.expiryStatusText,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(5),
                    icon: const Icon(Icons.soup_kitchen_rounded, color: AppColors.secondary, size: 19),
                    tooltip: 'Masak & Olah (Catat Hemat)',
                    onPressed: () {
                      final name = item.name;
                      Provider.of<AppProvider>(context, listen: false).markInventoryItemAsUsed(item.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('🎉 "$name" berhasil diolah & dicatat di Food Waste Wallet!'),
                          backgroundColor: AppColors.secondary,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                    },
                  ),
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(5),
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primary, size: 19),
                    onPressed: () => _showEditItemDialog(item),
                  ),
                  IconButton(
                    constraints: const BoxConstraints(),
                    padding: const EdgeInsets.all(5),
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 19),
                    onPressed: () {
                      Provider.of<AppProvider>(context, listen: false).removeFoodItem(item.id);
                    },
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUpgradeLimitModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 36),
              ),
              const SizedBox(height: 16),
              const Text(
                '⚠️ Batas Kulkas Gratis Penuh (15/15)!',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Anda telah mencapai batas 15 bahan makanan untuk Akun Gratis.\nUpgrade ke Lensa Dapur Pro 👑 untuk simpan stok kulkas tanpa batas!',
                style: TextStyle(fontSize: 13, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PremiumUpgradeScreen()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF9D4D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 20),
                  label: const Text('Upgrade ke Pro Sekarang 👑', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
