# Verificación de FrioTrack
Alternativa B · Programación Móvil II · Grupo B. La evidencia automatizada incluye datos ficticios, sin coordenadas de usuarios.

| Requisito | Funcionalidad implementada | Archivo o clase responsable | Evidencia | Estado de verificación |
|---|---|---|---|---|
| Dominio propio | Control térmico, clasificación y resolución por lote | InspeccionTermica, InicioView | Flujo de las cinco pantallas | Implementado. El equipo debe confirmar exclusividad de dominio con su curso |
| Identificación del equipo | FrioTrack RSM-SCR-JDGE y com.friolog.friotrack_rsm_scr_jdge | lib/app.dart, android/app/build.gradle.kts, web/ | LEEME.txt explica el cambio de identificadores | Iniciales incorporadas al código |
| Unidad 6 y funcionalidad (20 %) | Cinco pantallas, Form y GlobalKey, búsqueda, filtros y lista de inspecciones | lib/views/, NavegacionFrio | test/widget_test.dart realiza registro, búsqueda y resolución en anchos de 390 y 1100 píxeles | Probado en pruebas de widgets |
| Formularios y RN-02 | Campos requeridos, números finitos y captura entre −60 y 60 °C | validarTexto, validarTemperatura, InspeccionTermica.registrar | test/reglas_test.dart incluye campos vacíos, NaN, coma y límites | Probado |
| Clasificación térmica RN-01 | Vista previa y clasificación con extremos incluidos | clasificar, CategoriaAlimento, RegistroInspeccionView | Casos de lácteos y congelados, límites y desviaciones en las cuatro categorías | Probado |
| Cierre RN-03 | Acción obligatoria, confirmación y fecha, conservación de lectura | InspeccionTermica.resolver, DetalleInspeccionView | Pruebas de rechazo, cierre, doble cierre y recorrido visual | Probado |
| Persistencia | JSON local con SharedPreferences. Recuperación después de recargar | InspeccionRepository.cargar y guardar | test/repositorio_test.dart y evidencia/chrome-persistencia.png con el lote DEMO-F01 tras recargar | Probado en memoria de pruebas y en Chrome |
| Separación y asincronía | Modelo inmutable, vistas, ViewModel, repositorio y servicio | lib/models/, lib/viewmodels/, lib/repositories/, lib/services/ | Código y pruebas de escritura, notificación y recuperación | Implementado y probado en el flujo principal |
| Alternativa B, web (parte del 15 %) | Compilación release y ejecución en Chrome | web/, lib/app.dart | flutter run -d chrome, build/web y evidencia/chrome-inicio.png | Compilado y ejecutado |
| Alternativa B, Android (parte del 15 %) | Paquete e interfaz adaptativa Android | android/, lib/app.dart | Ver comprobación Android al pie | Véase comprobación Android |
| Servicio y reglas (15 %) | Ubicación puntual opcional con permisos y espera máxima de 15 segundos | UbicacionService.obtener y AndroidManifest.xml | Chrome con permiso denegado mostró que se podía guardar sin coordenadas. Ver comprobación Android al pie | Denegación comprobada en Chrome. Pendiente obtener posición en equipo físico |
| Arquitectura e integración oral (15 %) | Recorrido de datos y adaptación de conceptos de unidades anteriores | README.md, LEEME.txt | Ejemplos vinculados a clases concretas | Material preparado. Defensa individual pendiente |
| Preguntas y modificación en vivo (20 %) | Ensayo con preguntas y cambios de código | GUIA_DEFENSA.txt, PROMPT_IA.txt | 35 preguntas con respuestas y 12 ejercicios | Material preparado. Evaluación individual pendiente |
| Justificación de decisiones (15 %) | Dominio, arquitectura, almacenamiento, límites y alternativas | GUIA_DEFENSA.txt | Preguntas sobre decisiones y alternativas | Material preparado. Evaluación individual pendiente |

## Resultados del entorno
Flutter 3.50.1 estable y Dart 3.14.0 en Windows. El formateador procesó 17 archivos. El análisis devolvió `No issues found!` y las 12 pruebas terminaron con `All tests passed!`. La compilación web release finalizó correctamente. Chrome abrió Inicio y Nueva inspección, guardó una lectura introducida por la interfaz y recuperó el registro al recargar el mismo origen. También comprobó la denegación de ubicación y el cierre con acción correctiva. Véase evidencia/chrome-resolucion.png.

## Comprobación Android
El APK release se compiló, se instaló y se ejecutó en un emulador Android 13. Se verificaron Inicio, el formulario, el diálogo de permiso de Android y el aviso que permite continuar tras denegarlo. Las capturas están en evidencia/android-*.png. La comprobación en un teléfono físico queda pendiente.

## Verificación por el equipo
1. Introducir las iniciales reales en el nombre y el paquete, recompilar y comprobar los nombres en ambas plataformas.
2. En un teléfono físico, permitir la ubicación durante el uso y verificar que las coordenadas corresponden al lugar del control. Comprobar también servicio desactivado y permiso bloqueado de forma permanente.
3. Guardar un lote, cerrar el proceso y abrir de nuevo la app sin borrar datos. Probar el recorrido completo en el equipo de la exposición.
4. Confirmar la exclusividad del dominio y el horario de defensa con el docente. El enunciado de evaluación lleva fecha 04/12/26 y el texto de preparación indica 03/12/26 a las 16:20.
