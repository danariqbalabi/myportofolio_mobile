import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/gallery_form.dart';
import 'package:myportofolio_mobile/screens/gallery_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

import 'support/test_app.dart';

Future<void> fillGallery(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'Foto baru');
  await tester.enterText(find.byType(TextFormField).at(1), '2026');
  await tester.enterText(
    find.byType(TextFormField).at(2),
    '/static/img/foto.jpg',
  );
}

Future<void> submitGallery(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Simpan'));
  await tester.tap(find.text('Simpan'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'Kartu drawer dan submit meminta login saat belum terautentikasi',
    (tester) async {
      await tester.pumpWidget(testApp(token: null));
      await tester.ensureVisible(find.text('Tambah Foto Gallery'));
      await tester.tap(find.text('Tambah Foto Gallery'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(GalleryFormPage), findsNothing);
      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'Tambah Foto Gallery'));
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        testApp(home: const GalleryFormPage(), token: null),
      );
      await tester.pumpAndSettle();
      await fillGallery(tester);
      await submitGallery(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Foto disimpan dengan token lalu muncul setelah kembali ke daftar',
    (tester) async {
      final entries = <Map<String, dynamic>>[];
      var getRequests = 0;
      var postRequests = 0;
      final api = ApiClient(
        client: MockClient((request) async {
          if (request.method == 'GET') {
            getRequests++;
            return http.Response(jsonEncode(entries), 200);
          }
          postRequests++;
          expect(request.headers['Authorization'], 'Token test-token');
          final item = jsonDecode(request.body) as Map<String, dynamic>;
          expect(item['year'], 2026);
          expect(item.containsKey('id'), isFalse);
          entries.add({...item, 'id': 31});
          return http.Response(jsonEncode(entries.last), 201);
        }),
      );
      await tester.pumpWidget(
        testApp(home: const GalleryListScreen(), api: api),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tambah Foto Gallery'));
      await tester.pumpAndSettle();
      await fillGallery(tester);
      await submitGallery(tester);
      expect(find.text('Foto Gallery berhasil disimpan!'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Lihat Gallery'));
      await tester.pumpAndSettle();
      expect(find.byType(GalleryListScreen), findsOneWidget);
      expect(find.byType(GalleryFormPage), findsNothing);
      expect(find.text('Foto baru'), findsOneWidget);
      expect(getRequests, 2);
      expect(postRequests, 1);
      expect(
        Navigator.of(tester.element(find.byType(GalleryListScreen))).canPop(),
        isFalse,
      );
    },
  );

  testWidgets(
    '401 menghapus sesi dan meminta login ulang sambil menjaga isian',
    (tester) async {
      var posts = 0;
      final api = ApiClient(
        client: MockClient((_) async {
          posts++;
          return http.Response('{}', 401);
        }),
      );
      await tester.pumpWidget(testApp(home: const GalleryFormPage(), api: api));
      await fillGallery(tester);
      await submitGallery(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Foto baru'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await submitGallery(tester);
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(posts, 1);
    },
  );

  for (final code in [400, 403, 500]) {
    testWidgets('HTTP $code menampilkan error tanpa dialog sukses', (
      tester,
    ) async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response('private traceback', code),
        ),
      );
      await tester.pumpWidget(testApp(home: const GalleryFormPage(), api: api));
      await fillGallery(tester);
      await submitGallery(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.textContaining('private traceback'), findsNothing);
      expect(find.text('Foto baru'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Simpan'),
            )
            .onPressed,
        isNotNull,
      );
    });
  }

  testWidgets(
    'Request tertunda menonaktifkan Simpan dan aman saat halaman ditutup',
    (tester) async {
      final response = Completer<http.Response>();
      var posts = 0;
      final api = ApiClient(
        client: MockClient((_) {
          posts++;
          return response.future;
        }),
      );
      await tester.pumpWidget(testApp(home: const GalleryFormPage(), api: api));
      await fillGallery(tester);
      await submitGallery(tester);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Mengirim...'),
            )
            .onPressed,
        isNull,
      );
      expect(posts, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      response.complete(http.Response('{}', 500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
