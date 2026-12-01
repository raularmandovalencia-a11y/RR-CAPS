import 'package:material_ui/material_ui.dart';
import '../theme/estilo_calle.dart';

Future<void> abrirGaleria(
  BuildContext context,
  List<String> fotos, {
  int inicial = 0,
  String titulo = '',
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.85),
    builder: (BuildContext context) =>
        _Galeria(fotos: fotos, inicial: inicial, titulo: titulo),
  );
}

class _Galeria extends StatefulWidget {
  const _Galeria({
    required this.fotos,
    required this.inicial,
    required this.titulo,
  });

  final List<String> fotos;
  final int inicial;
  final String titulo;

  @override
  State<_Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<_Galeria> {
  late final PageController _pagina = PageController(initialPage: widget.inicial);
  late int _actual = widget.inicial;

  void _ir(int indice) {
    if (indice < 0 || indice >= widget.fotos.length) return;
    _pagina.animateToPage(
      indice,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 6, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.titulo.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Calle.titular(size: 22),
                    ),
                  ),
                  Text(
                    '${_actual + 1}/${widget.fotos.length}',
                    style: Calle.tag(size: 14, color: Calle.neon),
                  ),
                  IconButton(
                    tooltip: 'Cerrar',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Flexible(
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  children: [
                    PageView.builder(
                      controller: _pagina,
                      itemCount: widget.fotos.length,
                      onPageChanged: (int i) => setState(() => _actual = i),
                      itemBuilder: (BuildContext context, int i) => ColoredBox(
                        color: Calle.asfalto,
                        child: Image.network(
                          widget.fotos[i],
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        ),
                      ),
                    ),
                    if (_actual > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _Flecha(
                          icono: Icons.chevron_left,
                          onTap: () => _ir(_actual - 1),
                        ),
                      ),
                    if (_actual < widget.fotos.length - 1)
                      Align(
                        alignment: Alignment.centerRight,
                        child: _Flecha(
                          icono: Icons.chevron_right,
                          onTap: () => _ir(_actual + 1),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (widget.fotos.length > 1)
              SizedBox(
                height: 76,
                child: ListView.separated(
                  padding: const EdgeInsets.all(10),
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.fotos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int i) => GestureDetector(
                    onTap: () => _ir(i),
                    child: Container(
                      width: 56,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: i == _actual ? Calle.neon : Calle.grafito,
                          width: 2,
                        ),
                      ),
                      child: Image.network(
                        widget.fotos[i],
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Flecha extends StatelessWidget {
  const _Flecha({required this.icono, required this.onTap});

  final IconData icono;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Material(
        color: Calle.neon,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(icono, color: Calle.asfalto, size: 28),
          ),
        ),
      ),
    );
  }
}
