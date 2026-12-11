import 'package:dio/dio.dart';
import '../core/dio_error.dart';

class UploadService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.escuelajs.co/api/v1',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  Future<String> uploadFoto(
    String path,
    void Function(int terkirim, int total) onProgress,
  ) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          path,
          filename: path.split('/').last,
        ),
      });
      final response = await _dio.post(
        '/files/upload',
        data: formData,
        onSendProgress: onProgress,
      );
      return response.data['location'];
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
