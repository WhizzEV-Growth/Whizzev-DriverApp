class QrModel {
  String? device_imei;
  String? companyCode;

  QrModel({
    this.device_imei,
    this.companyCode,
  });

  QrModel.fromJson(Map<String, dynamic> json) {
      device_imei: json['device_imei'];
      companyCode: json['companyCode'];

  }

  Map<String, dynamic> toJson() {
    return {
      'device_imei': device_imei,
      'companyCode': companyCode,
    };
  }
}
