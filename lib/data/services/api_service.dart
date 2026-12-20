import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class PredictionResult {
  final double riskScore;
  final bool usedFallback;

  const PredictionResult({
    required this.riskScore,
    required this.usedFallback,
  });
}

class ApiService {
  // Try Android emulator host loopback first, then local LAN IP for physical devices.
  static const List<String> _backendUrls = [
    "http://10.0.2.2:5000/predict",
    "http://192.168.29.37:5000/predict",
  ];

  static const String _deepSeekUrl = "https://openrouter.ai/api/v1/chat/completions";
  static const String _deepSeekKey =
      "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";

  static Future<PredictionResult> predictHeartRiskDetailed(
    Map<String, double> data,
  ) async {
    for (final url in _backendUrls) {
      try {
        debugPrint("Connecting to: $url");
        final response = await http
            .post(
              Uri.parse(url),
              headers: {"Content-Type": "application/json"},
              body: jsonEncode(data),
            )
            .timeout(const Duration(seconds: 4));

        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          final score = (body['risk_score'] as num).toDouble();
          return PredictionResult(riskScore: score, usedFallback: false);
        }
      } catch (e) {
        debugPrint("Backend attempt failed ($url): $e");
      }
    }

    return PredictionResult(
      riskScore: _fallbackCalculation(data),
      usedFallback: true,
    );
  }

  static Future<double> predictHeartRisk(Map<String, double> data) async {
    final result = await predictHeartRiskDetailed(data);
    return result.riskScore;
  }

  static Future<String> getChatResponse(String query) async {
    try {
      final response = await http.post(
        Uri.parse(_deepSeekUrl),
        headers: {
          "Authorization": "Bearer $_deepSeekKey",
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "model": "deepseek/deepseek-r1",
          "messages": [
            {
              "role": "system",
              "content": "You are DilProtek, a cardiac assistant. Be brief.",
            },
            {"role": "user", "content": query},
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['choices'] != null && (data['choices'] as List).isNotEmpty) {
          return data['choices'][0]['message']['content'];
        }
      }
      return "I am currently offline. Please check connection.";
    } catch (e) {
      return "Connection Error: $e";
    }
  }

  static double _fallbackCalculation(Map<String, double> d) {
    double score = 12;
    if ((d['cp'] ?? 0) > 0) score += 18;
    if ((d['chol'] ?? 0) > 240) score += 15;
    if ((d['trtbps'] ?? 0) > 140) score += 12;
    if ((d['age'] ?? 0) > 50) score += 12;
    if ((d['exng'] ?? 0) > 0) score += 12;
    if ((d['oldpeak'] ?? 0) > 1.5) score += 10;
    return score > 99 ? 99 : score;
  }
}
