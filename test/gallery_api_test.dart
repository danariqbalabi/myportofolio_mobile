import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/gallery_item.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

void main() {
  const item = GalleryItem(
    title: 'Foto café',
    year: 2026,
    image: '/static/img/foto.jpg',
  );
  test('GET Gallery publik mempertahankan teks UTF-8', () async {
    final api = ApiClient(
      client: MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/api/v1/gallery/');
        expect(request.headers.containsKey('Authorization'), isFalse);
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {...item.toJson(), 'id': 1},
            ]),
          ),
          200,
        );
      }),
    );
    expect((await api.getGallery()).single.title, 'Foto café');
  });
  test(
    'POST Gallery mengirim token dan payload tanpa field read-only',
    () async {
      final api = ApiClient(
        client: MockClient((request) async {
          expect(request.method, 'POST');
          expect(request.url.path, '/api/v1/gallery/');
          expect(request.headers['Authorization'], 'Token test-token');
          expect(request.headers['Content-Type'], contains('application/json'));
          expect(jsonDecode(request.body), item.toJson());
          return http.Response.bytes(
            utf8.encode(jsonEncode({...item.toJson(), 'id': 9})),
            201,
          );
        }),
      );
      expect((await api.createGallery(item, token: 'test-token')).id, 9);
    },
  );
  for (final code in [400, 401, 403, 500]) {
    test('Error HTTP $code diteruskan sebagai ApiException', () async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('server error', code)),
      );
      final error = isA<ApiException>().having(
        (e) => e.statusCode,
        'statusCode',
        code,
      );
      await expectLater(api.getGallery(), throwsA(error));
      await expectLater(
        api.createGallery(item, token: 'invalid'),
        throwsA(error),
      );
    });
  }
  test(
    'Path gambar lokal memakai origin backend dan URL eksternal tetap valid',
    () {
      final api = ApiClient(baseUrl: 'https://portfolio.example');
      expect(
        api.galleryImageUrl('/static/img/foto.jpg'),
        'https://portfolio.example/static/img/foto.jpg',
      );
      expect(
        api.galleryImageUrl('https://cdn.example/foto.jpg'),
        'https://cdn.example/foto.jpg',
      );
      api.close();
    },
  );
}
