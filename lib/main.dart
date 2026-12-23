import 'package:flutter/widgets.dart';

import 'app.dart';
import 'data/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(ConstellobeApp(store: await AppStore.open()));
}
