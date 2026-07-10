import '../../services/api_service.dart';

class ImpactService {
  static Future<Map<String, dynamic>> getDashboard() async {
    final response = await ApiService().get('/impact/dashboard');
    return response.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getCharts() async {
    final response = await ApiService().get('/impact/charts');
    return response.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getInsights() async {
    final response = await ApiService().get('/impact/insights');
    return response.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getMonthlyReport() async {
    final response = await ApiService().get('/impact/monthly-report');
    return response.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getHistory() async {
    final response = await ApiService().get('/impact/history');
    return response.data as Map<String, dynamic>;
  }
}
