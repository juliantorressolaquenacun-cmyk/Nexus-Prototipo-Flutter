import 'dart:async';
import 'package:flutter/material.dart';
import '../estilo_principal/colores_app.dart';
import '../models/conexion.dart';
import '../models/datos_app.dart';
import '../models/elemento.dart';
import '../models/tipos_elemento.dart';
import '../services/api_service.dart';
import '../ventanas_emergentes/crear_elemento.dart';
import '../widgets/conexiones.dart';
import '../widgets/elemento.dart';
import '../widgets/panel_rutinas.dart';
import '../widgets/panel_tareas.dart';
import 'detalle_elemento.dart';

class MapaScreen extends StatefulWidget {
  final DatosApp datos;
  final ApiService api;

  const MapaScreen({super.key, required this.datos, required this.api});

  @override
  State<MapaScreen> createState() => _MapaScreenState();
}

class _MapaScreenState extends State<MapaScreen> {
  static const double _tamanoLienzo = 2400;

  final TransformationController _controlMapa = TransformationController();
  final TextEditingController _buscadorController = TextEditingController();

  String _textoBusqueda = '';
  String? _origenConexionId;
  bool _mostrarRutinas = false;
  bool _mostrarTareas = false;

  Timer? _timerRutinas;
  String? _ultimaRutinaAvisada;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ancho = MediaQuery.of(context).size.width;
      final alto = MediaQuery.of(context).size.height;
      _controlMapa.value = Matrix4.identity()
        ..translate(
          -(_tamanoLienzo / 2) + (ancho / 2),
          -(_tamanoLienzo / 2) + (alto / 2),
        );
    });
    _iniciarAvisosRutinas();
  }

  @override
  void dispose() {
    _timerRutinas?.cancel();
    _controlMapa.dispose();
    _buscadorController.dispose();
    super.dispose();
  }

  void _iniciarAvisosRutinas() {
    _timerRutinas = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      final ahora = DateTime.now();
      for (final r in widget.datos.rutinas) {
        if (!r.activo || !r.estaProgramadaHoy() || r.completadaHoy()) continue;
        if (r.hora == ahora.hour && r.minuto == ahora.minute) {
          final clave = '${r.id}-${ahora.hour}:${ahora.minute}';
          if (_ultimaRutinaAvisada != clave) {
            _ultimaRutinaAvisada = clave;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Recordatorio de rutina: ${r.titulo}'),
                backgroundColor: ColoresApp.primario,
              ),
            );
          }
        }
      }
    });
  }

  Future<void> _crearElemento(TipoElemento tipo) async {
    final cantidad = widget.datos.elementos.length;
    final posX = (_tamanoLienzo / 2) - 105 + ((cantidad * 35) % 210) - 70;
    final posY = (_tamanoLienzo / 2) - 68 + ((cantidad * 35) % 180) - 60;

    final borrador = await showDialog<ElementoMapa>(
      context: context,
      builder: (_) => CrearElementoDialog(
        tipoInicial: tipo,
        posicionX: posX,
        posicionY: posY,
      ),
    );
    if (borrador == null || !mounted) return;

    final guardado = await widget.api.crearElemento(borrador);
    if (!mounted) return;
    setState(() => widget.datos.elementos.add(guardado ?? borrador));
  }

  Future<void> _abrirDetalle(ElementoMapa elemento) async {
    final resultado = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => DetalleElementoScreen(elemento: elemento),
      ),
    );
    if (!mounted) return;
    if (resultado == 'eliminar') {
      await widget.api.eliminarElemento(elemento.id);
      if (!mounted) return;
      setState(() {
        widget.datos.elementos.removeWhere((e) => e.id == elemento.id);
        widget.datos.conexiones
            .removeWhere((c) => c.desdeId == elemento.id || c.hastaId == elemento.id);
      });
    } else {
      await widget.api.actualizarElemento(elemento);
      if (mounted) setState(() {});
    }
  }

  Future<void> _manejarToque(ElementoMapa elemento) async {
    if (_origenConexionId != null) {
      if (_origenConexionId == elemento.id) {
        setState(() => _origenConexionId = null);
        return;
      }
      final yaExiste = widget.datos.conexiones.any(
        (c) =>
            (c.desdeId == _origenConexionId && c.hastaId == elemento.id) ||
            (c.desdeId == elemento.id && c.hastaId == _origenConexionId),
      );
      final origenId = _origenConexionId!;
      setState(() => _origenConexionId = null);

      if (!yaExiste) {
        final nueva = await widget.api.crearConexion(origenId, elemento.id);
        if (nueva != null && mounted) {
          setState(() => widget.datos.conexiones.add(nueva));
        }
      }
      return;
    }
    _abrirDetalle(elemento);
  }

  Future<void> _confirmarBorrarConexion(ConexionMapa conexion) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        title: const Text('Eliminar conexión'),
        content: const Text('¿Desea eliminar el vínculo entre estos elementos?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ColoresApp.peligro),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar == true && mounted) {
      await widget.api.eliminarConexion(conexion.id);
      if (!mounted) return;
      setState(() => widget.datos.conexiones.removeWhere((c) => c.id == conexion.id));
    }
  }

  ElementoMapa? _buscar(String id) {
    for (final e in widget.datos.elementos) {
      if (e.id == id) return e;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = widget.datos.elementos.where((e) {
      if (_textoBusqueda.trim().isEmpty) return true;
      return e.titulo.toLowerCase().contains(_textoBusqueda.toLowerCase());
    }).toList();

    return Scaffold(
      backgroundColor: ColoresApp.fondo,
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            const Icon(Icons.account_tree_outlined, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            const Text('NexusPrototipo',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(width: 14),
            Expanded(
              child: Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: ColoresApp.barraBuscador,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: TextField(
                  controller: _buscadorController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Buscar elemento...',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 13),
                    border: InputBorder.none,
                    icon: Icon(Icons.search, color: Colors.white54, size: 17),
                  ),
                  onChanged: (v) => setState(() => _textoBusqueda = v),
                ),
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<TipoElemento>(
            color: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            onSelected: _crearElemento,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add, color: ColoresApp.primario, size: 17),
                  SizedBox(width: 4),
                  Text('Crear',
                      style: TextStyle(
                          color: ColoresApp.primario,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ],
              ),
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(value: TipoElemento.carpeta, child: Text('Carpeta')),
              PopupMenuItem(value: TipoElemento.meta, child: Text('Meta')),
              PopupMenuItem(value: TipoElemento.tarea, child: Text('Tarea')),
              PopupMenuItem(value: TipoElemento.nota, child: Text('Nota')),
              PopupMenuItem(value: TipoElemento.recurso, child: Text('Recurso')),
            ],
          ),
          IconButton(
            tooltip: 'Rutinas',
            icon: Icon(Icons.repeat_rounded,
                color: _mostrarRutinas ? const Color(0xFF93C5FD) : Colors.white70),
            onPressed: () {
              setState(() {
                _mostrarRutinas = !_mostrarRutinas;
                if (_mostrarRutinas) _mostrarTareas = false;
              });
            },
          ),
          IconButton(
            tooltip: 'Tareas',
            icon: Icon(Icons.checklist_rounded,
                color: _mostrarTareas ? const Color(0xFF93C5FD) : Colors.white70),
            onPressed: () {
              setState(() {
                _mostrarTareas = !_mostrarTareas;
                if (_mostrarTareas) _mostrarRutinas = false;
              });
            },
          ),
          IconButton(
            tooltip: 'Ajustes',
            icon: const Icon(Icons.settings_outlined, color: Colors.white70),
            onPressed: () async {
              await Navigator.pushNamed(context, '/ajustes');
              if (mounted) setState(() {});
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          InteractiveViewer(
            transformationController: _controlMapa,
            constrained: false,
            minScale: 0.4,
            maxScale: 2.0,
            boundaryMargin: const EdgeInsets.all(400),
            child: SizedBox(
              width: _tamanoLienzo,
              height: _tamanoLienzo,
              child: Stack(
                children: [
                  CustomPaint(
                    size: const Size(_tamanoLienzo, _tamanoLienzo),
                    painter: MapaPainter(
                      elementos: filtrados,
                      conexiones: widget.datos.conexiones,
                    ),
                  ),
                  for (final elemento in filtrados)
                    Positioned(
                      key: ValueKey(elemento.id),
                      left: elemento.x,
                      top: elemento.y,
                      child: GestureDetector(
                        onPanUpdate: (d) {
                          setState(() {
                            elemento.x += d.delta.dx;
                            elemento.y += d.delta.dy;
                          });
                        },
                        onPanEnd: (_) => widget.api.actualizarElemento(elemento),
                        child: NodoMapaCard(
                          elemento: elemento,
                          esOrigenConexion: _origenConexionId == elemento.id,
                          alTocar: () => _manejarToque(elemento),
                          alTocarConectar: () {
                            setState(() {
                              _origenConexionId =
                                  _origenConexionId == elemento.id ? null : elemento.id;
                            });
                          },
                          alCambiarTarea: () {
                            setState(() => elemento.completada = !elemento.completada);
                            widget.api.actualizarElemento(elemento);
                          },
                        ),
                      ),
                    ),
                  for (final c in widget.datos.conexiones)
                    Builder(
                      builder: (_) {
                        final a = _buscar(c.desdeId);
                        final b = _buscar(c.hastaId);
                        if (a == null || b == null) return const SizedBox.shrink();
                        if (!filtrados.contains(a) || !filtrados.contains(b)) {
                          return const SizedBox.shrink();
                        }
                        final mx = ((a.x + 105) + (b.x + 105)) / 2;
                        final my = ((a.y + 68) + (b.y + 68)) / 2;
                        return Positioned(
                          left: mx - 11,
                          top: my - 11,
                          child: GestureDetector(
                            onTap: () => _confirmarBorrarConexion(c),
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3),
                                border: Border.all(color: ColoresApp.textoTenue),
                              ),
                              child: const Icon(Icons.close, size: 13),
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
          if (widget.datos.elementos.isEmpty)
            const Center(
              child: Text(
                'El espacio de trabajo está vacío.\nSeleccione "+ Crear" arriba para añadir un elemento.',
                textAlign: TextAlign.center,
                style: TextStyle(color: ColoresApp.textoTenue, fontSize: 14),
              ),
            ),
          if (_origenConexionId != null)
            Positioned(
              top: 12,
              left: 16,
              right: 16,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: ColoresApp.primario,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Seleccione otro elemento para vincularlo',
                          style: TextStyle(color: Colors.white, fontSize: 13)),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => setState(() => _origenConexionId = null),
                        child: const Text('Cancelar',
                            style: TextStyle(
                                color: Color(0xFF93C5FD), fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_mostrarRutinas)
            Positioned(
              top: 12,
              right: 12,
              bottom: 12,
              child: RutinasPanel(
                datos: widget.datos,
                api: widget.api,
                alCerrar: () => setState(() => _mostrarRutinas = false),
                alCambiar: () => setState(() {}),
              ),
            ),
          if (_mostrarTareas)
            Positioned(
              top: 12,
              right: 12,
              bottom: 12,
              child: TareasPanel(
                datos: widget.datos,
                api: widget.api,
                alCerrar: () => setState(() => _mostrarTareas = false),
                alCambiar: () => setState(() {}),
                alEnfocarElemento: (el) {
                  final w = MediaQuery.of(context).size.width;
                  final h = MediaQuery.of(context).size.height;
                  _controlMapa.value = Matrix4.identity()
                    ..translate(-(el.x + 105) + (w / 2), -(el.y + 68) + (h / 2));
                  setState(() => _mostrarTareas = false);
                },
                alAbrirDetalle: _abrirDetalle,
              ),
            ),
        ],
      ),
    );
  }
}