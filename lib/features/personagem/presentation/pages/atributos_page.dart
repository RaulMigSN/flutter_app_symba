import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/resultado.dart';
import '../../domain/entities/atributos.dart';
import '../../domain/entities/personagem.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import '../widgets/ficha_visual.dart';
import '../widgets/secao_de_vida.dart';

/// Vitalidade, Corrupção, Defesa e os oito atributos.
class AtributosPage extends ConsumerWidget {
  final Personagem personagem;
  const AtributosPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final cores = Theme.of(context).colorScheme;
    final a = p.atributosEfetivos;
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
      appBar: AppBar(
        title: TituloDaFicha(nome: p.nome, aba: AbasDaFicha.atributos),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            LosangoVitalidade(
              vitalidadeMaxima: p.vitalidadeMaxima,
              limiarDeDor: p.usaLimiarDeDor ? p.limiarDeDor : null,
              corrupcaoPermanente: p.corrupcao.permanente,
              limiarDeCorrupcao: p.limiarDeCorrupcao,
              marcado: p.marcado,
            ),
            // Os atributos logo abaixo do losango: é o que mais se consulta na mesa.
            const TituloSecao('Atributos'),
            LayoutBuilder(
              builder: (context, c) {
                const colunas = 4, espaco = 8.0;
                final largura = (c.maxWidth - espaco * (colunas - 1)) / colunas;
                return Wrap(
                  spacing: espaco,
                  runSpacing: espaco,
                  children: [
                    for (final e in atributos.entries)
                      SizedBox(
                        width: largura,
                        child: CaixaDeAtributo(nome: e.key, valor: e.value),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Atalhos de combate: um toque registra 1 de dano ou de cura.
                IconButton.outlined(
                  tooltip: 'Perder 1 de Vitalidade',
                  icon: const Icon(Icons.remove),
                  onPressed: p.morto || p.vitalidadeAtual == 0
                      ? null
                      : () => mostrarResultado(context, acoes.sofrerDano(1)),
                ),
                const SizedBox(width: 6),
                MinorAttributeField(
                  label: 'Vitalidade atual',
                  value: '${p.vitalidadeAtual}',
                  destaque: p.morrendo
                      ? cores.error
                      : p.vitalidadeAtual < p.vitalidadeMaxima
                      ? Colors.orange
                      : null,
                ),
                const SizedBox(width: 6),
                IconButton.outlined(
                  tooltip: 'Recuperar 1 de Vitalidade',
                  icon: const Icon(Icons.add),
                  onPressed: p.morto || p.vitalidadeAtual >= p.vitalidadeMaxima
                      ? null
                      : () => mostrarResultado(context, acoes.curar(1)),
                ),
                const SizedBox(width: 12),
                MinorAttributeField(label: 'Corrupção temporária', value: '${p.corrupcao.temporaria}'),
              ],
            ),
            PainelDeSecao(
              titulo: 'Vida',
              icone: Icons.favorite_border,
              margem: const EdgeInsets.only(top: 16),
              preenchimento: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              children: [SecaoDeVida(personagem: p)],
            ),
            PainelDeSecao(
              titulo: 'Corrupção',
              icone: Icons.blur_on,
              margem: const EdgeInsets.only(top: 12),
              preenchimento: const EdgeInsets.all(12),
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton(
                      child: const Text('+ Temp.'),
                      onPressed: () => numero('Corrupção temporária', (n) => acoes.sofrerCorrupcao(n)),
                    ),
                    OutlinedButton(
                      child: const Text('+ Perm.'),
                      onPressed: () =>
                          numero('Corrupção permanente', (n) => acoes.sofrerCorrupcao(n, permanente: true)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total ${p.corrupcao.total} de ${a.resoluto} (Resoluto)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (p.abominacao)
                  Text(
                    'A corrupção total passou do Resoluto: o personagem virou uma abominação.',
                    style: TextStyle(color: cores.error, fontWeight: FontWeight.bold),
                  )
                else if (p.marcado)
                  Text('Marcado pela mácula: o personagem tem um Estigma.', style: TextStyle(color: cores.error)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    // Mesmo estilo dos outros botões de corrupção: é uma ação, não um rótulo.
                    OutlinedButton.icon(
                      icon: const Icon(Icons.nights_stay_outlined),
                      label: const Text('Encerrar cena'),
                      onPressed: p.corrupcao.temporaria == 0
                          ? null
                          : () async {
                              if (await confirmar(
                                    context,
                                    'Encerrar a cena?',
                                    'A corrupção temporária (${p.corrupcao.temporaria}) volta a 0.',
                                    acao: 'Encerrar',
                                  ) &&
                                  context.mounted) {
                                await mostrarResultado(
                                  context,
                                  acoes.encerrarCena(),
                                  sucesso: 'Fim de cena: corrupção temporária zerada.',
                                );
                              }
                            },
                    ),
                  ],
                ),
              ],
            ),
            PainelDeSecao(
              titulo: 'Defesa',
              icone: Icons.shield_outlined,
              margem: const EdgeInsets.only(top: 12),
              preenchimento: const EdgeInsets.all(12),
              children: [
                Row(
                  children: [
                    MinorAttributeField(label: 'Defesa', value: '${p.defesa}'),
                    const SizedBox(width: 8),
                    MinorAttributeField(label: 'Proteção', value: '${p.protecao}'),
                    const SizedBox(width: 8),
                    MinorAttributeField(label: 'Obstrutiva', value: armadura == null ? '0' : '−${armadura.obstrutiva}'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  [
                    'Defesa com ${p.atributoDeDefesa.nome} (${p.atributoDeDefesa.valor})'
                        '${p.bonusDeDefesaPorHabilidades > 0 ? ', +${p.bonusDeDefesaPorHabilidades} de habilidades' : ''}.',
                    if (p.protecao.fontes.isEmpty)
                      'Sem armadura vestida.'
                    else
                      'Proteção: ${p.protecao.fontes.join('; ')}.',
                    if (p.danoExtraDeRobusto case final d?)
                      'Robusto: +$d de dano em um ataque corpo a corpo por turno.',
                    if (p.atributosExcepcionais.isNotEmpty)
                      'Atributo Excepcional já somado: '
                          '${p.atributosExcepcionais.map((h) => '${Atributos.rotulos[h.escolha]} +${h.bonus}').join(', ')}.',
                  ].join('\n'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
