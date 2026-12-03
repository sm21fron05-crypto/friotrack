import 'package:material_ui/material_ui.dart';

import '../models/categoria_alimento.dart';
import '../models/inspeccion_termica.dart';

String fechaLocal(DateTime fecha) {
  final t = fecha.toLocal();
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(t.day)}/${dos(t.month)}/${t.year} · ${dos(t.hour)}:${dos(t.minute)}';
}

String grados(double t) =>
    '${t.toString().replaceFirst(RegExp(r"\.0$"), "").replaceAll(".", ",")} °C';
(Color, IconData) estiloEstado(EstadoInspeccion e) => switch (e) {
  EstadoInspeccion.conforme => (
    const Color(0xff16a34a),
    Icons.check_circle_outline,
  ),
  EstadoInspeccion.pendiente => (
    const Color(0xffdc2626),
    Icons.warning_amber_rounded,
  ),
  EstadoInspeccion.resuelta => (const Color(0xff2563eb), Icons.task_alt),
};

class EstadoTermico extends StatelessWidget {
  const EstadoTermico(this.estado, {super.key});
  final EstadoInspeccion estado;
  @override
  Widget build(BuildContext context) {
    final (color, icono) = estiloEstado(estado);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: .09),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          children: [
            Icon(icono, size: 16, color: color),
            Text(
              estado.etiqueta,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class TarjetaInspeccion extends StatelessWidget {
  const TarjetaInspeccion(this.inspeccion, {required this.abrir, super.key});
  final InspeccionTermica inspeccion;
  final VoidCallback abrir;
  @override
  Widget build(BuildContext context) {
    final i = inspeccion;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: abrir,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      i.alimento,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    grados(i.temperatura),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              Text('Lote ${i.lote} · ${i.categoria.etiqueta}'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [EstadoTermico(i.estado), Text(fechaLocal(i.fecha))],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {super.key});
  final String texto;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      texto,
      style: Theme.of(context).textTheme.headlineSmall
          ?.copyWith(fontWeight: FontWeight.bold, letterSpacing: -.6),
    ),
  );
}

void aviso(BuildContext context, String mensaje) {
  final mensajero = ScaffoldMessenger.of(context);
  mensajero.hideCurrentSnackBar();
  mensajero.showSnackBar(SnackBar(content: Text(mensaje)));
}
