import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../services/api_service.dart';

class RecuperarContrasenaScreen extends StatefulWidget {
  final ApiService api;

  const RecuperarContrasenaScreen({super.key, required this.api});

  @override
  State<RecuperarContrasenaScreen> createState() =>
      _RecuperarContrasenaScreenState();
}

class _RecuperarContrasenaScreenState extends State<RecuperarContrasenaScreen> {
  final _correoCtrl = TextEditingController();
  final _codigoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _enviado = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _codigoCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarCodigo() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final msg = await widget.api.enviarCodigoCorreo(_correoCtrl.text.trim());
    if (!mounted) return;
    setState(() {
      _cargando = false;
      if (msg == null) {
        _enviado = true;
      } else {
        _error = msg;
      }
    });
  }

  Future<void> _restablecer() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final msg = await widget.api.restablecerContrasena(
      _correoCtrl.text.trim(),
      _codigoCtrl.text.trim(),
      _passCtrl.text,
    );
    if (!mounted) return;
    if (msg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contraseña actualizada. Inicia sesión.')),
      );
      Navigator.pop(context);
    } else {
      setState(() {
        _cargando = false;
        _error = msg;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(title: const Text('Recuperar contraseña')),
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
                Text(
                  _enviado ? 'Ingresa el código' : 'Recuperación por correo',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  _enviado
                      ? 'Revisa tu correo (o storage/logs/laravel.log en modo local).'
                      : 'Te enviaremos un código de 6 dígitos desde Laravel.',
                  style: const TextStyle(color: ColoresApp.textoTenue, fontSize: 13),
                ),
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
                  controller: _correoCtrl,
                  enabled: !_enviado,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                if (_enviado) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _codigoCtrl,
                    decoration: InputDecoration(
                      labelText: 'Código de 6 dígitos',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Nueva contraseña',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _cargando ? null : (_enviado ? _restablecer : _enviarCodigo),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  child: Text(_cargando
                      ? 'Procesando...'
                      : (_enviado ? 'Cambiar contraseña' : 'Enviar código')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}