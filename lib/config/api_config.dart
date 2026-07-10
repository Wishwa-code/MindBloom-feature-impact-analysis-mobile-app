import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  /// Reads API_BASE_URL from the .env file.
  /// To change the server IP, edit the .env file at the project root.
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://192.168.1.5:5000/api';
}
