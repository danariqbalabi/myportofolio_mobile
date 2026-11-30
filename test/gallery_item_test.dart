import 'package:flutter_test/flutter_test.dart';
import 'package:myportofolio_mobile/models/gallery_item.dart';

void main() {
  test('Gallery memakai id integer dan snake case dari DRF', () {
    final item = GalleryItem.fromJson({
      'id': 7,
      'title': 'Foto kampus',
      'year': 2026,
      'image': '/static/img/kampus.jpg',
      'star_count': 2,
      'is_starred': true,
      'starred_by_names': 'danar, burhan',
    });
    expect(item.id, 7);
    expect(item.starCount, 2);
    expect(item.isStarred, isTrue);
    expect(item.starredByNames, 'danar, burhan');
    expect(item.toJson(), {
      'title': 'Foto kampus',
      'year': 2026,
      'image': '/static/img/kampus.jpg',
      'caption': '',
      'category': '',
      'location': '',
      'featured': false,
    });
  });

  test('Field opsional yang null memakai nilai default', () {
    final item = GalleryItem.fromJson({
      'title': 'Foto',
      'year': 2000,
      'image': 'https://example.com/foto.jpg',
      'caption': null,
      'category': null,
      'location': null,
      'featured': null,
      'star_count': null,
      'is_starred': null,
      'starred_by_names': null,
    });
    expect(item.id, isNull);
    expect(item.caption, '');
    expect(item.category, '');
    expect(item.location, '');
    expect(item.featured, isFalse);
    expect(item.starCount, 0);
    expect(item.isStarred, isFalse);
    expect(item.starredByNames, '');
  });
}
