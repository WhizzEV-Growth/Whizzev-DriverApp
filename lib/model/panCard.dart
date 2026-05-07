class PanCardDetailsModel {
  final String pancardname;
  final String pancardnumber;
  final String pancarddob;
  final String? riderId;
  final String pancardimage;
  final String pancardStatus;

  PanCardDetailsModel( {
    required this.pancardname,
    required this.pancardnumber,
    required this.pancarddob,
    this.riderId,
    required this.pancardimage,
    required this.pancardStatus,
  });

  factory PanCardDetailsModel.fromJson(Map<String, dynamic> json) {
    return PanCardDetailsModel(
      pancardname: json['pancardname'],
      pancardnumber: json['pancardnumber'],
      pancarddob: json['pancarddob'],
      riderId: json['riderId'],
      pancardimage: json['pancardimage'], pancardStatus: json['pancardStatus'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'pancardname': pancardname,
      'pancardnumber': pancardnumber,
      'pancarddob': pancarddob,
      'riderId': riderId,
      'pancardimage': pancardimage,
      'pancardStatus':pancardStatus
    };
  }
}
