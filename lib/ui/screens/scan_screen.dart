import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:airtel_airtime_scanner/ui/components/copy_button.dart';
import 'package:airtel_airtime_scanner/ui/components/recharge_button.dart';
import '../../utils/filter_utils.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final TextRecognizer _textRecognizer = GoogleMlKit.vision.textRecognizer();
  String? _extractedCode;
  bool _shouldDetect = true;
  CameraController? _cameraController;

  // Red Brown Palette
  static const Color primaryRedBrown = Color(0xFF8B0000);
  static const Color accentBrown = Color(0xFF5D2E2E);

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  void _initCamera() async {
    List<CameraDescription> cameras = await availableCameras();
    if (cameras.isEmpty) return;

    _cameraController = CameraController(
      cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
    );

    try {
      await _cameraController?.initialize();
      if (!mounted) return;

      setState(() {});

      await _cameraController?.startImageStream((image) async {
        if (_shouldDetect) {
          RecognizedText? recognizedText = await _detect(image: image);
          if (mounted && recognizedText != null) {
            String filteredCode = filter(recognizedText) ?? "";

            if (filteredCode.isNotEmpty) {
              setState(() {
                _extractedCode = filteredCode;
              });
              _shouldDetect = false;
              await Future.delayed(const Duration(seconds: 4));
              if (mounted) {
                setState(() {
                  _extractedCode = null; // Clear to allow next scan
                  _shouldDetect = true;
                });
              }
            }
          }
        }
      });
    } catch (e) {
      debugPrint('Camera error: $e');
    }
  }

  Future<RecognizedText?> _detect({required CameraImage image}) async {
    InputImage? inputImage = _inputImage(image: image);
    if (inputImage != null) {
      return await _textRecognizer.processImage(inputImage);
    }
    return null;
  }

  InputImage? _inputImage({required CameraImage image}) {
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null) return null;

    return InputImage.fromBytes(
      bytes: _concatenatePlanes(image.planes),
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _concatenatePlanes(List<Plane> planes) {
    final WriteBuffer allBytes = WriteBuffer();
    for (var plane in planes) {
      allBytes.putUint8List(plane.bytes);
    }
    return allBytes.done().buffer.asUint8List();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: const Color(0xFFFDF8F7),
        appBar: _buildModernAppBar(),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildCameraPreview(),
                const SizedBox(height: 24),
                _buildStatusIndicator(),
                const SizedBox(height: 20),
                if (_extractedCode != null) _buildResultCard(),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Styled App Bar matching the Home Screen's Red-Brown theme
  PreferredSizeWidget _buildModernAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(80),
      child: Container(
        padding: const EdgeInsets.only(top: 30),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryRedBrown, accentBrown],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(25),
            bottomRight: Radius.circular(25),
          ),
        ),
        child: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          title: const Text(
            "Live Scanner",
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.height * 0.45,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: primaryRedBrown.withOpacity(0.2),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _cameraController != null && _cameraController!.value.isInitialized
          ? Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_cameraController!),
                Center(
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.7,
                    height: 80,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: _extractedCode != null
                            ? Colors.greenAccent
                            : Colors.white.withOpacity(0.6),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(
                strokeCap: StrokeCap.round,
                color: primaryRedBrown,
              ),
            ),
    );
  }

  Widget _buildStatusIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _shouldDetect ? Icons.center_focus_weak : Icons.pause_circle_filled,
          size: 20,
          color: _shouldDetect ? primaryRedBrown : Colors.grey,
        ),
        const SizedBox(width: 8),
        Text(
          _shouldDetect ? "FOCUS ON THE SCRATCH AREA" : "PIN DETECTED",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: _shouldDetect ? primaryRedBrown : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildResultCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: primaryRedBrown,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: primaryRedBrown.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            "PIN RECOGNIZED",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: Colors.white.withOpacity(0.7),
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          SelectableText(
            _extractedCode!,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 3.0,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: RechargeButton(code: _extractedCode!)),
              const SizedBox(width: 12),
              Expanded(child: CopyButton(code: _extractedCode!)),
            ],
          ),
        ],
      ),
    );
  }
}
