class Evento {
  final String id;
  final String nome;
  final String local;
  final int capacidade;

  Evento({
    required this.id,
    required this.nome,
    required this.local,
    required this.capacidade,
  });

  factory Evento.fromJson(Map<String, dynamic> json) {
    return Evento(
      id: json['id'].toString(),
      nome: (json['nome'] ?? '').toString(),
      local: (json['local'] ?? '').toString(),
      capacidade: int.tryParse(json['capacidade'].toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'local': local,
      'capacidade': capacidade,
    };
  }
}
