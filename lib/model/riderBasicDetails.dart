class RidersBasicDetailsModel {
  final String dob;
  final String gender;
  final String fatherName;
  final String nationality;
  final int emergencyContact;
  final int alternateNumber;
  final String alternativeContactNumber;
  final String riderId;

  RidersBasicDetailsModel({
    required this.dob,
    required this.gender,
    required this.fatherName,
    required this.nationality,
    required this.emergencyContact,
    required this.alternateNumber,
    required this.alternativeContactNumber,
    required this.riderId,
  });

  factory RidersBasicDetailsModel.fromJson(Map<String, dynamic> json) {
    return RidersBasicDetailsModel(
      dob: json['dob'],
      gender: json['gender'],
      fatherName: json['fatherName'],
      nationality: json['nationality'],
      emergencyContact: json['emergencyContact'],
      alternateNumber: json['alternateNumber'],
      alternativeContactNumber: json['alternativeContactNumber'],
      riderId: json['riderId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dob': dob,
      'gender': gender,
      'fatherName': fatherName,
      'nationality': nationality,
      'emergencyContact': emergencyContact,
      'alternateNumber': alternateNumber,
      'alternativeContactNumber': alternativeContactNumber,
      'riderId': riderId,
    };
  }
}
