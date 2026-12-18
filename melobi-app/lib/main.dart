import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'app/settings/settings_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStore.load();
  runApp(MelobiApp(settings: settings));
}
