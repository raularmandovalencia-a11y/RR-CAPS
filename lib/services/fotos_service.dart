import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FotosService {
  static const String bucket = 'productos';

  static StorageFileApi get _storage =>
      Supabase.instance.client.storage.from(bucket);

  static Future<String> subir(XFile foto) async {
    final String extension = _extension(foto.name);
    final String ruta =
        'gorras/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _storage.uploadBinary(
      ruta,
      await foto.readAsBytes(),
      fileOptions: FileOptions(
        contentType: foto.mimeType ?? _tipo(extension),
        cacheControl: '31536000',
      ),
    );

    return _storage.getPublicUrl(ruta);
  }

  static Future<void> borrar(Iterable<String> urls) async {
    final String marca = '/storage/v1/object/public/$bucket/';
    final List<String> rutas = [
      for (final String url in urls)
        if (url.contains(marca))
          Uri.decodeComponent(url.split(marca).last.split('?').first),
    ];
    if (rutas.isEmpty) return;
    try {
      await _storage.remove(rutas);
    } catch (_) {}
  }

  static String _extension(String nombre) {
    final int punto = nombre.lastIndexOf('.');
    final String ext =
        punto == -1 ? 'jpg' : nombre.substring(punto + 1).toLowerCase();
    return const ['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext)
        ? ext
        : 'jpg';
  }

  static String _tipo(String extension) => switch (extension) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        'gif' => 'image/gif',
        _ => 'image/jpeg',
      };
}
