import 'package:flutter_test/flutter_test.dart';
import 'package:friotrack/models/categoria_alimento.dart';
import 'package:friotrack/models/inspeccion_termica.dart';
import 'package:friotrack/utils/reglas_termicas.dart';

InspeccionTermica muestra({double t = 8}) => InspeccionTermica.registrar(
  id: 'i1',
  lote: 'L-10',
  alimento: 'Leche',
  categoria: CategoriaAlimento.lacteos,
  temperatura: t,
  operario: 'Turno A',
  observaciones: 'Control de recepción',
  fecha: DateTime.utc(2026, 12, 3, 13),
  latitud: null,
  longitud: null,
);

void main() {
  for (final c in CategoriaAlimento.values) {
    test('Límites y desviaciones de ${c.etiqueta}', () {
      for (final t in [c.minimo.toDouble(), c.maximo.toDouble()]) {
        expect(clasificar(c, t), EstadoInspeccion.conforme);
      }
      for (final t in [c.minimo - .1, c.maximo + .1]) {
        expect(clasificar(c, t), EstadoInspeccion.pendiente);
      }
    });
  }
  test('Ejemplos de recepción', () {
    expect(clasificar(CategoriaAlimento.lacteos, 3), EstadoInspeccion.conforme);
    expect(
      clasificar(CategoriaAlimento.lacteos, 8),
      EstadoInspeccion.pendiente,
    );
    expect(
      clasificar(CategoriaAlimento.congelados, -20),
      EstadoInspeccion.conforme,
    );
    expect(
      clasificar(CategoriaAlimento.congelados, -10),
      EstadoInspeccion.pendiente,
    );
  });
  test('RN-02 exige datos y una lectura finita dentro de los límites', () {
    for (final t in ['', 'texto', 'NaN', 'Infinity', '-60.01', '60.01']) {
      expect(validarTemperatura(t), isNotNull);
    }
    for (final t in ['-60', '60', '-12,7', '2.4']) {
      expect(validarTemperatura(t), isNull);
    }
    expect(leerTemperatura('-12,7'), -12.7);
    expect(validarTexto('  '), isNotNull);
    expect(validarTexto(null), isNotNull);
    for (final campo in ['lote', 'alimento', 'categoria', 'operario']) {
      expect(
        () => InspeccionTermica.registrar(
          id: 'id',
          lote: campo == 'lote' ? ' ' : 'A',
          alimento: campo == 'alimento' ? '' : 'Leche',
          categoria: campo == 'categoria' ? null : CategoriaAlimento.lacteos,
          temperatura: 3,
          operario: campo == 'operario' ? ' ' : 'Turno A',
          observaciones: '',
          fecha: DateTime.now(),
        ),
        throwsFormatException,
      );
    }
  });
  test('RN-03 conserva la evidencia original y solo admite una resolución', () {
    final i = muestra();
    final fecha = DateTime.now();
    expect(() => i.resolver('  ', fecha), throwsFormatException);
    expect(
      () => muestra(t: 3).resolver('Revisado', fecha),
      throwsFormatException,
    );
    final r = i.resolver(' Traslado a cámara ', fecha);
    expect(r.estado, EstadoInspeccion.resuelta);
    expect(r.accion, 'Traslado a cámara');
    expect(r.resolucion, fecha);
    expect(r.temperatura, i.temperatura);
    expect(r.fecha, i.fecha);
    expect(i.estado, EstadoInspeccion.pendiente);
    expect(() => r.resolver('Otra acción', fecha), throwsFormatException);
  });
  test('JSON conserva todos los campos en los tres estados', () {
    for (final i in [
      muestra(),
      muestra(t: 3),
      muestra().resolver('Reponer frío', DateTime.now()),
    ]) {
      expect(InspeccionTermica.fromJson(i.toJson()).toJson(), i.toJson());
    }
  });
}
