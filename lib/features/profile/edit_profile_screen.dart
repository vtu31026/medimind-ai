import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../models/user_profile.dart';
import '../../services/user_profile_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  bool loading = true;

  final name = TextEditingController();
  final blood = TextEditingController();
  final gender = TextEditingController();
  final dob = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();
  final emergencyName = TextEditingController();
  final emergencyPhone = TextEditingController();

  final List<String> bloodGroups = [
    "A+",
    "A-",
    "B+",
    "B-",
    "AB+",
    "AB-",
    "O+",
    "O-",
  ];

  final List<String> genders = ["Male", "Female", "Other"];

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        if (!mounted) return;

        setState(() {
          loading = false;
        });

        return;
      }

      developer.log(
        "Loading profile for UID: ${user.uid}",
        name: "EditProfileScreen",
      );

      final profile = await UserProfileService.getProfile(user.uid);

      if (!mounted) return;

      developer.log("Profile loaded successfully", name: "EditProfileScreen");

      if (profile != null) {
        name.text = profile.name;
        blood.text = profile.bloodGroup;
        gender.text = profile.gender;
        dob.text = profile.dateOfBirth;
        height.text = profile.height;
        weight.text = profile.weight;
        emergencyName.text = profile.emergencyContact;
        emergencyPhone.text = profile.emergencyPhone;
      }

      setState(() {
        loading = false;
      });
    } catch (e, stackTrace) {
      developer.log(
        "Failed to load profile",
        name: "EditProfileScreen",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  @override
  void dispose() {
    name.dispose();
    blood.dispose();
    gender.dispose();
    dob.dispose();
    height.dispose();
    weight.dispose();
    emergencyName.dispose();
    emergencyPhone.dispose();
    super.dispose();
  }

  Widget field(
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        readOnly: readOnly,
        onTap: onTap,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "Required";
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (!mounted) return;

    if (picked != null) {
      dob.text = "${picked.day}/${picked.month}/${picked.year}";
    }
  }

  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("User not logged in")));

        return;
      }

      final profile = UserProfile(
        uid: user.uid,
        name: name.text.trim(),
        email: user.email ?? "",
        bloodGroup: blood.text.trim(),
        gender: gender.text.trim(),
        dateOfBirth: dob.text.trim(),
        height: height.text.trim(),
        weight: weight.text.trim(),
        emergencyContact: emergencyName.text.trim(),
        emergencyPhone: emergencyPhone.text.trim(),
      );

      await UserProfileService.saveProfile(profile);

      developer.log("Profile saved successfully", name: "EditProfileScreen");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully")),
      );

      Navigator.pop(context);
    } catch (e, stackTrace) {
      developer.log(
        "Failed to save profile",
        name: "EditProfileScreen",
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue,
                child: Icon(Icons.person, size: 55, color: Colors.white),
              ),

              const SizedBox(height: 30),

              field("Full Name", name),

              DropdownButtonFormField<String>(
                initialValue: blood.text.isEmpty ? null : blood.text,
                decoration: const InputDecoration(labelText: "Blood Group"),
                items: bloodGroups
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    blood.text = value;
                  }
                },
              ),

              const SizedBox(height: 18),

              DropdownButtonFormField<String>(
                initialValue: gender.text.isEmpty ? null : gender.text,
                decoration: const InputDecoration(labelText: "Gender"),
                items: genders
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    gender.text = value;
                  }
                },
              ),

              const SizedBox(height: 18),

              field("Date of Birth", dob, readOnly: true, onTap: pickDate),

              field("Height (cm)", height, keyboard: TextInputType.number),

              field("Weight (kg)", weight, keyboard: TextInputType.number),

              field("Emergency Contact Name", emergencyName),

              field(
                "Emergency Contact Phone",
                emergencyPhone,
                keyboard: TextInputType.phone,
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: saveProfile,
                  icon: const Icon(Icons.save),
                  label: const Text(
                    "Save Profile",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text("Cancel", style: TextStyle(fontSize: 18)),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Your personal information is stored securely in Firebase.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
