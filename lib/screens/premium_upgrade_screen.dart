import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'qris_payment_screen.dart';

class PremiumUpgradeScreen extends StatefulWidget {
  const PremiumUpgradeScreen({super.key});

  @override
  State<PremiumUpgradeScreen> createState() => _PremiumUpgradeScreenState();
}

class _PremiumUpgradeScreenState extends State<PremiumUpgradeScreen> {
  int _selectedPlanIndex = 0; // 0 = Bulanan (Rp 29.000), 1 = Tahunan (Rp 199.000)

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AppProvider>(context);
    final isPro = provider.isProMember;
    final expiryDate = provider.proExpiryDate;
    final isAutoRenew = provider.isAutoRenew;

    final formattedExpiry = expiryDate != null
        ? DateFormat('d MMMM yyyy', 'id_ID').format(expiryDate)
        : '30 Hari';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Lensa Dapur PRO 👑', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2C2411), Color(0xFF4A3B18), Color(0xFF1E170A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFFFA500)]),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFFFD700).withValues(alpha: 0.5), blurRadius: 10),
                      ],
                    ),
                    child: const Icon(Icons.workspace_premium_rounded, color: Colors.black87, size: 42),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isPro ? 'Status: PRO VIP MEMBER 👑' : 'Lensa Dapur PRO Member',
                        style: const TextStyle(color: Color(0xFFFFD700), fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isPro
                        ? 'Akses Kulkas & AI Koki Anda saat ini aktif tanpa batas hingga $formattedExpiry.'
                        : 'Simpan bahan makanan tanpa batas & nikmati asisten AI koki 24/7 tanpa kompromi.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // If already Pro Member, show Manage Subscription Options
            if (isPro) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.orange.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.workspace_premium_rounded, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('Detail Paket Langganan Pro 👑', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Sisa Masa Aktif Pro:', style: TextStyle(fontSize: 13, color: Colors.black87)),
                        Text(formattedExpiry, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Perpanjangan Otomatis:', style: TextStyle(fontSize: 13, color: Colors.black87)),
                        Text(
                          isAutoRenew ? 'AKTIF ⚡' : 'DIBATALKAN ⚠️',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: isAutoRenew ? Colors.green : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (isAutoRenew)
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _confirmCancelSubscriptionDialog(context, provider, formattedExpiry);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.cancel_outlined, size: 18),
                          label: const Text('Batalkan Perpanjangan Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      )
                    else
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            await provider.renewProSubscription();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('🎉 Perpanjangan otomatis Lensa Dapur Pro berhasil diaktifkan kembali!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.autorenew_rounded, size: 18),
                          label: const Text('Aktifkan Kembali Perpanjangan 👑', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Comparison Table Section Header
            const Text(
              'Perbandingan Fitur Akun 📊',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Free vs Pro Feature Matrix Table
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10),
                ],
              ),
              child: Column(
                children: [
                  // Table Header Row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    child: const Row(
                      children: [
                        Expanded(flex: 3, child: Text('Fitur Layanan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                        Expanded(flex: 2, child: Text('Gratis ⚪', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                        Expanded(flex: 2, child: Text('PRO 👑', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.deepOrange))),
                      ],
                    ),
                  ),
                  _buildMatrixRow('Kapasitas Kulkas', '15 Bahan', 'UNLIMITED ♾️', isHighlight: true),
                  const Divider(height: 1),
                  _buildMatrixRow('Pencarian Resep AI', '4x / Hari', 'UNLIMITED ♾️', isHighlight: true),
                  const Divider(height: 1),
                  _buildMatrixRow('Chat Asisten AI', '5 Chat / Hari', 'UNLIMITED ♾️', isHighlight: true),
                  const Divider(height: 1),
                  _buildMatrixRow('Badge Profil VIP', 'Biasa', 'Badge Emas 👑', isHighlight: false),
                  const Divider(height: 1),
                  _buildMatrixRow('Banner Iklan Promosi', 'Tampil', 'BEBAS IKLAN ✨', isHighlight: false),
                ],
              ),
            ),

            const SizedBox(height: 24),

            if (!isPro) ...[
              const Text(
                'Pilih Paket Langganan 💎',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Plan Selection Cards
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedPlanIndex = 0),
                      child: _buildPlanCard(
                        'Bulanan',
                        'Rp 29.000',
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
                        'Tahunan (Hemat 40%)',
                        'Rp 199.000',
                        '/ tahun',
                        _selectedPlanIndex == 1,
                        'BEST VALUE ⭐',
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Instant QRIS Upgrade Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    final double price = _selectedPlanIndex == 0 ? 29000.0 : 199000.0;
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
                    backgroundColor: const Color(0xFFFF9D4D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
                  label: const Text(
                    'Aktifkan Lensa Dapur PRO via QRIS 👑',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMatrixRow(String title, String freeVal, String proVal, {required bool isHighlight}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Expanded(flex: 2, child: Text(freeVal, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey))),
          Expanded(
            flex: 2,
            child: Text(
              proVal,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isHighlight ? Colors.deepOrange : Colors.black87,
              ),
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
          color: isSelected ? const Color(0xFFFF9D4D) : Colors.grey.shade300,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: isSelected
            ? [BoxShadow(color: const Color(0xFFFF9D4D).withValues(alpha: 0.2), blurRadius: 10)]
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
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isSelected ? const Color(0xFFFF9D4D) : Colors.black87)),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.onBackground)),
          Text(period, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        ],
      ),
    );
  }

  void _confirmCancelSubscriptionDialog(BuildContext context, AppProvider provider, String formattedExpiry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
            SizedBox(width: 10),
            Text('Batalkan Langganan?'),
          ],
        ),
        content: Text(
          'Apakah Anda yakin ingin membatalkan perpanjangan otomatis?\n\n'
          'Sisa masa aktif Lensa Dapur Pro Anda TETAP BISA DIGUNAKAN sampai $formattedExpiry tanpa dipotong.',
          style: const TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () async {
              await provider.cancelProAutoRenewal();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('⚠️ Perpanjangan dibatalkan. Akses Pro Anda tetap aktif hingga $formattedExpiry.'),
                    backgroundColor: Colors.orange.shade800,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Ya, Batalkan', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
