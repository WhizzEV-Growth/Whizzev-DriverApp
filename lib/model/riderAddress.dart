class RidersAddressModel {
  final String currentaddline1;
  final String currentaddline2;
  final String? googleaddress;
  final String street;
  final String city;
  final String state;
  final String landmark;
  final int pincode;
  final bool sameAsCurrent;
  final String permanentaddline1;
  final String permanentaddline2;
  final String googleaddress2;
  final String street1;
  final String city1;
  final String state1;
  final String landmark1;
  final int pincode1;
  final String? riderId;

  RidersAddressModel({
    required this.currentaddline1,
    required this.currentaddline2,
    this.googleaddress,
    required this.street,
    required this.city,
    required this.state,
    required this.landmark,
    required this.pincode,
    required this.sameAsCurrent,
    required this.permanentaddline1,
    required this.permanentaddline2,
    required this.googleaddress2,
    required this.street1,
    required this.city1,
    required this.state1,
    required this.landmark1,
    required this.pincode1,
    this.riderId,
  });

  factory RidersAddressModel.fromJson(Map<String, dynamic> json) {
    return RidersAddressModel(
      currentaddline1: json['currentaddline1'],
      currentaddline2: json['currentaddline2'],
      googleaddress: json['googleaddress'],
      street: json['street'],
      city: json['city'],
      state: json['state'],
      landmark: json['landmark'],
      pincode: json['pincode'],
      sameAsCurrent: json['sameAsCurrent'],
      permanentaddline1: json['permanentaddline1'],
      permanentaddline2: json['permanentaddline2'],
      googleaddress2: json['googleaddress2'],
      street1: json['street1'],
      city1: json['city1'],
      state1: json['state1'],
      landmark1: json['landmark1'],
      pincode1: json['pincode1'],
      riderId: json['riderId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentaddline1': currentaddline1,
      'currentaddline2': currentaddline2,
      'googleaddress': googleaddress,
      'street': street,
      'city': city,
      'state': state,
      'landmark': landmark,
      'pincode': pincode,
      'sameAsCurrent': sameAsCurrent,
      'permanentaddline1': permanentaddline1,
      'permanentaddline2': permanentaddline2,
      'googleaddress2': googleaddress2,
      'street1': street1,
      'city1': city1,
      'state1': state1,
      'landmark1': landmark1,
      'pincode1': pincode1,
      'riderId': riderId,
    };
  }
}
