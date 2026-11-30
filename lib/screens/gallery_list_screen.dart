import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/models/gallery_item.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/screens/gallery_detail_screen.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/screens/gallery_form.dart';

class GalleryListScreen extends StatefulWidget {
  const GalleryListScreen({super.key});

  @override
  State<GalleryListScreen> createState() => _GalleryListScreenState();
}

class _GalleryListScreenState extends State<GalleryListScreen> {
  late Future<List<GalleryItem>> _galleryFuture;

  @override
  void initState() {
    super.initState();
    _galleryFuture = context.read<ApiClient>().getGallery();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getGallery();
    setState(() {
      _galleryFuture = future;
    });
    try {
      await future;
    } catch (_) {
      // FutureBuilder displays failures for both initial loads and refreshes.
    }
  }

  Future<void> _openForm() async {
    if (!await ensureLoggedIn(context) || !mounted) return;
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const GalleryFormPage(returnToList: true),
      ),
    );
    if (mounted) await _reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Gallery')),
    drawer: const LeftDrawer(),
    floatingActionButton: FloatingActionButton(
      onPressed: _openForm,
      tooltip: 'Tambah Foto Gallery',
      child: const Icon(Icons.add_photo_alternate),
    ),
    body: FutureBuilder<List<GalleryItem>>(
      future: _galleryFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Gallery belum dapat dimuat. Periksa koneksi ke server.',
                  ),
                  ElevatedButton.icon(
                    onPressed: _reload,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          );
        }
        final items = snapshot.data ?? const <GalleryItem>[];
        return RefreshIndicator(
          onRefresh: _reload,
          child: items.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Belum ada foto Gallery.')),
                    ),
                  ],
                )
              : ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.photo_outlined),
                        title: Text(item.title),
                        subtitle: Text(
                          '${item.year} • ${item.category.isEmpty ? '-' : item.category}',
                        ),
                        trailing: item.featured ? const Icon(Icons.star) : null,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => GalleryDetailScreen(item: item),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    ),
  );
}
