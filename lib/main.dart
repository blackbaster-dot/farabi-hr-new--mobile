import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'data.dart';
import 'splash.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    statusBarBrightness: Brightness.light,
    systemNavigationBarColor: C.canvas,
    systemNavigationBarIconBrightness: Brightness.dark,
  ));
  runApp(FarabiApp(state: AppState()));
}

class FarabiApp extends StatelessWidget {
  final AppState state;
  const FarabiApp({super.key, required this.state});
  @override
  Widget build(BuildContext context) {
    return App(
      state: state,
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Farabi HR',
          debugShowCheckedModeBanner: false,
          locale: state.locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: creamTheme(state.locale),
          home: const Splash(),
        ),
      ),
    );
  }
}
