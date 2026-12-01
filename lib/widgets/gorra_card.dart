import 'package:material_ui/material_ui.dart';
import '../models/gorra.dart';
import '../theme/estilo_calle.dart';
import 'galeria_fotos.dart';

String formatearPrecio(int precio) {
  final String texto = precio.toString().replaceAll(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        '.',
      );
  return '\$$texto';
}

class GorraCard extends StatefulWidget {
  const GorraCard({
    super.key,
    required this.gorra,
    required this.onAlternarAgotada,
    required this.onEditar,
    required this.onEliminar,
  });

  final Gorra gorra;
  final VoidCallback onAlternarAgotada;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  @override
  State<GorraCard> createState() => _GorraCardState();
}

class _GorraCardState extends State<GorraCard> {
  bool _encima = false;

  @override
  Widget build(BuildContext context) {
    final Gorra gorra = widget.gorra;
    final TextTheme textos = Theme.of(context).textTheme;

    return MouseRegion(
      onEnter: (_) => setState(() => _encima = true),
      onExit: (_) => setState(() => _encima = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(
          _encima ? -3 : 0,
          _encima ? -3 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: Calle.concreto,
          border: Border.all(
            color: _encima ? Calle.neon : Calle.grafito,
            width: 2,
          ),
          boxShadow: _encima ? Calle.sombraDura(Calle.neon, 6) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ClipRect(
                child: _FotoGorra(
                  gorra: gorra,
                  onTap: gorra.imagenes.isEmpty
                      ? widget.onEditar
                      : () => abrirGaleria(
                            context,
                            gorra.imagenes,
                            titulo: gorra.nombre,
                          ),
                ),
              ),
            ),
            Container(height: 2, color: _encima ? Calle.neon : Calle.grafito),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 4, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          gorra.nombre.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textos.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        tooltip: 'Más opciones',
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (String opcion) {
                          if (opcion == 'editar') widget.onEditar();
                          if (opcion == 'eliminar') widget.onEliminar();
                        },
                        itemBuilder: (BuildContext context) => const [
                          PopupMenuItem<String>(
                            value: 'editar',
                            child: Text('EDITAR'),
                          ),
                          PopupMenuItem<String>(
                            value: 'eliminar',
                            child: Text(
                              'ELIMINAR',
                              style: TextStyle(color: Calle.fuego),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatearPrecio(gorra.precio),
                        style: Calle.titular(size: 26, color: Calle.neon),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(right: 10, bottom: 4),
                        child: _EtiquetaEstado(gorra: gorra),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: SizedBox(
                      width: double.infinity,
                      child: gorra.disponible
                          ? OutlinedButton.icon(
                              onPressed: widget.onAlternarAgotada,
                              icon: const Icon(Icons.block, size: 18),
                              label: const Text('MARCAR AGOTADA'),
                            )
                          : FilledButton.icon(
                              onPressed: widget.onAlternarAgotada,
                              style: FilledButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              icon: const Icon(Icons.bolt, size: 18),
                              label: const Text('REPONER'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FotoGorra extends StatelessWidget {
  const _FotoGorra({required this.gorra, required this.onTap});

  final Gorra gorra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget marcador = Container(
      color: Calle.asfalto,
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.add_a_photo_outlined, size: 36, color: Calle.humo),
          const SizedBox(height: 6),
          Text('SIN FOTO', style: Calle.tag(color: Calle.humo)),
        ],
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Stack(
          fit: StackFit.expand,
          children: [
            gorra.imagen1.isEmpty
                ? marcador
                : Image.network(
                    gorra.imagen1,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => marcador,
                  ),
            if (!gorra.disponible) ...[
              Container(color: Colors.black.withValues(alpha: 0.55)),
              Center(
                child: Transform.rotate(
                  angle: -0.22,
                  child: OverflowBox(
                    maxWidth: double.infinity,
                    child: Container(
                      width: 700,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      color: Calle.fuego,
                      alignment: Alignment.center,
                      child: Text(
                        'AGOTADA  ✕  AGOTADA  ✕  AGOTADA  ✕  AGOTADA',
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: Calle.titular(size: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            if (gorra.promocion.isNotEmpty)
              Positioned(
                top: 12,
                left: 10,
                child: Transform.rotate(
                  angle: -0.09,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Calle.sticker,
                      border: Border.all(color: Calle.asfalto, width: 2),
                      boxShadow: Calle.sombraDura(Calle.asfalto, 3),
                    ),
                    child: Text(
                      gorra.promocion.toUpperCase(),
                      style: Calle.titular(size: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            if (gorra.categoria.isNotEmpty)
              Positioned(
                top: 12,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  color: Calle.asfalto.withValues(alpha: 0.8),
                  child: Text(
                    gorra.categoria.toUpperCase(),
                    style: Calle.tag(size: 11, color: Calle.tiza),
                  ),
                ),
              ),
            if (gorra.imagenes.length > 1)
              Positioned(
                bottom: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: Calle.neon,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.photo_library_outlined,
                        size: 14,
                        color: Calle.asfalto,
                      ),
                      const SizedBox(width: 4),
                      Text('${gorra.imagenes.length}', style: Calle.tag()),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EtiquetaEstado extends StatelessWidget {
  const _EtiquetaEstado({required this.gorra});

  final Gorra gorra;

  @override
  Widget build(BuildContext context) {
    final bool disponible = gorra.disponible;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(
          color: disponible ? Calle.neon : Calle.fuego,
          width: 2,
        ),
      ),
      child: Text(
        disponible ? 'STOCK ${gorra.stock}' : 'SOLD OUT',
        style: Calle.tag(
          size: 11,
          color: disponible ? Calle.neon : Calle.fuego,
        ),
      ),
    );
  }
}
