import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:uuid/uuid.dart';
import '../models/qr_entry.dart';
import '../services/tag_rules.dart';
import 'detail_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isProcessing) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode == null || barcode.rawValue == null) return;

    _isProcessing = true;
    final rawValue = barcode.rawValue!;

    final box = Hive.box<QrEntry>('qr_entries');

    // 重複チェック
    QrEntry? existing;
    for (final entry in box.values) {
      if (entry.rawValue == rawValue) {
        existing = entry;
        break;
      }
    }

    if (existing != null) {
      existing.lastUsedAt = DateTime.now();
      await existing.save();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('このQRコードは既に保存されています')),
        );
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(entryKey: existing!.key as int),
          ),
        );
      }
      _isProcessing = false;
      return;
    }

    // 新規保存確認
    if (!mounted) return;
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QRコード検出'),
        content: Text(
          rawValue.length > 200 ? '${rawValue.substring(0, 200)}...' : rawValue,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('キャンセル'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('保存'),
          ),
        ],
      ),
    );

    if (shouldSave == true) {
      final analysis = TagRules.analyze(rawValue);
      final entry = QrEntry(
        id: const Uuid().v4(),
        rawValue: rawValue,
        systemType: analysis.systemType,
        systemTags: List<String>.from(analysis.systemTags),
        createdAt: DateTime.now(),
      );
      final key = await box.add(entry);

      if (mounted) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailScreen(entryKey: key),
          ),
        );
      }
    }

    _isProcessing = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QR Scan'),
        actions: [
          IconButton(
            icon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (_, state, __) {
                return Icon(
                  state.torchState == TorchState.on
                      ? Icons.flash_on
                      : Icons.flash_off,
                );
              },
            ),
            onPressed: () => _controller.toggleTorch(),
          ),
          IconButton(
            icon: const Icon(Icons.cameraswitch),
            onPressed: () => _controller.switchCamera(),
          ),
        ],
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: _onDetect,
      ),
    );
  }
}
