import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/screens/gallery_list_screen.dart';
import 'package:myportofolio_mobile/screens/gallery_detail_screen.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('Loading lalu empty mendukung pull to refresh tanpa login', (
    tester,
  ) async {
    final response = Completer<http.Response>();
    var requests = 0;
    final api = ApiClient(
      client: MockClient((_) {
        requests++;
        if (requests == 1) return response.future;
        return Future.value(http.Response('[]', 200));
      }),
    );
    await tester.pumpWidget(
      testApp(home: const GalleryListScreen(), token: null, api: api),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump();
    expect(requests, 1);
    response.complete(http.Response('[]', 200));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada foto Gallery.'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(requests, 2);
  });

  testWidgets('Retry memuat daftar dan detail menampilkan seluruh field', (
    tester,
  ) async {
    var requests = 0;
    final api = ApiClient(
      baseUrl: 'https://backend.example',
      client: MockClient((_) async {
        requests++;
        if (requests == 1) {
          return http.Response('<html>private error</html>', 500);
        }
        return http.Response(
          jsonEncode([
            {
              'id': 12,
              'title': 'Foto kampus',
              'year': 2026,
              'image': '/static/img/kampus.jpg',
              'caption': 'Momen sore',
              'category': 'Kampus',
              'location': 'Depok',
              'featured': true,
              'star_count': 2,
              'is_starred': false,
              'starred_by_names': 'danar, burhan',
            },
          ]),
          200,
        );
      }),
    );
    await tester.pumpWidget(
      testApp(home: const GalleryListScreen(), token: null, api: api),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('private error'), findsNothing);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foto kampus'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryDetailScreen), findsOneWidget);
    for (final text in [
      'ID: 12',
      'Tahun: 2026',
      'Caption: Momen sore',
      'Kategori: Kampus',
      'Lokasi: Depok',
      'Featured: Ya',
      'Jumlah bintang: 2',
      'Ditandai akun ini: Tidak',
      'Ditandai oleh: danar, burhan',
      'Gambar: /static/img/kampus.jpg',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as NetworkImage).url,
      'https://backend.example/static/img/kampus.jpg',
    );
    expect(requests, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Kartu dan drawer membuka daftar Gallery secara publik', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(token: null));
    await tester.ensureVisible(find.text('Lihat Gallery'));
    await tester.tap(find.text('Lihat Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryListScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ListTile, 'Lihat Gallery'));
    await tester.tap(find.widgetWithText(ListTile, 'Lihat Gallery'));
    await tester.pumpAndSettle();
    expect(find.byType(GalleryListScreen), findsOneWidget);
    expect(
      Navigator.of(tester.element(find.byType(GalleryListScreen))).canPop(),
      isFalse,
    );
  });
}
