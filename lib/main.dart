import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:control/login.dart';
import 'package:control/trabajadores.dart';

void main() {
  // Ocultar la animación de carga de Flutter
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      // Deshabilitar animaciones de transición
      theme: ThemeData(
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      home: LoginPage(),
      routes: {
        '/login': (context) => LoginPage(),
        '/trabajadores': (context) {
          // Obtener usuario de los argumentos
          final args = ModalRoute.of(context)?.settings.arguments;
          if (args is Map<String, dynamic>) {
            return TrabajadoresPage(usuario: args);
          }
          // Si no hay argumentos, redirigir al login
          return LoginPage();
        },
      },
    );
  }
}
