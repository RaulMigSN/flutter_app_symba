import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/item.dart';
import '../domain/entities/raca.dart';
import '../domain/repositories/compendio_repository.dart';

final habilidadesDoCatalogoProvider = FutureProvider<List<Habilidade>>(
    (ref) => ref.watch(compendioRepositoryProvider).habilidades());

/// Invalide depois de salvar um item personalizado.
final itensDoCatalogoProvider =
    FutureProvider<List<Item>>((ref) => ref.watch(compendioRepositoryProvider).itens());

final artefatosDoCatalogoProvider =
    FutureProvider<List<Artefato>>((ref) => ref.watch(compendioRepositoryProvider).artefatos());

final qualidadesDoCatalogoProvider =
    FutureProvider<List<Qualidade>>((ref) => ref.watch(compendioRepositoryProvider).qualidades());

final racasDoCatalogoProvider =
    FutureProvider<List<Raca>>((ref) => ref.watch(compendioRepositoryProvider).racas());

final resumoDoCatalogoProvider =
    FutureProvider<ResumoDoCatalogo>((ref) => ref.watch(compendioRepositoryProvider).resumo());

/// Depois de importar ou cadastrar: as listas do catálogo leem de novo.
void recarregarCatalogo(WidgetRef ref) {
  ref.invalidate(habilidadesDoCatalogoProvider);
  ref.invalidate(itensDoCatalogoProvider);
  ref.invalidate(artefatosDoCatalogoProvider);
  ref.invalidate(qualidadesDoCatalogoProvider);
  ref.invalidate(racasDoCatalogoProvider);
  ref.invalidate(resumoDoCatalogoProvider);
}
