class Gorra {
  final int id;
  final String nombre;
  final int precio;
  final bool disponible;
  final int stock;
  final String categoria;
  final List<String> imagenes;
  final String descripcion;
  final String promocion;

  const Gorra({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.disponible,
    required this.stock,
    required this.categoria,
    required this.imagenes,
    required this.descripcion,
    required this.promocion,
  });

  String get imagen1 => imagenes.isEmpty ? '' : imagenes.first;

  factory Gorra.fromMap(Map<String, dynamic> mapa) {
    final List<String> imagenes = [
      for (final dynamic url in (mapa['imagenes'] as List<dynamic>? ?? []))
        if (url is String && url.isNotEmpty) url,
    ];
    final String imagen1 = (mapa['imagen1'] ?? '') as String;
    if (imagenes.isEmpty && imagen1.isNotEmpty) imagenes.add(imagen1);

    return Gorra(
      id: mapa['id'] as int,
      nombre: mapa['nombre'] as String,
      precio: mapa['precio'] as int,
      disponible: mapa['disponible'] as bool,
      stock: mapa['stock'] as int,
      categoria: (mapa['categoria'] ?? '') as String,
      imagenes: imagenes,
      descripcion: (mapa['descripcion'] ?? '') as String,
      promocion: (mapa['promocion'] ?? '') as String,
    );
  }

  Gorra copyWith({bool? disponible, int? stock}) {
    return Gorra(
      id: id,
      nombre: nombre,
      precio: precio,
      disponible: disponible ?? this.disponible,
      stock: stock ?? this.stock,
      categoria: categoria,
      imagenes: imagenes,
      descripcion: descripcion,
      promocion: promocion,
    );
  }
}
