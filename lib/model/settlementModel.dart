import 'package:cloud_firestore/cloud_firestore.dart';

class SetllementModel {
  final String settlementId;
  final num voucherValue;
  final String voucherStatus;
  final FieldValue timestamp;
  final String voucherDescription;
  final String voucherType; // Date and time when the update was captured

  SetllementModel({
    required this.settlementId,
    required this.voucherValue,
    required this.voucherStatus,
    required this.timestamp,
    required this.voucherDescription,
    required this.voucherType,
  });

  factory SetllementModel.fromJson(Map<String, dynamic> json) {
    return SetllementModel(
      settlementId: json['settlementId'],
      voucherValue: json['voucherValue'],
        voucherStatus: json['voucherStatus'],
      timestamp: json['timestamp'],
      voucherDescription: json['voucherDescription'],
      voucherType: json['voucherType']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'settlementId': settlementId,
      'voucherValue': voucherValue,
      'voucherStatus':voucherStatus,
      'timestamp': timestamp,
      'voucherDescription': voucherDescription,
      'voucherType': voucherType
    };
  }
}
