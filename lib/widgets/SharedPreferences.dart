import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TestSharedPreferences {
  final Map<String, dynamic> testObject = {
    "id": 1,
    "name": "Test Object",
    "description": "This is a test description"
  };

  Future<void> saveTestObject() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(testObject);
    print("Saving test object: $jsonString");
    await prefs.setString('testObjectKey', jsonString);
  }

  Future<Map<String, dynamic>?> loadTestObject() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('testObjectKey');
    if (jsonString != null) {
      print("Loaded test object: $jsonString");
      return json.decode(jsonString);
    } else {
      print("No test object found.");
      return null;
    }
  }
}

void main() async {
  final test = TestSharedPreferences();

  await test.saveTestObject();
  final loadedObject = await test.loadTestObject();
  print("Result: $loadedObject");
}
