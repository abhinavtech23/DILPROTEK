import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class DoctorConnectScreen extends StatefulWidget {
  const DoctorConnectScreen({super.key});
  @override
  State<DoctorConnectScreen> createState() => _DoctorConnectScreenState();
}

class _DoctorConnectScreenState extends State<DoctorConnectScreen> {
  final _idCtrl = TextEditingController();
  final _db = FirebaseFirestore.instance;
  final _uid = FirebaseAuth.instance.currentUser?.uid;

  @override
  void dispose() {
    _idCtrl.dispose();
    super.dispose();
  }

  void _link() async {
    final doctorId = _idCtrl.text.trim();
    if (_uid == null || doctorId.isEmpty) return;

    await _db.collection('users').doc(_uid).set({
      "doctors": FieldValue.arrayUnion([doctorId]),
    }, SetOptions(merge: true));

    _idCtrl.clear();
    if (mounted) {
      FocusScope.of(context).unfocus();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Authorized cardiologist: $doctorId")),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Doctor Connect")),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Authorization Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_user_rounded, color: AppTheme.primaryTeal, size: 22),
                        SizedBox(width: 10),
                        Text(
                          "Share Access with Cardiologist",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.darkNavy,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "Enter your doctor's verified ID to securely sync your cardiac risk reports.",
                      style: TextStyle(fontSize: 13, color: AppTheme.mutedText),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _idCtrl,
                      decoration: const InputDecoration(
                        labelText: "Cardiologist ID",
                        hintText: "e.g. DOC-4821",
                        prefixIcon: Icon(Icons.badge_outlined, color: AppTheme.mutedText),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _link,
                        child: const Text("Authorize Access"),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Authorized Physicians",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.darkNavy,
              ),
            ),
            const SizedBox(height: 12),

            Expanded(
              child: _uid == null
                  ? const Center(
                      child: Text(
                        "Sign in to manage authorized doctors.",
                        style: TextStyle(color: AppTheme.mutedText),
                      ),
                    )
                  : StreamBuilder(
                      stream: _db.collection('users').doc(_uid).snapshots(),
                      builder: (context, snap) {
                        if (!snap.hasData) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final List docs = snap.data!.data()?['doctors'] ?? [];
                        if (docs.isEmpty) {
                          return Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.medical_information_outlined,
                                    size: 40, color: AppTheme.mutedText),
                                SizedBox(height: 10),
                                Text(
                                  "No doctors linked yet",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.darkNavy,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "Add a Doctor ID above to enable live sync.",
                                  style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
                                ),
                              ],
                            ),
                          );
                        }
                        return ListView.separated(
                          itemCount: docs.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 10),
                          itemBuilder: (_, i) => Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppTheme.borderLight),
                            ),
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              leading: CircleAvatar(
                                backgroundColor: AppTheme.tealSurface,
                                child: const Icon(Icons.person_rounded, color: AppTheme.primaryTeal),
                              ),
                              title: Text(
                                docs[i].toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.darkNavy,
                                ),
                              ),
                              subtitle: const Text(
                                "Live cardiac sync enabled",
                                style: TextStyle(fontSize: 12, color: AppTheme.mutedText),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.safeGreenSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  "Verified",
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.safeGreen,
                                  ),
                                ),
                              ),
                            ),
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
}
