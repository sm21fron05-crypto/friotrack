import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:friotrack/app.dart';
import 'package:friotrack/repositories/inspeccion_repository.dart';
import 'package:friotrack/viewmodels/inspeccion_viewmodel.dart';

void main() {
  for (final ancho in [390.0, 1100.0]) {
    testWidgets('Registrar, buscar y resolver a ${ancho.toInt()} px', (
      tester,
    ) async {
      tester.view.physicalSize = Size(ancho, 850);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final vm = InspeccionViewModel(InspeccionRepository());
      await vm.cargar();
      await tester.pumpWidget(
        ChangeNotifierProvider.value(value: vm, child: const FrioTrackApp()),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(ancho < 820 ? NavigationBar : NavigationRail),
        findsOneWidget,
      );
      await tester.tap(find.text('Nueva inspección'));
      await tester.pumpAndSettle();
      Future<void> editar(String label, String valor) async {
        final f = find.widgetWithText(TextFormField, label);
        await tester.ensureVisible(f);
        await tester.enterText(f, valor);
        await tester.pump();
      }

      await editar('Código de lote', 'F-03');
      await editar('Nombre del alimento', 'Leche');
      await tester.tap(find.text('Categoría'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lácteos').last);
      await tester.pumpAndSettle();
      await editar('Temperatura medida', '8');
      await editar('Operario', 'Turno A');
      final guardar = find.text('Guardar inspección');
      await tester.ensureVisible(guardar);
      await tester.tap(guardar);
      await tester.pumpAndSettle();
      expect(vm.registros.single.temperatura, 8);
      // Deja que desaparezca la confirmación antes de abrir otra acción.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Historial'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'inexistente');
      await tester.pump();
      expect(find.textContaining('Sin resultados'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'F-03');
      await tester.pump();
      await tester.tap(find.text('Leche'));
      await tester.pumpAndSettle();
      final accion = find.widgetWithText(TextFormField, 'Acción correctiva');
      await tester.scrollUntilVisible(
        accion,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await editar('Acción correctiva', 'Traslado a cámara');
      final cerrar = find.widgetWithText(FilledButton, 'Resolver incidencia');
      await tester.ensureVisible(cerrar);
      await tester.tap(cerrar);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(vm.registros.single.accion, 'Traslado a cámara');
      expect(find.text('Incidencia resuelta'), findsOneWidget);
    });
  }
}
