import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/health_report.dart';
import '../../../data/services/api_service.dart';
import '../../widgets/ai_doctor_sheet.dart';
import '../../widgets/digital_heart_twin.dart';

class HeartPredictionScreen extends StatefulWidget {
  const HeartPredictionScreen({super.key});
  @override
  State<HeartPredictionScreen> createState() => _HeartPredictionScreenState();
}

class _HeartPredictionScreenState extends State<HeartPredictionScreen> {
  double age = 50;
  double trtbps = 120;
  double chol = 200;
  double thalachh = 150;
  double oldpeak = 1.0;
  int sex = 1; // 1 = Male, 0 = Female
  int cp = 0; // 0..3
  bool highFbs = false; // > 120 mg/dL
  bool exng = false; // Exercise-induced angina
  bool _loading = false;

  static const _chestPainLabels = [
    "Typical",
    "Atypical",
    "Non-anginal",
    "Asymptomatic",
  ];

  Future<void> _analyze() async {
    setState(() => _loading = true);

    final payload = <String, double>{
      "age": age,
      "sex": sex.toDouble(),
      "cp": cp.toDouble(),
      "trtbps": trtbps,
      "chol": chol,
      "fbs": highFbs ? 1.0 : 0.0,
      "restecg": 0.0,
      "thalachh": thalachh,
      "exng": exng ? 1.0 : 0.0,
      "caa": 0.0,
      "oldpeak": oldpeak,
      "slp": 1.0,
      "thall": 2.0,
    };

    final result = await ApiService.predictHeartRiskDetailed(payload);
    final report = HealthReport(
      riskScore: result.riskScore,
      age: age,
      sex: sex,
      cp: cp,
      trtbps: trtbps,
      chol: chol,
      fbs: highFbs ? 1 : 0,
      thalachh: thalachh,
      exng: exng ? 1 : 0,
      oldpeak: oldpeak,
      source: result.usedFallback ? 'local_fallback' : 'ml_backend',
      createdAt: DateTime.now(),
    );

    await _saveReport(report);

    if (!mounted) return;
    setState(() => _loading = false);

    _showResultDialog(report, result.usedFallback);
  }

