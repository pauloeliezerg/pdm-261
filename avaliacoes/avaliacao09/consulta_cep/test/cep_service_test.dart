import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:consulta_cep/services/cep_service.dart';

void main() {
  test('retorna endereço para CEP válido', () async {
    final client = MockClient((_) async => http.Response(
          '{"cep":"01001-000","logradouro":"Praça da Sé","bairro":"Sé",'
          '"localidade":"São Paulo","uf":"SP","ibge":"3550308","ddd":"11"}',
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ));
    final e = await CepService(client: client).buscar('01001-000');
    expect(e.localidade, 'São Paulo');
  });

  test('lança exceção para CEP inexistente', () async {
    final client =
        MockClient((_) async => http.Response('{"erro":"true"}', 200));
    expect(
      () => CepService(client: client).buscar('99999999'),
      throwsA(isA<CepException>()),
    );
  });
}
