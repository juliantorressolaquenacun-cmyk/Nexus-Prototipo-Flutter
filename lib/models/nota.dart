class HojaNota {
  String id;
  String titulo;
  String contenido;
  bool negrita;
  double tamanoFuente;
  int colorTexto;

  HojaNota({
    required this.id,
    required this.titulo,
    this.contenido = '',
    this.negrita = false,
    this.tamanoFuente = 15,
    this.colorTexto = 0xFF0F172A,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'contenido': contenido,
        'negrita': negrita,
        'tamanoFuente': tamanoFuente,
        'colorTexto': colorTexto,
      };

  factory HojaNota.fromJson(Map<String, dynamic> json) => HojaNota(
        id: (json['id'] ?? 'hoja_1').toString(),
        titulo: json['titulo'] ?? 'Hoja 1',
        contenido: json['contenido'] ?? '',
        negrita: json['negrita'] ?? false,
        tamanoFuente: (json['tamanoFuente'] as num?)?.toDouble() ?? 15,
        colorTexto: json['colorTexto'] ?? 0xFF0F172A,
      );
}