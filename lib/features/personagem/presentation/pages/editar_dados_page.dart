import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/personagem.dart';
import '../../domain/entities/raca_e_arquetipo.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';

/// Edita os dados descritivos (nome, ocupação, arquétipo e perfil).
class EditarDadosPage extends ConsumerStatefulWidget {
  final Personagem personagem;
  const EditarDadosPage({required this.personagem, super.key});

  @override
  ConsumerState<EditarDadosPage> createState() => _EditarDadosPageState();
}

class _EditarDadosPageState extends ConsumerState<EditarDadosPage> {
  late final Map<String, TextEditingController> _c;
  Arquetipo? _arquetipo;

  @override
  void initState() {
    super.initState();
    final p = widget.personagem;
    final f = p.perfil;
    String n(num? v) => v == null ? '' : '$v';
    _c = {
      'nome': TextEditingController(text: p.nome),
      'ocupacao': TextEditingController(text: p.ocupacao),
      'idade': TextEditingController(text: n(f.idade)),
      'altura': TextEditingController(text: n(f.altura)),
      'peso': TextEditingController(text: n(f.peso)),
      'citacao': TextEditingController(text: f.citacao),
      'sombra': TextEditingController(text: f.sombra),
      'objetivo': TextEditingController(text: f.objetivoPessoal),
      'aparencia': TextEditingController(text: f.aparencia),
      'historico': TextEditingController(text: f.historico),
      'amigos': TextEditingController(text: f.amigosECompanheiros),
    };
    _arquetipo = p.arquetipo;
  }

  @override
  void dispose() {
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  double? _decimal(String k) => double.tryParse(_c[k]!.text.replaceAll(',', '.'));

  Future<void> _salvar() async {
    final perfil = widget.personagem.perfil.copyWith(
      idade: int.tryParse(_c['idade']!.text),
      altura: _decimal('altura'),
      peso: _decimal('peso'),
      citacao: _c['citacao']!.text,
      sombra: _c['sombra']!.text,
      objetivoPessoal: _c['objetivo']!.text,
      aparencia: _c['aparencia']!.text,
      historico: _c['historico']!.text,
      amigosECompanheiros: _c['amigos']!.text,
    );
    final ok = await mostrarResultado(
      context,
      ref.read(fichaAcoesProvider(widget.personagem.id)).editarDados(
            nome: _c['nome']!.text,
            ocupacao: _c['ocupacao']!.text,
            arquetipo: _arquetipo,
            removerArquetipo: _arquetipo == null,
            perfil: perfil,
          ),
    );
    if (ok && mounted) Navigator.pop(context);
  }

  Widget _campo(String chave, String rotulo, {int linhas = 1, TextInputType? teclado, String? unidade}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: _c[chave],
          minLines: linhas,
          maxLines: linhas == 1 ? 1 : null,
          keyboardType: teclado,
          textCapitalization: TextCapitalization.sentences,
          // A unidade fica dentro do campo: com três campos lado a lado, o
          // rótulo com a unidade não cabia e aparecia cortado.
          decoration: InputDecoration(labelText: rotulo, suffixText: unidade),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const numero = TextInputType.numberWithOptions(decimal: true);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar dados'),
        actions: [TextButton(onPressed: _salvar, child: const Text('Salvar'))],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _campo('nome', 'Nome'),
          _campo('ocupacao', 'Ocupação'),
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DropdownButtonFormField<Arquetipo?>(
              isExpanded: true,
              initialValue: _arquetipo,
              decoration: const InputDecoration(labelText: 'Arquétipo'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Nenhum')),
                for (final a in Arquetipo.values) DropdownMenuItem(value: a, child: Text(a.rotulo)),
              ],
              onChanged: (a) => setState(() => _arquetipo = a),
            ),
          ),
          Row(
            children: [
              Expanded(child: _campo('idade', 'Idade', teclado: TextInputType.number)),
              const SizedBox(width: 8),
              Expanded(child: _campo('altura', 'Altura', teclado: numero, unidade: 'm')),
              const SizedBox(width: 8),
              Expanded(child: _campo('peso', 'Peso', teclado: numero, unidade: 'kg')),
            ],
          ),
          _campo('citacao', 'Citação', linhas: 2),
          _campo('sombra', 'Sombra', linhas: 2),
          _campo('objetivo', 'Objetivo pessoal', linhas: 2),
          _campo('aparencia', 'Aparência', linhas: 3),
          _campo('historico', 'Histórico', linhas: 4),
          _campo('amigos', 'Amigos & companheiros', linhas: 3),
          const SizedBox(height: 8),
          FilledButton(onPressed: _salvar, child: const Text('Salvar')),
        ],
      ),
    );
  }
}
