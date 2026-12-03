# FrioTrack
Aplicación de Programación Móvil II, Grupo B, Universidad Privada del Valle. FrioLog Bolivia, empresa ficticia, necesita saber qué lotes se desviaron de su rango térmico, dónde se revisaron y qué hizo el operario para corregir el problema.

## Recorrido
Desde Inicio se registra una lectura manual de un termómetro externo. La categoría determina el rango y la clasificación previa. Se puede pedir la ubicación del control, guardar, buscar en el historial y documentar el cierre de una incidencia. El tablero calcula la conformidad sobre todas las inspecciones. Una incidencia resuelta sigue contando como desviación de origen.

## Ejecución
Entorno de desarrollo utilizado: Flutter 3.50.1 estable, Dart 3.14, Android SDK y Chrome. Para desarrollar en Android, instalar las herramientas de línea de comandos, aceptar sus licencias y conectar un teléfono con depuración USB o iniciar un emulador. Conservar `pubspec.lock`.

```powershell
flutter doctor -v
flutter pub get
flutter devices
flutter run -d chrome --web-port=7350
# Sustituir ID_ANDROID por el identificador que devuelve flutter devices
flutter run -d ID_ANDROID
```

## Control de calidad y compilación
```powershell
dart format lib test
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
flutter build apk --release
```
La salida web queda en `build/web/` y debe servirse por HTTP local o HTTPS. El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`. La plantilla usa firma de depuración para la distribución académica. El resultado real de cada comprobación está en `RUBRICA_VERIFICACION.md`.

## Reglas del negocio ficticio

| Categoría | Mínimo °C | Máximo °C |
|---|---:|---:|
| Lácteos | 0 | 4 |
| Carnes refrigeradas | 0 | 4 |
| Congelados | −30 | −18 |
| Frutas y verduras | 2 | 8 |

1. **RN-01.** Ambos extremos están incluidos. Fuera del intervalo se abre una incidencia.
2. **RN-02.** Son obligatorios lote, alimento, categoría, operario y lectura numérica finita entre −60 y 60 °C. Se admiten signo, coma y punto decimal.
3. **RN-03.** Una incidencia pendiente solo se resuelve con una acción escrita. Se guardan acción y fecha de resolución manteniendo la medición original.

Los rangos son parámetros académicos de FrioLog Bolivia y carecen de valor de certificación sanitaria.

## Estructura y arquitectura
| Ruta | Responsabilidad |
|---|---|
| lib/main.dart y lib/app.dart | Inyección del repositorio y del estado, tema, idioma y navegación adaptativa |
| lib/models/ | Inspección inmutable, estados, categorías y conversión JSON |
| lib/utils/ | Validaciones y clasificación térmica |
| lib/viewmodels/ | Coordinación de carga, registro, resolución y notificaciones |
| lib/repositories/ | Lectura y escritura de la colección local |
| lib/services/ | Ubicación puntual y permisos |
| lib/views/ | Inicio, nueva inspección, historial, detalle e información |
| lib/widgets/ | Tarjetas, estados, formato de fecha y temperatura |
| test/ | Reglas, recuperación de datos y recorrido de interfaz |
| android/ y web/ | Configuración de cada plataforma |

Una vista llama al ViewModel a través de Provider. El ViewModel valida la operación, espera al repositorio y publica la lista actualizada con ChangeNotifier. Las pantallas suscritas vuelven a construirse. La vista del formulario solicita la posición al servicio solo al pulsar el botón.

## Integración de unidades
La Unidad 6 aporta widgets, listas, formularios, Navigator y diseño adaptable. La espera de entrada/salida se expresa con Future y async/await. El acceso a ubicación del sistema se adapta a un complemento multiplataforma. SharedPreferences guarda JSON para la persistencia y el ViewModel observable representa el estado compartido entre pantallas.

## Alcance de los datos
La instalación Android y cada origen/perfil de Chrome tienen historiales independientes. Utilizar el mismo protocolo, host y puerto web para recuperar los datos. Borrar los datos del sitio o desinstalar la aplicación puede eliminarlos. El proyecto está pensado para un operario y una instancia activa a la vez. Se puede trabajar sin coordenadas. Para geolocalización web usar HTTPS o localhost. La operación local funciona con la aplicación cargada y sus recursos disponibles.

## Equipo y distribución
Equipo: Ronny Severiche Mariaca (RSM), Sofia Cuellar Roca (SCR) y Jorge Daniel Gutierrez Espana (JDGE). Para ensayar, abrir `GUIA_DEFENSA.txt`; para una tutoría con IA, usar `PROMPT_IA.txt`.

