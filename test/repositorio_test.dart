import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:friotrack/models/categoria_alimento.dart';
import 'package:friotrack/repositories/inspeccion_repository.dart';
import 'package:friotrack/viewmodels/inspeccion_viewmodel.dart';

import 'reglas_test.dart' show muestra;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Registro y resolución se recuperan al crear otro ViewModel', () async {
    SharedPreferences.setMockInitialValues({});
    final inicial = InspeccionViewModel(InspeccionRepository());
    await inicial.cargar();
    await inicial.registrar(muestra());
    final segundo = InspeccionViewModel(InspeccionRepository());
    await segundo.cargar();
    expect(segundo.registros.single.estado, EstadoInspeccion.pendiente);
    await segundo.resolver('i1', 'Ajustar el equipo');
    final tercero = InspeccionViewModel(InspeccionRepository());
    await tercero.cargar();
    expect(tercero.registros.single.accion, 'Ajustar el equipo');
    expect(tercero.registros.single.estado, EstadoInspeccion.resuelta);
  });
  test('Un JSON ilegible bloquea escrituras y conserva el contenido', () async {
    SharedPreferences.setMockInitialValues({
      InspeccionRepository.clave: '{incompleto',
    });
    final vm = InspeccionViewModel(InspeccionRepository());
    await vm.cargar();
    expect(vm.errorCarga, isNotNull);
    await expectLater(vm.registrar(muestra()), throwsStateError);
    expect(
      (await SharedPreferences.getInstance()).getString(
        InspeccionRepository.clave,
      ),
      '{incompleto',
    );
  });
}
