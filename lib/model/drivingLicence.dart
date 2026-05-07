class DrivingLicenseDetailsModel {
  final String drivinglicensename;
  final String drivinglicensenum;
  final String drivinglicensedob;
  final String drivingexpire;
  final String? riderId;
  final String drivinglicenseimage;
  final String drivinglicenceStatus;

  DrivingLicenseDetailsModel({
    required this.drivinglicensename,
    required this.drivinglicensenum,
    required this.drivinglicensedob,
    required this.drivingexpire,
    this.riderId,
    required this.drivinglicenseimage,
  required this.drivinglicenceStatus,
  });

  factory DrivingLicenseDetailsModel.fromJson(Map<String, dynamic> json) {
    return DrivingLicenseDetailsModel(
      drivinglicensename: json['drivinglicensename'],
      drivinglicensenum: json['drivinglicensenum'],
      drivinglicensedob: json['drivinglicensedob'],
      drivingexpire: json['drivingexpire'],
      riderId: json['riderId'],
      drivinglicenseimage: json['drivinglicenseimage'],
      drivinglicenceStatus: json['drivinglicenceStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'drivinglicensename': drivinglicensename,
      'drivinglicensenum': drivinglicensenum,
      'drivinglicensedob': drivinglicensedob,
      'drivingexpire': drivingexpire,
      'riderId': riderId,
      'drivinglicenseimage': drivinglicenseimage,
      'drivinglicenceStatus': drivinglicenceStatus,
    };
  }
}
