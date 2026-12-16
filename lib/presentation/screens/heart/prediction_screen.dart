import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/ai_doctor_sheet.dart';

class HeartPredictionScreen extends StatefulWidget {
  const HeartPredictionScreen({super.key});
  @override
  State<HeartPredictionScreen> createState() => _HeartPredictionScreenState();
}

class _HeartPredictionScreenState extends State<HeartPredictionScreen> {
  double age = 50, chol = 200, thalachh = 150, trtbps = 120, cp = 0;
  bool _loading = false;

  static const _chestPainLabels = [
    "Typical",
    "Atypical",
    "Non-anginal",
    "Asymptomatic",
  ];

  void _analyze() async {
    setState(() => _loading = true);

    final risk = await ApiService.predictHeartRisk({
      "age": age,
      "sex": 1,
      "cp": cp,
      "trtbps": trtbps,
      "chol": chol,
      "fbs": 0,
      "restecg": 0,
      "thalachh": thalachh,
      "exng": 0,
      "caa": 0,
    });

    if (!mounted) return;
    setState(() => _loading = false);

    _showResultDialog(risk);
  }

  void _showResultDialog(double risk) {
    final bool isHighRisk = risk > 50;
    final Color statusColor = isHighRisk ? AppTheme.alertRed : AppTheme.safeGreen;
    final Color statusBg = isHighRisk ? AppTheme.alertRedSoft : AppTheme.safeGreenSoft;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.78,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          children: [
            // Drag Handle
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),

            // 3D Heart Container
            Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: statusColor.withValues(alpha: 0.2)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: const ModelViewer(
                  src: 'assets/lowpoly_human_heart.glb',
                  autoPlay: true,
                  autoRotate: true,
                  cameraControls: true,
                  backgroundColor: Colors.transparent,
                ),
              ),
            ),

            const SizedBox(height: 22),

            // Status Pill
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: statusBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isHighRisk ? Icons.warning_amber_rounded : Icons.verified_rounded,
                    size: 16,
                    color: statusColor,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    isHighRisk ? "Elevated Cardiac Risk" : "Optimal Heart Profile",
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            Text(
              "${risk.toStringAsFixed(1)}%",
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.5,
                color: AppTheme.darkNavy,
              ),
            ),
            const Text(
              "Predicted Risk Score",
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.auto_awesome_rounded, size: 20),
                label: const Text("Consult Dr. DilProtek AI"),
                onPressed: () {
                  Navigator.pop(ctx);
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => AiDoctorSheet(
                      contextData:
                          "Patient Risk: ${risk.toStringAsFixed(1)}%. Age: ${age.toInt()}. Resting BP: ${trtbps.toInt()} mmHg. Cholesterol: ${chol.toInt()} mg/dL. Max HR: ${thalachh.toInt()} bpm.",
                      initialPrompt:
                          "The patient has a ${risk.toStringAsFixed(1)}% heart disease risk. Provide a personalized diet plan, safe exercise routine, and immediate precautions.",
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Heart Risk Predictor")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info Banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.tealSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.2)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline_rounded, color: AppTheme.primaryTeal, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Adjust your clinical vitals below to run our ML cardiovascular risk model.",
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.slateText,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            _sectionCard(
              icon: Icons.favorite_border_rounded,
              title: "Patient Vitals",
              children: [
                _slider("Age", age, 20, 100, "yrs", (v) => age = v),
                const Divider(),
                _slider("Resting Blood Pressure", trtbps, 90, 200, "mmHg", (v) => trtbps = v),
                const Divider(),
                _slider("Serum Cholesterol", chol, 120, 400, "mg/dL", (v) => chol = v),
              ],
            ),

            const SizedBox(height: 18),

            _sectionCard(
              icon: Icons.speed_rounded,
              title: "Cardiac Metrics",
              children: [
                _slider("Max Heart Rate", thalachh, 60, 220, "bpm", (v) => thalachh = v),
                const Divider(),
                const SizedBox(height: 4),
                const Text(
                  "Chest Pain Type",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.darkNavy,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(_chestPainLabels.length, (index) {
                    final selected = cp.toInt() == index;
                    return ChoiceChip(
                      label: Text(_chestPainLabels[index]),
                      selected: selected,
                      onSelected: (_) => setState(() => cp = index.toDouble()),
                      selectedColor: AppTheme.primaryTeal,
                      backgroundColor: AppTheme.softGrey,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppTheme.slateText,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      side: BorderSide(
                        color: selected ? AppTheme.primaryTeal : AppTheme.borderLight,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      showCheckmark: false,
                    );
                  }),
                ),
              ],
            ),

            const SizedBox(height: 28),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _loading ? null : _analyze,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.analytics_outlined, size: 20),
                          SizedBox(width: 10),
                          Text("Analyze Heart Risk"),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.tealSurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 18, color: AppTheme.primaryTeal),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _slider(
    String label,
    double val,
    double min,
    double max,
    String unit,
    Function(double) set,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.slateText,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.tealSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "${val.toInt()} $unit",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryTealDark,
                ),
              ),
            ),
          ],
        ),
        Slider(
          value: val,
          min: min,
          max: max,
          onChanged: (v) => setState(() => set(v)),
        ),
      ],
    );
  }
}
