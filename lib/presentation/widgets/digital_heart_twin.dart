import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../core/theme/app_theme.dart';

class DigitalHeartTwin extends StatelessWidget {
  final double riskScore;
  final int? heartRate;
  final double height;

  const DigitalHeartTwin({
    super.key,
    required this.riskScore,
    this.heartRate,
    this.height = 240,
  });

  @override
  Widget build(BuildContext context) {
    final bool isHighRisk = riskScore >= 60;
    final bool isModerateRisk = riskScore >= 30 && riskScore < 60;

    final Color accentColor = isHighRisk
        ? AppTheme.alertRed
        : (isModerateRisk ? AppTheme.warnAmber : AppTheme.safeGreen);
    final Color bgColor = isHighRisk
        ? AppTheme.alertRedSoft
        : (isModerateRisk ? AppTheme.warnAmberSoft : AppTheme.safeGreenSoft);
    final String statusLabel = isHighRisk
        ? "High Strain Detected"
        : (isModerateRisk ? "Moderate Strain" : "Optimal Rhythm");

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.28),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: const ModelViewer(
              src: 'assets/lowpoly_human_heart.glb',
              alt: "3D Digital Twin of Heart",
              ar: false,
              autoRotate: true,
              autoPlay: true,
              cameraControls: true,
              backgroundColor: Colors.transparent,
            ),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.view_in_ar_rounded, size: 14, color: AppTheme.primaryTeal),
                  SizedBox(width: 4),
                  Text(
                    "3D Twin",
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.darkNavy,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppTheme.darkNavy.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.monitor_heart_rounded, color: accentColor, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        statusLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                if (heartRate != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Text(
                      "$heartRate bpm",
                      style: const TextStyle(
                        color: AppTheme.darkNavy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
