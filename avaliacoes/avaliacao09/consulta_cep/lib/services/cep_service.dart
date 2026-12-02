import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/endereco.dart';

class CepException implements Exception {
  final String mensagem;
  CepException(this.mensagem);
  @override
  String toString() => mensagem;
}

class CepService {
  final http.Client _client;
  CepService({http.Client? client}) : _client = client ?? http.Client();

  Future<Endereco> buscar(String entrada) async {
    final cep = entrada.replaceAll(RegExp(r'\D'), '');
    if (cep.length != 8) {
      throw CepException('CEP inválido: informe 8 dígitos.');
    }

    final uri = Uri.https('viacep.com.br', '/ws/$cep/json/');

    try {
      final response = await _client.get(uri, headers: {
        'Accept': 'application/json'
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode == 400) {
        throw CepException('Formato de CEP inválido.');
      }
      if (response.statusCode != 200) {
        throw CepException('Falha na consulta (HTTP ${response.statusCode}).');
      }

      final dados = jsonDecode(response.body) as Map<String, dynamic>;
      if (dados.containsKey('erro')) {
        throw CepException('CEP não encontrado.');
      }
      return Endereco.fromJson(dados);
    } on SocketException {
      throw CepException('Sem conexão com a internet.');
    } on FormatException {
      throw CepException('Resposta inesperada do servidor.');
    }
  }
}
