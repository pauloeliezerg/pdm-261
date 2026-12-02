class Endereco {
  final String cep;
  final String logradouro;
  final String complemento;
  final String bairro;
  final String localidade;
  final String uf;
  final String ibge;
  final String ddd;

  const Endereco({
    required this.cep,
    required this.logradouro,
    required this.complemento,
    required this.bairro,
    required this.localidade,
    required this.uf,
    required this.ibge,
    required this.ddd,
  });

  factory Endereco.fromJson(Map<String, dynamic> json) => Endereco(
        cep: json['cep'] as String? ?? '',
        logradouro: json['logradouro'] as String? ?? '',
        complemento: json['complemento'] as String? ?? '',
        bairro: json['bairro'] as String? ?? '',
        localidade: json['localidade'] as String? ?? '',
        uf: json['uf'] as String? ?? '',
        ibge: json['ibge'] as String? ?? '',
        ddd: json['ddd'] as String? ?? '',
      );
}
