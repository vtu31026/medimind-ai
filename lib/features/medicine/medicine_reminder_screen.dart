import 'package:flutter/material.dart';

class MedicineReminderScreen extends StatelessWidget {
  const MedicineReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0B1120),
      appBar: AppBar(
        title: const Text("Medicine Reminder"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Card(
              color: const Color(0xff1E293B),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.green,
                  child: Icon(Icons.medication, color: Colors.white),
                ),
                title: const Text(
                  "Paracetamol",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  "8:00 AM",
                  style: TextStyle(color: Colors.white70),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.greenAccent,
                  ),
                  onPressed: () {},
                ),
              ),
            ),

            const SizedBox(height: 15),

            Card(
              color: const Color(0xff1E293B),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Colors.orange,
                  child: Icon(Icons.medication_liquid, color: Colors.white),
                ),
                title: const Text(
                  "Vitamin D",
                  style: TextStyle(color: Colors.white),
                ),
                subtitle: const Text(
                  "9:00 PM",
                  style: TextStyle(color: Colors.white70),
                ),
                trailing: IconButton(
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.greenAccent,
                  ),
                  onPressed: () {},
                ),
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text("Add Medicine"),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back),
                label: const Text("Back"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
