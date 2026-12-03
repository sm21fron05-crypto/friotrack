import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/inspeccion_termica.dart';

class InspeccionRepository {
  static const clave = 'friotrack_inspecciones_v1';

  Future<List<InspeccionTermica>> cargar() async {
    final prefs = await SharedPreferences.getInstance();
    final contenido = prefs.getString(clave);
    if (contenido == null) return [];
    final filas = jsonDecode(contenido) as List;
    final registros = filas
        .map((fila) => InspeccionTermica.fromJson(fila))
        .toList();
    if (registros.map((i) => i.id).toSet().length != registros.length) {
      throw const FormatException('Identificadores duplicados.');
    }
    return registros..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  Future<void> guardar(List<InspeccionTermica> registros) async {
    final prefs = await SharedPreferences.getInstance();
    final correcto = await prefs.setString(
      clave,
      jsonEncode(registros.map((i) => i.toJson()).toList()),
    );
    if (!correcto) throw StateError('No se pudo escribir el registro local.');
  }
}
