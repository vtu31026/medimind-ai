import 'dart:ui';

import 'package:flutter/material.dart';

import '../../models/medicine.dart';
import '../../services/medicine_service.dart';
import '../../services/notification_service.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  final nameController = TextEditingController();
  final dosageController = TextEditingController();
  final notesController = TextEditingController();

  List<Medicine> medicines = [];

  String selectedType = "Tablet";
  String selectedRepeat = "Daily";

  TimeOfDay selectedTime = TimeOfDay.now();
  DateTime selectedDate = DateTime.now();

  final List<String> medicineTypes = [
    "Tablet",
    "Capsule",
    "Syrup",
    "Injection",
    "Drops",
  ];

  final List<String> repeatOptions = ["Once", "Daily"];

  @override
  void initState() {
    super.initState();
    loadMedicines();
  }

  @override
  void dispose() {
    nameController.dispose();
    dosageController.dispose();
    notesController.dispose();
    super.dispose();
  }

  Future<void> loadMedicines() async {
    final result = await MedicineService.getMedicines();

    if (!mounted) return;

    setState(() {
      medicines = result;
    });
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              surface: Color(0xff0B1728),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: selectedTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.cyanAccent,
              surface: Color(0xff0B1728),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedTime = picked;
      });
    }
  }

  Future<void> addMedicine() async {
    if (nameController.text.trim().isEmpty ||
        dosageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter medicine name and dosage")),
      );
      return;
    }

    final notificationId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final medicine = Medicine(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: nameController.text.trim(),
      dosage: dosageController.text.trim(),
      type: selectedType,
      date: "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
      time: selectedTime.format(context),
      repeat: selectedRepeat,
      notes: notesController.text.trim(),
      notificationId: notificationId,
    );

    await MedicineService.saveMedicine(medicine);

    await NotificationService.scheduleNotification(
      id: notificationId,
      title: "Medicine Reminder 💊",
      body: "${medicine.name} - ${medicine.dosage}",
      dateTime: DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      ),
      repeat: medicine.repeat,
    );

    nameController.clear();
    dosageController.clear();
    notesController.clear();

    await loadMedicines();

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Medicine added • Reminder scheduled")),
    );
  }

  Future<void> deleteMedicine(String id) async {
    final medicine = medicines.firstWhere((element) => element.id == id);

    await NotificationService.cancelNotification(medicine.notificationId);

    await MedicineService.deleteMedicine(id);

    await loadMedicines();
  }

  Future<void> markTaken(String id) async {
    await MedicineService.markAsTaken(id);

    await loadMedicines();
  }

  void openAddMedicine() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _AddMedicineSheet(
          nameController: nameController,
          dosageController: dosageController,
          notesController: notesController,
          selectedType: selectedType,
          selectedRepeat: selectedRepeat,
          medicineTypes: medicineTypes,
          repeatOptions: repeatOptions,
          selectedDate: selectedDate,
          selectedTime: selectedTime,
          onTypeChanged: (value) {
            if (value == null) return;

            setState(() {
              selectedType = value;
            });
          },
          onRepeatChanged: (value) {
            if (value == null) return;

            setState(() {
              selectedRepeat = value;
            });
          },
          onPickDate: pickDate,
          onPickTime: pickTime,
          onSave: addMedicine,
        );
      },
    );
  }

  Widget medicineCard(Medicine medicine) {
    final bool taken = medicine.taken;

    return _MedicineCard(
      medicine: medicine,
      taken: taken,
      onTaken: taken ? null : () => markTaken(medicine.id),
      onDelete: () => deleteMedicine(medicine.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final takenCount = medicines.where((medicine) => medicine.taken).length;

    final pendingCount = medicines.length - takenCount;

    return Scaffold(
      backgroundColor: const Color(0xff020617),
      floatingActionButton: _AddMedicineButton(onTap: openAddMedicine),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          const Positioned.fill(child: _MedicineBackground()),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 130),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Header(medicineCount: medicines.length),

                  const SizedBox(height: 24),

                  _MedicationOverview(
                    total: medicines.length,
                    taken: takenCount,
                    pending: pendingCount,
                  ),

                  const SizedBox(height: 30),

                  const _SectionHeading(
                    title: "TODAY'S MEDICATION",
                    subtitle: "Stay consistent with your treatment",
                  ),

                  const SizedBox(height: 15),

                  if (medicines.isEmpty)
                    const _EmptyMedicineState()
                  else
                    ...medicines.map(
                      (medicine) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: medicineCard(medicine),
                      ),
                    ),

                  const SizedBox(height: 25),

                  Center(
                    child: Text(
                      "MEDIMIND AI • MEDICATION SPACE",
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.3),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// BACKGROUND
// =============================================================

class _MedicineBackground extends StatelessWidget {
  const _MedicineBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xff061A2B), Color(0xff03111F), Color(0xff020617)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -100,
            right: -80,
            child: _Glow(size: 280, color: Colors.cyanAccent),
          ),
          Positioned(
            bottom: 100,
            left: -130,
            child: _Glow(size: 300, color: Colors.blueAccent),
          ),
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  final double size;
  final Color color;

  const _Glow({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color.withValues(alpha: 0.14),
              color.withValues(alpha: 0.03),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================
// HEADER
// =============================================================

class _Header extends StatelessWidget {
  final int medicineCount;

  const _Header({required this.medicineCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "MEDICATION SPACE",
                style: TextStyle(
                  color: Colors.cyanAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Your treatment,\norganized.",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                medicineCount == 0
                    ? "No medicines scheduled"
                    : "$medicineCount medicine${medicineCount == 1 ? '' : 's'} scheduled",
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.45),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff4FC3F7), Color(0xff1565C0)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.25),
                blurRadius: 25,
              ),
            ],
          ),
          child: const Icon(
            Icons.medication_rounded,
            color: Colors.white,
            size: 38,
          ),
        ),
      ],
    );
  }
}

