import 'dashboard_service.dart';

class DashboardRepository {
  final DashboardService service;

  DashboardRepository(this.service);

  Future<Map<String, dynamic>> admin() async {
    final response = await service.admin();
    return response.data['data'];
  }

  Future<Map<String, dynamic>> donatur() async {
    final response = await service.donatur();
    return response.data['data'];
  }

  Future<Map<String, dynamic>> driver() async {
    final response = await service.driver();
    return response.data['data'];
  }

  Future<Map<String, dynamic>> penerima() async {
    final response = await service.penerima();
    return response.data['data'];
  }
}
