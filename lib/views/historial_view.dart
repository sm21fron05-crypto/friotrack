import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/categoria_alimento.dart';
import '../viewmodels/inspeccion_viewmodel.dart';
import '../widgets/componentes.dart';
import 'detalle_inspeccion_view.dart';

class HistorialView extends StatefulWidget {
  const HistorialView({super.key});
  @override
  State<HistorialView> createState() => _HistorialViewState();
}

class _HistorialViewState extends State<HistorialView> {
  String busqueda = '';
  CategoriaAlimento? categoria;
  EstadoInspeccion? estado;
  @override
  Widget build(BuildContext context) {
    final registros = context.watch<InspeccionViewModel>().registros;
    final lista = registros
        .where(
          (i) =>
              (categoria == null || i.categoria == categoria) &&
              (estado == null || i.estado == estado) &&
              [
                i.alimento,
                i.lote,
                i.operario,
              ].any((texto) => texto.toLowerCase().contains(busqueda)),
        )
        .toList();
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: lista.length + 1,
      itemBuilder: (context, n) {
        if (n > 0) {
          final i = lista[n - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: TarjetaInspeccion(
              i,
              abrir: () => abrirDetalle(context, i.id),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TituloSeccion('Historial de inspecciones'),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Buscar lote, alimento u operario',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) =>
                  setState(() => busqueda = v.toLowerCase().trim()),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                DropdownButton<CategoriaAlimento?>(
                  value: categoria,
                  hint: const Text('Todas las categorías'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todas las categorías'),
                    ),
                    for (final c in CategoriaAlimento.values)
                      DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                  ],
                  onChanged: (v) => setState(() => categoria = v),
                ),
                DropdownButton<EstadoInspeccion?>(
                  value: estado,
                  hint: const Text('Todos los estados'),
                  items: [
                    const DropdownMenuItem(
                      value: null,
                      child: Text('Todos los estados'),
                    ),
                    for (final e in EstadoInspeccion.values)
                      DropdownMenuItem(value: e, child: Text(e.etiqueta)),
                  ],
                  onChanged: (v) => setState(() => estado = v),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                lista.isEmpty
                    ? 'Sin resultados. Revisa los filtros o registra una inspección.'
                    : '${lista.length} registros · Más recientes primero',
              ),
            ),
          ],
        );
      },
    );
  }
}
