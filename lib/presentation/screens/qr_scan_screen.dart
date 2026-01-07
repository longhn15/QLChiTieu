// qr_scan_screen.dart
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../data/qrscan/qr_utils.dart';
import 'add_transaction_screen.dart';

class QRScanScreen extends StatefulWidget {
  const QRScanScreen({Key? key}) : super(key: key);

  @override
  State<QRScanScreen> createState() => _QRScanScreenState();
}

class _QRScanScreenState extends State<QRScanScreen> {
  // Controller để điều khiển camera (bật đèn flash, lật cam)
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates, // Tránh quét 1 mã nhiều lần quá nhanh
  );

  bool _isProcessing = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quét mã giao dịch'),
        actions: [
          // Nút bật đèn Flash
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: controller,
              builder: (context, state, child) {
                final torchOn = state.torchState == TorchState.on;
                return Icon(torchOn ? Icons.flash_on : Icons.flash_off);
              },
            ),
            onPressed: () => controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: controller,
            onDetect: _handleDetect,
          ),
          // Tạo cái khung nhìn cho chuyên nghiệp
          QRScannerOverlay(overlayColour: Colors.black.withOpacity(0.5)),
          _buildBottomPanel(context),
        ],
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext context) {
    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isProcessing ? 'Đã đọc mã, đang mở biểu mẫu…' : 'Đưa mã QR vào khung để quét',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  'Ví dụ: 50000|Cafe sáng',
                  style: TextStyle(color: Colors.white.withOpacity(0.8)),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.redAccent),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _restartScanner,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Thử lại'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isProcessing
                      ? null
                      : () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
                          );
                        },
                  icon: const Icon(Icons.edit),
                  label: const Text('Nhập tay'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;

    String? rawValue;
    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue;
      if (code != null && code.isNotEmpty) {
        rawValue = code;
        break;
      }
    }

    if (rawValue == null) return;

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    await controller.stop();

    final parsed = QRTransactionParser.parse(rawValue);
    final hasData = parsed.amount != null || (parsed.note?.isNotEmpty ?? false);

    if (!hasData) {
      setState(() => _errorMessage = 'Mã QR không hợp lệ. Định dạng đúng: SỐ_TIEN|GHI_CHÚ');
      await controller.start();
      setState(() => _isProcessing = false);
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, rawValue);
  }

  Future<void> _restartScanner() async {
    await controller.stop();
    await controller.start();
    setState(() {
      _isProcessing = false;
      _errorMessage = null;
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}

// Widget vẽ khung vuông (Optional - cho đẹp)
class QRScannerOverlay extends StatelessWidget {
  final Color overlayColour;
  const QRScannerOverlay({Key? key, required this.overlayColour}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Code vẽ khung vuông đơn giản
    double scanArea = (MediaQuery.of(context).size.width < 400 ||
            MediaQuery.of(context).size.height < 400)
        ? 200.0
        : 300.0;
    return Stack(children: [
      ColorFiltered(
        colorFilter: ColorFilter.mode(overlayColour, BlendMode.srcOut),
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                color: Colors.red,
                backgroundBlendMode: BlendMode.dstOut,
              ),
            ),
            Center(
              child: Container(
                height: scanArea,
                width: scanArea,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ],
        ),
      ),
    ]);
  }
}