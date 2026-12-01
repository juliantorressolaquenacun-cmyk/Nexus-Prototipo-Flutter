class Rutina {
  final String id;
  String titulo;
  int hora;
  int minuto;
  List<int> diasSemana;
  int racha;
  String? ultimaFechaCompletada;
  bool activo;

  Rutina({
    required this.id,
    required this.titulo,
    this.hora = 9,
    this.minuto = 0,
    List<int>? diasSemana,
    this.racha = 0,
    this.ultimaFechaCompletada,
    this.activo = true,
  }) : diasSemana = diasSemana ?? [1, 2, 3, 4, 5];

  bool estaProgramadaHoy() => diasSemana.contains(DateTime.now().weekday);

  bool completadaHoy() {
    final hoy = DateTime.now();
    return ultimaFechaCompletada == '${hoy.year}-${hoy.month}-${hoy.day}';
  }

  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'hora': hora,
        'minuto': minuto,
        'dias_semana': diasSemana,
        'racha': racha,
        'ultima_fecha_completada': ultimaFechaCompletada,
        'activo': activo,
      };

  factory Rutina.fromJson(Map<String, dynamic> json) => Rutina(
        id: (json['id'] ?? '').toString(),
        titulo: json['titulo'] ?? '',
        hora: json['hora'] ?? 9,
        minuto: json['minuto'] ?? 0,
        diasSemana: json['dias_semana'] != null
            ? List<int>.from(json['dias_semana'])
            : [1, 2, 3, 4, 5],
        racha: json['racha'] ?? 0,
        ultimaFechaCompletada: json['ultima_fecha_completada'],
        activo: json['activo'] ?? true,
      );
}