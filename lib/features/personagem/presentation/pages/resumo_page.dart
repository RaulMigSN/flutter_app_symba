import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/entities/personagem.dart';
import '../widgets/componentes.dart';
import 'editar_dados_page.dart';
import 'perfil_page.dart';

/// Primeira página da ficha (antiga CharacterSheetScreen), agora rolável.
class ResumoPage extends StatelessWidget {
  final Personagem personagem;
  const ResumoPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context) {
    final p = personagem;
    final xp = p.experiencia;
    return Scaffold(
      appBar: AppBar(
        title: Text(p.nome),
        actions: [
          IconButton(
            tooltip: 'Editar dados',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => EditarDadosPage(personagem: p))),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CampoRotulado('Raça', p.raca.rotulo),
                      CampoRotulado('Arquétipo', p.arquetipo?.rotulo ?? ''),
                      CampoRotulado('Ocupação', p.ocupacao),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CampoRotulado('Experiência', '${xp.totalGanho} (não gasta: ${xp.disponivel})'),
                      CampoRotulado('Citação', p.perfil.citacao),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _Retrato(
              personagem: p,
              onTap: () => Navigator.push(
                  context, MaterialPageRoute(builder: (_) => PerfilPage(personagemId: p.id))),
            ),
            const SizedBox(height: 48),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: CampoRotulado('Sombra', p.perfil.sombra)),
                const SizedBox(width: 24),
                Expanded(child: CampoRotulado('Objetivo', p.perfil.objetivoPessoal)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// O losango da imagem, como no desenho original.
class _Retrato extends StatelessWidget {
  final Personagem personagem;
  final VoidCallback onTap;
  const _Retrato({required this.personagem, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final imagem = personagem.perfil.imagem;
    final cores = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Abrir perfil de ${personagem.nome}',
      child: GestureDetector(
        onTap: onTap,
        child: Transform.rotate(
          angle: math.pi / 4,
          child: Container(
            width: 150,
            height: 150,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: cores.surfaceContainerHighest,
              border: Border.all(color: cores.outline),
            ),
            child: Transform.rotate(
              angle: -math.pi / 4,
              child: imagem != null
                  ? Transform.scale(scale: 1.45, child: Image.memory(imagem, fit: BoxFit.cover))
                  : const Center(
                      child: Text('Perfil', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
