import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/models/gallery_item.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

class GalleryDetailScreen extends StatelessWidget {
  const GalleryDetailScreen({required this.item, super.key});
  final GalleryItem item;

  @override
  Widget build(BuildContext context) {
    final imageUrl = context.read<ApiClient>().galleryImageUrl(item.image);
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Image.network(
                imageUrl,
                semanticLabel: item.title,
                errorBuilder: (context, error, stackTrace) =>
                    const Text('Gambar tidak dapat dimuat.'),
              ),
              const SizedBox(height: 16),
              Text(
                item.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text('ID: ${item.id ?? '-'}'),
              Text('Tahun: ${item.year}'),
              Text('Caption: ${item.caption.isEmpty ? '-' : item.caption}'),
              Text('Kategori: ${item.category.isEmpty ? '-' : item.category}'),
              Text('Lokasi: ${item.location.isEmpty ? '-' : item.location}'),
              Text('Featured: ${item.featured ? 'Ya' : 'Tidak'}'),
              Text('Jumlah bintang: ${item.starCount}'),
              Text('Ditandai akun ini: ${item.isStarred ? 'Ya' : 'Tidak'}'),
              Text(
                'Ditandai oleh: ${item.starredByNames.isEmpty ? '-' : item.starredByNames}',
              ),
              const SizedBox(height: 12),
              SelectableText('Gambar: ${item.image}'),
            ],
          ),
        ),
      ),
    );
  }
}
