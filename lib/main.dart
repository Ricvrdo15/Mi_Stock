import 'package:material_ui/material_ui.dart';
import 'screens/login.dart';
import 'screens/home.dart';
import 'screens/welcome.dart';

void main() { WidgetsFlutterBinding.ensureInitialized(); runApp(const InventoryApp()); }

class InventoryApp extends StatefulWidget {
  const InventoryApp({super.key});
  @override State<InventoryApp> createState() => _InventoryAppState();
}
class _InventoryAppState extends State<InventoryApp> {
  bool allowed = false;
  bool showWelcome = false;
  @override Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner:false,
    title:'Mi Stock',
    locale:const Locale('es','CL'), supportedLocales:const [Locale('es','CL'), Locale('es')],
    localizationsDelegates:GlobalMaterialLocalizations.delegates,
    theme:ThemeData(useMaterial3:true, colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xffb91c28)), scaffoldBackgroundColor:const Color(0xfff6f5f5),
      appBarTheme:const AppBarTheme(backgroundColor:Color(0xff181818),foregroundColor:Colors.white),
      inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14))),
      filledButtonTheme:FilledButtonThemeData(style:FilledButton.styleFrom(minimumSize:const Size(0,52),backgroundColor:const Color(0xffb91c28),foregroundColor:Colors.white,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))),
      outlinedButtonTheme:OutlinedButtonThemeData(style:OutlinedButton.styleFrom(minimumSize:const Size(0,50),shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(14)))),
    ),
    home: !allowed
        ? LoginScreen(onAllowed: () => setState(() {
            allowed = true;
            showWelcome = true;
          }))
        : showWelcome
            ? WelcomeScreen(onClose: () => setState(() => showWelcome = false))
            : HomeScreen(onLogout: () => setState(() => allowed = false)),
  );
}
