import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/categoria_alimento.dart';
import '../viewmodels/inspeccion_viewmodel.dart';
import '../utils/reglas_termicas.dart';
import '../widgets/componentes.dart';

void abrirDetalle(BuildContext context, String id) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => DetalleInspeccionView(id: id)),
);

class DetalleInspeccionView extends StatefulWidget {
  const DetalleInspeccionView({required this.id, super.key});
  final String id;
  @override
  State<DetalleInspeccionView> createState() => _DetalleInspeccionViewState();
}

class _DetalleInspeccionViewState extends State<DetalleInspeccionView> {
  final formulario = GlobalKey<FormState>();
  String accion = '';
  bool confirmando = false;
  Future<void> resolver() async {
    if (confirmando || !formulario.currentState!.validate()) return;
    setState(() => confirmando = true);
    try {
      final confirmar = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('¿Resolver esta incidencia?'),
          content: Text(accion.trim()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Volver'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      );
      if (confirmar != true || !mounted) return;
      await context.read<InspeccionViewModel>().resolver(widget.id, accion);
      if (mounted) aviso(context, 'Acción registrada. Incidencia resuelta.');
    } catch (_) {
      if (mounted) {
        aviso(
          context,
          'No se pudo completar la resolución. Vuelve a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => confirmando = false);
    }
  }

  Widget dato(String titulo, String valor) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: Theme.of(context).textTheme.labelMedium),
        SelectableText(valor),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final i = context.watch<InspeccionViewModel>().registros.firstWhere(
      (i) => i.id == widget.id,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de inspección')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 690),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TituloSeccion(i.alimento),
                Align(
                  alignment: Alignment.centerLeft,
                  child: EstadoTermico(i.estado),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        dato('Código de lote', i.lote),
                        dato('Categoría', i.categoria.etiqueta),
                        dato('Temperatura original', grados(i.temperatura)),
                        dato('Rango académico configurado', i.categoria.rango),
                        dato('Fecha del control', fechaLocal(i.fecha)),
                        dato('Operario', i.operario),
                        dato(
                          'Observaciones',
                          i.observaciones.isEmpty
                              ? 'Sin observaciones'
                              : i.observaciones,
                        ),
                        dato(
                          'Ubicación',
                          i.latitud == null
                              ? 'Sin coordenadas registradas'
                              : '${i.latitud}, ${i.longitud}',
                        ),
                        if (i.accion != null) ...[
                          const Divider(),
                          dato('Acción correctiva', i.accion!),
                          dato(
                            'Fecha de resolución',
                            fechaLocal(i.resolucion!),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (i.estado == EstadoInspeccion.pendiente) ...[
                  const SizedBox(height: 20),
                  const TituloSeccion('Resolver incidencia'),
                  Form(
                    key: formulario,
                    child: TextFormField(
                      maxLines: 3,
                      validator: validarTexto,
                      onChanged: (v) => accion = v,
                      decoration: const InputDecoration(
                        labelText: 'Acción correctiva',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: confirmando ? null : resolver,
                    child: const Text('Resolver incidencia'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
