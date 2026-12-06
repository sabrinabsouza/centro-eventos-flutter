import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/evento.dart';

class EventoService {
  static const String baseUrl = 'http://192.168.0.50:3000/eventos';

  Future<List<Evento>> listarEventos() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> dados = jsonDecode(response.body);
      return dados.map((item) => Evento.fromJson(item)).toList();
    } else {
      throw Exception('Falha ao listar eventos (HTTP ${response.statusCode})');
    }
  }

  Future<void> criarEvento({
    required String nome,
    required String local,
    required int capacidade,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'local': local,
        'capacidade': capacidade,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Falha ao cadastrar evento (HTTP ${response.statusCode})');
    }
  }

  Future<void> atualizarEvento({
    required String id,
    required String nome,
    required String local,
    required int capacidade,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'local': local,
        'capacidade': capacidade,
      }),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Falha ao atualizar evento (HTTP ${response.statusCode})');
    }
  }

  Future<void> excluirEvento(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Falha ao excluir evento (HTTP ${response.statusCode})');
    }
  }
}



