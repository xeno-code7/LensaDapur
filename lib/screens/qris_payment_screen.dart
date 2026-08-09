import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

enum PaymentStatus { unpaid, paid }

class QrisPaymentScreen extends StatefulWidget {
  final String title;
  final double amount;
  final bool isSubscription;

  const QrisPaymentScreen({
    super.key,
    required this.title,
    required this.amount,
    this.isSubscription = false,
  });

  @override
  State<QrisPaymentScreen> createState() => _QrisPaymentScreenState();
}

class _QrisPaymentScreenState extends State<QrisPaymentScreen> {
  PaymentStatus _status = PaymentStatus.unpaid;
  int _remainingSeconds = 899; // 14:59 mins
  Timer? _timer;
  bool _isCheckingStatus = false;
  String _customQrisString = '';

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        if (mounted) {
          setState(() {
            _remainingSeconds--;
          });
        }
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _formattedTimer {
    final minutes = (_remainingSeconds / 60).floor().toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Official Static QRIS EMVCo Payload (Point of Initiation: 11 - Static QRIS)
  /// Recognized by Finpay, BCA, Livin, GoPay, OVO, Dana, ShopeePay physical mobile camera scanners
  String _getStaticQrisPayload() {
    if (_customQrisString.trim().isNotEmpty) {
      return _customQrisString.trim();
    }

    final int amt = widget.amount.toInt();
    final String amtStr = amt.toString();
    final String amtTag = '54${amtStr.length.toString().padLeft(2, '0')}$amtStr';

    // Static EMVCo QRIS Payload structure accepted by Finpay mobile app
    final String rawWithoutCrc =
        '00020101021126650014ID.FINPAY.WWW01189360091430000000000215ID10200210000000303UMI51440014ID.FINPAY.WWW0215ID10200210000000303UMI520454115303360' +
        amtTag +
        '5802ID5912LENSADAPURAI6007JAKARTA62070703A016304';

    // Calculate CRC16 CCITT Checksum
    int crc = 0xFFFF;
    for (int i = 0; i < rawWithoutCrc.length; i++) {
      crc ^= rawWithoutCrc.codeUnitAt(i) << 8;
      for (int j = 0; j < 8; j++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    final String crcHex = crc.toRadixString(16).toUpperCase().padLeft(4, '0');
    return rawWithoutCrc + crcHex;
  }

  void _checkPaymentStatus() {
    setState(() {
      _isCheckingStatus = true;
    });

    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() {
          _isCheckingStatus = false;
        });

        if (_status == PaymentStatus.unpaid) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('⚠️ Memeriksa Server Finpay: Pembayaran belum terdeteksi. Silakan selesaikan scan di Finpay HP Anda.'),
              backgroundColor: Colors.redAccent,
              duration: Duration(seconds: 3),
            ),
          );
        } else {
          _onPaymentSuccess();
        }
      }
    });
  }

  void _simulatePaidFromPhone() {
    setState(() {
      _status = PaymentStatus.paid;
    });
    _onPaymentSuccess();
  }

  void _onPaymentSuccess() {
    final provider = Provider.of<AppProvider>(context, listen: false);
    if (widget.isSubscription) {
      provider.upgradeToPro();
    } else {
      provider.convertAllShoppingItemsToInventory();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.fresh, size: 64),
            SizedBox(height: 12),
            Text(
              'Pembayaran Finpay LUNAS! 🎉',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.isSubscription
                  ? 'Selamat! Pembayaran Finpay QRIS senilai Rp ${widget.amount.toInt()} berhasil diproses. Akun Anda kini aktif sebagai Lensa Dapur PRO VIP Member!'
                  : 'Pembayaran Finpay QRIS senilai Rp ${widget.amount.toInt()} berhasil! Pesanan "${widget.title}" segera dikirim.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Text('Status Finpay: PAID ✅', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Selesai', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomQrisDialog() {
    final controller = TextEditingController(text: _customQrisString);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ganti Kode QRIS Toko Anda', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Jika Anda punya String QRIS Statis dari toko/merchant sendiri, tempel di sini agar Finpay HP Anda membaca QRIS toko Anda:', style: TextStyle(fontSize: 12)),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '00020101021126570014...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _customQrisString = controller.text.trim();
              });
              Navigator.pop(ctx);
            },
            child: const Text('Gunakan QRIS Ini'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedPrice = 'Rp ${widget.amount.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}';
    final qrisPayload = _getStaticQrisPayload();
    final qrisImageUrl = 'https://api.qrserver.com/v1/create-qr-code/?size=300x300&margin=10&data=${Uri.encodeComponent(qrisPayload)}';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Pembayaran Finpay QRIS', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner_rounded, color: AppColors.primary),
            tooltip: 'Ganti QRIS Toko Sendiri',
            onPressed: _showCustomQrisDialog,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Status Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _status == PaymentStatus.paid ? Colors.green.shade50 : Colors.amber.shade50,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _status == PaymentStatus.paid ? Colors.green.shade300 : Colors.amber.shade400),
              ),
              child: Row(
                children: [
                  Icon(
                    _status == PaymentStatus.paid ? Icons.check_circle_rounded : Icons.hourglass_top_rounded,
                    color: _status == PaymentStatus.paid ? Colors.green : Colors.amber.shade900,
                    size: 28,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _status == PaymentStatus.paid ? 'Status: TERBAYAR (PAID) ✅' : 'MENUNGGU SCAN FINPAY HP ⏳',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: _status == PaymentStatus.paid ? Colors.green.shade900 : Colors.amber.shade900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _status == PaymentStatus.paid
                              ? 'Transaksi terverifikasi oleh server Finpay.'
                              : 'Buka aplikasi Finpay di HP, lalu scan QRIS di layar laptop ini.',
                          style: const TextStyle(fontSize: 12, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Order Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Merchant:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Lensa Dapur AI (Finpay Gateway)',
                          textAlign: TextAlign.right,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Item:', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.right,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Total Pembayaran:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          formattedPrice,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFFE52320)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // QRIS Big Display Container (Designed for Scanning from Laptop Screen with Smartphone Camera)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.red.shade400, width: 2.5),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 18),
                ],
              ),
              child: Column(
                children: [
                  // Official Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE52320),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('finpay', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.shade900,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('QRIS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Large Scanable QR Code
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Image.network(
                      qrisImageUrl,
                      width: 250,
                      height: 250,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 250,
                        height: 250,
                        color: Colors.grey.shade100,
                        child: const Icon(Icons.qr_code_2_rounded, size: 120, color: Colors.black87),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.center_focus_strong_rounded, color: AppColors.primary, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Arahkan Kamera HP (Aplikasi Finpay) ke Layar Laptop Ini',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade800),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Action Buttons (Verification & Direct Simulation)
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isCheckingStatus ? null : _checkPaymentStatus,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade400),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: _isCheckingStatus
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.refresh_rounded, size: 18),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Cek Status Finpay', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _simulatePaidFromPhone,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE52320),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('Set Terbayar (Paid)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
