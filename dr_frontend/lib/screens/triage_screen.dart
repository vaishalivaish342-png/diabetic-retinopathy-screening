import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TriageScreen extends StatefulWidget {
  const TriageScreen({super.key});

  @override
  State<TriageScreen> createState() => _TriageScreenState();
}

class _TriageScreenState extends State<TriageScreen> {
  List<dynamic> queue = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    try {
      final data = await ApiService.getTriageQueue();
      setState(() {
        queue = data;
        isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Priority Triage Queue'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () {
            setState(() => isLoading = true);
            _loadQueue();
          })
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : queue.isEmpty
              ? const Center(child: Text('No patients in queue'))
              : ListView.builder(
                  itemCount: queue.length,
                  itemBuilder: (context, index) {
                    final item = queue[index];
                    final prediction = item['prediction'];
                    final score = item['risk_score'] as double;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getRiskColor(prediction),
                          child: const Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text('Patient ID: ${item['patient_id'].toString().substring(0, 8)}...'),
                        subtitle: Text('Prediction: $prediction\nRisk Score: ${(score * 100).toStringAsFixed(1)}%'),
                        isThreeLine: true,
                        trailing: ElevatedButton(
                          onPressed: () {
                            // Implement navigation to detail/history if needed
                          },
                          child: const Text('Review'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
