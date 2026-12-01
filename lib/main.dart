import 'package:flutter/material.dart';
import 'estilo_principal/colores_app.dart';
import 'interfazes/ajustes.dart';
import 'interfazes/login.dart';
import 'interfazes/mapa.dart';
import 'models/datos_app.dart';
import 'services/api_service.dart';

void main() {
  runApp(MyApp(datos: DatosApp(), api: ApiService()));
}

class MyApp extends StatelessWidget {
  final DatosApp datos;
  final ApiService api;

  const MyApp({super.key, required this.datos, required this.api});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NexusPrototipo',
      theme: ThemeData.light().copyWith(
        scaffoldBackgroundColor: ColoresApp.fondo,
        colorScheme: ColorScheme.fromSeed(
          seedColor: ColoresApp.primario,
          primary: ColoresApp.primario,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: ColoresApp.barraSuperior,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: ColoresApp.primario,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ColoresApp.primario,
            side: const BorderSide(color: ColoresApp.bordeFuerte),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        dialogTheme: DialogThemeData(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        ),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => LoginScreen(datos: datos, api: api),
        '/mapa': (context) => MapaScreen(datos: datos, api: api),
        '/ajustes': (context) => AjustesScreen(datos: datos, api: api),
      },
    );
  }
}