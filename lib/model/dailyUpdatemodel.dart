class DailyUpdateModel {
  final String orderReceived;
  final String orderDelivered;
  final String orderCanceled;
  final String orderPickup;
  final String orderCash;
  final String captureDateTime; // Date and time when the update was captured

  DailyUpdateModel({
    required this.orderReceived,
    required this.orderDelivered,
    required this.orderCanceled,
    required this.orderPickup,
    required this.orderCash,
    required this.captureDateTime,
  });

  factory DailyUpdateModel.fromJson(Map<String, dynamic> json) {
    return DailyUpdateModel(
      orderReceived: json['orderReceived'],
      orderDelivered: json['orderDelivered'],
      orderCanceled: json['orderCanceled'],
      orderPickup: json['orderPickup'],
      orderCash: json['orderCash'],
      captureDateTime: json['captureDateTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderReceived': orderReceived,
      'orderDelivered': orderDelivered,
      'orderCanceled': orderCanceled,
      'orderPickup': orderPickup,
      'orderCash': orderCash,
      'captureDateTime': captureDateTime,
    };
  }
}
