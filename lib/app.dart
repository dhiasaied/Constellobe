import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/palette.dart';
import 'core/theme.dart';
import 'data/app_store.dart';
import 'features/shell/shell_controller.dart';
import 'features/splash/splash_screen.dart';
import 'state/bag_controller.dart';
import 'state/looks_controller.dart';
import 'state/orders_controller.dart';
import 'state/stack_controller.dart';
import 'state/theme_controller.dart';

class ConstellobeApp extends StatelessWidget {
  const ConstellobeApp(
      {super.key,
      required this.store,
      this.home = const SplashScreen(),
      this.shell,
      this.clock});
  final AppStore store;
  final Widget home;
  final ShellController? shell;
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) => MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeController(store)),
          ChangeNotifierProvider(create: (_) => StackController(store)),
          ChangeNotifierProvider(create: (_) => BagController(store)),
          ChangeNotifierProvider(
              create: (_) => LooksController(store, clock: clock)),
          ChangeNotifierProvider(
              create: (_) => OrdersController(store, clock: clock)),
          ChangeNotifierProvider(create: (_) => shell ?? ShellController()),
        ],
        child: Builder(builder: (context) {
          final palette = Palette.from(context.watch<ThemeController>().choice);
          final light = palette.primary.computeLuminance() > .4;
          return MaterialApp(
            title: 'Constellobe',
            debugShowCheckedModeBanner: false,
            scaffoldMessengerKey: context.read<ShellController>().notes,
            theme: buildTheme(palette),
            themeAnimationDuration: Motion.quick,
            home: home,
            builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    palette.isDark ? Brightness.light : Brightness.dark,
                statusBarBrightness:
                    palette.isDark ? Brightness.dark : Brightness.light,
                systemNavigationBarColor: palette.primary,
                systemNavigationBarIconBrightness:
                    light ? Brightness.dark : Brightness.light,
              ),
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.4, child: child!),
            ),
          );
        }),
      );
}
