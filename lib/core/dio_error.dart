import 'package:dio/dio.dart';
import 'api_exception.dart';

ApiException mapDioError(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return ApiException('Koneksi timeout, coba lagi');
    case DioExceptionType.connectionError:
      return ApiException('Tidak ada koneksi internet');
    case DioExceptionType.cancel:
      return ApiException('Permintaan dibatalkan');
    case DioExceptionType.badResponse:
      final kode = e.response?.statusCode ?? 0;
      if (kode == 401) {
        return ApiException('Sesi habis, silakan login ulang', statusCode: kode);
      }
      if (kode == 403) {
        return ApiException('Akses ditolak', statusCode: kode);
      }
      if (kode == 404) {
        return ApiException('Data tidak ditemukan', statusCode: kode);
      }
      if (kode >= 500) {
        return ApiException('Server sedang bermasalah', statusCode: kode);
      }
      return ApiException('Terjadi kesalahan ($kode)', statusCode: kode);
    default:
      return ApiException('Terjadi kesalahan, coba lagi');
  }
}
