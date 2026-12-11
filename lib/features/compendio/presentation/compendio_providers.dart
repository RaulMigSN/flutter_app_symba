import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../domain/entities/artefato.dart';
import '../domain/entities/habilidade.dart';
import '../domain/entities/item.dart';

final habilidadesDoCatalogoProvider = FutureProvider<List<Habilidade>>(
    (ref) => ref.watch(compendioRepositoryProvider).habilidades());

/// Invalide depois de salvar um item personalizado.
final itensDoCatalogoProvider =
    FutureProvider<List<Item>>((ref) => ref.watch(compendioRepositoryProvider).itens());

final artefatosDoCatalogoProvider =
    FutureProvider<List<Artefato>>((ref) => ref.watch(compendioRepositoryProvider).artefatos());

final qualidadesDoCatalogoProvider =
    FutureProvider<List<Qualidade>>((ref) => ref.watch(compendioRepositoryProvider).qualidades());
