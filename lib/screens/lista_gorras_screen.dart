import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gorra.dart';
import '../providers/gorras_provider.dart';
import '../theme/estilo_calle.dart';
import '../widgets/gorra_card.dart';
import 'formulario_gorra_screen.dart';

class ListaGorrasScreen extends ConsumerWidget {
  const ListaGorrasScreen({super.key});

  void _abrirFormulario(BuildContext context, {Gorra? gorra}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (BuildContext context) => FormularioGorraScreen(gorra: gorra),
      ),
    );
  }

  void _avisar(BuildContext context, String mensaje) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  Future<void> _alternarAgotada(
    BuildContext context,
    WidgetRef ref,
    Gorra gorra,
  ) async {
    try {
      if (gorra.disponible) {
        final bool? confirmado = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('¿SE ACABÓ?'),
            content: Text('"${gorra.nombre}" queda agotada y su stock '
                'pasa de ${gorra.stock} a 0.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('NAH, DÉJALA'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Calle.fuego,
                  foregroundColor: Colors.white,
                ),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('SÍ, AGOTADA'),
              ),
            ],
          ),
        );

        if (confirmado != true) return;
        await ref.read(gorrasProvider.notifier).marcarAgotada(gorra);
        if (context.mounted) _avisar(context, '${gorra.nombre} marcada como agotada');
      } else {
        final TextEditingController cantidad = TextEditingController();

        final bool? confirmado = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('¡LLEGÓ MERCANCÍA!'),
            content: TextField(
              controller: cantidad,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => Navigator.pop(context, true),
              decoration: const InputDecoration(
                labelText: '¿Cuántas unidades llegaron?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('CANCELAR'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('REPONER'),
              ),
            ],
          ),
        );

        final int? unidades = int.tryParse(cantidad.text.trim());
        cantidad.dispose();
        if (confirmado != true) return;

        if (unidades == null || unidades <= 0) {
          if (context.mounted) _avisar(context, 'Pon una cantidad mayor a 0');
          return;
        }

        await ref.read(gorrasProvider.notifier).reponer(gorra, unidades);
        if (context.mounted) {
          _avisar(context, '${gorra.nombre} de vuelta con $unidades unidades');
        }
      }
    } catch (error) {
      if (context.mounted) _avisar(context, 'No se pudo actualizar: $error');
    }
  }

  Future<void> _confirmarEliminar(
    BuildContext context,
    WidgetRef ref,
    Gorra gorra,
  ) async {
    final bool? confirmado = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('¿LA SACAMOS DEL CATÁLOGO?'),
        content: Text('"${gorra.nombre}" y sus fotos se borran para siempre. '
            'No hay vuelta atrás.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Calle.fuego,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );

    if (confirmado != true) return;

    try {
      await ref.read(gorrasProvider.notifier).eliminar(gorra);
      if (context.mounted) _avisar(context, '${gorra.nombre} eliminada');
    } catch (error) {
      if (context.mounted) _avisar(context, 'No se pudo eliminar: $error');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Gorra>> gorrasAsync = ref.watch(gorrasProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('RR CAPS'),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: Calle.neon,
              child: Text('ADMIN', style: Calle.tag(size: 11)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(gorrasProvider),
          ),
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () => Supabase.instance.client.auth.signOut(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(boxShadow: Calle.sombraDura(Calle.tiza, 4)),
        child: FloatingActionButton.extended(
          elevation: 0,
          onPressed: () => _abrirFormulario(context),
          icon: const Icon(Icons.add),
          label: const Text(
            'SUBIR GORRA',
            style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
          ),
        ),
      ),
      body: gorrasAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('ALGO SE ROMPIÓ', style: Calle.titular(color: Calle.fuego)),
                const SizedBox(height: 12),
                Text(
                  'No se pudieron cargar las gorras\n$error',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Calle.humo),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => ref.invalidate(gorrasProvider),
                  child: const Text('REINTENTAR'),
                ),
              ],
            ),
          ),
        ),
        data: (List<Gorra> gorras) {
          final int disponibles = gorras.where((Gorra g) => g.disponible).length;
          final int enPromo = gorras.where((Gorra g) => g.promocion.isNotEmpty).length;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1200),
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('EL DROP', style: Calle.titular(size: 48)),
                          Text(
                            'Todo el catálogo en tus manos. Sube, edita, agota y repone.',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Calle.humo),
                          ),
                          const SizedBox(height: 18),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              _Contador(
                                valor: gorras.length,
                                texto: 'GORRAS',
                                color: Calle.tiza,
                              ),
                              _Contador(
                                valor: disponibles,
                                texto: 'EN STOCK',
                                color: Calle.neon,
                              ),
                              _Contador(
                                valor: gorras.length - disponibles,
                                texto: 'AGOTADAS',
                                color: Calle.fuego,
                              ),
                              _Contador(
                                valor: enPromo,
                                texto: 'EN PROMO',
                                color: Calle.sticker,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (gorras.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'ESTO ESTÁ VACÍO',
                              style: Calle.titular(size: 32, color: Calle.humo),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Sube la primera gorra con el botón de abajo.',
                              style: TextStyle(color: Calle.humo),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                      sliver: SliverGrid.builder(
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 300,
                          mainAxisSpacing: 20,
                          crossAxisSpacing: 20,
                          childAspectRatio: 0.68,
                        ),
                        itemCount: gorras.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Gorra gorra = gorras[index];
                          return GorraCard(
                            gorra: gorra,
                            onAlternarAgotada: () =>
                                _alternarAgotada(context, ref, gorra),
                            onEditar: () =>
                                _abrirFormulario(context, gorra: gorra),
                            onEliminar: () =>
                                _confirmarEliminar(context, ref, gorra),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.valor,
    required this.texto,
    required this.color,
  });

  final int valor;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 6, 14, 6),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('$valor', style: Calle.titular(size: 24, color: color)),
          const SizedBox(width: 8),
          Text(texto, style: Calle.tag(color: color)),
        ],
      ),
    );
  }
}
