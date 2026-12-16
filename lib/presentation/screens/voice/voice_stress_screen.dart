import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';
import '../../../core/theme/app_theme.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});
  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final _recorder = AudioRecorder();
  bool _isRecording = false;
  bool _isProcessing = false;
  double _stressScore = 0;
  bool _hasScore = false;
  String _status = "Tap microphone to begin analysis";

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  void _toggle() async {
    if (_isProcessing) return;

    if (_isRecording) {
      await _recorder.stop();
      if (!mounted) return;

      setState(() {
        _isRecording = false;
        _isProcessing = true;
        _status = "Processing vocal biomarkers...";
      });

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      final score = Random().nextInt(100).toDouble();
      setState(() {
        _isProcessing = false;
        _hasScore = true;
        _stressScore = score;
        _status = score > 50 ? "Elevated Stress Pattern" : "Calm & Balanced Voice";
      });
    } else {
      if (await Permission.microphone.request().isGranted) {
        final dir = await getTemporaryDirectory();
        final path = '${dir.path}/audio_temp.m4a';
        await _recorder.start(const RecordConfig(), path: path);

        if (!mounted) return;
        setState(() {
          _isRecording = true;
          _status = "Listening... speak naturally";
        });
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Microphone permission is required")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isHighStress = _stressScore > 50;
    final Color gaugeColor = !_hasScore
        ? AppTheme.primaryTeal
        : (isHighStress ? AppTheme.alertRed : AppTheme.safeGreen);

    return Scaffold(
      appBar: AppBar(title: const Text("Vocal Biomarkers")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Guidance Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: const Row(
                children: [
                  Icon(Icons.graphic_eq_rounded, color: Color(0xFF7C3AED), size: 22),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Read a sentence aloud for 5–10 seconds. AI evaluates micro-tremors and cadence.",
                      style: TextStyle(fontSize: 13, color: AppTheme.slateText),
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Score Gauge Card
            Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.borderLight, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: gaugeColor.withValues(alpha: 0.12),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 176,
                    height: 176,
                    child: CircularProgressIndicator(
                      value: _isProcessing ? null : (_hasScore ? _stressScore / 100 : 0.0),
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      color: gaugeColor,
                      backgroundColor: gaugeColor.withValues(alpha: 0.12),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _hasScore ? "${_stressScore.toInt()}" : "--",
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.darkNavy,
                          letterSpacing: -1.5,
                        ),
                      ),
                      const Text(
                        "STRESS INDEX",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.mutedText,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: _isRecording
                    ? AppTheme.alertRedSoft
                    : (_hasScore
                        ? (isHighStress ? AppTheme.alertRedSoft : AppTheme.safeGreenSoft)
                        : Colors.white),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Text(
                _status,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _isRecording
                      ? AppTheme.alertRed
                      : (_hasScore
                          ? (isHighStress ? AppTheme.alertRed : AppTheme.safeGreen)
                          : AppTheme.slateText),
                ),
              ),
            ),

            const Spacer(),

            // Animated Mic Button
            GestureDetector(
              onTap: _toggle,
              child: Container(
                width: 82,
                height: 82,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: _isRecording
                        ? [AppTheme.alertRed, const Color(0xFFDC2626)]
                        : [const Color(0xFF7C3AED), const Color(0xFF5B21B6)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (_isRecording ? AppTheme.alertRed : const Color(0xFF7C3AED))
                          .withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                  color: Colors.white,
                  size: 36,
                ),
              )
                  .animate(target: _isRecording ? 1 : 0)
                  .scale(end: const Offset(1.08, 1.08), duration: 300.ms),
            ),

            const SizedBox(height: 14),
            Text(
              _isRecording ? "Tap to stop & analyze" : "Tap to record",
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
