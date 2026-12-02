# Consulta de CEP

Aplicativo Flutter que consulta endereços a partir de um CEP usando a API
pública [ViaCEP](https://viacep.com.br/). O projeto demonstra o padrão de
consumo de uma API REST (HTTP GET + JSON), conversão da resposta em modelo
e exibição reativa na tela.

## Funcionalidades

- Entrada de CEP com máscara e validação (apenas dígitos e hífen).
- Requisição HTTP GET à API ViaCEP.
- Conversão do JSON em objetos `Endereco`.
- Exibição do endereço em um card estilizado.
- Tratamento de erros com mensagens amigáveis:
  - CEP com formato inválido (não tem 8 dígitos).
  - CEP inexistente na base.
  - Falha de rede / sem conexão.
  - Resposta inesperada do servidor.
- Indicador de progresso (`CircularProgressIndicator`) durante a consulta.

## Requisitos

- Flutter SDK 3.x (canal stable).
- Android SDK (para executar no Android) ou outro dispositivo/emulador.

## Como executar

```bash
git clone <url-do-repositorio>
cd consulta_cep
flutter pub get
flutter run
```

Em **Android**, garanta que o manifest principal contenha a permissão de
internet. Edite `android/app/src/main/AndroidManifest.xml` e verifique se
existe, dentro de `<manifest>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Os manifests de debug e profile já a incluem por padrão. A adição acima é
necessária para builds de **release**.

## Estrutura do projeto

```
lib/
 ├─ main.dart                  # Ponto de entrada
 ├─ models/endereco.dart       # Modelo com Endereco.fromJson
 ├─ services/cep_service.dart  # Cliente HTTP da ViaCEP + CepException
 └─ pages/cep_page.dart        # Interface de consulta
test/
 └─ cep_service_test.dart      # Testes unitários com MockClient
```

## Como funciona

1. O usuário digita um CEP na `CepPage`.
2. `CepService.buscar` remove caracteres não numéricos, valida o tamanho e
   monta a URI `https://viacep.com.br/ws/{cep}/json/`.
3. A resposta é decodificada com `jsonDecode` e convertida em `Endereco`
   via `Endereco.fromJson`.
4. Se a API retornar `{"erro": "true"}` (CEP inexistente), o serviço lança
   `CepException('CEP não encontrado.')`.
5. Erros de rede (`SocketException`), JSON inválido (`FormatException`) e
   status HTTP inesperados são convertidos em `CepException` com mensagens
   amigáveis.
6. A tela usa `setState` para controlar três estados: carregando, erro e
   resultado.

## Testes

```bash
flutter test
```

Os testes usam `MockClient` do pacote `http/testing.dart` para simular a
resposta da API, sem depender de rede.

## Exemplos de uso

| Entrada    | Resultado esperado                        |
|------------|-------------------------------------------|
| `01001000` | Praça da Sé, São Paulo/SP                 |
| `99999999` | "CEP não encontrado."                     |
| `123`      | "CEP inválido: informe 8 dígitos."        |
| Sem rede   | "Sem conexão com a internet."             |

## Próximos passos sugeridos

- Substituir `setState` por `Provider`, `Riverpod` ou `BLoC` para escalar o
  gerenciamento de estado.
- Aplicar máscara de CEP com `mask_text_input_formatter`.
- Cachear consultas recentes com `shared_preferences` ou `Hive`.
- Implementar busca reversa (por UF/cidade/logradouro) — a ViaCEP retorna
  uma lista, exigindo `List<Endereco>`.
- Adicionar um serviço alternativo (ex.: BrasilAPI) como fallback.
