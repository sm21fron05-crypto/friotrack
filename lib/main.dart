import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'repositories/inspeccion_repository.dart';
import 'viewmodels/inspeccion_viewmodel.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => InspeccionViewModel(InspeccionRepository())..cargar(),
      child: const FrioTrackApp(),
    ),
  );
}
