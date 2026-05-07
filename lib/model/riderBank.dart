class RidersBankDetailsModel {
  final String accountholdername;
  final int accountnumber;
  final String bankname;
  final String ifsccode;
  final String bankbranchname;
  final String riderId;
  final String bankProof;
  final String bankverifyStatus;

  RidersBankDetailsModel({
    required this.accountholdername,
    required this.accountnumber,
    required this.bankname,
    required this.ifsccode,
    required this.bankbranchname,
    required this.riderId,
    required this.bankProof,
    required this.bankverifyStatus,
  });

  factory RidersBankDetailsModel.fromJson(Map<String, dynamic> json) {
    return RidersBankDetailsModel(
      accountholdername: json['accountholdername'],
      accountnumber: json['accountnumber'],
      bankname: json['bankname'],
      ifsccode: json['ifsccode'],
      bankbranchname: json['bankbranchname'],
      riderId: json['riderId'],
      bankProof: json['bankProof'], bankverifyStatus: json['bankverifyStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountholdername': accountholdername,
      'accountnumber': accountnumber,
      'bankname': bankname,
      'ifsccode': ifsccode,
      'bankbranchname': bankbranchname,
      'riderId': riderId,
      'bankProof': bankProof,
      'bankverifyStatus':bankverifyStatus,
    };
  }
}
