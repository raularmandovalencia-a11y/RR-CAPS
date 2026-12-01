import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gorra.dart';
import '../services/fotos_service.dart';

class GorrasNotifier extends AsyncNotifier<List<Gorra>> {
  @override
  Future<List<Gorra>> build() => _traerGorras();

  Future<List<Gorra>> _traerGorras() async {
    final List<Map<String, dynamic>> filas = await Supabase.instance.client
        .from('productos')
        .select()
        .order('id');

    return filas.map((Map<String, dynamic> fila) => Gorra.fromMap(fila)).toList();
  }

  Future<void> marcarAgotada(Gorra gorra) async {
    await Supabase.instance.client
        .from('productos')
        .update({'disponible': false, 'stock': 0})
        .eq('id', gorra.id);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id == gorra.id) g.copyWith(disponible: false, stock: 0) else g,
    ]);
  }

  Future<void> reponer(Gorra gorra, int stock) async {
    await Supabase.instance.client
        .from('productos')
        .update({'disponible': true, 'stock': stock})
        .eq('id', gorra.id);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id == gorra.id) g.copyWith(disponible: true, stock: stock) else g,
    ]);
  }

  Map<String, dynamic> _fila({
    required String nombre,
    required int precio,
    required int stock,
    required String categoria,
    required String descripcion,
    required String promocion,
    required bool disponible,
    required List<String> imagenes,
  }) =>
      {
        'nombre': nombre,
        'precio': precio,
        'stock': stock,
        'categoria': categoria,
        'descripcion': descripcion,
        'promocion': promocion,
        'disponible': disponible,
        'imagenes': imagenes,
        'imagen1': imagenes.isEmpty ? null : imagenes.first,
      };

  Future<void> agregar({
    required String nombre,
    required int precio,
    required int stock,
    required String categoria,
    required String descripcion,
    required String promocion,
    required bool disponible,
    required List<String> imagenes,
  }) async {
    await Supabase.instance.client.from('productos').insert(_fila(
          nombre: nombre,
          precio: precio,
          stock: stock,
          categoria: categoria,
          descripcion: descripcion,
          promocion: promocion,
          disponible: disponible,
          imagenes: imagenes,
        ));

    state = AsyncData(await _traerGorras());
  }

  Future<void> editar({
    required int id,
    required String nombre,
    required int precio,
    required int stock,
    required String categoria,
    required String descripcion,
    required String promocion,
    required bool disponible,
    required List<String> imagenes,
  }) async {
    await Supabase.instance.client
        .from('productos')
        .update(_fila(
          nombre: nombre,
          precio: precio,
          stock: stock,
          categoria: categoria,
          descripcion: descripcion,
          promocion: promocion,
          disponible: disponible,
          imagenes: imagenes,
        ))
        .eq('id', id);

    state = AsyncData(await _traerGorras());
  }

  Future<void> eliminar(Gorra gorra) async {
    await Supabase.instance.client.from('productos').delete().eq('id', gorra.id);
    await FotosService.borrar(gorra.imagenes);

    final List<Gorra> actuales = state.value ?? [];
    state = AsyncData([
      for (final Gorra g in actuales)
        if (g.id != gorra.id) g,
    ]);
  }
}

final gorrasProvider =
    AsyncNotifierProvider<GorrasNotifier, List<Gorra>>(GorrasNotifier.new);
