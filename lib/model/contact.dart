import 'package:flutter/foundation.dart';

class ContactModel {
  final String displayName;
  final List<String> phones;
  final List<String> emails;
  final String? namePrefix;
  final String? givenName;
  final String? middleName;
  final String? familyName;
  final String? nameSuffix;
  final String? company;
  final String? department;
  final String? jobDescription;
  final Uint8List? image;

  ContactModel({
    required this.displayName,
    required this.phones,
    required this.emails,
    this.namePrefix,
    this.givenName,
    this.middleName,
    this.familyName,
    this.nameSuffix,
    this.company,
    this.department,
    this.jobDescription,
    this.image,
  });

  // Method to convert contact model to a map
  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'phones': phones,
      'emails': emails,
      'namePrefix': namePrefix,
      'givenName': givenName,
      'middleName': middleName,
      'familyName': familyName,
      'nameSuffix': nameSuffix,
      'company': company,
      'department': department,
      'jobDescription': jobDescription,
      // Handle image as needed
    };
  }

  // Factory method to create ContactModel from a map
  factory ContactModel.fromMap(Map<String, dynamic> map) {
    return ContactModel(
      displayName: map['displayName'],
      phones: List<String>.from(map['phones']),
      emails: List<String>.from(map['emails']),
      namePrefix: map['namePrefix'],
      givenName: map['givenName'],
      middleName: map['middleName'],
      familyName: map['familyName'],
      nameSuffix: map['nameSuffix'],
      company: map['company'],
      department: map['department'],
      jobDescription: map['jobDescription'],
      // Handle image as needed
    );
  }
}