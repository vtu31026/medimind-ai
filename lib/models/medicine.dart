class Medicine {
  final String id;
  final String name;
  final String dosage;
  final String type;
  final String date;
  final String time;
  final String repeat;
  final String notes;
  final int notificationId;
  final bool taken;

  Medicine({
    required this.id,
    required this.name,
    required this.dosage,
    required this.type,
    required this.date,
    required this.time,
    required this.repeat,
    required this.notes,
    required this.notificationId,
    this.taken = false,
  });

  Medicine copyWith({
    String? id,
    String? name,
    String? dosage,
    String? type,
    String? date,
    String? time,
    String? repeat,
    String? notes,
    int? notificationId,
    bool? taken,
  }) {
    return Medicine(
      id: id ?? this.id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      type: type ?? this.type,
      date: date ?? this.date,
      time: time ?? this.time,
      repeat: repeat ?? this.repeat,
      notes: notes ?? this.notes,
      notificationId: notificationId ?? this.notificationId,
      taken: taken ?? this.taken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "dosage": dosage,
      "type": type,
      "date": date,
      "time": time,
      "repeat": repeat,
      "notes": notes,
      "notificationId": notificationId,
      "taken": taken,
    };
  }

  factory Medicine.fromJson(Map<String, dynamic> json) {
    return Medicine(
      id: json["id"] ?? "",
      name: json["name"] ?? "",
      dosage: json["dosage"] ?? "",
      type: json["type"] ?? "Tablet",
      date: json["date"] ?? "",
      time: json["time"] ?? "",
      repeat: json["repeat"] ?? "Once",
      notes: json["notes"] ?? "",
      notificationId: json["notificationId"] ?? 0,
      taken: json["taken"] ?? false,
    );
  }
}
