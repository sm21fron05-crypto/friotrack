import 'categoria_alimento.dart';
import '../utils/reglas_termicas.dart';

class InspeccionTermica {
  const InspeccionTermica._({
    required this.id,
    required this.lote,
    required this.alimento,
    required this.categoria,
    required this.temperatura,
    required this.fecha,
    required this.operario,
    required this.observaciones,
    required this.estado,
    this.latitud,
    this.longitud,
    this.accion,
    this.resolucion,
  });
  final String id, lote, alimento, operario, observaciones;
  final CategoriaAlimento categoria;
  final double temperatura;
  final DateTime fecha;
  final EstadoInspeccion estado;
  final double? latitud, longitud;
  final String? accion;
  final DateTime? resolucion;

  factory InspeccionTermica.registrar({
    required String id,
    required String lote,
    required String alimento,
    required CategoriaAlimento? categoria,
    required double temperatura,
    required String operario,
    required String observaciones,
    required DateTime fecha,
    double? latitud,
    double? longitud,
  }) {
    if ([id, lote, alimento, operario].any((s) => validarTexto(s) != null) ||
        categoria == null ||
        validarTemperatura(temperatura.toString()) != null) {
      throw const FormatException(
        'Revisa los datos obligatorios y la temperatura.',
      );
    }
    if ((latitud == null) != (longitud == null) ||
        (latitud != null && (!latitud.isFinite || latitud.abs() > 90)) ||
        (longitud != null && (!longitud.isFinite || longitud.abs() > 180))) {
      throw const FormatException('Coordenadas inválidas.');
    }
    return InspeccionTermica._(
      id: id,
      lote: lote.trim(),
      alimento: alimento.trim(),
      categoria: categoria,
      temperatura: temperatura,
      fecha: fecha,
      operario: operario.trim(),
      observaciones: observaciones.trim(),
      latitud: latitud,
      longitud: longitud,
      estado: clasificar(categoria, temperatura),
    );
  }

  // Se crea una copia para conservar la medición incluso si falla la escritura.
  InspeccionTermica resolver(String medida, DateTime momento) {
    if (estado != EstadoInspeccion.pendiente || validarTexto(medida) != null) {
      throw const FormatException(
        'Solo puedes resolver una incidencia pendiente con una acción correctiva.',
      );
    }
    return InspeccionTermica._(
      id: id,
      lote: lote,
      alimento: alimento,
      categoria: categoria,
      temperatura: temperatura,
      fecha: fecha,
      operario: operario,
      observaciones: observaciones,
      latitud: latitud,
      longitud: longitud,
      estado: EstadoInspeccion.resuelta,
      accion: medida.trim(),
      resolucion: momento,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'lote': lote,
    'alimento': alimento,
    'categoria': categoria.name,
    'temperatura': temperatura,
    'fecha': fecha.toUtc().toIso8601String(),
    'operario': operario,
    'observaciones': observaciones,
    'latitud': latitud,
    'longitud': longitud,
    'estado': estado.name,
    'accion': accion,
    'resolucion': resolucion?.toUtc().toIso8601String(),
  };

  factory InspeccionTermica.fromJson(Map<String, dynamic> json) {
    final registro = InspeccionTermica.registrar(
      id: json['id'],
      lote: json['lote'],
      alimento: json['alimento'],
      categoria: CategoriaAlimento.values.byName(json['categoria']),
      temperatura: (json['temperatura'] as num).toDouble(),
      fecha: DateTime.parse(json['fecha']).toLocal(),
      operario: json['operario'],
      observaciones: json['observaciones'],
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
    );
    // El estado histórico persiste aunque en el futuro se editen los rangos académicos.
    final estadoGuardado = EstadoInspeccion.values.byName(json['estado']);
    final accion = json['accion'] as String?;
    final resolucion = json['resolucion'] == null
        ? null
        : DateTime.parse(json['resolucion']).toLocal();
    if (estadoGuardado == EstadoInspeccion.resuelta
        ? validarTexto(accion) != null || resolucion == null
        : accion != null || resolucion != null) {
      throw const FormatException('Resolución incompleta o inesperada.');
    }
    return InspeccionTermica._(
      id: registro.id,
      lote: registro.lote,
      alimento: registro.alimento,
      categoria: registro.categoria,
      temperatura: registro.temperatura,
      fecha: registro.fecha,
      operario: registro.operario,
      observaciones: registro.observaciones,
      latitud: registro.latitud,
      longitud: registro.longitud,
      estado: estadoGuardado,
      accion: accion,
      resolucion: resolucion,
    );
  }
}
