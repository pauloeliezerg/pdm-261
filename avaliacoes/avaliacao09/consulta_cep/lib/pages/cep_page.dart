import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/endereco.dart';
import '../services/cep_service.dart';

class CepPage extends StatefulWidget {
  const CepPage({super.key});
  @override
  State<CepPage> createState() => _CepPageState();
}

class _CepPageState extends State<CepPage> {
  final _controller = TextEditingController();
  final _service = CepService();

  Endereco? _endereco;
  String? _erro;
  bool _carregando = false;

  Future<void> _consultar() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _carregando = true;
      _erro = null;
      _endereco = null;
    });
    try {
      final e = await _service.buscar(_controller.text);
      if (!mounted) return;
      setState(() => _endereco = e);
    } on CepException catch (e) {
      if (!mounted) return;
      setState(() => _erro = e.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Consulta de CEP')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              maxLength: 9,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9-]'))
              ],
              decoration: const InputDecoration(
                labelText: 'CEP',
                hintText: '01001-000',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _consultar(),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _carregando ? null : _consultar,
              child: const Text('Buscar'),
            ),
            const SizedBox(height: 24),
            if (_carregando) const Center(child: CircularProgressIndicator()),
            if (_erro != null)
              Text(
                _erro!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (_endereco != null) _ResultadoCard(endereco: _endereco!),
          ],
        ),
      ),
    );
  }
}

class _ResultadoCard extends StatelessWidget {
  final Endereco endereco;
  const _ResultadoCard({required this.endereco});

  @override
  Widget build(BuildContext context) {
    Widget linha(String r, String v) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: Text(
                  r,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(child: Text(v.isEmpty ? '—' : v)),
            ],
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          linha('CEP', endereco.cep),
          linha('Logradouro', endereco.logradouro),
          linha('Complemento', endereco.complemento),
          linha('Bairro', endereco.bairro),
          linha('Cidade', endereco.localidade),
          linha('UF', endereco.uf),
          linha('IBGE', endereco.ibge),
          linha('DDD', endereco.ddd),
        ]),
      ),
    );
  }
}
