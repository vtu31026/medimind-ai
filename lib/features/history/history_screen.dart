import 'package:flutter/material.dart';
import '../../services/health_storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> reports = [];

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  Future<void> loadReports() async {
    reports = await HealthStorageService.getRecords();

    reports = reports.reversed.toList();

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0F172A),

      appBar: AppBar(
        title: const Text("Health History"),
        backgroundColor: Colors.transparent,
        centerTitle: true,
      ),

      body: reports.isEmpty
          ? const Center(
              child: Text(
                "No Health Reports Found",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: reports.length,
              itemBuilder: (context, index) {
                final report = reports[index];

                return Card(
                  color: const Color(0xff1E293B),
                  margin: const EdgeInsets.only(bottom: 18),

                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        report["score"].toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    title: Text(
                      report["date"].toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 6),

                        Text(
                          "Risk: ${report["risk"]}",
                          style: const TextStyle(color: Colors.white70),
                        ),

                        Text(
                          "Tests: ${report["tests"]}",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),

                    trailing: const Icon(
                      Icons.history,
                      color: Colors.cyanAccent,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
