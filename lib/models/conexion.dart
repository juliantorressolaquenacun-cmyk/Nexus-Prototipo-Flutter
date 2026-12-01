class ConexionMapa {
  final String id;
  final String desdeId;
  final String hastaId;

  ConexionMapa({
    required this.id,
    required this.desdeId,
    required this.hastaId,
  });

  factory ConexionMapa.fromJson(Map<String, dynamic> json) => ConexionMapa(
        id: (json['id'] ?? '').toString(),
        desdeId: (json['desde_id'] ?? '').toString(),
        hastaId: (json['hasta_id'] ?? '').toString(),
      );
}