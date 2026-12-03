import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import 'viewmodels/inspeccion_viewmodel.dart';
import 'views/inicio_view.dart';
import 'views/historial_view.dart';
import 'views/informacion_view.dart';

const nombreApp = 'FrioTrack RSM-SCR-JDGE';
const azulFrio = Color(0xff075985);

class FrioTrackApp extends StatelessWidget {
  const FrioTrackApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: nombreApp,
    debugShowCheckedModeBanner: false,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: azulFrio).copyWith(
        primary: azulFrio,
        secondary: const Color(0xff0ea5e9),
        surface: Colors.white,
        onSurface: const Color(0xff0f172a),
      ),
      scaffoldBackgroundColor: const Color(0xfff1f5f9),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(),
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: Colors.white,
      ),
    ),
    home: const NavegacionFrio(),
  );
}

class NavegacionFrio extends StatefulWidget {
  const NavegacionFrio({super.key});
  @override
  State<NavegacionFrio> createState() => _NavegacionFrioState();
}

class _NavegacionFrioState extends State<NavegacionFrio> {
  int indice = 0;
  static const secciones = ['Inicio', 'Historial', 'Información'];
  static const iconos = [
    Icons.dashboard_outlined,
    Icons.inventory_2_outlined,
    Icons.info_outline,
  ];
  void ir(int destino) => setState(() => indice = destino);
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InspeccionViewModel>();
    final Widget cuerpo;
    if (vm.cargando) {
      cuerpo = const Center(child: CircularProgressIndicator());
    } else if (vm.errorCarga != null) {
      cuerpo = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(vm.errorCarga!),
            TextButton(
              onPressed: vm.cargar,
              child: const Text('Reintentar lectura'),
            ),
          ],
        ),
      );
    } else {
      cuerpo = IndexedStack(
        index: indice,
        children: [
          InicioView(abrirHistorial: () => ir(1)),
          const HistorialView(),
          const InformacionView(),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, limites) {
        final amplia = limites.maxWidth >= 820;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Row(
              children: [
                Icon(Icons.ac_unit, color: azulFrio),
                SizedBox(width: 10),
                Text(
                  nombreApp,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
              ],
            ),
          ),
          body: SafeArea(
            child: Row(
              children: [
                if (amplia)
                  NavigationRail(
                    labelType: NavigationRailLabelType.all,
                    selectedIndex: indice,
                    onDestinationSelected: ir,
                    destinations: [
                      for (var i = 0; i < secciones.length; i++)
                        NavigationRailDestination(
                          icon: Icon(iconos[i]),
                          label: Text(secciones[i]),
                        ),
                    ],
                  ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: cuerpo,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: amplia
              ? null
              : NavigationBar(
                  selectedIndex: indice,
                  onDestinationSelected: ir,
                  destinations: [
                    for (var i = 0; i < secciones.length; i++)
                      NavigationDestination(
                        icon: Icon(iconos[i]),
                        label: secciones[i],
                      ),
                  ],
                ),
        );
      },
    );
  }
}
