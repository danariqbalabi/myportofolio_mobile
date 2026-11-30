import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';
import 'package:myportofolio_mobile/models/gallery_item.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/screens/gallery_list_screen.dart';

class GalleryFormPage extends StatefulWidget {
  const GalleryFormPage({super.key, this.returnToList = false});

  final bool returnToList;

  @override
  State<GalleryFormPage> createState() => _GalleryFormPageState();
}

class _GalleryFormPageState extends State<GalleryFormPage> {
  final _formKey = GlobalKey<FormState>();
  String _title = '';
  String _year = '';
  String _image = '';
  String _caption = '';
  String _category = '';
  String _location = '';
  bool _featured = false;
  bool _isSubmitting = false;

  String? _validateImage(String? value) {
    final image = value?.trim() ?? '';
    if (image.isEmpty) return 'Gambar wajib diisi.';
    if (image.length > 500) return 'Gambar maksimal 500 karakter.';
    final uri = Uri.tryParse(image);
    if (uri == null || RegExp(r'\s').hasMatch(image)) {
      return 'Gunakan URL http/https atau path /static/img/.';
    }
    final isUrl =
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
    final isStaticPath =
        !uri.hasScheme &&
        !uri.hasAuthority &&
        uri.path.startsWith('/static/img/') &&
        uri.path.substring('/static/img/'.length).isNotEmpty &&
        !uri.pathSegments.any((segment) => segment == '.' || segment == '..');
    if (!isUrl && !isStaticPath) {
      return 'Gunakan URL http/https atau path /static/img/.';
    }
    return null;
  }

  Future<void> _submitForm() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    final item = GalleryItem(
      title: _title,
      year: int.parse(_year),
      image: _image,
      caption: _caption,
      category: _category,
      location: _location,
      featured: _featured,
    );
    setState(() => _isSubmitting = true);
    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final token = context.read<AuthState>().token;
      if (token == null) return;
      final saved = await context.read<ApiClient>().createGallery(
        item,
        token: token,
      );
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      final viewGallery = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          scrollable: true,
          title: const Text('Foto Gallery berhasil disimpan!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Judul: ${saved.title}'),
              Text('Tahun: ${saved.year}'),
              Text('Gambar: ${saved.image}'),
              Text('Caption: ${saved.caption.isEmpty ? '-' : saved.caption}'),
              Text(
                'Kategori: ${saved.category.isEmpty ? '-' : saved.category}',
              ),
              Text('Lokasi: ${saved.location.isEmpty ? '-' : saved.location}'),
              Text('Featured: ${saved.featured ? 'Ya' : 'Tidak'}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('OK'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Lihat Gallery'),
            ),
          ],
        ),
      );
      if (!mounted || viewGallery != true) return;
      final navigator = Navigator.of(context);
      if (widget.returnToList && navigator.canPop()) {
        navigator.pop(true);
      } else {
        navigator.pushReplacement(
          MaterialPageRoute(builder: (_) => const GalleryListScreen()),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      final message = error.statusCode == 403
          ? 'Akun ini tidak memiliki izin untuk menambah foto Gallery.'
          : error.userMessage;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      if (error.statusCode == 401) {
        context.read<AuthState>().clearSession();
        await ensureLoggedIn(context);
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Foto gagal dikirim. Periksa koneksi lalu coba lagi.',
            ),
          ),
        );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Foto Gallery'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Judul',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final title = value?.trim() ?? '';
                    if (title.isEmpty) return 'Judul wajib diisi.';
                    if (title.length > 255) {
                      return 'Judul maksimal 255 karakter.';
                    }
                    return null;
                  },
                  onSaved: (value) => _title = value!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Tahun',
                    hintText: '2000 sampai 2100',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Tahun wajib diisi.';
                    if (!RegExp(r'^\d+$').hasMatch(text)) {
                      return 'Tahun harus berupa angka bulat.';
                    }
                    final year = int.tryParse(text);
                    if (year == null || year < 2000 || year > 2100) {
                      return 'Tahun harus antara 2000 dan 2100.';
                    }
                    return null;
                  },
                  onSaved: (value) => _year = value!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Gambar',
                    hintText: 'https://example.com/foto.jpg',
                    helperText: 'URL http/https atau path /static/img/foto.jpg',
                    helperMaxLines: 2,
                    errorMaxLines: 2,
                    border: OutlineInputBorder(),
                  ),
                  validator: _validateImage,
                  onSaved: (value) => _image = value!.trim(),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Caption (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (value) => _caption = value?.trim() ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Kategori (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value?.trim().length ?? 0) > 100) {
                      return 'Kategori maksimal 100 karakter.';
                    }
                    return null;
                  },
                  onSaved: (value) => _category = value?.trim() ?? '',
                ),
                const SizedBox(height: 16),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Lokasi (opsional)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if ((value?.trim().length ?? 0) > 255) {
                      return 'Lokasi maksimal 255 karakter.';
                    }
                    return null;
                  },
                  onSaved: (value) => _location = value?.trim() ?? '',
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Tampilkan sebagai Featured'),
                  value: _featured,
                  onChanged: (value) {
                    setState(() => _featured = value ?? false);
                  },
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _isSubmitting ? null : _submitForm,
                  child: Text(_isSubmitting ? 'Mengirim...' : 'Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
