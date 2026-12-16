import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/repositories/food_repository.dart';

class FoodScreen extends StatefulWidget {
  const FoodScreen({super.key});
  @override
  State<FoodScreen> createState() => _FoodScreenState();
}

class _FoodScreenState extends State<FoodScreen> {
  CameraController? _cam;
  final _repo = FoodRepository();
  final _labeler = ImageLabeler(options: ImageLabelerOptions(confidenceThreshold: 0.6));
  bool _scanning = false;
  bool _cameraUnavailable = false;
  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _repo.loadCsv();
    _initCam();
  }

  @override
  void dispose() {
    _cam?.dispose();
    _labeler.close();
    super.dispose();
  }

  void _initCam() async {
    try {
      final cams = await availableCameras();
      if (cams.isEmpty) {
        if (mounted) setState(() => _cameraUnavailable = true);
        return;
      }

      _cam = CameraController(cams[0], ResolutionPreset.medium, enableAudio: false);
      await _cam!.initialize();
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) setState(() => _cameraUnavailable = true);
    }
  }

  void _scan() async {
    if (_scanning || _cam == null || !_cam!.value.isInitialized) return;
    setState(() => _scanning = true);

    try {
      final img = await _cam!.takePicture();
      final inputImg = InputImage.fromFilePath(img.path);
      final labels = await _labeler.processImage(inputImg);

      Map<String, dynamic>? match;
      for (var l in labels) {
        match = _repo.findFood(l.label);
        if (match != null) break;
      }

      if (!mounted) return;
      setState(() => _result = match);

      if (match == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Food not found in database. Try moving closer.")),
        );
      }
    } catch (e) {
      debugPrint("Scan Error: $e");
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Smart Food Scanner")),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: _buildCameraView(),
              ),
            ),
          ),

          // Bottom Nutrition Sheet
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_result != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _result!['name'],
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ),
                      if ((_result!['sodium'] as num) > 500)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.alertRedSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            "High Sodium",
                            style: TextStyle(
                              color: AppTheme.alertRed,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _statTile(
                          "Sodium",
                          "${_result!['sodium']} mg",
                          isBad: (_result!['sodium'] as num) > 500,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statTile(
                          "Cholesterol",
                          "${_result!['chol']} mg",
                          isBad: (_result!['chol'] as num) > 100,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  const Row(
                    children: [
                      Icon(Icons.restaurant_rounded, color: AppTheme.primaryTeal),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Point your camera at a meal to inspect cardiac nutrition metrics.",
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.slateText,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: (_cameraUnavailable || _scanning) ? null : _scan,
                    icon: _scanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.center_focus_strong_rounded),
                    label: Text(_scanning ? "Analyzing Meal..." : "Scan Food"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraView() {
    if (_cameraUnavailable) {
      return Container(
        color: AppTheme.darkNavy,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.no_photography_rounded, color: Colors.white54, size: 48),
              SizedBox(height: 12),
              Text(
                "Camera unavailable on this device",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }

    if (_cam == null || !_cam!.value.isInitialized) {
      return Container(
        color: AppTheme.darkNavy,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_cam!),
        Center(
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.7),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statTile(String label, String val, {bool isBad = false}) {
    final color = isBad ? AppTheme.alertRed : AppTheme.safeGreen;
    final bg = isBad ? AppTheme.alertRedSoft : AppTheme.safeGreenSoft;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.mutedText,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            val,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
