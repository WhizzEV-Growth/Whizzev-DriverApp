import 'dart:convert';
import 'package:http/http.dart' as http;

Future<void> callLambdaAPI() async {
  final String apiUrl =
      'https://mw3o0j6n8j.execute-api.ap-south-1.amazonaws.com/v1/vehicle-resume-api';

  // Define the request body as a JSON object
  final Map<String, dynamic> requestBody = {
    "device_imei": "358979100364895",
    "companyCode": "123456"
  };

  try {
    final response = await http.post(
      Uri.parse(apiUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(requestBody),
    );

    if (response.statusCode == 200) {
      // Request was successful
      print('API Response: ${response.body}');
      // You can parse the response JSON here if needed
      // final jsonResponse = json.decode(response.body);
      // print('Parsed Response: $jsonResponse');
    } else {
      // Request failed with an error status code
      print('API Request failed with status code ${response.statusCode}');
      print('Response Body: ${response.body}');
    }
  } catch (e) {
    // An error occurred while making the request
    print('API Request Error: $e');
  }
}
