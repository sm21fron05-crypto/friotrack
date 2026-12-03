import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../models/categoria_alimento.dart';
import '../widgets/componentes.dart';

class InformacionView extends StatelessWidget {
  const InformacionView({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      const TituloSeccion('Información del proyecto'),
      const Text('$nombreApp · Versión 1.0.0'),
      const SizedBox(height: 8),
      const Text(
        'FrioLog Bolivia es una empresa ficticia que transporta y almacena alimentos refrigerados. Una desviación térmica puede pasar inadvertida. FrioTrack reúne la medición del lote, su clasificación y la acción correctiva en un mismo registro.',
      ),
      const SizedBox(height: 20),
      const TituloSeccion('Reglas de inspección'),
      const Text(
        'RN-01 · Los límites están incluidos. Una lectura fuera del rango abre una incidencia pendiente.',
      ),
      const SizedBox(height: 8),
      const Text(
        'RN-02 · Cada registro requiere lote, alimento, categoría, operario y una temperatura finita de −60 a 60 °C.',
      ),
      const SizedBox(height: 8),
      const Text(
        'RN-03 · Resolver exige documentar la acción y conserva la lectura original y la fecha de resolución.',
      ),
      const SizedBox(height: 20),
      const TituloSeccion('Rangos académicos'),
      for (final c in CategoriaAlimento.values)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(c.etiqueta),
          trailing: Text(c.rango),
        ),
      const Text(
        'Parámetros demostrativos de la empresa ficticia. Carecen de valor de certificación sanitaria.',
      ),
      const SizedBox(height: 20),
      const TituloSeccion('Tecnología y equipo'),
      const Text(
        'Flutter y Dart · Material Design 3\nMVVM y Repository · Provider y ChangeNotifier\nSharedPreferences y JSON · Geolocator\n\nProgramación Móvil II, Grupo B\nUniversidad Privada del Valle · Santa Cruz\nRonny Severiche Mariaca (RSM), Sofia Cuellar Roca (SCR) y Jorge Daniel Gutierrez Espana (JDGE).',
      ),
    ],
  );
}
