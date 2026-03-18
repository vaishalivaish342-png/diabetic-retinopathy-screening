import 'dart:io';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

class PatientDetailScreen extends StatelessWidget {
  final String patientId;
  final String patientName;
  final Map<String, dynamic> result;
  final String localImagePath;

  const PatientDetailScreen({
    super.key,
    required this.patientId,
    required this.patientName,
    required this.result,
    required this.localImagePath,
  });

  Color _getRiskColor(String prediction) {
    switch (prediction) {
      case 'Normal': return Colors.green;
      case 'Mild DR': return Colors.yellow[700]!;
      case 'Moderate DR': return Colors.orange;
      case 'Severe DR': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pred = result['prediction'];
    final score = result['risk_score'] * 100;
    
    return Scaffold(
      appBar: AppBar(title: const Text('Screening Result')),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: _getRiskColor(pred).withOpacity(0.1),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Text(patientName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('ID: $patientId', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: _getRiskColor(pred),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pred,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Risk Score: ${score.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 16)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Explainable AI Result', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Text('The heatmap highlights areas where the AI detected signs of disease.'),
                  const SizedBox(height: 16),
                  // We simulate the gradcam overlay by showing a placeholder side by side
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Original'),
                            const SizedBox(height: 8),
                            Image.file(File(localImagePath), height: 150, fit: BoxFit.cover),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            const Text('Grad-CAM'),
                            const SizedBox(height: 8),
                            // In a real app we load Image.network from backendUrl + result['gradcam_url']
                            Container(
                              height: 150,
                              color: Colors.grey[300],
                              child: const Center(child: Text('AI Heatmap\n(Mocked)', textAlign: TextAlign.center,)),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const DashboardScreen()),
                          (route) => false,
                        );
                      },
                      child: const Text('Back to Dashboard', style: TextStyle(fontSize: 18)),
                    ),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
