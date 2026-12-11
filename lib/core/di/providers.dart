import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/compendio/data/compendio_repository_impl.dart';
import '../../features/compendio/domain/repositories/compendio_repository.dart';
import '../../features/personagem/data/personagem_repository_drift.dart';
import '../../features/personagem/domain/repositories/personagem_repository.dart';
import '../database/app_database.dart';
import '../gerador_uuid.dart';
import '../relogio_e_ids.dart';

/// Ligação das camadas. Os testes substituem o banco (em memória) e o
/// leitor de assets com `ProviderScope(overrides: ...)`.

final relogioProvider = Provider<Relogio>((ref) => DateTime.now);

final geradorDeIdProvider = Provider<GeradorDeId>((ref) => const GeradorUuid());

final bancoProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.local();
  ref.onDispose(db.close);
  return db;
});

final leitorDeAssetProvider = Provider<LeitorDeAsset>((ref) => rootBundle.loadString);

final compendioRepositoryProvider = Provider<CompendioRepository>((ref) => CompendioRepositoryImpl(
      lerAsset: ref.watch(leitorDeAssetProvider),
      db: ref.watch(bancoProvider),
      agora: ref.watch(relogioProvider),
    ));

final personagemRepositoryProvider = Provider<PersonagemRepository>((ref) => PersonagemRepositoryDrift(
      db: ref.watch(bancoProvider),
      compendio: ref.watch(compendioRepositoryProvider),
      agora: ref.watch(relogioProvider),
    ));

/// Enquanto o app é só local, há um único jogador. Com o Django, este id
/// passa a ser o do usuário autenticado.
final jogadorAtualProvider = Provider<String>((ref) => 'local');
