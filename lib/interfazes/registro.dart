import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/datos_app.dart';
import '../services/api_service.dart';

class RegistroScreen extends StatefulWidget {
  final DatosApp datos;
  final ApiService api;

  const RegistroScreen({super.key, required this.datos, required this.api});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });

    final msg = await widget.api.registrar(
      _nombreCtrl.text.trim(),
      _correoCtrl.text.trim(),
      _passCtrl.text,
    );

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
    Navigator.pushNamedAndRemoveUntil(context, '/mapa', (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(title: const Text('Crear cuenta')),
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
                const Text('Registro en NexusPrototipo',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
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
                  controller: _nombreCtrl,
                  decoration: InputDecoration(
                    labelText: 'Nombre completo',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Contraseña (mín. 6 caracteres)',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _cargando ? null : _registrar,
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text(_cargando ? 'Creando cuenta...' : 'Registrarse'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}