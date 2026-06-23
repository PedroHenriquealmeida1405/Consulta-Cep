import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/endereco.dart';

class ConsultaCep {
  static Future<Endereco> fetchCep(String cep) async {
    await Future.delayed(const Duration(seconds: 1));

    final response = await http.get(
      Uri.parse('https://viacep.com.br/ws/$cep/json/'),
    );

    if (response.statusCode != 200) {
      throw Exception('Erro ao consultar CEP');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (data.containsKey('erro')) {
      throw Exception('CEP não encontrado');
    }

    return Endereco.fromJson(data);
  }
}