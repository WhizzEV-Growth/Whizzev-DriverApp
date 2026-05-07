class AadharCardDetailsModel {
  final String idcardname;
  final int externalid;
  final String aadhardob;
  final String? riderId;
  final String aadharcardimage;
  final String aadharcardStatus;

  AadharCardDetailsModel({
    required this.idcardname,
    required this.externalid,
    required this.aadhardob,
    this.riderId,
    required this.aadharcardimage,
    required this.aadharcardStatus,
  });

  factory AadharCardDetailsModel.fromJson(Map<String, dynamic> json) {
    return AadharCardDetailsModel(
      idcardname: json['idcardname'],
      externalid: json['externalid'],
      aadhardob: json['aadhardob'],
      riderId: json['riderId'],
      aadharcardimage: json['aadharcardimage'],
      aadharcardStatus: json['aadharcardStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'idcardname': idcardname,
      'externalid': externalid,
      'aadhardob': aadhardob,
      'riderId': riderId,
      'aadharcardimage': aadharcardimage,
      'aadharcardStatus':aadharcardStatus,
    };
  }
}
