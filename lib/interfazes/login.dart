import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/datos_app.dart';
import '../services/api_service.dart';
import 'recuperar_contrasena.dart';
import 'registro.dart';

class LoginScreen extends StatefulWidget {
  final DatosApp datos;
  final ApiService api;

  const LoginScreen({super.key, required this.datos, required this.api});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _iniciar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    final msg = await widget.api.login(_correoCtrl.text.trim(), _passCtrl.text);
    if (msg != null) {
      if (!mounted) return;
      setState(() {
        _error = msg;
        _cargando = false;
      });
      return;
    }

    await widget.api.cargarMapa(widget.datos);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/mapa');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: 390,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: ColoresApp.tarjeta,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: ColoresApp.borde),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('NexusPrototipo',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: ColoresApp.primario)),
                const SizedBox(height: 4),
                const Text('Inicie sesión para acceder al mapa',
                    style: TextStyle(color: ColoresApp.textoTenue, fontSize: 13)),
                const Divider(height: 28, color: Color(0xFFE2E8F0)),
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 14),
                    color: const Color(0xFFFEF2F2),
                    child: Text(_error!,
                        style: const TextStyle(color: ColoresApp.peligro, fontSize: 13)),
                  ),
                ],
                TextField(
                  controller: _correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  onSubmitted: (_) => _iniciar(),
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _cargando ? null : _iniciar,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text(_cargando ? 'Ingresando...' : 'Iniciar sesión'),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RegistroScreen(datos: widget.datos, api: widget.api),
                        ),
                      ),
                      child: const Text('Registrarse'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecuperarContrasenaScreen(api: widget.api),
                        ),
                      ),
                      child: const Text('Olvidé mi contraseña'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}