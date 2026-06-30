import 'package:dio/dio.dart';

import 'dio_client.dart';
import 'models/truncgil_exception.dart';
import 'models/truncgil_response.dart';

class TruncgilApiClient {
  static const _url = 'https://finance.truncgil.com/api/today.json';

  final Dio _dio;

  /// [dio] enjekte edilmezse DioClient.instance singleton kullanılır.
  /// Test'te özel Dio geçilebilir.
  TruncgilApiClient({Dio? dio}) : _dio = dio ?? DioClient.instance;

  Future<TruncgilResponse> fetchToday() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(_url);
      final data = response.data;
      if (data == null) throw const TruncgilApiException('Boş yanıt gövdesi');
      return TruncgilResponse.fromJson(data);
    } on TruncgilApiException {
      rethrow;
    } on DioException catch (e) {
      throw TruncgilApiException(_dioMessage(e), cause: e);
    } catch (e) {
      throw TruncgilApiException('Parse hatası: $e', cause: e);
    }
  }

  static String _dioMessage(DioException e) => switch (e.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.receiveTimeout =>
      'Bağlantı zaman aşımına uğradı',
    DioExceptionType.connectionError => 'İnternet bağlantısı yok',
    DioExceptionType.badResponse =>
      'Sunucu hatası (${e.response?.statusCode})',
    _ => 'Ağ hatası: ${e.message}',
  };
}
