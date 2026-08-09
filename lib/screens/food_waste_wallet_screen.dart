import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class FoodWasteWalletScreen extends StatelessWidget {
  const FoodWasteWalletScreen({super.key});

  void _showRecordFoodSavedDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController(text: 'Hari ini • Dimasak / Diselamatkan');
    final valCtrl = TextEditingController(text: '20000');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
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
                        'Catat Penyelamatan Bahan 🥗',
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
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Bahan (misal: Daging Sapi, Susu, Bayam)',
                    hintText: 'Ketik nama bahan...',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Olahan (misal: Dimasak Sup Krim)',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: valCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Nilai Hemat (Rp)',
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isNotEmpty) {
                        final val = double.tryParse(valCtrl.text) ?? 20000.0;
                        Provider.of<AppProvider>(context, listen: false).recordFoodSaved(
                          foodName: nameCtrl.text.trim(),
                          actionDesc: descCtrl.text.trim(),
                          moneySaved: val,
                          weightKg: 0.35,
                        );
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('🎉 Penyelamatan makanan berhasil dicatat di Food Waste Wallet!'),
                            backgroundColor: AppColors.secondary,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                    child: const Text('Simpan Ke Wallet', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final stats = provider.wasteStats;
    final wasteLogs = provider.wasteLogs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Food Waste Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          ElevatedButton.icon(
            onPressed: () => _showRecordFoodSavedDialog(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondaryContainer,
              foregroundColor: AppColors.secondary,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Catat Hemat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main Money Saved Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E7D5B), Color(0xFF1E5B41)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.secondary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Total Estimasi Dihemat',
                          style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '🔥 ${stats.streakDays} Hari Streak',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Rp ${stats.moneySavedRupiah.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: _buildWalletSubStat(
                          Icons.eco_rounded,
                          '${stats.foodSavedKg} kg',
                          'Makanan Diselamatkan',
                        ),
                      ),
                      Expanded(
                        child: _buildWalletSubStat(
                          Icons.cloud_done_rounded,
                          '${stats.co2SavedKg} kg',
                          'Jejak CO2 Dicegah',
                        ),
                      ),
                      Expanded(
                        child: _buildWalletSubStat(
                          Icons.savings_rounded,
                          '${stats.rescuedItemsCount}',
                          'Item Bebas Waste',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'Lencana & Pencapaian Dapur 🏅',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildBadgeCard(
                    'Pahlawan Kulkas',
                    'Selamatkan 10+ bahan dari kadaluarsa',
                    Icons.workspace_premium_rounded,
                    AppColors.primary,
                    stats.rescuedItemsCount >= 10,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildBadgeCard(
                    'Zero Waste Chef',
                    'Masak 5 resep rekomendasi AI',
                    Icons.soup_kitchen_rounded,
                    AppColors.secondary,
                    stats.rescuedItemsCount >= 5,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildBadgeCard(
                    'Hemat Master',
                    'Hemat Rp 500rb belanjaan dapur',
                    Icons.monetization_on_rounded,
                    Colors.amber.shade700,
                    stats.moneySavedRupiah >= 500000,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildBadgeCard(
                    '30-Day Streak',
                    'Aktif kelola stok 30 hari berturut',
                    Icons.local_fire_department_rounded,
                    Colors.orange,
                    stats.streakDays >= 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Riwayat Hemat Makanan 📊',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '${wasteLogs.length} Catatan',
                  style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),

            if (wasteLogs.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Center(
                  child: Text(
                    'Belum ada riwayat penyelamatan makanan.\nYuk, olah bahan di kulkas atau tekan "+ Catat Hemat"!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: wasteLogs.asMap().entries.map((entry) {
                    final isLast = entry.key == wasteLogs.length - 1;
                    final log = entry.value;
                    final moneyStr = log.moneySaved.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.');
                    return Column(
                      children: [
                        _buildHistoryRow(
                          log.foodName,
                          '${log.formattedDate} • ${log.actionDescription}',
                          '+ Rp $moneyStr',
                        ),
                        if (!isLast) const Divider(),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletSubStat(IconData icon, String val, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
      ],
    );
  }

  Widget _buildBadgeCard(String title, String desc, IconData icon, Color color, bool unlocked) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: unlocked ? color.withValues(alpha: 0.5) : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: unlocked ? color.withValues(alpha: 0.12) : Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: unlocked ? color : Colors.grey, size: 24),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: unlocked ? AppColors.onBackground : Colors.grey,
                  ),
                ),
              ),
              if (unlocked)
                const Icon(Icons.check_circle_rounded, color: Colors.green, size: 14),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryRow(String title, String subtitle, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
