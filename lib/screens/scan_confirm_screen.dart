import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/food_item.dart';
import '../providers/app_provider.dart';
import '../services/ai_storage_helper.dart';
import '../theme/app_theme.dart';
import 'main_tab_screen.dart';

class ScanConfirmScreen extends StatefulWidget {
  const ScanConfirmScreen({super.key});

  @override
  State<ScanConfirmScreen> createState() => _ScanConfirmScreenState();
}

class _ScanConfirmScreenState extends State<ScanConfirmScreen> {
  final List<FoodItem> _editableItems = [];
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final provider = Provider.of<AppProvider>(context, listen: false);
      _editableItems.clear();
      for (var item in provider.scannedTempItems) {
        final suggestedLoc = AIStorageHelper.suggestLocation(item.name);
        final suggestedExp = item.daysUntilExpiry > 0 ? item.daysUntilExpiry : AIStorageHelper.suggestExpiryDays(item.name, suggestedLoc);
        _editableItems.add(FoodItem(
          id: item.id,
          name: item.name,
          category: item.category,
          quantity: item.quantity,
          unit: item.unit,
          expireDate: item.daysUntilExpiry > 0 ? item.expireDate : DateTime.now().add(Duration(days: suggestedExp)),
          addedDate: DateTime.now(),
          location: suggestedLoc,
          imageUrl: item.imageUrl,
        ));
      }
      _initialized = true;
    }
  }

  void _showEditScanItemDialog(int index) {
    final item = _editableItems[index];
    final nameController = TextEditingController(text: item.name);
    final qtyController = TextEditingController(text: item.quantity.toString());
    final unitController = TextEditingController(text: item.unit);
    int expDays = item.daysUntilExpiry > 0 ? item.daysUntilExpiry : 5;
    DateTime buyDate = item.addedDate;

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
                          'Edit Detail Hasil Scan AI ✏️',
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
                  const SizedBox(height: 14),

                  // AI Fixed Storage Location Badge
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
                            'Saran Penyimpanan AI: ${item.location.name.toUpperCase()} (Otomatis ditentukan AI)',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.onPrimaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Edit Expire Days (User Editable)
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

                  // Edit Tanggal Beli (User Editable)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today_rounded, color: AppColors.primary),
                    title: Text(
                      'Tanggal Beli: ${buyDate.day}/${buyDate.month}/${buyDate.year}',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                    subtitle: const Text('Klik untuk ubah tanggal beli lebih tepat', style: TextStyle(fontSize: 11)),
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
                          final newLoc = AIStorageHelper.suggestLocation(nameController.text.trim());
                          setState(() {
                            _editableItems[index] = FoodItem(
                              id: item.id,
                              name: nameController.text.trim(),
                              category: item.category,
                              quantity: double.tryParse(qtyController.text) ?? item.quantity,
                              unit: unitController.text.trim(),
                              expireDate: DateTime.now().add(Duration(days: expDays)),
                              addedDate: buyDate,
                              location: newLoc,
                              imageUrl: item.imageUrl,
                            );
                          });
                          Navigator.pop(context);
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

  Widget _buildManualInputMode() {
    final TextEditingController nameCtrl = TextEditingController();
    final TextEditingController qtyCtrl = TextEditingController(text: '1');
    final TextEditingController unitCtrl = TextEditingController(text: 'pcs');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: Colors.orange, size: 20),
                    SizedBox(width: 8),
                    Text('Mode Input Manual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.orange)),
                  ],
                ),
                SizedBox(height: 6),
                Text(
                  'Untuk menggunakan Scan AI yang sesungguhnya, masukkan API Key Gemini yang valid (dari aistudio.google.com).\n\nSementara ini, tambahkan bahan secara manual di bawah.',
                  style: TextStyle(fontSize: 12, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          const Text('Tambah Bahan Manual dari Foto 📸', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),

          TextField(
            controller: nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Bahan (misal: Wortel)',
              prefixIcon: Icon(Icons.restaurant_menu_rounded),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Jumlah'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(labelText: 'Satuan (pcs/gram/ikat)'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                final name = nameCtrl.text.trim();
                final loc = AIStorageHelper.suggestLocation(name);
                final expireDays = AIStorageHelper.estimateExpireDays(name);
                final timestamp = DateTime.now().millisecondsSinceEpoch;
                setState(() {
                  _editableItems.add(FoodItem(
                    id: 'manual_$timestamp',
                    name: name,
                    category: AIStorageHelper.suggestCategory(name),
                    quantity: double.tryParse(qtyCtrl.text) ?? 1.0,
                    unit: unitCtrl.text.trim().isNotEmpty ? unitCtrl.text.trim() : 'pcs',
                    expireDate: DateTime.now().add(Duration(days: expireDays)),
                    location: loc,
                    imageUrl: '',
                  ));
                  nameCtrl.clear();
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const Icon(Icons.add_rounded, color: Colors.white),
              label: const Text('Tambah Bahan ke Daftar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Konfirmasi Validasi Scan AI', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Banner Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: _editableItems.isEmpty
                ? Colors.orange.shade50
                : AppColors.primaryContainer.withValues(alpha: 0.5),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _editableItems.isEmpty ? Colors.orange : AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _editableItems.isEmpty ? Icons.edit_note_rounded : Icons.auto_awesome_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _editableItems.isEmpty
                            ? 'AI Tidak Dapat Mendeteksi Bahan 🔍'
                            : 'Ditemukan ${_editableItems.length} Bahan Makanan! ✨',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: _editableItems.isEmpty ? Colors.orange.shade800 : AppColors.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        _editableItems.isEmpty
                            ? 'API Key Gemini belum valid. Tambah bahan secara manual di bawah.'
                            : 'Periksa validasi nama, jumlah, & rekomendasi lokasi AI sebelum masuk Database.',
                        style: const TextStyle(fontSize: 12, color: Colors.black87),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _editableItems.isEmpty
                ? _buildManualInputMode()
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _editableItems.length,
                    itemBuilder: (context, index) {
                      final item = _editableItems[index];
                      final freshnessText = AIStorageHelper.predictFreshnessStatus(item.name);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(
                                item.imageUrl ?? '',
                                width: 60,
                                height: 60,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 60,
                                  height: 60,
                                  color: Colors.grey.shade200,
                                  child: const Icon(Icons.fastfood, color: Colors.grey),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Stok: ${item.quantity.toInt()} ${item.unit} • ${item.category}',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    freshnessText,
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                                  ),
                                  const SizedBox(height: 4),

                                  // AI Suggested Storage Location (Fixed Badge by AI)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Saran AI: Penyimpanan di ${item.location.name.toUpperCase()}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue.shade800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),

                                  // Expire Days (Editable)
                                  Row(
                                    children: [
                                      const Icon(Icons.event_outlined, size: 13, color: AppColors.primary),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'Kadaluarsa: H+${item.daysUntilExpiry} Hari (Bisa Diedit)',
                                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                              onPressed: () => _showEditScanItemDialog(index),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // Bottom Action Bar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Scan Ulang'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _editableItems.isEmpty
                        ? null
                        : () {
                            final count = _editableItems.length;
                            for (var item in _editableItems) {
                              provider.addFoodItem(item);
                            }
                            provider.scannedTempItems.clear();

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('🎉 Hore! $count bahan makanan tervalidasi berhasil disimpan ke Cloud Firestore!'),
                                backgroundColor: AppColors.primary,
                                duration: const Duration(seconds: 3),
                              ),
                            );
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (_) => const MainTabScreen(initialTab: 1)),
                              (route) => false,
                            );
                          },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text('Konfirmasi & Simpan 📥', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
