import 'models/truncgil_response.dart';

/// Fiyat verisi kaynağının soyut arayüzü.
///
/// [PriceRepository] somut istemciye değil bu arayüze bağlıdır — böylece
/// ileride (backend/serverless ara katman üzerinden) yeni bir kaynak
/// eklendiğinde tek yapılması gereken bu arayüzü uygulayan yeni bir sınıf
/// yazıp [setupLocator]'da kayıt satırını değiştirmektir; [PriceRepository]
/// ve üzeri hiç değişmez.
abstract class PriceApiClient {
  Future<TruncgilResponse> fetchToday();
}
