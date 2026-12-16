import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../core/theme/app_theme.dart';
import '../presentation/widgets/ai_doctor_sheet.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  File? _image;
  bool _isScanning = false;

  void _pickAndScan() async {
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.gallery);

    if (photo != null) {
      setState(() {
        _image = File(photo.path);
        _isScanning = true;
      });

      final inputImage = InputImage.fromFilePath(photo.path);
      final textRecognizer = TextRecognizer();
      final recognizedText = await textRecognizer.processImage(inputImage);

      if (!mounted) return;
      setState(() => _isScanning = false);

      if (recognizedText.text.length < 10) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No readable medical text found. Try a clearer image.")),
        );
        return;
      }

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AiDoctorSheet(
          contextData: recognizedText.text,
          initialPrompt:
              "Analyze this medical report. Explain the values clearly, flag abnormal results, and suggest next steps.",
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Lab Report Decoder")),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.tealSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryTeal, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Upload a blood panel or prescription image for instant OCR & AI interpretation.",
                      style: TextStyle(fontSize: 13, color: AppTheme.slateText),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Upload / Preview Card
            Expanded(
              child: GestureDetector(
                onTap: _isScanning ? null : _pickAndScan,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.borderLight, width: 1.5),
                  ),
                  child: _image == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                color: AppTheme.tealSurface,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.document_scanner_rounded,
                                size: 38,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              "Tap to select a lab report",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.darkNavy,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Supports blood tests, lipid panels & prescriptions",
                              style: TextStyle(fontSize: 13, color: AppTheme.mutedText),
                            ),
                          ],
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.file(_image!, fit: BoxFit.contain),
                        ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isScanning ? null : _pickAndScan,
                icon: _isScanning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file_rounded),
                label: Text(_isScanning ? "Decoding Report..." : "Upload & Analyze"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
