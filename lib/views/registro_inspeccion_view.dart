import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/categoria_alimento.dart';
import '../models/inspeccion_termica.dart';
import '../services/ubicacion_service.dart';
import '../viewmodels/inspeccion_viewmodel.dart';
import '../utils/reglas_termicas.dart';
import '../widgets/componentes.dart';

class RegistroInspeccionView extends StatefulWidget {
  const RegistroInspeccionView({super.key});
  @override
  State<RegistroInspeccionView> createState() => _RegistroInspeccionViewState();
}

class _RegistroInspeccionViewState extends State<RegistroInspeccionView> {
  final formulario = GlobalKey<FormState>();
  String lote = '',
      alimento = '',
      operario = '',
      observaciones = '',
      lectura = '';
  CategoriaAlimento? categoria;
  double? latitud, longitud;
  bool ubicando = false, enviando = false;
  String mensajeUbicacion = 'Sin coordenadas. La ubicación es opcional.';
  final fecha = DateTime.now();

  Future<void> obtenerUbicacion() async {
    setState(() => ubicando = true);
    try {
      final posicion = await UbicacionService().obtener();
      if (!mounted) return;
      setState(() {
        latitud = posicion.latitude;
        longitud = posicion.longitude;
        mensajeUbicacion =
            'Ubicación registrada · ${latitud!.toStringAsFixed(5)}, ${longitud!.toStringAsFixed(5)}';
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() {
        latitud = null;
        longitud = null;
        mensajeUbicacion = '${e.message} Puedes guardar sin coordenadas.';
      });
    } finally {
      if (mounted) setState(() => ubicando = false);
    }
  }

  Future<void> guardar() async {
    if (enviando || ubicando || !formulario.currentState!.validate()) return;
    setState(() => enviando = true);
    try {
      final registro = InspeccionTermica.registrar(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        fecha: fecha,
        lote: lote,
        alimento: alimento,
        categoria: categoria,
        temperatura: leerTemperatura(lectura)!,
        operario: operario,
        observaciones: observaciones,
        latitud: latitud,
        longitud: longitud,
      );
      await context.read<InspeccionViewModel>().registrar(registro);
      if (!mounted) return;
      aviso(context, 'Inspección guardada.');
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        aviso(
          context,
          'No se pudo guardar. Tus datos siguen en el formulario.',
        );
      }
    } finally {
      if (mounted) setState(() => enviando = false);
    }
  }

  Widget campo(
    String etiqueta,
    ValueChanged<String> cambiar, {
    bool opcional = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      onChanged: cambiar,
      validator: opcional ? null : validarTexto,
      maxLines: opcional ? 3 : 1,
      decoration: InputDecoration(labelText: etiqueta),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final valida = validarTemperatura(lectura) == null;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva inspección')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: formulario,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const TituloSeccion('Medición del lote'),
                  Text('Fecha del control · ${fechaLocal(fecha)}'),
                  const SizedBox(height: 16),
                  campo('Código de lote', (v) => lote = v),
                  campo('Nombre del alimento', (v) => alimento = v),
                  DropdownButtonFormField<CategoriaAlimento>(
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    isExpanded: true,
                    items: [
                      for (final c in CategoriaAlimento.values)
                        DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                    ],
                    onChanged: (v) => setState(() => categoria = v),
                    validator: (v) =>
                        v == null ? 'Selecciona una categoría.' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    onChanged: (v) => setState(() => lectura = v),
                    validator: validarTemperatura,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                      signed: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Temperatura medida',
                      suffixText: '°C',
                      helperText:
                          'Introduce la lectura del termómetro externo.',
                    ),
                  ),
                  if (categoria != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Rango académico · ${categoria!.rango}'),
                          if (valida)
                            EstadoTermico(
                              clasificar(categoria!, leerTemperatura(lectura)!),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),
                  campo('Operario', (v) => operario = v),
                  campo(
                    'Observaciones (opcional)',
                    (v) => observaciones = v,
                    opcional: true,
                  ),
                  OutlinedButton.icon(
                    onPressed: ubicando || enviando ? null : obtenerUbicacion,
                    icon: const Icon(Icons.my_location),
                    label: Text(
                      ubicando
                          ? 'Obteniendo ubicación…'
                          : 'Obtener ubicación actual',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(mensajeUbicacion),
                  ),
                  FilledButton.icon(
                    onPressed: enviando || ubicando ? null : guardar,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(enviando ? 'Guardando…' : 'Guardar inspección'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
