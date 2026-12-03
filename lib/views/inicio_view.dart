import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/categoria_alimento.dart';
import '../viewmodels/inspeccion_viewmodel.dart';
import '../widgets/componentes.dart';
import 'registro_inspeccion_view.dart';
import 'detalle_inspeccion_view.dart';

class InicioView extends StatelessWidget {
  const InicioView({required this.abrirHistorial, super.key});
  final VoidCallback abrirHistorial;
  @override
  Widget build(BuildContext context) {
    final registros = context.watch<InspeccionViewModel>().registros;
    final conteos = {
      for (final e in EstadoInspeccion.values)
        e: registros.where((i) => i.estado == e).length,
    };
    final proporcion = registros.isEmpty
        ? 0.0
        : conteos[EstadoInspeccion.conforme]! / registros.length;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              colors: [Color(0xff083653), Color(0xff075985)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'FrioLog Bolivia',
                style: TextStyle(
                  color: Color(0xffa5e4ff),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Control de cadena de frío',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xff075985),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Nueva inspección'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const RegistroInspeccionView(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const TituloSeccion('Resumen de inspecciones'),
        LayoutBuilder(
          builder: (context, box) {
            final columnas = box.maxWidth > 700
                ? 4
                : box.maxWidth > 270
                ? 2
                : 1;
            final ancho = (box.maxWidth - 10 * (columnas - 1)) / columnas;
            final datos = [
              (
                'Total',
                registros.length,
                Icons.inventory_2_outlined,
                const Color(0xff075985),
              ),
              for (final (e, nombre) in [
                (EstadoInspeccion.conforme, 'Conformes'),
                (EstadoInspeccion.pendiente, 'Pendientes'),
                (EstadoInspeccion.resuelta, 'Resueltas'),
              ])
                (nombre, conteos[e]!, estiloEstado(e).$2, estiloEstado(e).$1),
            ];
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final d in datos)
                  SizedBox(
                    width: ancho,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(d.$3, color: d.$4),
                            const SizedBox(height: 7),
                            Text(
                              '${d.$2}',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            Text(d.$1),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Conformidad de origen · ${(proporcion * 100).toStringAsFixed(0)} %',
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: proporcion),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const TituloSeccion('Últimas inspecciones'),
        if (registros.isEmpty)
          const Text(
            'Aún no hay inspecciones. Registra una medición para comenzar.',
          ),
        for (final i in registros.take(3))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TarjetaInspeccion(
              i,
              abrir: () => abrirDetalle(context, i.id),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: abrirHistorial,
            icon: const Icon(Icons.history),
            label: const Text('Ver historial completo'),
          ),
        ),
      ],
    );
  }
}
