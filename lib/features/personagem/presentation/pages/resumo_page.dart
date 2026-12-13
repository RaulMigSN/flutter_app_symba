import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/personagem.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
import '../widgets/dialogos.dart';
import 'editar_dados_page.dart';
import 'perfil_page.dart';

/// Primeira página da ficha, no desenho da ficha alternativa: dados nos
/// cantos, o retrato em losango no centro e as descrições embaixo.
class ResumoPage extends ConsumerWidget {
  final Personagem personagem;
  const ResumoPage({required this.personagem, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = personagem;
    final f = p.perfil;
    final xp = p.experiencia;
    String n(num? v, String u) {
      if (v == null) return '—';
      final texto = v == v.roundToDouble() ? '${v.round()}' : '$v'.replaceAll('.', ',');
      return '$texto $u';
    }

    void abrirPerfil() =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => PerfilPage(personagemId: p.id)));

    void editar() =>
        Navigator.push(context, MaterialPageRoute(builder: (_) => EditarDadosPage(personagem: p)));
    bool preenchido((String, String) c) => c.$2.trim().isNotEmpty;
    final medidas = [
      if (f.idade != null) '${f.idade} anos',
      if (f.altura != null) n(f.altura, 'm'),
      if (f.peso != null) n(f.peso, 'kg'),
    ].join(' · ');
    final todos = <(String, String)>[
      ('Ocupação', p.ocupacao),
      ('Arquétipo', p.arquetipo?.rotulo ?? ''),
      ('Idade · Altura · Peso', medidas),
      ('Citação', f.citacao),
      ('Sombra', f.sombra),
      ('Aparência', f.aparencia),
      ('Histórico', f.historico),
      ('Objetivo pessoal', f.objetivoPessoal),
    ];
    final esquerda = [('Raça', p.raca.rotulo), ...todos.sublist(0, 2).where(preenchido)];
    final direita = [('Para gastar', '${xp.disponivel} de ${xp.totalGanho} XP'), ...todos.sublist(2, 4).where(preenchido)];
    final descricoes = todos.sublist(4).where(preenchido).toList();
    final faltaPerfil = !todos.every(preenchido);

    return Scaffold(
      appBar: AppBar(
        title: TituloDaFicha(nome: p.nome, aba: AbasDaFicha.ficha),
        actions: [
          IconButton(
            tooltip: 'Perfil completo',
            icon: const Icon(Icons.badge_outlined),
            onPressed: abrirPerfil,
          ),
          IconButton(
            tooltip: 'Editar dados',
            icon: const Icon(Icons.edit_outlined),
            onPressed: editar,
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
                    children: [for (final (r, t) in esquerda) CampoRotulado(r, t)],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [for (final (r, t) in direita) CampoRotulado(r, t, direita: true)],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RetratoEmLosango(personagem: p, tamanho: 190, onLongPress: abrirPerfil),
            const SizedBox(height: 8),
            Text('Toque no losango para escolher a imagem', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            for (final (r, t) in descricoes) SizedBox(width: double.infinity, child: CampoRotulado(r, t)),
            // Campos vazios não ocupam a tela: um botão só leva à edição.
            if (faltaPerfil)
              OutlinedButton.icon(
                onPressed: editar,
                icon: const Icon(Icons.edit_note),
                label: Text(descricoes.isEmpty ? 'Completar perfil' : 'Completar o resto do perfil'),
              ),
          ],
        ),
      ),
    );
  }
}

/// Retrato em losango. Tocar escolhe a imagem (galeria ou câmera).
class RetratoEmLosango extends ConsumerWidget {
  final Personagem personagem;
  final double tamanho;
  final VoidCallback? onLongPress;

  const RetratoEmLosango({required this.personagem, this.tamanho = 190, this.onLongPress, super.key});

  Future<void> _escolher(BuildContext context, WidgetRef ref) async {
    final temImagem = personagem.perfil.imagem != null;
    final escolha = await escolherOpcao<String>(context, 'Retrato', [
      (valor: 'galeria', titulo: 'Escolher da galeria', detalhe: null, icone: Icons.photo_library_outlined),
      (valor: 'camera', titulo: 'Tirar foto', detalhe: null, icone: Icons.photo_camera_outlined),
      if (temImagem)
        (valor: 'remover', titulo: 'Remover imagem', detalhe: null, icone: Icons.hide_image_outlined),
    ]);
    if (escolha == null || !context.mounted) return;
    final acoes = ref.read(fichaAcoesProvider(personagem.id));
    final perfil = personagem.perfil;

    if (escolha == 'remover') {
      await mostrarResultado(context, acoes.editarDados(perfil: perfil.semImagem()));
      return;
    }
    try {
      final arquivo = await ImagePicker().pickImage(
        source: escolha == 'camera' ? ImageSource.camera : ImageSource.gallery,
        // Reduz para não pesar no banco do celular.
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (arquivo == null || !context.mounted) return;
      final bytes = await arquivo.readAsBytes();
      if (!context.mounted) return;
      await mostrarResultado(context, acoes.editarDados(perfil: perfil.copyWith(imagem: bytes)));
    } catch (e) {
      if (context.mounted) {
        avisar(context, 'Não foi possível abrir a imagem: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imagem = personagem.perfil.imagem;
    final cores = Theme.of(context).colorScheme;
    // O quadrado girado ocupa lado·√2; reservamos esse espaço.
    final lado = tamanho / math.sqrt2;
    return Semantics(
      button: true,
      label: imagem == null ? 'Escolher imagem de ${personagem.nome}' : 'Trocar imagem de ${personagem.nome}',
      child: SizedBox(
        width: tamanho,
        height: tamanho,
        child: Center(
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: lado,
              height: lado,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                border: Border.all(color: cores.onSurface, width: 1.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Material(
                color: cores.surfaceContainerHighest,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: cores.onSurface, width: 0.8),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: InkWell(
                  onTap: () => _escolher(context, ref),
                  onLongPress: onLongPress,
                  child: Transform.rotate(
                    angle: -math.pi / 4,
                    child: imagem != null
                        // Escala √2 para a imagem cobrir o losango inteiro.
                        ? Transform.scale(
                            scale: math.sqrt2,
                            child: Image.memory(imagem, fit: BoxFit.cover, width: lado, height: lado),
                          )
                        : Icon(Icons.add_a_photo_outlined, size: 36, color: cores.onSurfaceVariant),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
