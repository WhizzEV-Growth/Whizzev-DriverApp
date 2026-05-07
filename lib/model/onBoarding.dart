
class OnBoardingModel {
  final String id;
  final String firstname;
  final String lastname;
  final String email;
  // final num mobile;
  final String brand;
  final String hub;
  final String creationDate;
  final String city;
  final String mapMarker;
  final String? RiderStatus;
  final String? store;
  final String? selectVehicle;
  final String teamLeader;// Date and time when the update was captured
  // final String profilepic;
  // final String Token;
  // final String employeeid;
  // final String RentStartDate;
  // final String RiderApprovalStatus;
  OnBoardingModel({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    // required this.mobile,
    required this.brand,
    required this.hub,
  required this.creationDate,
  required this.city,
  required this.mapMarker,
  required this.RiderStatus,
    this.store,
    required this.selectVehicle,
    required this.teamLeader
  });

  factory OnBoardingModel.fromJson(Map<String, dynamic> json) {
    return OnBoardingModel(
      id: json['id'],
      firstname: json['firstname'],
      lastname: json['lastname'],
      email: json['email'],
      // mobile: json['mobile'],
      brand: json['brand'],
      hub: json['hub'],
      creationDate:json['creationDate'],
      city: json['city'],
      mapMarker: json['mapMarker'],
      RiderStatus: json['RiderStatus'],
      store: json['store'],
      selectVehicle: json['selectVehicle'],
      teamLeader: json['teamLeader'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstname': firstname,
      'lastname': lastname,
      'email': email,
      // 'mobile': mobile,
      'brand': brand,
      'hub': hub,
      'creationDate':creationDate,
      'city':city,
      'mapMarker':mapMarker,
      'RiderStatus':RiderStatus,
      'store': store,
      'selectVehicle': selectVehicle,
      'teamLeader': teamLeader,
    };
  }
}
