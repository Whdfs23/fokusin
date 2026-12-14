import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'state/app_state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Data disimpan lokal di perangkat (bukan di server).
  final prefs = await SharedPreferences.getInstance();
  final state = AppState(prefs);

  runApp(FokusinApp(state: state));
}

class FokusinApp extends StatelessWidget {
  const FokusinApp({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fokusin',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: HomeScreen(state: state),
    );
  }
}
