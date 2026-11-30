import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'core/store.dart';
import 'notifications/alarm_service.dart';
import 'state/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Hive.init((await getApplicationSupportDirectory()).path);
  final store = await Store.open('vakit');
  await initializeDateFormatting();
  await AlarmService.instance.init();
  runApp(ProviderScope(
    overrides: [storeProvider.overrideWithValue(store)],
    child: const VakitApp(),
  ));
}
