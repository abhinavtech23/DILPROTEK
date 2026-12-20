import 'package:cloud_firestore/cloud_firestore.dart';

class HealthReport {
  final String id;
  final double riskScore;
  final double age;
  final int sex;
  final int cp;
  final double trtbps;
  final double chol;
  final int fbs;
  final double thalachh;
  final int exng;
  final double oldpeak;
  final String source;
  final DateTime createdAt;

  const HealthReport({
    this.id = '',
    required this.riskScore,
    required this.age,
    required this.sex,
    required this.cp,
    required this.trtbps,
    required this.chol,
    required this.fbs,
    required this.thalachh,
    required this.exng,
    required this.oldpeak,
    required this.source,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'risk_score': riskScore,
        'age': age,
        'sex': sex,
        'cp': cp,
        'trtbps': trtbps,
        'chol': chol,
        'fbs': fbs,
        'thalachh': thalachh,
        'exng': exng,
        'oldpeak': oldpeak,
        'source': source,
        'created_at': Timestamp.fromDate(createdAt),
      };

  factory HealthReport.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['created_at'];
    return HealthReport(
      id: id,
      riskScore: (map['risk_score'] as num?)?.toDouble() ?? 0,
      age: (map['age'] as num?)?.toDouble() ?? 50,
      sex: (map['sex'] as num?)?.toInt() ?? 1,
      cp: (map['cp'] as num?)?.toInt() ?? 0,
      trtbps: (map['trtbps'] as num?)?.toDouble() ?? 120,
      chol: (map['chol'] as num?)?.toDouble() ?? 200,
      fbs: (map['fbs'] as num?)?.toInt() ?? 0,
      thalachh: (map['thalachh'] as num?)?.toDouble() ?? 150,
      exng: (map['exng'] as num?)?.toInt() ?? 0,
      oldpeak: (map['oldpeak'] as num?)?.toDouble() ?? 0,
      source: map['source'] as String? ?? 'ml_backend',
      createdAt: ts is Timestamp ? ts.toDate() : DateTime.now(),
    );
  }
}
