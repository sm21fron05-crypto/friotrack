import 'package:flutter/foundation.dart';

import '../models/inspeccion_termica.dart';
import '../repositories/inspeccion_repository.dart';

class InspeccionViewModel extends ChangeNotifier {
  InspeccionViewModel(this.repositorio);
  final InspeccionRepository repositorio;
  List<InspeccionTermica> _registros = [];
  List<InspeccionTermica> get registros => List.unmodifiable(_registros);
  bool cargando = true, guardando = false;
  String? errorCarga;

  Future<void> cargar() async {
    cargando = true;
    errorCarga = null;
    notifyListeners();
    try {
      _registros = await repositorio.cargar();
    } catch (_) {
      errorCarga =
          'No se pudo leer el historial. Los datos almacenados se conservan.';
    } finally {
      cargando = false;
      notifyListeners();
    }
  }

  Future<void> registrar(InspeccionTermica registro) async {
    if (_registros.any((i) => i.id == registro.id)) {
      throw StateError('Identificador repetido.');
    }
    await _guardar(
      [registro, ..._registros]..sort((a, b) => b.fecha.compareTo(a.fecha)),
    );
  }

  Future<void> resolver(String id, String accion) async {
    final actualizados = [..._registros];
    final indice = actualizados.indexWhere((i) => i.id == id);
    if (indice < 0) throw StateError('No se encontró la inspección.');
    actualizados[indice] = actualizados[indice].resolver(
      accion,
      DateTime.now(),
    );
    await _guardar(actualizados);
  }

  Future<void> _guardar(List<InspeccionTermica> cambios) async {
    if (cargando || guardando || errorCarga != null) {
      throw StateError('Almacenamiento ocupado o inaccesible.');
    }
    guardando = true;
    notifyListeners();
    try {
      await repositorio.guardar(cambios);
      _registros = cambios;
    } finally {
      guardando = false;
      notifyListeners();
    }
  }
}
