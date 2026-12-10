import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';

class DashboardService {
  Future<Response> admin() {
    return DioClient.dio.get('/dashboard/admin');
  }

  Future<Response> donatur() {
    return DioClient.dio.get('/dashboard/donatur');
  }

  Future<Response> driver() {
    return DioClient.dio.get('/dashboard/driver');
  }

  Future<Response> penerima() {
    return DioClient.dio.get('/dashboard/penerima');
  }
}
