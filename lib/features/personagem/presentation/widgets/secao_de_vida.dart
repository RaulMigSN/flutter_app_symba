import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/movimento.dart';
import '../../domain/entities/personagem.dart';
import '../../domain/entities/saude_e_anotacoes.dart';
import '../controllers/ficha_controller.dart';
import 'componentes.dart';
import 'dialogos.dart';

/// Vitalidade atual, estado (consciente, desmaiado, morto) e as ações:
/// dano, cura, ajuste e histórico.
class SecaoDeVida extends ConsumerWidget {
  final Personagem personagem;
  const SecaoDeVida({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final acoes = ref.read(fichaAcoesProvider(p.id));
    final cores = Theme.of(context).colorScheme;

    Future<void> mudar(
      String titulo,
      Future Function(int, String) acao, {
      String? ajuda,
      int inicial = 1,
      bool aceitaZero = false,
    }) async {
      final r = await pedirMudancaDeVida(
        context,
        titulo,
        ajuda: ajuda,
        inicial: inicial,
        aceitaZero: aceitaZero,
      );
      if (r != null && context.mounted) {
        await mostrarResultado(context, acao(r.$1, r.$2).then((x) => x));
      }
    }

    final (corEstado, iconeEstado) = switch (p.estado) {
      EstadoDeSaude.consciente => (cores.primary, Icons.favorite),
      EstadoDeSaude.desmaiado => (Colors.orange.shade800, Icons.bedtime),
      EstadoDeSaude.morto => (cores.error, Icons.heart_broken),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AnimatedSwitcher(
              duration: Movimento.curto,
              switchInCurve: Movimento.curva,
              switchOutCurve: Movimento.curva,
              child: Chip(
                key: ValueKey(p.estado),
                avatar: Icon(iconeEstado, color: corEstado, size: 18),
                label: Text(
                  p.estado.rotulo,
                  style: TextStyle(color: corEstado, fontWeight: FontWeight.bold),
                ),
                side: BorderSide(color: corEstado),
              ),
            ),
            const Spacer(),
            PopupMenuButton<EstadoDeSaude>(
              tooltip: 'Mudar estado',
              icon: const Icon(Icons.more_vert),
              onSelected: (e) => mostrarResultado(context, acoes.marcarEstado(e)),
              itemBuilder: (_) => [
                if (p.estado != EstadoDeSaude.consciente)
                  PopupMenuItem(
                    value: EstadoDeSaude.consciente,
                    child: Text(p.morto ? 'Trazer de volta' : 'Acordou'),
                  ),
                if (p.estado == EstadoDeSaude.consciente)
                  const PopupMenuItem(value: EstadoDeSaude.desmaiado, child: Text('Marcar como desmaiado')),
                if (!p.morto)
                  const PopupMenuItem(value: EstadoDeSaude.morto, child: Text('Marcar como morto')),
              ],
            ),
          ],
        ),
        if (p.morrendo)
          Text(
            'Desmaiado com Vitalidade 0: Teste de Morte a cada turno até alguém estabilizar.',
            style: TextStyle(color: cores.error, fontWeight: FontWeight.bold),
          )
        else if (p.morto)
          Text(
            'Morto. Dano e cura ficam bloqueados; use o menu se ele voltar à vida.',
            style: TextStyle(color: cores.error, fontWeight: FontWeight.bold),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            OutlinedButton(
              onPressed: p.morto
                  ? null
                  : () => mudar(
                      'Dano sofrido',
                      (n, m) => acoes.sofrerDano(n, motivo: m.isEmpty ? 'Dano' : m),
                      ajuda: 'Já descontada a Armadura',
                    ),
              child: const Text('Dano'),
            ),
            OutlinedButton(
              onPressed: p.morto
                  ? null
                  : () =>
                        mudar('Vitalidade curada', (n, m) => acoes.curar(n, motivo: m.isEmpty ? 'Cura' : m)),
              child: const Text('Curar'),
            ),
            OutlinedButton(
              onPressed: p.morto
                  ? null
                  : () => mudar(
                      'Vitalidade atual',
                      (n, m) => acoes.definirVitalidade(n, motivo: m.isEmpty ? 'Ajuste' : m),
                      inicial: p.vitalidadeAtual,
                      aceitaZero: true,
                      ajuda: 'De 0 a ${p.vitalidadeMaxima}',
                    ),
              child: const Text('Ajustar'),
            ),
            TextButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => HistoricoDeVidaPage(personagemId: p.id)),
              ),
              icon: const Icon(Icons.history),
              label: Text('Histórico (${p.registrosDeVida.length})'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Todas as mudanças de Vitalidade e de estado, da mais recente à mais antiga.
class HistoricoDeVidaPage extends ConsumerWidget {
  final String personagemId;
  const HistoricoDeVidaPage({required this.personagemId, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(fichaProvider(personagemId)).valueOrNull;
    final registros = p?.registrosDeVida.reversed.toList() ?? const <RegistroDeVida>[];
    final cores = Theme.of(context).colorScheme;
    String data(DateTime d) =>
        '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year} '
        '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico de vida')),
      body: registros.isEmpty
          ? const Center(child: Text('Nenhum dano ou cura registrado ainda.'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: registros.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final r = registros[i];
                final (texto, cor) = r.variacao < 0
                    ? ('${r.variacao}', cores.error)
                    : r.variacao > 0
                    ? ('+${r.variacao}', cores.primary)
                    : ('•', cores.outline);
                return ListTile(
                  leading: SizedBox(
                    width: 44,
                    child: Text(
                      texto,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cor, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ),
                  title: Text(r.motivo),
                  subtitle: Text(data(r.data)),
                  trailing: Text('${r.vitalidade} de vida'),
                );
              },
            ),
    );
  }
}
