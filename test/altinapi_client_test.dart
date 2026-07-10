// AltinApiClient testi — worker yanıtındaki (updatedAt/stale/minAppVersion/
// data) alanlarının doğru parse edildiğini doğrular. Gerçek network YOK; Dio'nun
// HttpClientAdapter'ı sahtelenir, sabit bir JSON gövdesi döner.
// flutter test test/altinapi_client_test.dart

import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:efes/core/network/altinapi_client.dart';
import 'package:efes/core/network/models/truncgil_exception.dart';

/// Sabit bir JSON gövdesi 200 OK olarak döndüren sahte adapter — gerçek
/// network yok.
class _FakeAdapter implements HttpClientAdapter {
  final String body;

  _FakeAdapter(this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromString(
      body,
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

AltinApiClient _clientWith(String jsonBody) {
  final dio = Dio()..httpClientAdapter = _FakeAdapter(jsonBody);
  return AltinApiClient(dio: dio);
}

void main() {
  test('gerçek updatedAt, stale ve minAppVersion doğru parse edilir', () async {
    final client = _clientWith(
      jsonEncode({
        'updatedAt': '2026-07-08T17:30:24.270Z',
        'stale': true,
        'minAppVersion': '1.2.0',
        'data': [
          {'symbol': 'ALTIN', 'bid': 6200.0, 'ask': 6210.0, 'close': 6150.0},
        ],
      }),
    );

    final response = await client.fetchToday();

    expect(
      response.meta.updateDate,
      DateTime.parse('2026-07-08T17:30:24.270Z'),
    );
    expect(response.meta.sourceStale, isTrue);
    expect(response.meta.minAppVersion, '1.2.0');
    expect(response.rates['HAS']?.buying, 6200.0);
    expect(response.rates['HAS']?.selling, 6210.0);
    expect(response.rates['HAS']?.close, 6150.0);
  });

  test(
    'updatedAt/stale/minAppVersion eksikse güvenli varsayılana düşer',
    () async {
      final client = _clientWith(
        jsonEncode({
          'data': [
            {'symbol': 'ALTIN', 'bid': 6200.0, 'ask': 6210.0},
          ],
        }),
      );

      final response = await client.fetchToday();

      // updatedAt sunucudan gelmedi → istemci zamanına düşülür (yakın geçmiş).
      expect(
        DateTime.now().difference(response.meta.updateDate).inSeconds.abs(),
        lessThan(5),
      );
      expect(response.meta.sourceStale, isFalse);
      expect(response.meta.minAppVersion, isNull);
      // close bazı kalemlerde hiç gelmez (Gümüş, Ons) — null kalmalı, çökmemeli.
      expect(response.rates['HAS']?.close, isNull);
    },
  );

  test('updatedAt parse edilemezse istemci zamanına düşer (çökmez)', () async {
    final client = _clientWith(
      jsonEncode({
        'updatedAt': 'geçersiz-tarih',
        'data': <Map<String, dynamic>>[],
      }),
    );

    final response = await client.fetchToday();
    expect(
      DateTime.now().difference(response.meta.updateDate).inSeconds.abs(),
      lessThan(5),
    );
  });

  test('data alanı null/eksik → TruncgilApiException fırlatır', () async {
    final client = _clientWith('null');
    expect(client.fetchToday(), throwsA(isA<TruncgilApiException>()));
  });

  test('eşlenmemiş semboller sessizce atlanır (çökmez)', () async {
    final client = _clientWith(
      jsonEncode({
        'data': [
          {'symbol': 'BILINMEYEN', 'bid': 1.0, 'ask': 2.0},
          {'symbol': 'ALTIN', 'bid': 6200.0, 'ask': 6210.0},
        ],
      }),
    );

    final response = await client.fetchToday();
    expect(response.rates.length, 1);
    expect(response.rates.containsKey('HAS'), isTrue);
  });
}
