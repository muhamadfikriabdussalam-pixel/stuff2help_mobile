import 'package:dio/dio.dart';

import '../../../core/network/dio_client.dart';

class BarangService {
  Future<Response> getBarang() {
    return DioClient.dio.get('/barang-donasi');
  }

  // Method baru: getBarangWithFilter untuk filter bulan & tahun
  Future<Response> getBarangWithFilter({int? month, int? year}) async {
    final query = <String, dynamic>{};
    if (month != null && year != null) {
      query['month'] = month;
      query['year'] = year;
    }
    return DioClient.dio.get('/barang-donasi', queryParameters: query);
  }

  Future<Response> getDetail(int id) {
    return DioClient.dio.get('/barang-donasi/$id');
  }

  // ✅ Diubah parameter menjadi dynamic untuk mendukung FormData
  Future<Response> createBarang(dynamic data) {
    return DioClient.dio.post('/barang-donasi', data: data);
  }

  // ✅ Diubah menjadi dynamic dan menggunakan POST + Method Spoofing '?_method=PUT'
  // Ini trik wajib di Laravel agar bisa membaca kiriman berkas gambar baru saat update data
  Future<Response> updateBarang(int id, dynamic data) {
    return DioClient.dio.post('/barang-donasi/$id?_method=PUT', data: data);
  }

  Future<Response> deleteBarang(int id) {
    return DioClient.dio.delete('/barang-donasi/$id');
  }
}
