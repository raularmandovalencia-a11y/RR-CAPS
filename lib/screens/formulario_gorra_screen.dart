import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../models/gorra.dart';
import '../providers/gorras_provider.dart';
import '../services/fotos_service.dart';
import '../theme/estilo_calle.dart';

class _Foto {
  const _Foto.guardada(String this.url)
      : archivo = null,
        bytes = null;
  const _Foto.nueva(XFile this.archivo, Uint8List this.bytes) : url = null;

  final String? url;
  final XFile? archivo;
  final Uint8List? bytes;
}

class FormularioGorraScreen extends ConsumerStatefulWidget {
  const FormularioGorraScreen({super.key, this.gorra});

  final Gorra? gorra;

  @override
  ConsumerState<FormularioGorraScreen> createState() =>
      _FormularioGorraScreenState();
}

class _FormularioGorraScreenState extends ConsumerState<FormularioGorraScreen> {
  static const List<String> _promosRapidas = [
    '-10%',
    '-20%',
    '-30%',
    '2x1',
    'NUEVO',
    'ÚLTIMAS',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nombre;
  late final TextEditingController _precio;
  late final TextEditingController _stock;
  late String _categoria;
  late final TextEditingController _descripcion;
  late final TextEditingController _promocion;
  late bool _disponible;
  late final List<_Foto> _fotos;
  bool _guardando = false;
  String _estado = '';

  bool get _esEdicion => widget.gorra != null;

  @override
  void initState() {
    super.initState();
    final Gorra? g = widget.gorra;
    _nombre = TextEditingController(text: g?.nombre ?? '');
    _precio = TextEditingController(text: g?.precio.toString() ?? '');
    _stock = TextEditingController(text: g?.stock.toString() ?? '');
    _categoria = Gorra.normalizarCategoria(g?.categoria ?? '');
    _descripcion = TextEditingController(text: g?.descripcion ?? '');
    _promocion = TextEditingController(text: g?.promocion ?? '');
    _disponible = g?.disponible ?? true;
    _fotos = [for (final String url in g?.imagenes ?? <String>[]) _Foto.guardada(url)];
  }

  @override
  void dispose() {
    _nombre.dispose();
    _precio.dispose();
    _stock.dispose();
    _descripcion.dispose();
    _promocion.dispose();
    super.dispose();
  }

  String? _obligatorio(String? valor) {
    if (valor == null || valor.trim().isEmpty) return 'Este campo es obligatorio';
    return null;
  }

  Future<void> _elegirFotos() async {
    try {
      final List<XFile> elegidas = await ImagePicker().pickMultiImage(
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (elegidas.isEmpty) return;

      final List<_Foto> nuevas = [
        for (final XFile f in elegidas) _Foto.nueva(f, await f.readAsBytes()),
      ];
      if (mounted) setState(() => _fotos.addAll(nuevas));
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudieron cargar las fotos: $error')),
        );
      }
    }
  }

  void _hacerPortada(int indice) {
    setState(() => _fotos.insert(0, _fotos.removeAt(indice)));
  }

