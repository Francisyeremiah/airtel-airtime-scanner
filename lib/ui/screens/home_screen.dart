import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:airtel_airtime_scanner/services/scan_image_file.dart';
import 'package:airtel_airtime_scanner/ui/components/copy_button.dart';
import 'package:airtel_airtime_scanner/ui/components/recharge_button.dart';
import 'package:airtel_airtime_scanner/ui/screens/scan_screen.dart';
import '../../services/open_gallery.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextRecognizer _textRecognizer = GoogleMlKit.vision.textRecognizer();
  bool _isScanning = false;
  String _extractedCode = "";
  XFile? _imageFile;

  // Define the Red Brown Color Palette
  static const Color primaryRedBrown = Color(0xFF8B0000); // Dark Red/Mahogany
  static const Color accentBrown = Color(0xFF5D2E2E);

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  void _startScanning() async {
    if (_imageFile == null) return;

    setState(() {
      _isScanning = true;
      _extractedCode = "";
    });

    try {
      final result = await scanImageFile(
        imageFile: File(_imageFile!.path),
        textRecognizer: _textRecognizer,
      );
      if (result != null) {
        setState(() {
          _extractedCode = result;
        });
      }
    } catch (e) {
      debugPrint('Error scanning image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to read text from image.")),
      );
    }
    setState(() {
      _isScanning = false;
    });
  }

  void _pickPhoto() async {
    if (_imageFile == null) {
      final pickedImage = await openGallery();
      setState(() {
        _imageFile = pickedImage;
      });
    } else {
      setState(() {
        _imageFile = null;
        _extractedCode = "";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // Keep status bar icons white
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF8F7), // Very subtle warm white
        appBar: _buildModernAppBar(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 24),
                _buildImagePreview(),
                const SizedBox(height: 30),
                _buildScanningDashboard(),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: _buildModernActionButtons(),
      ),
    );
  }

  // --- REDESIGNED APP BAR ---
  PreferredSizeWidget _buildModernAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(100),
      child: Container(
        padding: const EdgeInsets.only(top: 40, left: 20, right: 20),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryRedBrown, accentBrown],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(30),
            bottomRight: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  "Airtel Scanner",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  "Fast Airtime Extraction",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const IconButton(
                onPressed: null,
                icon: Icon(Icons.bolt_rounded, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: primaryRedBrown.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _imageFile != null
          ? Stack(
              fit: StackFit.expand,
              children: [
                Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton.filledTonal(
                    onPressed: _pickPhoto,
                    style: IconButton.styleFrom(
                      backgroundColor: primaryRedBrown,
                    ),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ),
              ],
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_a_photo_outlined,
                  size: 64,
                  color: primaryRedBrown,
                ),
                const SizedBox(height: 16),
                Text(
                  "Upload Scratch Card",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.brown.shade800,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildScanningDashboard() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _isScanning
          ? const Column(
              children: [
                CircularProgressIndicator(
                  strokeWidth: 3,
                  color: primaryRedBrown,
                ),
                SizedBox(height: 16),
                Text(
                  "Analyzing image...",
                  style: TextStyle(color: primaryRedBrown),
                ),
              ],
            )
          : _extractedCode.isNotEmpty
          ? _buildResultCard()
          : _imageFile != null
          ? SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _startScanning,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text("EXTRACT NOW"),
                style: FilledButton.styleFrom(
                  backgroundColor: primaryRedBrown,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F1), // Soft red tint
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryRedBrown.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          const Text(
            "PIN EXTRACTED",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: primaryRedBrown,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(
            _extractedCode,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              color: accentBrown,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: RechargeButton(code: _extractedCode)),
              const SizedBox(width: 12),
              Expanded(child: CopyButton(code: _extractedCode)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModernActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: FloatingActionButton.extended(
              heroTag: "pick",
              onPressed: _pickPhoto,
              backgroundColor: Colors.white,
              foregroundColor: primaryRedBrown,
              elevation: 4,
              icon: Icon(
                _imageFile == null ? Icons.photo_library : Icons.refresh,
              ),
              label: Text(_imageFile == null ? "Gallery" : "Replace"),
            ),
          ),
          const SizedBox(width: 16),
          FloatingActionButton(
            heroTag: "scan",
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ScanScreen()),
            ),
            backgroundColor: primaryRedBrown,
            elevation: 4,
            child: const Icon(Icons.camera_alt_rounded, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