// =============================================================
// OVERVIEW
// =============================================================

class _MedicationOverview extends StatelessWidget {
  final int total;
  final int taken;
  final int pending;

  const _MedicationOverview({
    required this.total,
    required this.taken,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _OverviewCard(
            icon: Icons.medication_rounded,
            value: "$total",
            label: "TOTAL",
            color: Colors.cyanAccent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _OverviewCard(
            icon: Icons.check_circle_rounded,
            value: "$taken",
            label: "TAKEN",
            color: Colors.greenAccent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _OverviewCard(
            icon: Icons.schedule_rounded,
            value: "$pending",
            label: "PENDING",
            color: Colors.orangeAccent,
          ),
        ),
      ],
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _OverviewCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white.withValues(alpha: 0.05),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 23),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.38),
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// SECTION
// =============================================================

class _SectionHeading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeading({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.cyanAccent,
            borderRadius: BorderRadius.circular(5),
            boxShadow: [
              BoxShadow(
                color: Colors.cyanAccent.withValues(alpha: 0.5),
                blurRadius: 10,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// =============================================================
// MEDICINE CARD
// =============================================================

class _MedicineCard extends StatefulWidget {
  final Medicine medicine;
  final bool taken;
  final VoidCallback? onTaken;
  final VoidCallback onDelete;

  const _MedicineCard({
    required this.medicine,
    required this.taken,
    required this.onTaken,
    required this.onDelete,
  });

  @override
  State<_MedicineCard> createState() => _MedicineCardState();
}

class _MedicineCardState extends State<_MedicineCard> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) {
    final medicine = widget.medicine;

    final Color accent = widget.taken ? Colors.greenAccent : Colors.cyanAccent;

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          pressed = true;
        });
      },
      onTapUp: (_) {
        setState(() {
          pressed = false;
        });
      },
      onTapCancel: () {
        setState(() {
          pressed = false;
        });
      },
      child: AnimatedScale(
        scale: pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                color: Colors.white.withValues(alpha: 0.055),
                border: Border.all(color: accent.withValues(alpha: 0.18)),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.07),
                    blurRadius: 25,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withValues(alpha: 0.11),
                      border: Border.all(color: accent.withValues(alpha: 0.22)),
                    ),
                    child: Icon(
                      widget.taken
                          ? Icons.check_rounded
                          : Icons.medication_rounded,
                      color: accent,
                      size: 28,
                    ),
                  ),

                  const SizedBox(width: 15),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          medicine.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          "${medicine.dosage} • ${medicine.type}",
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.48),
                            fontSize: 11.5,
                          ),
                        ),

                        const SizedBox(height: 9),

                        Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: accent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              medicine.time,
                              style: TextStyle(
                                color: accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              medicine.repeat,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.35),
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  Column(
                    children: [
                      IconButton(
                        tooltip: widget.taken ? "Taken" : "Mark as taken",
                        icon: Icon(
                          widget.taken
                              ? Icons.done_all_rounded
                              : Icons.check_circle_outline_rounded,
                          color: widget.taken
                              ? Colors.greenAccent
                              : Colors.white54,
                          size: 24,
                        ),
                        onPressed: widget.onTaken,
                      ),

                      IconButton(
                        tooltip: "Delete",
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: Colors.redAccent.withValues(alpha: 0.75),
                          size: 22,
                        ),
                        onPressed: () {
                          _confirmDelete(context);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: const Color(0xff0B1728),
          title: const Text(
            "Delete Medicine?",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
          ),
          content: Text(
            "Remove ${widget.medicine.name} and its reminder?",
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                "CANCEL",
                style: TextStyle(color: Colors.white54),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                widget.onDelete();
              },
              child: const Text(
                "DELETE",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// =============================================================
// EMPTY STATE
// =============================================================

class _EmptyMedicineState extends StatelessWidget {
  const _EmptyMedicineState();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 45, horizontal: 25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white.withValues(alpha: 0.04),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.cyanAccent.withValues(alpha: 0.08),
            ),
            child: const Icon(
              Icons.medication_outlined,
              color: Colors.cyanAccent,
              size: 40,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            "No medication scheduled",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            "Add your first medicine to start\n"
            "building your medication schedule.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.4),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// ADD MEDICINE BUTTON
// =============================================================

class _AddMedicineButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddMedicineButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        margin: const EdgeInsets.symmetric(horizontal: 25),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xff00BCD4), Color(0xff1565C0)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.cyanAccent.withValues(alpha: 0.22),
              blurRadius: 25,
              spreadRadius: 1,
            ),
          ],
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: Colors.white),
            SizedBox(width: 8),
            Text(
              "ADD MEDICINE",
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// ADD MEDICINE SHEET
// =============================================================

class _AddMedicineSheet extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController dosageController;
  final TextEditingController notesController;

  final String selectedType;
  final String selectedRepeat;

  final List<String> medicineTypes;
  final List<String> repeatOptions;

  final DateTime selectedDate;
  final TimeOfDay selectedTime;

  final ValueChanged<String?> onTypeChanged;
  final ValueChanged<String?> onRepeatChanged;

  final VoidCallback onPickDate;
  final VoidCallback onPickTime;
  final VoidCallback onSave;

  const _AddMedicineSheet({
    required this.nameController,
    required this.dosageController,
    required this.notesController,
    required this.selectedType,
    required this.selectedRepeat,
    required this.medicineTypes,
    required this.repeatOptions,
    required this.selectedDate,
    required this.selectedTime,
    required this.onTypeChanged,
    required this.onRepeatChanged,
    required this.onPickDate,
    required this.onPickTime,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xff071A2E),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 25,
        bottom: MediaQuery.of(context).viewInsets.bottom + 25,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 45,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "NEW MEDICATION",
              style: TextStyle(
                color: Colors.cyanAccent,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              "Add Medicine",
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),

            const SizedBox(height: 25),

            _Input(
              controller: nameController,
              label: "Medicine Name",
              icon: Icons.medication_rounded,
            ),

            const SizedBox(height: 14),

            _Input(
              controller: dosageController,
              label: "Dosage",
              icon: Icons.local_hospital_rounded,
            ),

            const SizedBox(height: 14),

            _Dropdown(
              value: selectedType,
              label: "Medicine Type",
              items: medicineTypes,
              onChanged: onTypeChanged,
            ),

            const SizedBox(height: 14),

            _Dropdown(
              value: selectedRepeat,
              label: "Repeat",
              items: repeatOptions,
              onChanged: onRepeatChanged,
            ),

            const SizedBox(height: 14),

            TextField(
              controller: notesController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: _inputDecoration("Notes", Icons.notes_rounded),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _DateTimeButton(
                    icon: Icons.calendar_month_rounded,
                    text:
                        "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}",
                    onTap: onPickDate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _DateTimeButton(
                    icon: Icons.schedule_rounded,
                    text: selectedTime.format(context),
                    onTap: onPickTime,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            GestureDetector(
              onTap: onSave,
              child: Container(
                width: double.infinity,
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    colors: [Color(0xff00BCD4), Color(0xff1565C0)],
                  ),
                ),
                child: const Center(
                  child: Text(
                    "SAVE MEDICINE",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// INPUT
// =============================================================

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _Input({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(label, icon),
    );
  }
}

InputDecoration _inputDecoration(String label, IconData icon) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Colors.white54),
    prefixIcon: Icon(icon, color: Colors.cyanAccent),
    filled: true,
    fillColor: Colors.white.withValues(alpha: 0.055),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(17),
      borderSide: const BorderSide(color: Colors.cyanAccent),
    ),
  );
}

// =============================================================
// DROPDOWN
// =============================================================

class _Dropdown extends StatelessWidget {
  final String value;
  final String label;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  const _Dropdown({
    required this.value,
    required this.label,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: const Color(0xff0B1728),
      style: const TextStyle(color: Colors.white),
      decoration: _inputDecoration(label, Icons.category_rounded),
      items: items.map((item) {
        return DropdownMenuItem(value: item, child: Text(item));
      }).toList(),
      onChanged: onChanged,
    );
  }
}

// =============================================================
// DATE / TIME
// =============================================================

class _DateTimeButton extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onTap;

  const _DateTimeButton({
    required this.icon,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white.withValues(alpha: 0.055),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.cyanAccent, size: 19),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