  Future<void> _saveReport(HealthReport report) async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) return;
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('health_reports')
          .add(report.toMap());
    } catch (e) {
      debugPrint("Failed to save health report: $e");
    }
  }

  void _showResultDialog(HealthReport report, bool usedFallback) {
    final double risk = report.riskScore;
    final bool isHighRisk = risk >= 60;
    final bool isModerate = risk >= 30 && risk < 60;
    final Color statusColor = isHighRisk
        ? AppTheme.alertRed
        : (isModerate ? AppTheme.warnAmber : AppTheme.safeGreen);
    final Color statusBg = isHighRisk
        ? AppTheme.alertRedSoft
        : (isModerate ? AppTheme.warnAmberSoft : AppTheme.safeGreenSoft);
    final String riskLabel = isHighRisk
        ? "Elevated Cardiac Risk"
        : (isModerate ? "Moderate Cardiac Risk" : "Optimal Heart Profile");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.84,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
        child: Column(
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 18),

            DigitalHeartTwin(
              riskScore: risk,
              heartRate: report.thalachh.toInt(),
              height: 220,
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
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
                        isHighRisk
                            ? Icons.warning_amber_rounded
                            : (isModerate ? Icons.info_outline_rounded : Icons.verified_rounded),
                        size: 16,
                        color: statusColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        riskLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.softGrey,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Text(
                    usedFallback ? "Offline Model" : "ML Server",
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.mutedText,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              "${risk.toStringAsFixed(1)}%",
              style: const TextStyle(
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

            const SizedBox(height: 16),

            Row(
              children: [
                _resultStat("BP", "${report.trtbps.toInt()} mmHg"),
                const SizedBox(width: 10),
                _resultStat("Chol", "${report.chol.toInt()} mg/dL"),
                const SizedBox(width: 10),
                _resultStat("Max HR", "${report.thalachh.toInt()} bpm"),
              ],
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
                          "Patient Risk: ${risk.toStringAsFixed(1)}%. Age: ${report.age.toInt()}, Sex: ${report.sex == 1 ? 'Male' : 'Female'}. Resting BP: ${report.trtbps.toInt()} mmHg. Cholesterol: ${report.chol.toInt()} mg/dL. Max HR: ${report.thalachh.toInt()} bpm. Chest Pain: ${_chestPainLabels[report.cp]}. Fasting Blood Sugar >120: ${report.fbs == 1 ? 'Yes' : 'No'}. Exercise Angina: ${report.exng == 1 ? 'Yes' : 'No'}.",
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

  Widget _resultStat(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.softGrey,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.mutedText,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(title: const Text("Heart Risk Predictor")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
                  Icon(Icons.info_outline_rounded, color: AppTheme.primaryTeal, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Adjust your clinical vitals below to run our ML cardiovascular risk model and update your 3D Digital Heart Twin.",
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
                const Text(
                  "Biological Sex",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.slateText,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _sexChip("Male", 1),
                    const SizedBox(width: 10),
                    _sexChip("Female", 0),
                  ],
                ),
                const Divider(),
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
                _slider(
                  "ST Depression (Oldpeak)",
                  oldpeak,
                  0.0,
                  6.0,
                  "mm",
                  (v) => oldpeak = double.parse(v.toStringAsFixed(1)),
                  isDecimal: true,
                ),
                const Divider(),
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
                    final selected = cp == index;
                    return ChoiceChip(
                      label: Text(_chestPainLabels[index]),
                      selected: selected,
                      onSelected: (_) => setState(() => cp = index),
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
                const Divider(),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppTheme.primaryTeal,
                  title: const Text(
                    "Fasting Blood Sugar > 120 mg/dL",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  value: highFbs,
                  onChanged: (v) => setState(() => highFbs = v),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppTheme.primaryTeal,
                  title: const Text(
                    "Exercise-Induced Angina",
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  value: exng,
                  onChanged: (v) => setState(() => exng = v),
                ),
              ],
            ),

            const SizedBox(height: 24),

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

            if (uid != null) ...[
              const SizedBox(height: 28),
              const Text(
                "Recent Assessments",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.darkNavy,
                ),
              ),
              const SizedBox(height: 10),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .collection('health_reports')
                    .orderBy('created_at', descending: true)
                    .limit(5)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox.shrink();
                  }
                  final docs = snapshot.data!.docs;
                  if (docs.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: const Text(
                        "No saved assessments yet. Run an analysis above to log your baseline.",
                        style: TextStyle(fontSize: 13, color: AppTheme.mutedText),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: docs.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final report = HealthReport.fromMap(docs[i].id, docs[i].data());
                      final high = report.riskScore >= 60;
                      final mod = report.riskScore >= 30 && report.riskScore < 60;
                      final color = high
                          ? AppTheme.alertRed
                          : (mod ? AppTheme.warnAmber : AppTheme.safeGreen);
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _showResultDialog(
                          report,
                          report.source == 'local_fallback',
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.borderLight),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "${report.riskScore.toInt()}%",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "BP ${report.trtbps.toInt()} • Chol ${report.chol.toInt()} • HR ${report.thalachh.toInt()}",
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.darkNavy,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      "${report.createdAt.day}/${report.createdAt.month}/${report.createdAt.year} • ${_chestPainLabels[report.cp.clamp(0, 3)]}",
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.mutedText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppTheme.mutedText,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sexChip(String label, int value) {
    final selected = sex == value;
    return Expanded(
      child: ChoiceChip(
        label: Center(child: Text(label)),
        selected: selected,
        onSelected: (_) => setState(() => sex = value),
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
    Function(double) set, {
    bool isDecimal = false,
  }) {
    final display = isDecimal ? val.toStringAsFixed(1) : val.toInt().toString();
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
                "$display $unit",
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
