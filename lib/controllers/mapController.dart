import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AddressSuggestions {
  final String description;

  AddressSuggestions({required this.description,
  });

  factory AddressSuggestions.fromJson(Map<String, dynamic> json) {
    return AddressSuggestions(description: json['description'],
    );
  }
}

class AddressController extends GetxController {
  var googleAddressSuggestions = <AddressSuggestions>[].obs;
  final apiKey = 'AIzaSyCw9lVpQK7TKXlzD9p63AFyR7Nxs_i3fB0';

  Future<void> fetchAddressSuggestions(String input) async {
    final endpoint =
        'https://maps.googleapis.com/maps/api/place/autocomplete/json';
    final params = {
      'input': input,
      'key': apiKey,
    };

    final uri = Uri.https("maps.googleapis.com", "maps/api/place/autocomplete/json",params);
    final response = await http.get(uri);
    print(response.body);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final predictions = data['predictions'] as List<dynamic>;
      final suggestions = predictions
          .map((prediction) => AddressSuggestions.fromJson(prediction))
          .toList();
      googleAddressSuggestions.assignAll(suggestions);
      print(googleAddressSuggestions);
    } else {
      throw Exception('Failed to fetch address suggestions');
    }
  }
}
