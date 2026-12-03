enum CategoriaAlimento {
  lacteos('Lácteos', 0, 4),
  carnes('Carnes refrigeradas', 0, 4),
  congelados('Congelados', -30, -18),
  vegetales('Frutas y verduras', 2, 8);

  const CategoriaAlimento(this.etiqueta, this.minimo, this.maximo);
  final String etiqueta;
  final int minimo, maximo;
  String get rango => '$minimo a $maximo °C';
}

enum EstadoInspeccion {
  conforme('Conforme'),
  pendiente('Incidencia pendiente'),
  resuelta('Incidencia resuelta');

  const EstadoInspeccion(this.etiqueta);
  final String etiqueta;
}
