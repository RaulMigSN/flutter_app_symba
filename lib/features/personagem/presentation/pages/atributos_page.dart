import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/resultado.dart';
import '../../domain/entities/personagem.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';

/// Vitalidade, Corrupção, Defesa e os oito atributos.
class AtributosPage extends ConsumerWidget {
  final Personagem personagem;
  const AtributosPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final cores = Theme.of(context).colorScheme;
    final a = p.atributos;
    final atributos = {
      'ASTUTO': a.astuto,
      'DISCRETO': a.discreto,
      'PERSUASIVO': a.persuasivo,
      'PRECISO': a.preciso,
      'RÁPIDO': a.rapido,
      'RESOLUTO': a.resoluto,
      'VIGILANTE': a.vigilante,
      'VIGOROSO': a.vigoroso,
    };
    final armadura = p.armaduraEquipada;

    Future<void> numero(String titulo, Future<Resultado> Function(int) acao, {String? ajuda}) async {
      final n = await pedirNumero(context, titulo, ajuda: ajuda);
      if (n != null && context.mounted) await mostrarResultado(context, acao(n));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Atributos')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TituloSecao('Vitalidade'),
            Row(
              children: [
                MinorAttributeField(label: 'Máxima', value: '${p.vitalidadeMaxima}'),
                const SizedBox(width: 8),
                MinorAttributeField(label: 'Limiar de Dor', value: '${p.limiarDeDor}'),
                const SizedBox(width: 8),
                MinorAttributeField(
                  label: 'Atual',
                  value: '${p.vitalidadeAtual}',
                  destaque: p.morrendo
                      ? cores.error
                      : p.vitalidadeAtual < p.vitalidadeMaxima
                          ? Colors.orange
                          : null,
                ),
              ],
            ),
            if (p.morrendo)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('Morrendo: faça um Teste de Morte por turno.',
                    style: TextStyle(color: cores.error, fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.remove),
                  label: const Text('Dano'),
                  onPressed: () => numero('Dano sofrido', acoes.sofrerDano, ajuda: 'Já descontada a Armadura'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Curar'),
                  onPressed: () => numero('Vitalidade curada', acoes.curar),
                ),
              ],
            ),
            const TituloSecao('Corrupção'),
            Row(
              children: [
                MinorAttributeField(label: 'Temporária', value: '${p.corrupcao.temporaria}'),
                const SizedBox(width: 8),
                MinorAttributeField(label: 'Limiar', value: '${p.limiarDeCorrupcao}'),
                const SizedBox(width: 8),
                MinorAttributeField(
                  label: 'Permanente',
                  value: '${p.corrupcao.permanente}',
                  destaque: p.marcado ? cores.error : null,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Total ${p.corrupcao.total} de ${a.resoluto} (Resoluto)',
                style: Theme.of(context).textTheme.bodySmall),
            if (p.abominacao)
              Text('A corrupção total passou do Resoluto: o personagem virou uma abominação.',
                  style: TextStyle(color: cores.error, fontWeight: FontWeight.bold))
            else if (p.marcado)
              Text('Marcado pela mácula: o personagem tem um Estigma.',
                  style: TextStyle(color: cores.error)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  child: const Text('+ Temporária'),
                  onPressed: () => numero('Corrupção temporária', (n) => acoes.sofrerCorrupcao(n)),
                ),
                OutlinedButton(
                  child: const Text('+ Permanente'),
                  onPressed: () =>
                      numero('Corrupção permanente', (n) => acoes.sofrerCorrupcao(n, permanente: true)),
                ),
                TextButton(
                  onPressed: p.corrupcao.temporaria == 0
                      ? null
                      : () => mostrarResultado(context, acoes.encerrarCena(),
                          sucesso: 'Fim de cena: corrupção temporária zerada.'),
                  child: const Text('Encerrar cena'),
                ),
              ],
            ),
            const TituloSecao('Defesa'),
            Row(
              children: [
                MinorAttributeField(label: 'Defesa', value: '${p.defesa}'),
                const SizedBox(width: 8),
                MinorAttributeField(label: 'Proteção', value: armadura?.protecao.toString() ?? '—'),
                const SizedBox(width: 8),
                MinorAttributeField(
                    label: 'Obstrutiva', value: armadura == null ? '0' : '−${armadura.obstrutiva}'),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              armadura == null ? 'Sem armadura vestida.' : 'Vestindo ${armadura.nome}.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const TituloSecao('Atributos'),
            LayoutBuilder(builder: (context, c) {
              const colunas = 3, espaco = 12.0;
              final largura = (c.maxWidth - espaco * (colunas - 1)) / colunas;
              return Wrap(
                spacing: espaco,
                runSpacing: espaco,
                children: [
                  for (final e in atributos.entries)
                    SizedBox(width: largura, child: AttributeCard(name: e.key, value: e.value)),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
