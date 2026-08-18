class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String bloodGroup;
  final String gender;
  final String dateOfBirth;
  final String height;
  final String weight;
  final String emergencyContact;
  final String emergencyPhone;

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.bloodGroup,
    required this.gender,
    required this.dateOfBirth,
    required this.height,
    required this.weight,
    required this.emergencyContact,
    required this.emergencyPhone,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map["uid"] ?? "",
      name: map["name"] ?? "",
      email: map["email"] ?? "",
      bloodGroup: map["bloodGroup"] ?? "",
      gender: map["gender"] ?? "",
      dateOfBirth: map["dateOfBirth"] ?? "",
      height: map["height"] ?? "",
      weight: map["weight"] ?? "",
      emergencyContact: map["emergencyContact"] ?? "",
      emergencyPhone: map["emergencyPhone"] ?? "",
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "uid": uid,
      "name": name,
      "email": email,
      "bloodGroup": bloodGroup,
      "gender": gender,
      "dateOfBirth": dateOfBirth,
      "height": height,
      "weight": weight,
      "emergencyContact": emergencyContact,
      "emergencyPhone": emergencyPhone,
    };
  }
}
