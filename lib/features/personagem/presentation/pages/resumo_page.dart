import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../domain/entities/personagem.dart';
import '../controllers/ficha_controller.dart';
import '../widgets/componentes.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(p.nome),
        actions: [
          IconButton(
            tooltip: 'Perfil completo',
            icon: const Icon(Icons.badge_outlined),
            onPressed: abrirPerfil,
          ),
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
                      CampoRotulado('Ocupação', p.ocupacao),
                      CampoRotulado('Arquétipo', p.arquetipo?.rotulo ?? ''),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _CampoDireita('Experiência / Não gasto', '${xp.totalGanho} / ${xp.disponivel}'),
                      _CampoDireita('Idade · Altura · Peso',
                          '${f.idade == null ? '—' : '${f.idade} anos'} · ${n(f.altura, 'm')} · ${n(f.peso, 'kg')}'),
                      _CampoDireita('Citação', f.citacao),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            RetratoEmLosango(personagem: p, tamanho: 190, onLongPress: abrirPerfil),
            const SizedBox(height: 8),
            Text('Toque no losango para escolher a imagem',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: CampoRotulado('Sombra', f.sombra)),
                const SizedBox(width: 16),
                Expanded(child: _CampoDireita('Aparência', f.aparencia)),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: CampoRotulado('Histórico', f.historico)),
                const SizedBox(width: 16),
                Expanded(child: _CampoDireita('Objetivo pessoal', f.objetivoPessoal)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo alinhado à direita, como na coluna direita da ficha.
class _CampoDireita extends StatelessWidget {
  final String rotulo;
  final String texto;
  const _CampoDireita(this.rotulo, this.texto);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(rotulo,
                textAlign: TextAlign.right,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 4),
            Text(texto.trim().isEmpty ? '—' : texto,
                textAlign: TextAlign.right, style: const TextStyle(fontSize: 16)),
          ],
        ),
      );
}

/// Retrato em losango. Tocar escolhe a imagem (galeria ou câmera).
class RetratoEmLosango extends ConsumerWidget {
  final Personagem personagem;
  final double tamanho;
  final VoidCallback? onLongPress;

  const RetratoEmLosango({required this.personagem, this.tamanho = 190, this.onLongPress, super.key});

  Future<void> _escolher(BuildContext context, WidgetRef ref) async {
    final temImagem = personagem.perfil.imagem != null;
    final escolha = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.pop(context, 'galeria'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            if (temImagem)
              ListTile(
                leading: const Icon(Icons.hide_image_outlined),
                title: const Text('Remover imagem'),
                onTap: () => Navigator.pop(context, 'remover'),
              ),
          ],
        ),
      ),
    );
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
        // Reduz para não pesar no banco (e, depois, na sincronização).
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Não foi possível abrir a imagem: $e')));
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
      label: imagem == null
          ? 'Escolher imagem de ${personagem.nome}'
          : 'Trocar imagem de ${personagem.nome}',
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
