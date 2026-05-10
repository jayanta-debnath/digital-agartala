import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class BarcodeScannerPage extends StatefulWidget {
  final FutureOr<Object?> Function(String) callback;

  const BarcodeScannerPage({super.key, required this.callback});

  @override
  _BarcodeScannerPageState createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController _scannerController = MobileScannerController();
  String? scannedValue;
  bool _isProcessingScan = false;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _handleBarcodeCapture(BarcodeCapture barcodeCapture) async {
    if (_isProcessingScan) return;

    for (final barcode in barcodeCapture.barcodes) {
      final value = barcode.rawValue;
      if (value == null) continue;

      _isProcessingScan = true;

      if (mounted) {
        setState(() {
          scannedValue = value;
        });
      }

      await _scannerController.stop();

      try {
        await widget.callback(value);
      } finally {
        if (!mounted) return;

        _isProcessingScan = false;
        await _scannerController.start();
      }
      break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Scan Barcode')),
      body: Column(
        children: [
          Expanded(
            flex: 4,
            child: MobileScanner(
              controller: _scannerController,
              onDetect: _handleBarcodeCapture,
            ),
          ),
          Expanded(
            flex: 1,
            child: Center(
              child: Text(
                scannedValue ?? 'Scan something',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
