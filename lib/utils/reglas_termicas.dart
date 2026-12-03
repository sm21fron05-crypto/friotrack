import '../models/categoria_alimento.dart';

String? validarTexto(String? texto) =>
    texto == null || texto.trim().isEmpty ? 'Completa este campo.' : null;

double? leerTemperatura(String? texto) =>
    double.tryParse((texto ?? '').trim().replaceAll(',', '.'));

String? validarTemperatura(String? texto) {
  final valor = leerTemperatura(texto);
  if (valor == null || !valor.isFinite) {
    return 'Introduce una temperatura numérica.';
  }
  if (valor < -60 || valor > 60) return 'Usa un valor entre −60 y 60 °C.';
  return null;
}

EstadoInspeccion clasificar(CategoriaAlimento categoria, double valor) =>
    valor >= categoria.minimo && valor <= categoria.maximo
    ? EstadoInspeccion.conforme
    : EstadoInspeccion.pendiente;
