import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'qris_payment_screen.dart';

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  int _selectedPlanIndex = 0; // 0 = Bulanan (Rp 19.000), 1 = Tahunan (Rp 149.000)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lensa Dapur PRO 👑', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Pro Crown Banner
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF9D4D), Color(0xFFE87E28), Color(0xFFCC6618)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Lensa Dapur PRO Member',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Kelola stok dapur tanpa batas & dapatkan rekomendasi resep AI tanpa kompromi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Benefits List
            _buildBenefitRow(Icons.auto_awesome_rounded, 'Unlimited AI Camera Scan', 'Scan foto kulkas & struk belanjaan tanpa batas kuota harian.'),
            _buildBenefitRow(Icons.notifications_active_rounded, 'Notifikasi WA Warning Kadaluarsa', 'Kirim pengingat dini ke WhatsApp saat ada bahan sisa yang mau busuk.'),
            _buildBenefitRow(Icons.restaurant_rounded, 'Resep Khusus Diet & MPASI', 'Akses menu diet Keto, Low-Carb, Diabetes, dan MPASI Bayi.'),
            _buildBenefitRow(Icons.block_rounded, 'Bebas Iklan & Dukungan Prioritas', 'Tampilan bersih 100% bebas iklan dan respon cepat asisten AI.'),

            const SizedBox(height: 24),

            const Text(
              'Pilih Paket Langganan 💎',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Plan Options
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPlanIndex = 0),
                    child: _buildPlanCard(
                      'Bulanan',
                      'Rp 19.000',
                      '/ bulan',
                      _selectedPlanIndex == 0,
                      null,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPlanIndex = 1),
                    child: _buildPlanCard(
                      'Tahunan (Hemat 35%)',
                      'Rp 149.000',
                      '/ tahun',
                      _selectedPlanIndex == 1,
                      'BEST VALUE ⭐',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Payment Action
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {
                  final double price = _selectedPlanIndex == 0 ? 19000.0 : 149000.0;
                  final String planName = _selectedPlanIndex == 0 ? 'Lensa Dapur PRO Bulanan' : 'Lensa Dapur PRO Tahunan';
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => QrisPaymentScreen(
                        title: planName,
                        amount: price,
                        isSubscription: true,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white),
                label: const Text(
                  'Bayar via QRIS (Instant Pro)',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitRow(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(String title, String price, String period, bool isSelected, String? badge) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isSelected ? AppColors.primary : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected
            ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.15), blurRadius: 10)]
            : [],
      ),
      child: Column(
        children: [
          if (badge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge,
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.orange.shade900),
              ),
            ),
            const SizedBox(height: 6),
          ],
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isSelected ? AppColors.primary : Colors.black87)),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.onBackground)),
          Text(period, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }
}
