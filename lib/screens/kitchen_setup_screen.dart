import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

class KitchenSetupScreen extends StatefulWidget {
  const KitchenSetupScreen({super.key});

  @override
  State<KitchenSetupScreen> createState() => _KitchenSetupScreenState();
}

class _KitchenSetupScreenState extends State<KitchenSetupScreen> {
  bool _enableExpiryNotification = true;
  int _alertDaysBefore = 3;
  bool _autoScanReceipt = true;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<AppProvider>(context, listen: false);
    _alertDaysBefore = provider.expiryWarningDays;
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Atur Dapurmu 🍳', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Zona Penyimpanan Dapur',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
          ),
          const SizedBox(height: 10),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _buildZoneTile('Kulkas Utama', 'Suhu ideal 2°C - 4°C • 12 Items', Icons.kitchen_rounded),
                const Divider(height: 1),
                _buildZoneTile('Freezer Daging & Es', 'Suhu ideal -18°C • 4 Items', Icons.ac_unit_rounded),
                const Divider(height: 1),
                _buildZoneTile('Pantry Kering', 'Suhu ruangan • Bumbu & Beras • 8 Items', Icons.shelves),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Pengaturan Notifikasi & AI',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54),
          ),
          const SizedBox(height: 10),

          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Notifikasi Kadaluarsa HP', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Ingatkan saat ada bahan makanan yang mendekati kadaluarsa di HP (bisa saat aplikasi tertutup)'),
                  value: _enableExpiryNotification,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _enableExpiryNotification = val),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Peringatan Dini Kadaluarsa', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('H-$_alertDaysBefore Hari', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        ],
                      ),
                      Slider(
                        value: _alertDaysBefore.toDouble(),
                        min: 1,
                        max: 7,
                        divisions: 6,
                        activeColor: AppColors.primary,
                        onChanged: (val) {
                          setState(() => _alertDaysBefore = val.toInt());
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Auto Scan Struk Belanja', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: const Text('Deteksi otomatis nama bahan & tanggal dari foto struk'),
                  value: _autoScanReceipt,
                  activeThumbColor: AppColors.primary,
                  onChanged: (val) => setState(() => _autoScanReceipt = val),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                provider.setExpiryWarningDays(_alertDaysBefore);
                if (_enableExpiryNotification) {
                  NotificationService().checkAndNotifyExpiringItems(
                    provider.inventory,
                    warningDaysThreshold: _alertDaysBefore,
                  );
                }
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('🔔 Pengaturan notifikasi H-$_alertDaysBefore hari berhasil disimpan!'),
                    backgroundColor: AppColors.primary,
                  ),
                );
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Simpan Pengaturan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoneTile(String title, String subtitle, IconData icon) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primaryContainer,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.grey),
      onTap: () {},
    );
  }
}
