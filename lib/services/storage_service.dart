import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static Future<void> saveCourtNumber(String courtNumber) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('court_number', courtNumber);
  }

  static Future<void> saveVenueName(String venueName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('venue_name', venueName);
  }

  static Future<String?> getCourtNumber() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('court_number');
  }

  static Future<String?> getVenueName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('venue_name');
  }
}