  void _quitarFoto(int indice) {
    setState(() => _fotos.removeAt(indice));
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final List<String> subidas = [];

    try {
      final List<String> urls = [];
      final int porSubir = _fotos.where((_Foto f) => f.url == null).length;
      for (final _Foto foto in _fotos) {
        if (foto.url != null) {
          urls.add(foto.url!);
        } else {
          setState(() => _estado = 'SUBIENDO FOTO ${subidas.length + 1}/$porSubir');
          final String url = await FotosService.subir(foto.archivo!);
          subidas.add(url);
          urls.add(url);
        }
      }

      setState(() => _estado = 'GUARDANDO');
      final GorrasNotifier notifier = ref.read(gorrasProvider.notifier);

      if (_esEdicion) {
        await notifier.editar(
          id: widget.gorra!.id,
          nombre: _nombre.text.trim(),
          precio: int.parse(_precio.text.trim()),
          stock: int.parse(_stock.text.trim()),
          categoria: _categoria,
          descripcion: _descripcion.text.trim(),
          promocion: _promocion.text.trim(),
          disponible: _disponible,
          imagenes: urls,
        );
        await FotosService.borrar(
          widget.gorra!.imagenes.where((String u) => !urls.contains(u)),
        );
      } else {
        await notifier.agregar(
          nombre: _nombre.text.trim(),
          precio: int.parse(_precio.text.trim()),
          stock: int.parse(_stock.text.trim()),
          categoria: _categoria,
          descripcion: _descripcion.text.trim(),
          promocion: _promocion.text.trim(),
          disponible: _disponible,
          imagenes: urls,
        );
      }

      if (mounted) Navigator.pop(context);
    } catch (error) {
      await FotosService.borrar(subidas);
      if (mounted) {
        setState(() {
          _guardando = false;
          _estado = '';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'EDITAR GORRA' : 'NUEVA GORRA'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              children: [
                const _Seccion('FOTOS'),
                Text(
                  'La primera es la portada. Toca la estrella para cambiarla.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Calle.humo),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    for (int i = 0; i < _fotos.length; i++)
                      _MiniaturaFoto(
                        foto: _fotos[i],
                        esPortada: i == 0,
                        onPortada: _guardando ? null : () => _hacerPortada(i),
                        onQuitar: _guardando ? null : () => _quitarFoto(i),
                      ),
                    _BotonAgregarFotos(
                      onTap: _guardando ? null : _elegirFotos,
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const _Seccion('INFO'),
                TextFormField(
                  controller: _nombre,
                  validator: _obligatorio,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _precio,
                        validator: _obligatorio,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(
                          labelText: 'Precio',
                          prefixText: '\$ ',
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _stock,
                        validator: _obligatorio,
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                        decoration: const InputDecoration(labelText: 'Stock'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  dropdownColor: Calle.concreto,
                  decoration: const InputDecoration(
                    labelText: 'Categoría (filtro de la tienda)',
                  ),
                  items: [
                    for (final MapEntry<String, String> c
                        in Gorra.categorias.entries)
                      DropdownMenuItem<String>(value: c.key, child: Text(c.value)),
                  ],
                  onChanged: (String? valor) {
                    if (valor != null) setState(() => _categoria = valor);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descripcion,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 28),
                const _Seccion('PROMO'),
                TextFormField(
                  controller: _promocion,
                  decoration: InputDecoration(
                    labelText: 'Etiqueta de promoción (opcional)',
                    hintText: 'Ejemplo: -20% u Oferta',
                    suffixIcon: ListenableBuilder(
                      listenable: _promocion,
                      builder: (BuildContext context, _) => _promocion.text.isEmpty
                          ? const SizedBox.shrink()
                          : IconButton(
                              tooltip: 'Quitar promo',
                              icon: const Icon(Icons.close),
                              onPressed: _promocion.clear,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final String promo in _promosRapidas)
                      _ChipPromo(
                        texto: promo,
                        onTap: () => _promocion.text = promo,
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _disponible ? Calle.neon : Calle.fuego,
                      width: 2,
                    ),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      _disponible ? 'DISPONIBLE' : 'AGOTADA',
                      style: Calle.tag(
                        size: 14,
                        color: _disponible ? Calle.neon : Calle.fuego,
                      ),
                    ),
                    subtitle: const Text('Si lo apagas, la gorra sale como agotada'),
                    value: _disponible,
                    onChanged: (bool valor) {
                      setState(() => _disponible = valor);
                    },
                  ),
                ),
                const SizedBox(height: 28),
                Container(
                  decoration: BoxDecoration(
                    boxShadow: _guardando ? null : Calle.sombraDura(Calle.tiza, 4),
                  ),
                  child: FilledButton(
                    onPressed: _guardando ? null : _guardar,
                    child: _guardando
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                              const SizedBox(width: 12),
                              Text(_estado),
                            ],
                          )
                        : Text(_esEdicion ? 'GUARDAR CAMBIOS' : 'SUBIR AL CATÁLOGO'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(width: 14, height: 14, color: Calle.neon),
          const SizedBox(width: 10),
          Text(texto, style: Calle.titular(size: 22)),
        ],
      ),
    );
  }
}

class _MiniaturaFoto extends StatelessWidget {
  const _MiniaturaFoto({
    required this.foto,
    required this.esPortada,
    required this.onPortada,
    required this.onQuitar,
  });

  final _Foto foto;
  final bool esPortada;
  final VoidCallback? onPortada;
  final VoidCallback? onQuitar;

  @override
  Widget build(BuildContext context) {
    final Widget imagen = foto.bytes != null
        ? Image.memory(foto.bytes!, fit: BoxFit.cover)
        : Image.network(
            foto.url!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) =>
                const Center(child: Icon(Icons.broken_image_outlined)),
          );

    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Calle.concreto,
        border: Border.all(
          color: esPortada ? Calle.neon : Calle.grafito,
          width: 2,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          imagen,
          if (esPortada)
            Positioned(
              left: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: Calle.neon,
                child: Text('PORTADA', style: Calle.tag(size: 10)),
              ),
            )
          else
            Positioned(
              left: 4,
              bottom: 4,
              child: _BotonMini(
                icono: Icons.star_outline,
                tooltip: 'Hacer portada',
                onTap: onPortada,
              ),
            ),
          if (foto.url == null)
            Positioned(
              left: 4,
              top: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                color: Calle.sticker,
                child: Text('NUEVA', style: Calle.tag(size: 9, color: Colors.white)),
              ),
            ),
          Positioned(
            right: 4,
            top: 4,
            child: _BotonMini(
              icono: Icons.close,
              tooltip: 'Quitar foto',
              onTap: onQuitar,
              peligro: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _BotonMini extends StatelessWidget {
  const _BotonMini({
    required this.icono,
    required this.tooltip,
    required this.onTap,
    this.peligro = false,
  });

  final IconData icono;
  final String tooltip;
  final VoidCallback? onTap;
  final bool peligro;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: peligro ? Calle.fuego : Calle.asfalto,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: Icon(icono, size: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _BotonAgregarFotos extends StatelessWidget {
  const _BotonAgregarFotos({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Calle.concreto,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Calle.neon, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 120,
          height: 120,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_photo_alternate_outlined, color: Calle.neon, size: 32),
              const SizedBox(height: 6),
              Text('AGREGAR\nFOTOS', textAlign: TextAlign.center, style: Calle.tag(color: Calle.neon)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipPromo extends StatelessWidget {
  const _ChipPromo({required this.texto, required this.onTap});

  final String texto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: Calle.sticker, width: 2),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Text(texto, style: Calle.tag(color: Calle.sticker)),
        ),
      ),
    );
  }
}
