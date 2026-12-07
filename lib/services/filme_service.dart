import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/filme.dart';

class FilmeService {
  // URL customizada: flutter run --dart-define=API_URL=<url>/filmes
  static const _apiUrl = String.fromEnvironment('API_URL');

  // Emulador Android: 10.0.2.2 | Web, Windows, iOS Simulator: localhost
  // Dispositivo físico: usar API_URL com o IP da máquina (ex.: http://192.168.0.10:3000/filmes)
  static String get baseUrl => _apiUrl.isNotEmpty
      ? _apiUrl
      : (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
          ? 'http://10.0.2.2:3000/filmes'
          : 'http://localhost:3000/filmes';

  static const _headers = {'Content-Type': 'application/json'};

  Future<List<Filme>> listar() async {
    final res = await http.get(Uri.parse(baseUrl));
    _verificar(res);
    final List dados = jsonDecode(res.body);
    return dados.map((e) => Filme.fromJson(e)).toList();
  }

  Future<void> cadastrar(Filme filme) async {
    final res = await http.post(Uri.parse(baseUrl),
        headers: _headers, body: jsonEncode(filme.toJson()));
    _verificar(res);
  }

  Future<void> atualizar(Filme filme) async {
    final res = await http.put(Uri.parse('$baseUrl/${filme.id}'),
        headers: _headers, body: jsonEncode(filme.toJson()));
    _verificar(res);
  }

  Future<void> excluir(String id) async {
    final res = await http.delete(Uri.parse('$baseUrl/$id'));
    _verificar(res);
  }

  void _verificar(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Erro ${res.statusCode} na API');
    }
  }
}
