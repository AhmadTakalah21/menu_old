import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// void saveLanguagePreference(String languageCode) async {
//   final prefs = await SharedPreferences.getInstance();
//   await prefs.setString('language', languageCode); // حفظ اللغة
// }

class TestSharedPreferences {
  // كائن اختبار لتخزينه واسترجاعه
  final Map<String, dynamic> testObject = {
    "id": 1,
    "name": "Test Object",
    "description": "This is a test description"
  };

  // حفظ الكائن
  Future<void> saveTestObject() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(testObject);
    print("Saving test object: $jsonString");
    await prefs.setString('testObjectKey', jsonString);
  }

  // استرجاع الكائن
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


  // حفظ الكائن
  await test.saveTestObject();

  // استرجاع الكائن
  final loadedObject = await test.loadTestObject();
  print("Result: $loadedObject");
}
