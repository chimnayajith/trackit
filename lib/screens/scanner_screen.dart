import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/user_service.dart';
import 'user_details_screen.dart';
import 'unknown_student.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key});

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> with WidgetsBindingObserver {
  bool _isProcessing = false;
  bool _torchOn = false;
  String _errorMessage = '';
  bool _hasPermission = false;
  final _rollNumberController = TextEditingController();
  
  late MobileScannerController _controller;
  final UserService _userService = UserService();
  
  static const Color primaryColor = Color(0xFFa21846);
  
  @override
  void initState() {
    super.initState();
    
    // Create a fresh controller - important to avoid state issues
    _controller = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      facing: CameraFacing.back,
      formats: [BarcodeFormat.code128],
      torchEnabled: false,
      returnImage: false,
    );
    
    WidgetsBinding.instance.addObserver(this);

    // Pre-load users
    _userService.loadUsers().then((_) {
      debugPrint("Users loaded successfully");
    }).catchError((error) {
      debugPrint("Failed to load users: $error");
    });
    
    // Small delay before starting scanner
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _startScanner();
    });
  }
  
  void _startScanner() {
    try {
      debugPrint("Starting scanner...");
      _controller.start().then((_) {
        debugPrint("Scanner started successfully");
        if (mounted) {
          setState(() {
            _hasPermission = true;
            _errorMessage = '';
          });
        }
      }).catchError((error) {
        debugPrint("Scanner start error: $error");
        if (mounted) {
          setState(() {
            _errorMessage = "Failed to start scanner: $error";
            _hasPermission = false;
          });
        }
      });
    } catch (e) {
      debugPrint("Scanner initialization error: $e");
      setState(() {
        _errorMessage = "Scanner initialization error: $e";
      });
    }
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startScanner();
    } else if (state == AppLifecycleState.paused) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _rollNumberController.dispose();
    
    try {
      // Turn off torch if it's on
      if (_torchOn) {
        _controller.toggleTorch();
      }
      
      // Always dispose controller
      _controller.dispose();
    } catch (e) {
      debugPrint("Error during disposal: $e");
    }
    
    super.dispose();
  }

  void _processRollNumber(String rollNumber) async {
    debugPrint("Processing roll number: $rollNumber");
    
    if (_isProcessing) {
      debugPrint("Already processing, ignoring");
      return;
    }
    
    setState(() {
      _isProcessing = true;
    });
    
    // Turn off torch if it's on
    if (_torchOn) {
      try {
        await _controller.toggleTorch();
        setState(() {
          _torchOn = false;
        });
      } catch (e) {
        debugPrint("Failed to toggle torch: $e");
      }
    }
    
    if (!mounted) return;
    
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        title: Text('Processing'),
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 16),
            Expanded(child: Text('Looking up student...')),
          ],
        ),
      ),
    );
    
    try {
      final user = await _userService.findUserByRoll(rollNumber);
      debugPrint("Search result: ${user != null ? 'Found' : 'Not found'}");
      
      if (!mounted) return;
      
      // Close the dialog
      Navigator.of(context).pop();
      
      if (user != null) {
        debugPrint("Navigating to details for: ${user.name}");
        
        // Navigate to details
        await Navigator.push(
          context, 
          MaterialPageRoute(
            builder: (context) => UserDetailsScreen(user: user),
          ),
        );
        
        // Reset state when returning
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      } else {
        // Navigate to user not found screen
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UserNotFoundScreen(
              scannedId: rollNumber,
              onScanAgain: () {
                Navigator.pop(context);
                setState(() {
                  _isProcessing = false;
                });
              },
              onEnterManually: () {
                Navigator.pop(context);
                setState(() {
                  _isProcessing = false;
                });
                _showManualInputDialog();
              },
            ),
          ),
        );
        
        // Reset state when returning
        if (mounted) {
          setState(() {
            _isProcessing = false;
          });
        }
      }
    } catch (e) {
      debugPrint("Error processing roll number: $e");
      
      if (!mounted) return;
      
      // Close loading dialog
      Navigator.of(context).pop();
      
      // Show error dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Error'),
          content: Text('Failed to process: $e'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isProcessing = false;
                });
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) {
      debugPrint("Already processing, ignoring barcode");
      return;
    }
    
    final List<Barcode> barcodes = capture.barcodes;
    
    if (barcodes.isNotEmpty && barcodes[0].rawValue != null) {
      final String scannedData = barcodes[0].rawValue!;
      debugPrint("Detected barcode: $scannedData");
      _processRollNumber(scannedData);
    }
  }

  void _showManualInputDialog() {
  _rollNumberController.clear();
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Enter Roll Number'),
      content: SingleChildScrollView(  // Add this wrapper
        child: TextField(
          controller: _rollNumberController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'e.g., AM.SC.U4CSE23020',
            labelText: 'Roll Number',
            border: OutlineInputBorder(),
          ),
          textInputAction: TextInputAction.go,
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              Navigator.pop(context);
              _processRollNumber(value);
            }
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_rollNumberController.text.isNotEmpty) {
              Navigator.pop(context);
              _processRollNumber(_rollNumberController.text);
            }
          },
          child: const Text('SEARCH'),
        ),
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final darkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = darkMode ? Colors.black : const Color(0xFFF5F5F5);
    
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Stack(
        children: [
          // Slanted background using ClipPath
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 420,
            child: ClipPath(
              clipper: SlantedClipper(),
              child: Container(
                decoration: const BoxDecoration(
                  color: primaryColor,
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              child: Column(
              children: [
                // Header section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      // Logo placeholder
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            'LOGO',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // App title
                      const Text(
                        'TrackIt',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Subtitle
                      const Text(
                        'Student ID Scanner',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Scanner area - ID card sized
                Center(
                  child: Container(
                    width: 400, // ID card width (approx 3.375 inches * 96 dpi)
                    height: 250, // ID card height (approx 2.125 inches * 96 dpi)
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _errorMessage.isNotEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.error_outline, color: Colors.red, size: 32),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Scanner Error',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      _errorMessage,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _startScanner,
                                    child: const Text('Try Again'),
                                  ),
                                ],
                              ),
                            )
                          : MobileScanner(
                              onDetect: _onDetect,
                              controller: _controller,
                              errorBuilder: (context, error, child) {
                                final String errorMsg = error.toString();
                                debugPrint("Scanner error: $errorMsg");
                                setState(() {
                                  _errorMessage = errorMsg;
                                });
                                return Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.error_outline, color: Colors.red, size: 32),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Camera Error',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        child: Text(
                                          errorMsg,
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                // Instructions text
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        'Position the ID card within the camera view',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: darkMode ? Colors.white : Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Or tap the keyboard to enter manually',
                        style: TextStyle(
                          fontSize: 14,
                          color: darkMode ? Colors.white70 : Colors.black54,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30), // Add some padding before controls
                // Bottom controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  child: Column(
                    children: [
                      // Scanner status indicator
                      if (!_hasPermission)
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.orange, width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.camera_alt_outlined,
                                color: Colors.orange,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Initializing Camera...',
                                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      // Manual entry button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _showManualInputDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primaryColor,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: primaryColor, width: 2),
                            ),
                            elevation: 0,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.keyboard, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Enter Manually',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            )
          ),
        ],
      ),
    );
  }
}

class SlantedClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    
    // Start from top-left
    path.moveTo(0, 0);
    
    // Go to top-right
    path.lineTo(size.width, 0);
    
    // Go to bottom-right but with a slant (45 degrees)
    path.lineTo(size.width, size.height * 0.7);
    
    // Go to bottom-left with slant
    path.lineTo(0, size.height * 0.9);
    
    // Close the path
    path.close();
    
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}