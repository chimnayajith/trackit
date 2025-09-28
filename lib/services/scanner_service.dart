import 'dart:async';
import 'package:mobile_scanner/mobile_scanner.dart';

enum ScannerStatus {
  ready,
  scanning,
  success,
  error,
}

class ScanResult {
  final String data;
  final BarcodeFormat format;
  
  ScanResult({required this.data, required this.format});
}

class ScannerService {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
    torchEnabled: false,
  );
  
  MobileScannerController get controller => _controller;
  
  ScannerStatus _status = ScannerStatus.ready;
  ScannerStatus get status => _status;
  
  // Stream controller to broadcast scan results
  final StreamController<ScanResult> _scanResultController = 
      StreamController<ScanResult>.broadcast();
  Stream<ScanResult> get onScan => _scanResultController.stream;
  
  // Process barcode capture and emit results
  void processCapture(BarcodeCapture capture) {
    if (_status == ScannerStatus.scanning) return;
    
    _status = ScannerStatus.scanning;
    
    final List<Barcode> barcodes = capture.barcodes;
    
    if (barcodes.isNotEmpty && barcodes[0].rawValue != null) {
      final barcode = barcodes[0];
      final BarcodeFormat format = barcode.format;
      final String data = barcode.rawValue!;
      
      _scanResultController.add(ScanResult(
        data: data,
        format: format,
      ));
      
      _status = ScannerStatus.success;
    } else {
      _status = ScannerStatus.error;
    }
  }
  
  // Toggle flashlight
  Future<void> toggleFlash() async {
    await _controller.toggleTorch();
  }
  
  // Switch camera
  Future<void> switchCamera() async {
    await _controller.switchCamera();
  }
  
  // Reset scanner to ready state
  void resetScanner() {
    _status = ScannerStatus.ready;
  }
  
  // Dispose resources
  void dispose() {
    _controller.dispose();
    _scanResultController.close();
  }
}