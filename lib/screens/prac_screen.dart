String generateCharacterUniqueId(String phoneNumber, String additionalChars) {
  // Remove any non-numeric characters from the phone number
  String cleanedPhoneNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');

print(cleanedPhoneNumber);

  // Combine phone number and additional characters
  String combinedData = '$cleanedPhoneNumber$additionalChars';

print(combinedData);
  // Hash the combined data using a simple hash function
  double hash = 0;
  for (int i = 0; i < combinedData.length; i++) {
    hash = 31 * hash + combinedData.codeUnitAt(i);
    print(hash);
  }



  // Convert the hash to a string
  String id = hash.toStringAsExponential();


print(id);
  return id;
}



void main() {
  String phoneNumber = "6396156087";
  String additionalChars = "whizz-ev";
  String uniqueId = generateCharacterUniqueId(phoneNumber, additionalChars);
  print("Generated Character Unique ID: $uniqueId");
}
