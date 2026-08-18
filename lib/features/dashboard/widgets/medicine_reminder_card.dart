import 'package:flutter/material.dart';

import '../../medicine/medicine_screen.dart';
import '../../../models/medicine.dart';
import '../../../services/medicine_service.dart';

class MedicineReminderCard extends StatefulWidget {
  const MedicineReminderCard({super.key});

  @override
  State<MedicineReminderCard> createState() => _MedicineReminderCardState();
}

class _MedicineReminderCardState extends State<MedicineReminderCard>
    with SingleTickerProviderStateMixin {
  List<Medicine> medicines = [];
  bool loading = true;

  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _animationController.forward();

    loadMedicines();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // =========================================================
  // LOAD MEDICINES
  // =========================================================

  Future<void> loadMedicines() async {
    if (mounted) {
      setState(() {
        loading = true;
      });
    }

    final allMedicines = await MedicineService.getMedicines();

    if (!mounted) return;

    final now = DateTime.now();

    final todayString = "${now.day}/${now.month}/${now.year}";

    final todayMedicines = allMedicines.where((medicine) {
      // Daily medicines are always part of today's schedule.
      if (medicine.repeat.toLowerCase() == "daily") {
        return true;
      }

      // Once medicines are shown only on their selected date.
      return medicine.date == todayString;
    }).toList();

    // Sort by time where possible.
    todayMedicines.sort((a, b) {
      final aMinutes = _timeToMinutes(a.time);
      final bMinutes = _timeToMinutes(b.time);

      return aMinutes.compareTo(bMinutes);
    });

    setState(() {
      medicines = todayMedicines;
      loading = false;
    });
  }

  // =========================================================
  // TIME SORTING
  // =========================================================

  int _timeToMinutes(String time) {
    try {
      final parts = time.trim().split(" ");

      if (parts.isEmpty) return 9999;

      final timePart = parts[0];

      final timeValues = timePart.split(":");

      if (timeValues.length < 2) return 9999;

      int hour = int.parse(timeValues[0]);
      final int minute = int.parse(timeValues[1]);

      if (parts.length > 1) {
        final period = parts[1].toUpperCase();

        if (period == "PM" && hour != 12) {
          hour += 12;
        }

        if (period == "AM" && hour == 12) {
          hour = 0;
        }
      }

      return hour * 60 + minute;
    } catch (_) {
      return 9999;
    }
  }

  // =========================================================
  // OPEN MEDICINE SCREEN
  // =========================================================

  Future<void> openMedicineScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MedicineScreen()),
    );

    // Refresh dashboard when user comes back.
    await loadMedicines();
  }

  // =========================================================
  // MARK MEDICINE AS TAKEN
  // =========================================================

  Future<void> markTaken(Medicine medicine) async {
    if (medicine.taken) return;

    await MedicineService.markAsTaken(medicine.id);

    await loadMedicines();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${medicine.name} marked as taken"),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final total = medicines.length;

    final taken = medicines.where((medicine) => medicine.taken).length;

    final pending = total - taken;

    final progress = total == 0 ? 0.0 : taken / total;

    return GestureDetector(
      onTap: openMedicineScreen,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff1E293B), Color(0xff0F172A)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .25),
              blurRadius: 25,
              offset: const Offset(0, 15),
            ),
          ],
          border: Border.all(color: Colors.white.withValues(alpha: .06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =====================================================
            // HEADER
            // =====================================================
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xffF59E0B), Color(0xffF97316)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withValues(alpha: .20),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.medication_liquid,
                    color: Colors.white,
                    size: 32,
                  ),
                ),

                const SizedBox(width: 18),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Medicine Reminder",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Today's Schedule",
                        style: TextStyle(color: Colors.white60, fontSize: 14),
                      ),
                    ],
                  ),
                ),

                // =================================================
                // PENDING COUNT
                // =================================================
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    key: ValueKey(pending),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: pending == 0
                          ? Colors.green.withValues(alpha: .20)
                          : Colors.orange.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      pending == 0 ? "Done" : "$pending Left",
                      style: TextStyle(
                        color: pending == 0
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),

            // =====================================================
            // PROGRESS
            // =====================================================
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: Colors.white10,
                    valueColor: const AlwaysStoppedAnimation(Color(0xff10B981)),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Text(
              total == 0
                  ? "No medicines scheduled for today"
                  : "$taken of $total medicines completed",
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),

            const SizedBox(height: 25),

            // =====================================================
            // MEDICINES
            // =====================================================
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 30),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Colors.cyanAccent,
                    strokeWidth: 2,
                  ),
                ),
              )
            else if (medicines.isEmpty)
              _emptyState()
            else
              ...medicines.map(
                (medicine) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _medicineTile(medicine),
                ),
              ),

            const SizedBox(height: 10),

            // =====================================================
            // MANAGE BUTTON
            // =====================================================
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: openMedicineScreen,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: const Icon(Icons.medication_rounded),
                label: const Text(
                  "Manage Medicines",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // MEDICINE TILE
  // =========================================================

  Widget _medicineTile(Medicine medicine) {
    final bool taken = medicine.taken;

    final Color color = taken
        ? Colors.greenAccent
        : _medicineColor(medicine.type);

    final IconData icon = _medicineIcon(medicine.type);

    return GestureDetector(
      onTap: taken ? null : () => markTaken(medicine),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: taken
              ? Colors.green.withValues(alpha: .06)
              : Colors.white.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color.withValues(alpha: taken ? .22 : .10)),
        ),
        child: Row(
          children: [
            // ===================================================
            // ICON
            // ===================================================
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                taken ? Icons.check_rounded : icon,
                color: color,
                size: 28,
              ),
            ),

            const SizedBox(width: 18),

            // ===================================================
            // MEDICINE INFORMATION
            // ===================================================
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    medicine.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      decoration: taken ? TextDecoration.lineThrough : null,
                      decorationColor: Colors.white54,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "${medicine.dosage} • ${medicine.type}",
                    style: const TextStyle(color: Colors.white60, fontSize: 12),
                  ),

                  const SizedBox(height: 7),

                  Row(
                    children: [
                      Icon(Icons.schedule_rounded, color: color, size: 15),

                      const SizedBox(width: 5),

                      Text(
                        medicine.time,
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      const SizedBox(width: 9),

                      Text(
                        medicine.repeat,
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            // ===================================================
            // TAKEN BUTTON
            // ===================================================
            GestureDetector(
              onTap: taken ? null : () => markTaken(medicine),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: taken
                      ? Colors.green.withValues(alpha: .20)
                      : Colors.white.withValues(alpha: .07),
                  border: Border.all(
                    color: taken
                        ? Colors.greenAccent.withValues(alpha: .40)
                        : Colors.white.withValues(alpha: .12),
                  ),
                ),
                child: Icon(
                  taken ? Icons.done_all_rounded : Icons.check_rounded,
                  color: taken ? Colors.greenAccent : Colors.white54,
                  size: 21,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // EMPTY STATE
  // =========================================================

  Widget _emptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .04),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: .07)),
      ),
      child: const Column(
        children: [
          Icon(Icons.medication_outlined, color: Colors.white30, size: 42),
          SizedBox(height: 10),
          Text(
            "No medicines scheduled today",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 5),
          Text(
            "Add a medicine to start your schedule.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 11),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // MEDICINE ICON
  // =========================================================

  IconData _medicineIcon(String type) {
    switch (type.toLowerCase()) {
      case "capsule":
        return Icons.medication_rounded;

      case "syrup":
        return Icons.local_drink_rounded;

      case "injection":
        return Icons.vaccines_rounded;

      case "drops":
        return Icons.water_drop_rounded;

      case "tablet":
      default:
        return Icons.medication_rounded;
    }
  }

  // =========================================================
  // MEDICINE COLOR
  // =========================================================

  Color _medicineColor(String type) {
    switch (type.toLowerCase()) {
      case "capsule":
        return Colors.blueAccent;

      case "syrup":
        return Colors.orangeAccent;

      case "injection":
        return Colors.purpleAccent;

      case "drops":
        return Colors.cyanAccent;

      case "tablet":
      default:
        return Colors.amber;
    }
  }
}
