import 'package:flutter_test/flutter_test.dart';

import 'package:rr_caps/models/gorra.dart';
import 'package:rr_caps/widgets/gorra_card.dart';

void main() {
  test('formatearPrecio pone puntos de miles', () {
    expect(formatearPrecio(75000), '\$75.000');
    expect(formatearPrecio(1250000), '\$1.250.000');
    expect(formatearPrecio(900), '\$900');
  });

  test('Gorra.fromMap lee varias fotos y usa la primera como portada', () {
    final Gorra gorra = Gorra.fromMap({
      'id': 1,
      'nombre': 'Snap',
      'precio': 60000,
      'disponible': true,
      'stock': 4,
      'imagenes': ['a.jpg', 'b.jpg', ''],
      'imagen1': 'a.jpg',
    });
    expect(gorra.imagenes, ['a.jpg', 'b.jpg']);
    expect(gorra.imagen1, 'a.jpg');
    expect(gorra.promocion, '');
  });

  test('Gorra.fromMap convierte imagen1 vieja en lista de fotos', () {
    final Gorra gorra = Gorra.fromMap({
      'id': 2,
      'nombre': 'Trucker',
      'precio': 50000,
      'disponible': false,
      'stock': 0,
      'imagenes': null,
      'imagen1': 'vieja.jpg',
    });
    expect(gorra.imagenes, ['vieja.jpg']);
  });
}
