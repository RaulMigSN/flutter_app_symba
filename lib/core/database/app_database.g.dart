// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $JogadoresTable extends Jogadores
    with TableInfo<$JogadoresTable, JogadorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JogadoresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [atualizadoEm, excluidoEm, id, nome];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jogadores';
  @override
  VerificationContext validateIntegrity(
    Insertable<JogadorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JogadorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JogadorRow(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
    );
  }

  @override
  $JogadoresTable createAlias(String alias) {
    return $JogadoresTable(attachedDatabase, alias);
  }
}

class JogadorRow extends DataClass implements Insertable<JogadorRow> {
  final DateTime atualizadoEm;
  final DateTime? excluidoEm;
  final String id;
  final String nome;
  const JogadorRow({
    required this.atualizadoEm,
    this.excluidoEm,
    required this.id,
    required this.nome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['id'] = Variable<String>(id);
    map['nome'] = Variable<String>(nome);
    return map;
  }

  JogadoresCompanion toCompanion(bool nullToAbsent) {
    return JogadoresCompanion(
      atualizadoEm: Value(atualizadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      id: Value(id),
      nome: Value(nome),
    );
  }

  factory JogadorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JogadorRow(
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      id: serializer.fromJson<String>(json['id']),
      nome: serializer.fromJson<String>(json['nome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'id': serializer.toJson<String>(id),
      'nome': serializer.toJson<String>(nome),
    };
  }

  JogadorRow copyWith({
    DateTime? atualizadoEm,
    Value<DateTime?> excluidoEm = const Value.absent(),
    String? id,
    String? nome,
  }) => JogadorRow(
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    id: id ?? this.id,
    nome: nome ?? this.nome,
  );
  JogadorRow copyWithCompanion(JogadoresCompanion data) {
    return JogadorRow(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      id: data.id.present ? data.id.value : this.id,
      nome: data.nome.present ? data.nome.value : this.nome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JogadorRow(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('nome: $nome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(atualizadoEm, excluidoEm, id, nome);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JogadorRow &&
          other.atualizadoEm == this.atualizadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.id == this.id &&
          other.nome == this.nome);
}

class JogadoresCompanion extends UpdateCompanion<JogadorRow> {
  final Value<DateTime> atualizadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<String> id;
  final Value<String> nome;
  final Value<int> rowid;
  const JogadoresCompanion({
    this.atualizadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.id = const Value.absent(),
    this.nome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JogadoresCompanion.insert({
    required DateTime atualizadoEm,
    this.excluidoEm = const Value.absent(),
    required String id,
    required String nome,
    this.rowid = const Value.absent(),
  }) : atualizadoEm = Value(atualizadoEm),
       id = Value(id),
       nome = Value(nome);
  static Insertable<JogadorRow> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<String>? id,
    Expression<String>? nome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (id != null) 'id': id,
      if (nome != null) 'nome': nome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JogadoresCompanion copyWith({
    Value<DateTime>? atualizadoEm,
    Value<DateTime?>? excluidoEm,
    Value<String>? id,
    Value<String>? nome,
    Value<int>? rowid,
  }) {
    return JogadoresCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      id: id ?? this.id,
      nome: nome ?? this.nome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JogadoresCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('nome: $nome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonagensTable extends Personagens
    with TableInfo<$PersonagensTable, PersonagemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonagensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jogadorIdMeta = const VerificationMeta(
    'jogadorId',
  );
  @override
  late final GeneratedColumn<String> jogadorId = GeneratedColumn<String>(
    'jogador_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ocupacaoMeta = const VerificationMeta(
    'ocupacao',
  );
  @override
  late final GeneratedColumn<String> ocupacao = GeneratedColumn<String>(
    'ocupacao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _racaMeta = const VerificationMeta('raca');
  @override
  late final GeneratedColumn<String> raca = GeneratedColumn<String>(
    'raca',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _arquetipoMeta = const VerificationMeta(
    'arquetipo',
  );
  @override
  late final GeneratedColumn<String> arquetipo = GeneratedColumn<String>(
    'arquetipo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _astutoMeta = const VerificationMeta('astuto');
  @override
  late final GeneratedColumn<int> astuto = GeneratedColumn<int>(
    'astuto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _discretoMeta = const VerificationMeta(
    'discreto',
  );
  @override
  late final GeneratedColumn<int> discreto = GeneratedColumn<int>(
    'discreto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _persuasivoMeta = const VerificationMeta(
    'persuasivo',
  );
  @override
  late final GeneratedColumn<int> persuasivo = GeneratedColumn<int>(
    'persuasivo',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _precisoMeta = const VerificationMeta(
    'preciso',
  );
  @override
  late final GeneratedColumn<int> preciso = GeneratedColumn<int>(
    'preciso',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rapidoMeta = const VerificationMeta('rapido');
  @override
  late final GeneratedColumn<int> rapido = GeneratedColumn<int>(
    'rapido',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resolutoMeta = const VerificationMeta(
    'resoluto',
  );
  @override
  late final GeneratedColumn<int> resoluto = GeneratedColumn<int>(
    'resoluto',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vigilanteMeta = const VerificationMeta(
    'vigilante',
  );
  @override
  late final GeneratedColumn<int> vigilante = GeneratedColumn<int>(
    'vigilante',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vigorosoMeta = const VerificationMeta(
    'vigoroso',
  );
  @override
  late final GeneratedColumn<int> vigoroso = GeneratedColumn<int>(
    'vigoroso',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vitalidadeAtualMeta = const VerificationMeta(
    'vitalidadeAtual',
  );
  @override
  late final GeneratedColumn<int> vitalidadeAtual = GeneratedColumn<int>(
    'vitalidade_atual',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corrupcaoPermanenteMeta =
      const VerificationMeta('corrupcaoPermanente');
  @override
  late final GeneratedColumn<int> corrupcaoPermanente = GeneratedColumn<int>(
    'corrupcao_permanente',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _corrupcaoTemporariaMeta =
      const VerificationMeta('corrupcaoTemporaria');
  @override
  late final GeneratedColumn<int> corrupcaoTemporaria = GeneratedColumn<int>(
    'corrupcao_temporaria',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dinheiroOrtegasMeta = const VerificationMeta(
    'dinheiroOrtegas',
  );
  @override
  late final GeneratedColumn<int> dinheiroOrtegas = GeneratedColumn<int>(
    'dinheiro_ortegas',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfilJsonMeta = const VerificationMeta(
    'perfilJson',
  );
  @override
  late final GeneratedColumn<String> perfilJson = GeneratedColumn<String>(
    'perfil_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagemMeta = const VerificationMeta('imagem');
  @override
  late final GeneratedColumn<Uint8List> imagem = GeneratedColumn<Uint8List>(
    'imagem',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estigmasJsonMeta = const VerificationMeta(
    'estigmasJson',
  );
  @override
  late final GeneratedColumn<String> estigmasJson = GeneratedColumn<String>(
    'estigmas_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regrasJsonMeta = const VerificationMeta(
    'regrasJson',
  );
  @override
  late final GeneratedColumn<String> regrasJson = GeneratedColumn<String>(
    'regras_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    atualizadoEm,
    excluidoEm,
    id,
    jogadorId,
    nome,
    ocupacao,
    raca,
    arquetipo,
    astuto,
    discreto,
    persuasivo,
    preciso,
    rapido,
    resoluto,
    vigilante,
    vigoroso,
    vitalidadeAtual,
    corrupcaoPermanente,
    corrupcaoTemporaria,
    dinheiroOrtegas,
    perfilJson,
    imagem,
    estigmasJson,
    regrasJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personagens';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonagemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('jogador_id')) {
      context.handle(
        _jogadorIdMeta,
        jogadorId.isAcceptableOrUnknown(data['jogador_id']!, _jogadorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_jogadorIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('ocupacao')) {
      context.handle(
        _ocupacaoMeta,
        ocupacao.isAcceptableOrUnknown(data['ocupacao']!, _ocupacaoMeta),
      );
    }
    if (data.containsKey('raca')) {
      context.handle(
        _racaMeta,
        raca.isAcceptableOrUnknown(data['raca']!, _racaMeta),
      );
    } else if (isInserting) {
      context.missing(_racaMeta);
    }
    if (data.containsKey('arquetipo')) {
      context.handle(
        _arquetipoMeta,
        arquetipo.isAcceptableOrUnknown(data['arquetipo']!, _arquetipoMeta),
      );
    }
    if (data.containsKey('astuto')) {
      context.handle(
        _astutoMeta,
        astuto.isAcceptableOrUnknown(data['astuto']!, _astutoMeta),
      );
    } else if (isInserting) {
      context.missing(_astutoMeta);
    }
    if (data.containsKey('discreto')) {
      context.handle(
        _discretoMeta,
        discreto.isAcceptableOrUnknown(data['discreto']!, _discretoMeta),
      );
    } else if (isInserting) {
      context.missing(_discretoMeta);
    }
    if (data.containsKey('persuasivo')) {
      context.handle(
        _persuasivoMeta,
        persuasivo.isAcceptableOrUnknown(data['persuasivo']!, _persuasivoMeta),
      );
    } else if (isInserting) {
      context.missing(_persuasivoMeta);
    }
    if (data.containsKey('preciso')) {
      context.handle(
        _precisoMeta,
        preciso.isAcceptableOrUnknown(data['preciso']!, _precisoMeta),
      );
    } else if (isInserting) {
      context.missing(_precisoMeta);
    }
    if (data.containsKey('rapido')) {
      context.handle(
        _rapidoMeta,
        rapido.isAcceptableOrUnknown(data['rapido']!, _rapidoMeta),
      );
    } else if (isInserting) {
      context.missing(_rapidoMeta);
    }
    if (data.containsKey('resoluto')) {
      context.handle(
        _resolutoMeta,
        resoluto.isAcceptableOrUnknown(data['resoluto']!, _resolutoMeta),
      );
    } else if (isInserting) {
      context.missing(_resolutoMeta);
    }
    if (data.containsKey('vigilante')) {
      context.handle(
        _vigilanteMeta,
        vigilante.isAcceptableOrUnknown(data['vigilante']!, _vigilanteMeta),
      );
    } else if (isInserting) {
      context.missing(_vigilanteMeta);
    }
    if (data.containsKey('vigoroso')) {
      context.handle(
        _vigorosoMeta,
        vigoroso.isAcceptableOrUnknown(data['vigoroso']!, _vigorosoMeta),
      );
    } else if (isInserting) {
      context.missing(_vigorosoMeta);
    }
    if (data.containsKey('vitalidade_atual')) {
      context.handle(
        _vitalidadeAtualMeta,
        vitalidadeAtual.isAcceptableOrUnknown(
          data['vitalidade_atual']!,
          _vitalidadeAtualMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_vitalidadeAtualMeta);
    }
    if (data.containsKey('corrupcao_permanente')) {
      context.handle(
        _corrupcaoPermanenteMeta,
        corrupcaoPermanente.isAcceptableOrUnknown(
          data['corrupcao_permanente']!,
          _corrupcaoPermanenteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_corrupcaoPermanenteMeta);
    }
    if (data.containsKey('corrupcao_temporaria')) {
      context.handle(
        _corrupcaoTemporariaMeta,
        corrupcaoTemporaria.isAcceptableOrUnknown(
          data['corrupcao_temporaria']!,
          _corrupcaoTemporariaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_corrupcaoTemporariaMeta);
    }
    if (data.containsKey('dinheiro_ortegas')) {
      context.handle(
        _dinheiroOrtegasMeta,
        dinheiroOrtegas.isAcceptableOrUnknown(
          data['dinheiro_ortegas']!,
          _dinheiroOrtegasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dinheiroOrtegasMeta);
    }
    if (data.containsKey('perfil_json')) {
      context.handle(
        _perfilJsonMeta,
        perfilJson.isAcceptableOrUnknown(data['perfil_json']!, _perfilJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilJsonMeta);
    }
    if (data.containsKey('imagem')) {
      context.handle(
        _imagemMeta,
        imagem.isAcceptableOrUnknown(data['imagem']!, _imagemMeta),
      );
    }
    if (data.containsKey('estigmas_json')) {
      context.handle(
        _estigmasJsonMeta,
        estigmasJson.isAcceptableOrUnknown(
          data['estigmas_json']!,
          _estigmasJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_estigmasJsonMeta);
    }
    if (data.containsKey('regras_json')) {
      context.handle(
        _regrasJsonMeta,
        regrasJson.isAcceptableOrUnknown(data['regras_json']!, _regrasJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_regrasJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PersonagemRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonagemRow(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      jogadorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}jogador_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      ocupacao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ocupacao'],
      )!,
      raca: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raca'],
      )!,
      arquetipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arquetipo'],
      ),
      astuto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}astuto'],
      )!,
      discreto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}discreto'],
      )!,
      persuasivo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}persuasivo'],
      )!,
      preciso: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preciso'],
      )!,
      rapido: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rapido'],
      )!,
      resoluto: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}resoluto'],
      )!,
      vigilante: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vigilante'],
      )!,
      vigoroso: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vigoroso'],
      )!,
      vitalidadeAtual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vitalidade_atual'],
      )!,
      corrupcaoPermanente: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}corrupcao_permanente'],
      )!,
      corrupcaoTemporaria: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}corrupcao_temporaria'],
      )!,
      dinheiroOrtegas: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dinheiro_ortegas'],
      )!,
      perfilJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_json'],
      )!,
      imagem: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}imagem'],
      ),
      estigmasJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estigmas_json'],
      )!,
      regrasJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}regras_json'],
      )!,
    );
  }

  @override
  $PersonagensTable createAlias(String alias) {
    return $PersonagensTable(attachedDatabase, alias);
  }
}

class PersonagemRow extends DataClass implements Insertable<PersonagemRow> {
  final DateTime atualizadoEm;
  final DateTime? excluidoEm;
  final String id;
  final String jogadorId;
  final String nome;
  final String ocupacao;
  final String raca;
  final String? arquetipo;
  final int astuto;
  final int discreto;
  final int persuasivo;
  final int preciso;
  final int rapido;
  final int resoluto;
  final int vigilante;
  final int vigoroso;
  final int vitalidadeAtual;
  final int corrupcaoPermanente;
  final int corrupcaoTemporaria;
  final int dinheiroOrtegas;

  /// Perfil (textos), estigmas e regras opcionais em JSON: são lidos e
  /// gravados sempre inteiros, nunca consultados por partes.
  final String perfilJson;
  final Uint8List? imagem;
  final String estigmasJson;
  final String regrasJson;
  const PersonagemRow({
    required this.atualizadoEm,
    this.excluidoEm,
    required this.id,
    required this.jogadorId,
    required this.nome,
    required this.ocupacao,
    required this.raca,
    this.arquetipo,
    required this.astuto,
    required this.discreto,
    required this.persuasivo,
    required this.preciso,
    required this.rapido,
    required this.resoluto,
    required this.vigilante,
    required this.vigoroso,
    required this.vitalidadeAtual,
    required this.corrupcaoPermanente,
    required this.corrupcaoTemporaria,
    required this.dinheiroOrtegas,
    required this.perfilJson,
    this.imagem,
    required this.estigmasJson,
    required this.regrasJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['id'] = Variable<String>(id);
    map['jogador_id'] = Variable<String>(jogadorId);
    map['nome'] = Variable<String>(nome);
    map['ocupacao'] = Variable<String>(ocupacao);
    map['raca'] = Variable<String>(raca);
    if (!nullToAbsent || arquetipo != null) {
      map['arquetipo'] = Variable<String>(arquetipo);
    }
    map['astuto'] = Variable<int>(astuto);
    map['discreto'] = Variable<int>(discreto);
    map['persuasivo'] = Variable<int>(persuasivo);
    map['preciso'] = Variable<int>(preciso);
    map['rapido'] = Variable<int>(rapido);
    map['resoluto'] = Variable<int>(resoluto);
    map['vigilante'] = Variable<int>(vigilante);
    map['vigoroso'] = Variable<int>(vigoroso);
    map['vitalidade_atual'] = Variable<int>(vitalidadeAtual);
    map['corrupcao_permanente'] = Variable<int>(corrupcaoPermanente);
    map['corrupcao_temporaria'] = Variable<int>(corrupcaoTemporaria);
    map['dinheiro_ortegas'] = Variable<int>(dinheiroOrtegas);
    map['perfil_json'] = Variable<String>(perfilJson);
    if (!nullToAbsent || imagem != null) {
      map['imagem'] = Variable<Uint8List>(imagem);
    }
    map['estigmas_json'] = Variable<String>(estigmasJson);
    map['regras_json'] = Variable<String>(regrasJson);
    return map;
  }

  PersonagensCompanion toCompanion(bool nullToAbsent) {
    return PersonagensCompanion(
      atualizadoEm: Value(atualizadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      id: Value(id),
      jogadorId: Value(jogadorId),
      nome: Value(nome),
      ocupacao: Value(ocupacao),
      raca: Value(raca),
      arquetipo: arquetipo == null && nullToAbsent
          ? const Value.absent()
          : Value(arquetipo),
      astuto: Value(astuto),
      discreto: Value(discreto),
      persuasivo: Value(persuasivo),
      preciso: Value(preciso),
      rapido: Value(rapido),
      resoluto: Value(resoluto),
      vigilante: Value(vigilante),
      vigoroso: Value(vigoroso),
      vitalidadeAtual: Value(vitalidadeAtual),
      corrupcaoPermanente: Value(corrupcaoPermanente),
      corrupcaoTemporaria: Value(corrupcaoTemporaria),
      dinheiroOrtegas: Value(dinheiroOrtegas),
      perfilJson: Value(perfilJson),
      imagem: imagem == null && nullToAbsent
          ? const Value.absent()
          : Value(imagem),
      estigmasJson: Value(estigmasJson),
      regrasJson: Value(regrasJson),
    );
  }

  factory PersonagemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonagemRow(
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      id: serializer.fromJson<String>(json['id']),
      jogadorId: serializer.fromJson<String>(json['jogadorId']),
      nome: serializer.fromJson<String>(json['nome']),
      ocupacao: serializer.fromJson<String>(json['ocupacao']),
      raca: serializer.fromJson<String>(json['raca']),
      arquetipo: serializer.fromJson<String?>(json['arquetipo']),
      astuto: serializer.fromJson<int>(json['astuto']),
      discreto: serializer.fromJson<int>(json['discreto']),
      persuasivo: serializer.fromJson<int>(json['persuasivo']),
      preciso: serializer.fromJson<int>(json['preciso']),
      rapido: serializer.fromJson<int>(json['rapido']),
      resoluto: serializer.fromJson<int>(json['resoluto']),
      vigilante: serializer.fromJson<int>(json['vigilante']),
      vigoroso: serializer.fromJson<int>(json['vigoroso']),
      vitalidadeAtual: serializer.fromJson<int>(json['vitalidadeAtual']),
      corrupcaoPermanente: serializer.fromJson<int>(
        json['corrupcaoPermanente'],
      ),
      corrupcaoTemporaria: serializer.fromJson<int>(
        json['corrupcaoTemporaria'],
      ),
      dinheiroOrtegas: serializer.fromJson<int>(json['dinheiroOrtegas']),
      perfilJson: serializer.fromJson<String>(json['perfilJson']),
      imagem: serializer.fromJson<Uint8List?>(json['imagem']),
      estigmasJson: serializer.fromJson<String>(json['estigmasJson']),
      regrasJson: serializer.fromJson<String>(json['regrasJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'id': serializer.toJson<String>(id),
      'jogadorId': serializer.toJson<String>(jogadorId),
      'nome': serializer.toJson<String>(nome),
      'ocupacao': serializer.toJson<String>(ocupacao),
      'raca': serializer.toJson<String>(raca),
      'arquetipo': serializer.toJson<String?>(arquetipo),
      'astuto': serializer.toJson<int>(astuto),
      'discreto': serializer.toJson<int>(discreto),
      'persuasivo': serializer.toJson<int>(persuasivo),
      'preciso': serializer.toJson<int>(preciso),
      'rapido': serializer.toJson<int>(rapido),
      'resoluto': serializer.toJson<int>(resoluto),
      'vigilante': serializer.toJson<int>(vigilante),
      'vigoroso': serializer.toJson<int>(vigoroso),
      'vitalidadeAtual': serializer.toJson<int>(vitalidadeAtual),
      'corrupcaoPermanente': serializer.toJson<int>(corrupcaoPermanente),
      'corrupcaoTemporaria': serializer.toJson<int>(corrupcaoTemporaria),
      'dinheiroOrtegas': serializer.toJson<int>(dinheiroOrtegas),
      'perfilJson': serializer.toJson<String>(perfilJson),
      'imagem': serializer.toJson<Uint8List?>(imagem),
      'estigmasJson': serializer.toJson<String>(estigmasJson),
      'regrasJson': serializer.toJson<String>(regrasJson),
    };
  }

  PersonagemRow copyWith({
    DateTime? atualizadoEm,
    Value<DateTime?> excluidoEm = const Value.absent(),
    String? id,
    String? jogadorId,
    String? nome,
    String? ocupacao,
    String? raca,
    Value<String?> arquetipo = const Value.absent(),
    int? astuto,
    int? discreto,
    int? persuasivo,
    int? preciso,
    int? rapido,
    int? resoluto,
    int? vigilante,
    int? vigoroso,
    int? vitalidadeAtual,
    int? corrupcaoPermanente,
    int? corrupcaoTemporaria,
    int? dinheiroOrtegas,
    String? perfilJson,
    Value<Uint8List?> imagem = const Value.absent(),
    String? estigmasJson,
    String? regrasJson,
  }) => PersonagemRow(
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    id: id ?? this.id,
    jogadorId: jogadorId ?? this.jogadorId,
    nome: nome ?? this.nome,
    ocupacao: ocupacao ?? this.ocupacao,
    raca: raca ?? this.raca,
    arquetipo: arquetipo.present ? arquetipo.value : this.arquetipo,
    astuto: astuto ?? this.astuto,
    discreto: discreto ?? this.discreto,
    persuasivo: persuasivo ?? this.persuasivo,
    preciso: preciso ?? this.preciso,
    rapido: rapido ?? this.rapido,
    resoluto: resoluto ?? this.resoluto,
    vigilante: vigilante ?? this.vigilante,
    vigoroso: vigoroso ?? this.vigoroso,
    vitalidadeAtual: vitalidadeAtual ?? this.vitalidadeAtual,
    corrupcaoPermanente: corrupcaoPermanente ?? this.corrupcaoPermanente,
    corrupcaoTemporaria: corrupcaoTemporaria ?? this.corrupcaoTemporaria,
    dinheiroOrtegas: dinheiroOrtegas ?? this.dinheiroOrtegas,
    perfilJson: perfilJson ?? this.perfilJson,
    imagem: imagem.present ? imagem.value : this.imagem,
    estigmasJson: estigmasJson ?? this.estigmasJson,
    regrasJson: regrasJson ?? this.regrasJson,
  );
  PersonagemRow copyWithCompanion(PersonagensCompanion data) {
    return PersonagemRow(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      id: data.id.present ? data.id.value : this.id,
      jogadorId: data.jogadorId.present ? data.jogadorId.value : this.jogadorId,
      nome: data.nome.present ? data.nome.value : this.nome,
      ocupacao: data.ocupacao.present ? data.ocupacao.value : this.ocupacao,
      raca: data.raca.present ? data.raca.value : this.raca,
      arquetipo: data.arquetipo.present ? data.arquetipo.value : this.arquetipo,
      astuto: data.astuto.present ? data.astuto.value : this.astuto,
      discreto: data.discreto.present ? data.discreto.value : this.discreto,
      persuasivo: data.persuasivo.present
          ? data.persuasivo.value
          : this.persuasivo,
      preciso: data.preciso.present ? data.preciso.value : this.preciso,
      rapido: data.rapido.present ? data.rapido.value : this.rapido,
      resoluto: data.resoluto.present ? data.resoluto.value : this.resoluto,
      vigilante: data.vigilante.present ? data.vigilante.value : this.vigilante,
      vigoroso: data.vigoroso.present ? data.vigoroso.value : this.vigoroso,
      vitalidadeAtual: data.vitalidadeAtual.present
          ? data.vitalidadeAtual.value
          : this.vitalidadeAtual,
      corrupcaoPermanente: data.corrupcaoPermanente.present
          ? data.corrupcaoPermanente.value
          : this.corrupcaoPermanente,
      corrupcaoTemporaria: data.corrupcaoTemporaria.present
          ? data.corrupcaoTemporaria.value
          : this.corrupcaoTemporaria,
      dinheiroOrtegas: data.dinheiroOrtegas.present
          ? data.dinheiroOrtegas.value
          : this.dinheiroOrtegas,
      perfilJson: data.perfilJson.present
          ? data.perfilJson.value
          : this.perfilJson,
      imagem: data.imagem.present ? data.imagem.value : this.imagem,
      estigmasJson: data.estigmasJson.present
          ? data.estigmasJson.value
          : this.estigmasJson,
      regrasJson: data.regrasJson.present
          ? data.regrasJson.value
          : this.regrasJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonagemRow(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('jogadorId: $jogadorId, ')
          ..write('nome: $nome, ')
          ..write('ocupacao: $ocupacao, ')
          ..write('raca: $raca, ')
          ..write('arquetipo: $arquetipo, ')
          ..write('astuto: $astuto, ')
          ..write('discreto: $discreto, ')
          ..write('persuasivo: $persuasivo, ')
          ..write('preciso: $preciso, ')
          ..write('rapido: $rapido, ')
          ..write('resoluto: $resoluto, ')
          ..write('vigilante: $vigilante, ')
          ..write('vigoroso: $vigoroso, ')
          ..write('vitalidadeAtual: $vitalidadeAtual, ')
          ..write('corrupcaoPermanente: $corrupcaoPermanente, ')
          ..write('corrupcaoTemporaria: $corrupcaoTemporaria, ')
          ..write('dinheiroOrtegas: $dinheiroOrtegas, ')
          ..write('perfilJson: $perfilJson, ')
          ..write('imagem: $imagem, ')
          ..write('estigmasJson: $estigmasJson, ')
          ..write('regrasJson: $regrasJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    atualizadoEm,
    excluidoEm,
    id,
    jogadorId,
    nome,
    ocupacao,
    raca,
    arquetipo,
    astuto,
    discreto,
    persuasivo,
    preciso,
    rapido,
    resoluto,
    vigilante,
    vigoroso,
    vitalidadeAtual,
    corrupcaoPermanente,
    corrupcaoTemporaria,
    dinheiroOrtegas,
    perfilJson,
    $driftBlobEquality.hash(imagem),
    estigmasJson,
    regrasJson,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonagemRow &&
          other.atualizadoEm == this.atualizadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.id == this.id &&
          other.jogadorId == this.jogadorId &&
          other.nome == this.nome &&
          other.ocupacao == this.ocupacao &&
          other.raca == this.raca &&
          other.arquetipo == this.arquetipo &&
          other.astuto == this.astuto &&
          other.discreto == this.discreto &&
          other.persuasivo == this.persuasivo &&
          other.preciso == this.preciso &&
          other.rapido == this.rapido &&
          other.resoluto == this.resoluto &&
          other.vigilante == this.vigilante &&
          other.vigoroso == this.vigoroso &&
          other.vitalidadeAtual == this.vitalidadeAtual &&
          other.corrupcaoPermanente == this.corrupcaoPermanente &&
          other.corrupcaoTemporaria == this.corrupcaoTemporaria &&
          other.dinheiroOrtegas == this.dinheiroOrtegas &&
          other.perfilJson == this.perfilJson &&
          $driftBlobEquality.equals(other.imagem, this.imagem) &&
          other.estigmasJson == this.estigmasJson &&
          other.regrasJson == this.regrasJson);
}

class PersonagensCompanion extends UpdateCompanion<PersonagemRow> {
  final Value<DateTime> atualizadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<String> id;
  final Value<String> jogadorId;
  final Value<String> nome;
  final Value<String> ocupacao;
  final Value<String> raca;
  final Value<String?> arquetipo;
  final Value<int> astuto;
  final Value<int> discreto;
  final Value<int> persuasivo;
  final Value<int> preciso;
  final Value<int> rapido;
  final Value<int> resoluto;
  final Value<int> vigilante;
  final Value<int> vigoroso;
  final Value<int> vitalidadeAtual;
  final Value<int> corrupcaoPermanente;
  final Value<int> corrupcaoTemporaria;
  final Value<int> dinheiroOrtegas;
  final Value<String> perfilJson;
  final Value<Uint8List?> imagem;
  final Value<String> estigmasJson;
  final Value<String> regrasJson;
  final Value<int> rowid;
  const PersonagensCompanion({
    this.atualizadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.id = const Value.absent(),
    this.jogadorId = const Value.absent(),
    this.nome = const Value.absent(),
    this.ocupacao = const Value.absent(),
    this.raca = const Value.absent(),
    this.arquetipo = const Value.absent(),
    this.astuto = const Value.absent(),
    this.discreto = const Value.absent(),
    this.persuasivo = const Value.absent(),
    this.preciso = const Value.absent(),
    this.rapido = const Value.absent(),
    this.resoluto = const Value.absent(),
    this.vigilante = const Value.absent(),
    this.vigoroso = const Value.absent(),
    this.vitalidadeAtual = const Value.absent(),
    this.corrupcaoPermanente = const Value.absent(),
    this.corrupcaoTemporaria = const Value.absent(),
    this.dinheiroOrtegas = const Value.absent(),
    this.perfilJson = const Value.absent(),
    this.imagem = const Value.absent(),
    this.estigmasJson = const Value.absent(),
    this.regrasJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonagensCompanion.insert({
    required DateTime atualizadoEm,
    this.excluidoEm = const Value.absent(),
    required String id,
    required String jogadorId,
    required String nome,
    this.ocupacao = const Value.absent(),
    required String raca,
    this.arquetipo = const Value.absent(),
    required int astuto,
    required int discreto,
    required int persuasivo,
    required int preciso,
    required int rapido,
    required int resoluto,
    required int vigilante,
    required int vigoroso,
    required int vitalidadeAtual,
    required int corrupcaoPermanente,
    required int corrupcaoTemporaria,
    required int dinheiroOrtegas,
    required String perfilJson,
    this.imagem = const Value.absent(),
    required String estigmasJson,
    required String regrasJson,
    this.rowid = const Value.absent(),
  }) : atualizadoEm = Value(atualizadoEm),
       id = Value(id),
       jogadorId = Value(jogadorId),
       nome = Value(nome),
       raca = Value(raca),
       astuto = Value(astuto),
       discreto = Value(discreto),
       persuasivo = Value(persuasivo),
       preciso = Value(preciso),
       rapido = Value(rapido),
       resoluto = Value(resoluto),
       vigilante = Value(vigilante),
       vigoroso = Value(vigoroso),
       vitalidadeAtual = Value(vitalidadeAtual),
       corrupcaoPermanente = Value(corrupcaoPermanente),
       corrupcaoTemporaria = Value(corrupcaoTemporaria),
       dinheiroOrtegas = Value(dinheiroOrtegas),
       perfilJson = Value(perfilJson),
       estigmasJson = Value(estigmasJson),
       regrasJson = Value(regrasJson);
  static Insertable<PersonagemRow> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<String>? id,
    Expression<String>? jogadorId,
    Expression<String>? nome,
    Expression<String>? ocupacao,
    Expression<String>? raca,
    Expression<String>? arquetipo,
    Expression<int>? astuto,
    Expression<int>? discreto,
    Expression<int>? persuasivo,
    Expression<int>? preciso,
    Expression<int>? rapido,
    Expression<int>? resoluto,
    Expression<int>? vigilante,
    Expression<int>? vigoroso,
    Expression<int>? vitalidadeAtual,
    Expression<int>? corrupcaoPermanente,
    Expression<int>? corrupcaoTemporaria,
    Expression<int>? dinheiroOrtegas,
    Expression<String>? perfilJson,
    Expression<Uint8List>? imagem,
    Expression<String>? estigmasJson,
    Expression<String>? regrasJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (id != null) 'id': id,
      if (jogadorId != null) 'jogador_id': jogadorId,
      if (nome != null) 'nome': nome,
      if (ocupacao != null) 'ocupacao': ocupacao,
      if (raca != null) 'raca': raca,
      if (arquetipo != null) 'arquetipo': arquetipo,
      if (astuto != null) 'astuto': astuto,
      if (discreto != null) 'discreto': discreto,
      if (persuasivo != null) 'persuasivo': persuasivo,
      if (preciso != null) 'preciso': preciso,
      if (rapido != null) 'rapido': rapido,
      if (resoluto != null) 'resoluto': resoluto,
      if (vigilante != null) 'vigilante': vigilante,
      if (vigoroso != null) 'vigoroso': vigoroso,
      if (vitalidadeAtual != null) 'vitalidade_atual': vitalidadeAtual,
      if (corrupcaoPermanente != null)
        'corrupcao_permanente': corrupcaoPermanente,
      if (corrupcaoTemporaria != null)
        'corrupcao_temporaria': corrupcaoTemporaria,
      if (dinheiroOrtegas != null) 'dinheiro_ortegas': dinheiroOrtegas,
      if (perfilJson != null) 'perfil_json': perfilJson,
      if (imagem != null) 'imagem': imagem,
      if (estigmasJson != null) 'estigmas_json': estigmasJson,
      if (regrasJson != null) 'regras_json': regrasJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonagensCompanion copyWith({
    Value<DateTime>? atualizadoEm,
    Value<DateTime?>? excluidoEm,
    Value<String>? id,
    Value<String>? jogadorId,
    Value<String>? nome,
    Value<String>? ocupacao,
    Value<String>? raca,
    Value<String?>? arquetipo,
    Value<int>? astuto,
    Value<int>? discreto,
    Value<int>? persuasivo,
    Value<int>? preciso,
    Value<int>? rapido,
    Value<int>? resoluto,
    Value<int>? vigilante,
    Value<int>? vigoroso,
    Value<int>? vitalidadeAtual,
    Value<int>? corrupcaoPermanente,
    Value<int>? corrupcaoTemporaria,
    Value<int>? dinheiroOrtegas,
    Value<String>? perfilJson,
    Value<Uint8List?>? imagem,
    Value<String>? estigmasJson,
    Value<String>? regrasJson,
    Value<int>? rowid,
  }) {
    return PersonagensCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      id: id ?? this.id,
      jogadorId: jogadorId ?? this.jogadorId,
      nome: nome ?? this.nome,
      ocupacao: ocupacao ?? this.ocupacao,
      raca: raca ?? this.raca,
      arquetipo: arquetipo ?? this.arquetipo,
      astuto: astuto ?? this.astuto,
      discreto: discreto ?? this.discreto,
      persuasivo: persuasivo ?? this.persuasivo,
      preciso: preciso ?? this.preciso,
      rapido: rapido ?? this.rapido,
      resoluto: resoluto ?? this.resoluto,
      vigilante: vigilante ?? this.vigilante,
      vigoroso: vigoroso ?? this.vigoroso,
      vitalidadeAtual: vitalidadeAtual ?? this.vitalidadeAtual,
      corrupcaoPermanente: corrupcaoPermanente ?? this.corrupcaoPermanente,
      corrupcaoTemporaria: corrupcaoTemporaria ?? this.corrupcaoTemporaria,
      dinheiroOrtegas: dinheiroOrtegas ?? this.dinheiroOrtegas,
      perfilJson: perfilJson ?? this.perfilJson,
      imagem: imagem ?? this.imagem,
      estigmasJson: estigmasJson ?? this.estigmasJson,
      regrasJson: regrasJson ?? this.regrasJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (jogadorId.present) {
      map['jogador_id'] = Variable<String>(jogadorId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (ocupacao.present) {
      map['ocupacao'] = Variable<String>(ocupacao.value);
    }
    if (raca.present) {
      map['raca'] = Variable<String>(raca.value);
    }
    if (arquetipo.present) {
      map['arquetipo'] = Variable<String>(arquetipo.value);
    }
    if (astuto.present) {
      map['astuto'] = Variable<int>(astuto.value);
    }
    if (discreto.present) {
      map['discreto'] = Variable<int>(discreto.value);
    }
    if (persuasivo.present) {
      map['persuasivo'] = Variable<int>(persuasivo.value);
    }
    if (preciso.present) {
      map['preciso'] = Variable<int>(preciso.value);
    }
    if (rapido.present) {
      map['rapido'] = Variable<int>(rapido.value);
    }
    if (resoluto.present) {
      map['resoluto'] = Variable<int>(resoluto.value);
    }
    if (vigilante.present) {
      map['vigilante'] = Variable<int>(vigilante.value);
    }
    if (vigoroso.present) {
      map['vigoroso'] = Variable<int>(vigoroso.value);
    }
    if (vitalidadeAtual.present) {
      map['vitalidade_atual'] = Variable<int>(vitalidadeAtual.value);
    }
    if (corrupcaoPermanente.present) {
      map['corrupcao_permanente'] = Variable<int>(corrupcaoPermanente.value);
    }
    if (corrupcaoTemporaria.present) {
      map['corrupcao_temporaria'] = Variable<int>(corrupcaoTemporaria.value);
    }
    if (dinheiroOrtegas.present) {
      map['dinheiro_ortegas'] = Variable<int>(dinheiroOrtegas.value);
    }
    if (perfilJson.present) {
      map['perfil_json'] = Variable<String>(perfilJson.value);
    }
    if (imagem.present) {
      map['imagem'] = Variable<Uint8List>(imagem.value);
    }
    if (estigmasJson.present) {
      map['estigmas_json'] = Variable<String>(estigmasJson.value);
    }
    if (regrasJson.present) {
      map['regras_json'] = Variable<String>(regrasJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonagensCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('jogadorId: $jogadorId, ')
          ..write('nome: $nome, ')
          ..write('ocupacao: $ocupacao, ')
          ..write('raca: $raca, ')
          ..write('arquetipo: $arquetipo, ')
          ..write('astuto: $astuto, ')
          ..write('discreto: $discreto, ')
          ..write('persuasivo: $persuasivo, ')
          ..write('preciso: $preciso, ')
          ..write('rapido: $rapido, ')
          ..write('resoluto: $resoluto, ')
          ..write('vigilante: $vigilante, ')
          ..write('vigoroso: $vigoroso, ')
          ..write('vitalidadeAtual: $vitalidadeAtual, ')
          ..write('corrupcaoPermanente: $corrupcaoPermanente, ')
          ..write('corrupcaoTemporaria: $corrupcaoTemporaria, ')
          ..write('dinheiroOrtegas: $dinheiroOrtegas, ')
          ..write('perfilJson: $perfilJson, ')
          ..write('imagem: $imagem, ')
          ..write('estigmasJson: $estigmasJson, ')
          ..write('regrasJson: $regrasJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $HabilidadesAprendidasTable extends HabilidadesAprendidas
    with TableInfo<$HabilidadesAprendidasTable, HabilidadeAprendidaRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HabilidadesAprendidasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personagemIdMeta = const VerificationMeta(
    'personagemId',
  );
  @override
  late final GeneratedColumn<String> personagemId = GeneratedColumn<String>(
    'personagem_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES personagens (id)',
    ),
  );
  static const VerificationMeta _habilidadeIdMeta = const VerificationMeta(
    'habilidadeId',
  );
  @override
  late final GeneratedColumn<String> habilidadeId = GeneratedColumn<String>(
    'habilidade_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nivelMeta = const VerificationMeta('nivel');
  @override
  late final GeneratedColumn<String> nivel = GeneratedColumn<String>(
    'nivel',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daRacaMeta = const VerificationMeta('daRaca');
  @override
  late final GeneratedColumn<bool> daRaca = GeneratedColumn<bool>(
    'da_raca',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("da_raca" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    personagemId,
    habilidadeId,
    nivel,
    daRaca,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'habilidades_aprendidas';
  @override
  VerificationContext validateIntegrity(
    Insertable<HabilidadeAprendidaRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('personagem_id')) {
      context.handle(
        _personagemIdMeta,
        personagemId.isAcceptableOrUnknown(
          data['personagem_id']!,
          _personagemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personagemIdMeta);
    }
    if (data.containsKey('habilidade_id')) {
      context.handle(
        _habilidadeIdMeta,
        habilidadeId.isAcceptableOrUnknown(
          data['habilidade_id']!,
          _habilidadeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_habilidadeIdMeta);
    }
    if (data.containsKey('nivel')) {
      context.handle(
        _nivelMeta,
        nivel.isAcceptableOrUnknown(data['nivel']!, _nivelMeta),
      );
    } else if (isInserting) {
      context.missing(_nivelMeta);
    }
    if (data.containsKey('da_raca')) {
      context.handle(
        _daRacaMeta,
        daRaca.isAcceptableOrUnknown(data['da_raca']!, _daRacaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personagemId, habilidadeId};
  @override
  HabilidadeAprendidaRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HabilidadeAprendidaRow(
      personagemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personagem_id'],
      )!,
      habilidadeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}habilidade_id'],
      )!,
      nivel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nivel'],
      )!,
      daRaca: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}da_raca'],
      )!,
    );
  }

  @override
  $HabilidadesAprendidasTable createAlias(String alias) {
    return $HabilidadesAprendidasTable(attachedDatabase, alias);
  }
}

class HabilidadeAprendidaRow extends DataClass
    implements Insertable<HabilidadeAprendidaRow> {
  final String personagemId;
  final String habilidadeId;
  final String nivel;

  /// Veio de graça com a raça (schema 2).
  final bool daRaca;
  const HabilidadeAprendidaRow({
    required this.personagemId,
    required this.habilidadeId,
    required this.nivel,
    required this.daRaca,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['personagem_id'] = Variable<String>(personagemId);
    map['habilidade_id'] = Variable<String>(habilidadeId);
    map['nivel'] = Variable<String>(nivel);
    map['da_raca'] = Variable<bool>(daRaca);
    return map;
  }

  HabilidadesAprendidasCompanion toCompanion(bool nullToAbsent) {
    return HabilidadesAprendidasCompanion(
      personagemId: Value(personagemId),
      habilidadeId: Value(habilidadeId),
      nivel: Value(nivel),
      daRaca: Value(daRaca),
    );
  }

  factory HabilidadeAprendidaRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HabilidadeAprendidaRow(
      personagemId: serializer.fromJson<String>(json['personagemId']),
      habilidadeId: serializer.fromJson<String>(json['habilidadeId']),
      nivel: serializer.fromJson<String>(json['nivel']),
      daRaca: serializer.fromJson<bool>(json['daRaca']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personagemId': serializer.toJson<String>(personagemId),
      'habilidadeId': serializer.toJson<String>(habilidadeId),
      'nivel': serializer.toJson<String>(nivel),
      'daRaca': serializer.toJson<bool>(daRaca),
    };
  }

  HabilidadeAprendidaRow copyWith({
    String? personagemId,
    String? habilidadeId,
    String? nivel,
    bool? daRaca,
  }) => HabilidadeAprendidaRow(
    personagemId: personagemId ?? this.personagemId,
    habilidadeId: habilidadeId ?? this.habilidadeId,
    nivel: nivel ?? this.nivel,
    daRaca: daRaca ?? this.daRaca,
  );
  HabilidadeAprendidaRow copyWithCompanion(
    HabilidadesAprendidasCompanion data,
  ) {
    return HabilidadeAprendidaRow(
      personagemId: data.personagemId.present
          ? data.personagemId.value
          : this.personagemId,
      habilidadeId: data.habilidadeId.present
          ? data.habilidadeId.value
          : this.habilidadeId,
      nivel: data.nivel.present ? data.nivel.value : this.nivel,
      daRaca: data.daRaca.present ? data.daRaca.value : this.daRaca,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HabilidadeAprendidaRow(')
          ..write('personagemId: $personagemId, ')
          ..write('habilidadeId: $habilidadeId, ')
          ..write('nivel: $nivel, ')
          ..write('daRaca: $daRaca')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(personagemId, habilidadeId, nivel, daRaca);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HabilidadeAprendidaRow &&
          other.personagemId == this.personagemId &&
          other.habilidadeId == this.habilidadeId &&
          other.nivel == this.nivel &&
          other.daRaca == this.daRaca);
}

class HabilidadesAprendidasCompanion
    extends UpdateCompanion<HabilidadeAprendidaRow> {
  final Value<String> personagemId;
  final Value<String> habilidadeId;
  final Value<String> nivel;
  final Value<bool> daRaca;
  final Value<int> rowid;
  const HabilidadesAprendidasCompanion({
    this.personagemId = const Value.absent(),
    this.habilidadeId = const Value.absent(),
    this.nivel = const Value.absent(),
    this.daRaca = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HabilidadesAprendidasCompanion.insert({
    required String personagemId,
    required String habilidadeId,
    required String nivel,
    this.daRaca = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : personagemId = Value(personagemId),
       habilidadeId = Value(habilidadeId),
       nivel = Value(nivel);
  static Insertable<HabilidadeAprendidaRow> custom({
    Expression<String>? personagemId,
    Expression<String>? habilidadeId,
    Expression<String>? nivel,
    Expression<bool>? daRaca,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personagemId != null) 'personagem_id': personagemId,
      if (habilidadeId != null) 'habilidade_id': habilidadeId,
      if (nivel != null) 'nivel': nivel,
      if (daRaca != null) 'da_raca': daRaca,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HabilidadesAprendidasCompanion copyWith({
    Value<String>? personagemId,
    Value<String>? habilidadeId,
    Value<String>? nivel,
    Value<bool>? daRaca,
    Value<int>? rowid,
  }) {
    return HabilidadesAprendidasCompanion(
      personagemId: personagemId ?? this.personagemId,
      habilidadeId: habilidadeId ?? this.habilidadeId,
      nivel: nivel ?? this.nivel,
      daRaca: daRaca ?? this.daRaca,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personagemId.present) {
      map['personagem_id'] = Variable<String>(personagemId.value);
    }
    if (habilidadeId.present) {
      map['habilidade_id'] = Variable<String>(habilidadeId.value);
    }
    if (nivel.present) {
      map['nivel'] = Variable<String>(nivel.value);
    }
    if (daRaca.present) {
      map['da_raca'] = Variable<bool>(daRaca.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HabilidadesAprendidasCompanion(')
          ..write('personagemId: $personagemId, ')
          ..write('habilidadeId: $habilidadeId, ')
          ..write('nivel: $nivel, ')
          ..write('daRaca: $daRaca, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItensDoInventarioTable extends ItensDoInventario
    with TableInfo<$ItensDoInventarioTable, ItemDoInventarioRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensDoInventarioTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personagemIdMeta = const VerificationMeta(
    'personagemId',
  );
  @override
  late final GeneratedColumn<String> personagemId = GeneratedColumn<String>(
    'personagem_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES personagens (id)',
    ),
  );
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantidadeMeta = const VerificationMeta(
    'quantidade',
  );
  @override
  late final GeneratedColumn<int> quantidade = GeneratedColumn<int>(
    'quantidade',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _equipadoMeta = const VerificationMeta(
    'equipado',
  );
  @override
  late final GeneratedColumn<bool> equipado = GeneratedColumn<bool>(
    'equipado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("equipado" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personagemId,
    itemId,
    quantidade,
    equipado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_do_inventario';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemDoInventarioRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('personagem_id')) {
      context.handle(
        _personagemIdMeta,
        personagemId.isAcceptableOrUnknown(
          data['personagem_id']!,
          _personagemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personagemIdMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('quantidade')) {
      context.handle(
        _quantidadeMeta,
        quantidade.isAcceptableOrUnknown(data['quantidade']!, _quantidadeMeta),
      );
    } else if (isInserting) {
      context.missing(_quantidadeMeta);
    }
    if (data.containsKey('equipado')) {
      context.handle(
        _equipadoMeta,
        equipado.isAcceptableOrUnknown(data['equipado']!, _equipadoMeta),
      );
    } else if (isInserting) {
      context.missing(_equipadoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemDoInventarioRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemDoInventarioRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personagemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personagem_id'],
      )!,
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      quantidade: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantidade'],
      )!,
      equipado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}equipado'],
      )!,
    );
  }

  @override
  $ItensDoInventarioTable createAlias(String alias) {
    return $ItensDoInventarioTable(attachedDatabase, alias);
  }
}

class ItemDoInventarioRow extends DataClass
    implements Insertable<ItemDoInventarioRow> {
  final String id;
  final String personagemId;
  final String itemId;
  final int quantidade;
  final bool equipado;
  const ItemDoInventarioRow({
    required this.id,
    required this.personagemId,
    required this.itemId,
    required this.quantidade,
    required this.equipado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['personagem_id'] = Variable<String>(personagemId);
    map['item_id'] = Variable<String>(itemId);
    map['quantidade'] = Variable<int>(quantidade);
    map['equipado'] = Variable<bool>(equipado);
    return map;
  }

  ItensDoInventarioCompanion toCompanion(bool nullToAbsent) {
    return ItensDoInventarioCompanion(
      id: Value(id),
      personagemId: Value(personagemId),
      itemId: Value(itemId),
      quantidade: Value(quantidade),
      equipado: Value(equipado),
    );
  }

  factory ItemDoInventarioRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemDoInventarioRow(
      id: serializer.fromJson<String>(json['id']),
      personagemId: serializer.fromJson<String>(json['personagemId']),
      itemId: serializer.fromJson<String>(json['itemId']),
      quantidade: serializer.fromJson<int>(json['quantidade']),
      equipado: serializer.fromJson<bool>(json['equipado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personagemId': serializer.toJson<String>(personagemId),
      'itemId': serializer.toJson<String>(itemId),
      'quantidade': serializer.toJson<int>(quantidade),
      'equipado': serializer.toJson<bool>(equipado),
    };
  }

  ItemDoInventarioRow copyWith({
    String? id,
    String? personagemId,
    String? itemId,
    int? quantidade,
    bool? equipado,
  }) => ItemDoInventarioRow(
    id: id ?? this.id,
    personagemId: personagemId ?? this.personagemId,
    itemId: itemId ?? this.itemId,
    quantidade: quantidade ?? this.quantidade,
    equipado: equipado ?? this.equipado,
  );
  ItemDoInventarioRow copyWithCompanion(ItensDoInventarioCompanion data) {
    return ItemDoInventarioRow(
      id: data.id.present ? data.id.value : this.id,
      personagemId: data.personagemId.present
          ? data.personagemId.value
          : this.personagemId,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      quantidade: data.quantidade.present
          ? data.quantidade.value
          : this.quantidade,
      equipado: data.equipado.present ? data.equipado.value : this.equipado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemDoInventarioRow(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('itemId: $itemId, ')
          ..write('quantidade: $quantidade, ')
          ..write('equipado: $equipado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personagemId, itemId, quantidade, equipado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemDoInventarioRow &&
          other.id == this.id &&
          other.personagemId == this.personagemId &&
          other.itemId == this.itemId &&
          other.quantidade == this.quantidade &&
          other.equipado == this.equipado);
}

class ItensDoInventarioCompanion extends UpdateCompanion<ItemDoInventarioRow> {
  final Value<String> id;
  final Value<String> personagemId;
  final Value<String> itemId;
  final Value<int> quantidade;
  final Value<bool> equipado;
  final Value<int> rowid;
  const ItensDoInventarioCompanion({
    this.id = const Value.absent(),
    this.personagemId = const Value.absent(),
    this.itemId = const Value.absent(),
    this.quantidade = const Value.absent(),
    this.equipado = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItensDoInventarioCompanion.insert({
    required String id,
    required String personagemId,
    required String itemId,
    required int quantidade,
    required bool equipado,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personagemId = Value(personagemId),
       itemId = Value(itemId),
       quantidade = Value(quantidade),
       equipado = Value(equipado);
  static Insertable<ItemDoInventarioRow> custom({
    Expression<String>? id,
    Expression<String>? personagemId,
    Expression<String>? itemId,
    Expression<int>? quantidade,
    Expression<bool>? equipado,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personagemId != null) 'personagem_id': personagemId,
      if (itemId != null) 'item_id': itemId,
      if (quantidade != null) 'quantidade': quantidade,
      if (equipado != null) 'equipado': equipado,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItensDoInventarioCompanion copyWith({
    Value<String>? id,
    Value<String>? personagemId,
    Value<String>? itemId,
    Value<int>? quantidade,
    Value<bool>? equipado,
    Value<int>? rowid,
  }) {
    return ItensDoInventarioCompanion(
      id: id ?? this.id,
      personagemId: personagemId ?? this.personagemId,
      itemId: itemId ?? this.itemId,
      quantidade: quantidade ?? this.quantidade,
      equipado: equipado ?? this.equipado,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personagemId.present) {
      map['personagem_id'] = Variable<String>(personagemId.value);
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (quantidade.present) {
      map['quantidade'] = Variable<int>(quantidade.value);
    }
    if (equipado.present) {
      map['equipado'] = Variable<bool>(equipado.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensDoInventarioCompanion(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('itemId: $itemId, ')
          ..write('quantidade: $quantidade, ')
          ..write('equipado: $equipado, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtefatosDoPersonagemTable extends ArtefatosDoPersonagem
    with TableInfo<$ArtefatosDoPersonagemTable, ArtefatoDoPersonagemRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtefatosDoPersonagemTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personagemIdMeta = const VerificationMeta(
    'personagemId',
  );
  @override
  late final GeneratedColumn<String> personagemId = GeneratedColumn<String>(
    'personagem_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES personagens (id)',
    ),
  );
  static const VerificationMeta _artefatoIdMeta = const VerificationMeta(
    'artefatoId',
  );
  @override
  late final GeneratedColumn<String> artefatoId = GeneratedColumn<String>(
    'artefato_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vinculoMeta = const VerificationMeta(
    'vinculo',
  );
  @override
  late final GeneratedColumn<String> vinculo = GeneratedColumn<String>(
    'vinculo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, personagemId, artefatoId, vinculo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artefatos_do_personagem';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtefatoDoPersonagemRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('personagem_id')) {
      context.handle(
        _personagemIdMeta,
        personagemId.isAcceptableOrUnknown(
          data['personagem_id']!,
          _personagemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personagemIdMeta);
    }
    if (data.containsKey('artefato_id')) {
      context.handle(
        _artefatoIdMeta,
        artefatoId.isAcceptableOrUnknown(data['artefato_id']!, _artefatoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_artefatoIdMeta);
    }
    if (data.containsKey('vinculo')) {
      context.handle(
        _vinculoMeta,
        vinculo.isAcceptableOrUnknown(data['vinculo']!, _vinculoMeta),
      );
    } else if (isInserting) {
      context.missing(_vinculoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArtefatoDoPersonagemRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtefatoDoPersonagemRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      personagemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personagem_id'],
      )!,
      artefatoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artefato_id'],
      )!,
      vinculo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vinculo'],
      )!,
    );
  }

  @override
  $ArtefatosDoPersonagemTable createAlias(String alias) {
    return $ArtefatosDoPersonagemTable(attachedDatabase, alias);
  }
}

class ArtefatoDoPersonagemRow extends DataClass
    implements Insertable<ArtefatoDoPersonagemRow> {
  final String id;
  final String personagemId;
  final String artefatoId;
  final String vinculo;
  const ArtefatoDoPersonagemRow({
    required this.id,
    required this.personagemId,
    required this.artefatoId,
    required this.vinculo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['personagem_id'] = Variable<String>(personagemId);
    map['artefato_id'] = Variable<String>(artefatoId);
    map['vinculo'] = Variable<String>(vinculo);
    return map;
  }

  ArtefatosDoPersonagemCompanion toCompanion(bool nullToAbsent) {
    return ArtefatosDoPersonagemCompanion(
      id: Value(id),
      personagemId: Value(personagemId),
      artefatoId: Value(artefatoId),
      vinculo: Value(vinculo),
    );
  }

  factory ArtefatoDoPersonagemRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtefatoDoPersonagemRow(
      id: serializer.fromJson<String>(json['id']),
      personagemId: serializer.fromJson<String>(json['personagemId']),
      artefatoId: serializer.fromJson<String>(json['artefatoId']),
      vinculo: serializer.fromJson<String>(json['vinculo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'personagemId': serializer.toJson<String>(personagemId),
      'artefatoId': serializer.toJson<String>(artefatoId),
      'vinculo': serializer.toJson<String>(vinculo),
    };
  }

  ArtefatoDoPersonagemRow copyWith({
    String? id,
    String? personagemId,
    String? artefatoId,
    String? vinculo,
  }) => ArtefatoDoPersonagemRow(
    id: id ?? this.id,
    personagemId: personagemId ?? this.personagemId,
    artefatoId: artefatoId ?? this.artefatoId,
    vinculo: vinculo ?? this.vinculo,
  );
  ArtefatoDoPersonagemRow copyWithCompanion(
    ArtefatosDoPersonagemCompanion data,
  ) {
    return ArtefatoDoPersonagemRow(
      id: data.id.present ? data.id.value : this.id,
      personagemId: data.personagemId.present
          ? data.personagemId.value
          : this.personagemId,
      artefatoId: data.artefatoId.present
          ? data.artefatoId.value
          : this.artefatoId,
      vinculo: data.vinculo.present ? data.vinculo.value : this.vinculo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtefatoDoPersonagemRow(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('artefatoId: $artefatoId, ')
          ..write('vinculo: $vinculo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, personagemId, artefatoId, vinculo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtefatoDoPersonagemRow &&
          other.id == this.id &&
          other.personagemId == this.personagemId &&
          other.artefatoId == this.artefatoId &&
          other.vinculo == this.vinculo);
}

class ArtefatosDoPersonagemCompanion
    extends UpdateCompanion<ArtefatoDoPersonagemRow> {
  final Value<String> id;
  final Value<String> personagemId;
  final Value<String> artefatoId;
  final Value<String> vinculo;
  final Value<int> rowid;
  const ArtefatosDoPersonagemCompanion({
    this.id = const Value.absent(),
    this.personagemId = const Value.absent(),
    this.artefatoId = const Value.absent(),
    this.vinculo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtefatosDoPersonagemCompanion.insert({
    required String id,
    required String personagemId,
    required String artefatoId,
    required String vinculo,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       personagemId = Value(personagemId),
       artefatoId = Value(artefatoId),
       vinculo = Value(vinculo);
  static Insertable<ArtefatoDoPersonagemRow> custom({
    Expression<String>? id,
    Expression<String>? personagemId,
    Expression<String>? artefatoId,
    Expression<String>? vinculo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personagemId != null) 'personagem_id': personagemId,
      if (artefatoId != null) 'artefato_id': artefatoId,
      if (vinculo != null) 'vinculo': vinculo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtefatosDoPersonagemCompanion copyWith({
    Value<String>? id,
    Value<String>? personagemId,
    Value<String>? artefatoId,
    Value<String>? vinculo,
    Value<int>? rowid,
  }) {
    return ArtefatosDoPersonagemCompanion(
      id: id ?? this.id,
      personagemId: personagemId ?? this.personagemId,
      artefatoId: artefatoId ?? this.artefatoId,
      vinculo: vinculo ?? this.vinculo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (personagemId.present) {
      map['personagem_id'] = Variable<String>(personagemId.value);
    }
    if (artefatoId.present) {
      map['artefato_id'] = Variable<String>(artefatoId.value);
    }
    if (vinculo.present) {
      map['vinculo'] = Variable<String>(vinculo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtefatosDoPersonagemCompanion(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('artefatoId: $artefatoId, ')
          ..write('vinculo: $vinculo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LancamentosXpTable extends LancamentosXp
    with TableInfo<$LancamentosXpTable, LancamentoXpRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LancamentosXpTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _personagemIdMeta = const VerificationMeta(
    'personagemId',
  );
  @override
  late final GeneratedColumn<String> personagemId = GeneratedColumn<String>(
    'personagem_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES personagens (id)',
    ),
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descricaoMeta = const VerificationMeta(
    'descricao',
  );
  @override
  late final GeneratedColumn<String> descricao = GeneratedColumn<String>(
    'descricao',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<int> valor = GeneratedColumn<int>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataMeta = const VerificationMeta('data');
  @override
  late final GeneratedColumn<DateTime> data = GeneratedColumn<DateTime>(
    'data',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    personagemId,
    ordem,
    descricao,
    valor,
    data,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lancamentos_xp';
  @override
  VerificationContext validateIntegrity(
    Insertable<LancamentoXpRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('personagem_id')) {
      context.handle(
        _personagemIdMeta,
        personagemId.isAcceptableOrUnknown(
          data['personagem_id']!,
          _personagemIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_personagemIdMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    } else if (isInserting) {
      context.missing(_ordemMeta);
    }
    if (data.containsKey('descricao')) {
      context.handle(
        _descricaoMeta,
        descricao.isAcceptableOrUnknown(data['descricao']!, _descricaoMeta),
      );
    } else if (isInserting) {
      context.missing(_descricaoMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    if (data.containsKey('data')) {
      context.handle(
        _dataMeta,
        this.data.isAcceptableOrUnknown(data['data']!, _dataMeta),
      );
    } else if (isInserting) {
      context.missing(_dataMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LancamentoXpRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LancamentoXpRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      personagemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}personagem_id'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
      descricao: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descricao'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valor'],
      )!,
      data: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}data'],
      )!,
    );
  }

  @override
  $LancamentosXpTable createAlias(String alias) {
    return $LancamentosXpTable(attachedDatabase, alias);
  }
}

class LancamentoXpRow extends DataClass implements Insertable<LancamentoXpRow> {
  final int id;
  final String personagemId;
  final int ordem;
  final String descricao;
  final int valor;
  final DateTime data;
  const LancamentoXpRow({
    required this.id,
    required this.personagemId,
    required this.ordem,
    required this.descricao,
    required this.valor,
    required this.data,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['personagem_id'] = Variable<String>(personagemId);
    map['ordem'] = Variable<int>(ordem);
    map['descricao'] = Variable<String>(descricao);
    map['valor'] = Variable<int>(valor);
    map['data'] = Variable<DateTime>(data);
    return map;
  }

  LancamentosXpCompanion toCompanion(bool nullToAbsent) {
    return LancamentosXpCompanion(
      id: Value(id),
      personagemId: Value(personagemId),
      ordem: Value(ordem),
      descricao: Value(descricao),
      valor: Value(valor),
      data: Value(data),
    );
  }

  factory LancamentoXpRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LancamentoXpRow(
      id: serializer.fromJson<int>(json['id']),
      personagemId: serializer.fromJson<String>(json['personagemId']),
      ordem: serializer.fromJson<int>(json['ordem']),
      descricao: serializer.fromJson<String>(json['descricao']),
      valor: serializer.fromJson<int>(json['valor']),
      data: serializer.fromJson<DateTime>(json['data']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'personagemId': serializer.toJson<String>(personagemId),
      'ordem': serializer.toJson<int>(ordem),
      'descricao': serializer.toJson<String>(descricao),
      'valor': serializer.toJson<int>(valor),
      'data': serializer.toJson<DateTime>(data),
    };
  }

  LancamentoXpRow copyWith({
    int? id,
    String? personagemId,
    int? ordem,
    String? descricao,
    int? valor,
    DateTime? data,
  }) => LancamentoXpRow(
    id: id ?? this.id,
    personagemId: personagemId ?? this.personagemId,
    ordem: ordem ?? this.ordem,
    descricao: descricao ?? this.descricao,
    valor: valor ?? this.valor,
    data: data ?? this.data,
  );
  LancamentoXpRow copyWithCompanion(LancamentosXpCompanion data) {
    return LancamentoXpRow(
      id: data.id.present ? data.id.value : this.id,
      personagemId: data.personagemId.present
          ? data.personagemId.value
          : this.personagemId,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
      descricao: data.descricao.present ? data.descricao.value : this.descricao,
      valor: data.valor.present ? data.valor.value : this.valor,
      data: data.data.present ? data.data.value : this.data,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LancamentoXpRow(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('ordem: $ordem, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, personagemId, ordem, descricao, valor, data);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LancamentoXpRow &&
          other.id == this.id &&
          other.personagemId == this.personagemId &&
          other.ordem == this.ordem &&
          other.descricao == this.descricao &&
          other.valor == this.valor &&
          other.data == this.data);
}

class LancamentosXpCompanion extends UpdateCompanion<LancamentoXpRow> {
  final Value<int> id;
  final Value<String> personagemId;
  final Value<int> ordem;
  final Value<String> descricao;
  final Value<int> valor;
  final Value<DateTime> data;
  const LancamentosXpCompanion({
    this.id = const Value.absent(),
    this.personagemId = const Value.absent(),
    this.ordem = const Value.absent(),
    this.descricao = const Value.absent(),
    this.valor = const Value.absent(),
    this.data = const Value.absent(),
  });
  LancamentosXpCompanion.insert({
    this.id = const Value.absent(),
    required String personagemId,
    required int ordem,
    required String descricao,
    required int valor,
    required DateTime data,
  }) : personagemId = Value(personagemId),
       ordem = Value(ordem),
       descricao = Value(descricao),
       valor = Value(valor),
       data = Value(data);
  static Insertable<LancamentoXpRow> custom({
    Expression<int>? id,
    Expression<String>? personagemId,
    Expression<int>? ordem,
    Expression<String>? descricao,
    Expression<int>? valor,
    Expression<DateTime>? data,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (personagemId != null) 'personagem_id': personagemId,
      if (ordem != null) 'ordem': ordem,
      if (descricao != null) 'descricao': descricao,
      if (valor != null) 'valor': valor,
      if (data != null) 'data': data,
    });
  }

  LancamentosXpCompanion copyWith({
    Value<int>? id,
    Value<String>? personagemId,
    Value<int>? ordem,
    Value<String>? descricao,
    Value<int>? valor,
    Value<DateTime>? data,
  }) {
    return LancamentosXpCompanion(
      id: id ?? this.id,
      personagemId: personagemId ?? this.personagemId,
      ordem: ordem ?? this.ordem,
      descricao: descricao ?? this.descricao,
      valor: valor ?? this.valor,
      data: data ?? this.data,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (personagemId.present) {
      map['personagem_id'] = Variable<String>(personagemId.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (descricao.present) {
      map['descricao'] = Variable<String>(descricao.value);
    }
    if (valor.present) {
      map['valor'] = Variable<int>(valor.value);
    }
    if (data.present) {
      map['data'] = Variable<DateTime>(data.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LancamentosXpCompanion(')
          ..write('id: $id, ')
          ..write('personagemId: $personagemId, ')
          ..write('ordem: $ordem, ')
          ..write('descricao: $descricao, ')
          ..write('valor: $valor, ')
          ..write('data: $data')
          ..write(')'))
        .toString();
  }
}

class $ItensPersonalizadosTable extends ItensPersonalizados
    with TableInfo<$ItensPersonalizadosTable, ItemPersonalizadoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensPersonalizadosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [atualizadoEm, excluidoEm, id, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_personalizados';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemPersonalizadoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemPersonalizadoRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemPersonalizadoRow(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $ItensPersonalizadosTable createAlias(String alias) {
    return $ItensPersonalizadosTable(attachedDatabase, alias);
  }
}

class ItemPersonalizadoRow extends DataClass
    implements Insertable<ItemPersonalizadoRow> {
  final DateTime atualizadoEm;
  final DateTime? excluidoEm;
  final String id;
  final String json;
  const ItemPersonalizadoRow({
    required this.atualizadoEm,
    this.excluidoEm,
    required this.id,
    required this.json,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  ItensPersonalizadosCompanion toCompanion(bool nullToAbsent) {
    return ItensPersonalizadosCompanion(
      atualizadoEm: Value(atualizadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      id: Value(id),
      json: Value(json),
    );
  }

  factory ItemPersonalizadoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemPersonalizadoRow(
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
    };
  }

  ItemPersonalizadoRow copyWith({
    DateTime? atualizadoEm,
    Value<DateTime?> excluidoEm = const Value.absent(),
    String? id,
    String? json,
  }) => ItemPersonalizadoRow(
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    id: id ?? this.id,
    json: json ?? this.json,
  );
  ItemPersonalizadoRow copyWithCompanion(ItensPersonalizadosCompanion data) {
    return ItemPersonalizadoRow(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemPersonalizadoRow(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(atualizadoEm, excluidoEm, id, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemPersonalizadoRow &&
          other.atualizadoEm == this.atualizadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.id == this.id &&
          other.json == this.json);
}

class ItensPersonalizadosCompanion
    extends UpdateCompanion<ItemPersonalizadoRow> {
  final Value<DateTime> atualizadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<String> id;
  final Value<String> json;
  final Value<int> rowid;
  const ItensPersonalizadosCompanion({
    this.atualizadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItensPersonalizadosCompanion.insert({
    required DateTime atualizadoEm,
    this.excluidoEm = const Value.absent(),
    required String id,
    required String json,
    this.rowid = const Value.absent(),
  }) : atualizadoEm = Value(atualizadoEm),
       id = Value(id),
       json = Value(json);
  static Insertable<ItemPersonalizadoRow> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<String>? id,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItensPersonalizadosCompanion copyWith({
    Value<DateTime>? atualizadoEm,
    Value<DateTime?>? excluidoEm,
    Value<String>? id,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return ItensPersonalizadosCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      id: id ?? this.id,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensPersonalizadosCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ArtefatosPersonalizadosTable extends ArtefatosPersonalizados
    with TableInfo<$ArtefatosPersonalizadosTable, ArtefatoPersonalizadoRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ArtefatosPersonalizadosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _excluidoEmMeta = const VerificationMeta(
    'excluidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> excluidoEm = GeneratedColumn<DateTime>(
    'excluido_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _jsonMeta = const VerificationMeta('json');
  @override
  late final GeneratedColumn<String> json = GeneratedColumn<String>(
    'json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [atualizadoEm, excluidoEm, id, json];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'artefatos_personalizados';
  @override
  VerificationContext validateIntegrity(
    Insertable<ArtefatoPersonalizadoRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_atualizadoEmMeta);
    }
    if (data.containsKey('excluido_em')) {
      context.handle(
        _excluidoEmMeta,
        excluidoEm.isAcceptableOrUnknown(data['excluido_em']!, _excluidoEmMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('json')) {
      context.handle(
        _jsonMeta,
        json.isAcceptableOrUnknown(data['json']!, _jsonMeta),
      );
    } else if (isInserting) {
      context.missing(_jsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ArtefatoPersonalizadoRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ArtefatoPersonalizadoRow(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      )!,
      excluidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}excluido_em'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}json'],
      )!,
    );
  }

  @override
  $ArtefatosPersonalizadosTable createAlias(String alias) {
    return $ArtefatosPersonalizadosTable(attachedDatabase, alias);
  }
}

class ArtefatoPersonalizadoRow extends DataClass
    implements Insertable<ArtefatoPersonalizadoRow> {
  final DateTime atualizadoEm;
  final DateTime? excluidoEm;
  final String id;
  final String json;
  const ArtefatoPersonalizadoRow({
    required this.atualizadoEm,
    this.excluidoEm,
    required this.id,
    required this.json,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    if (!nullToAbsent || excluidoEm != null) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm);
    }
    map['id'] = Variable<String>(id);
    map['json'] = Variable<String>(json);
    return map;
  }

  ArtefatosPersonalizadosCompanion toCompanion(bool nullToAbsent) {
    return ArtefatosPersonalizadosCompanion(
      atualizadoEm: Value(atualizadoEm),
      excluidoEm: excluidoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(excluidoEm),
      id: Value(id),
      json: Value(json),
    );
  }

  factory ArtefatoPersonalizadoRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ArtefatoPersonalizadoRow(
      atualizadoEm: serializer.fromJson<DateTime>(json['atualizadoEm']),
      excluidoEm: serializer.fromJson<DateTime?>(json['excluidoEm']),
      id: serializer.fromJson<String>(json['id']),
      json: serializer.fromJson<String>(json['json']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime>(atualizadoEm),
      'excluidoEm': serializer.toJson<DateTime?>(excluidoEm),
      'id': serializer.toJson<String>(id),
      'json': serializer.toJson<String>(json),
    };
  }

  ArtefatoPersonalizadoRow copyWith({
    DateTime? atualizadoEm,
    Value<DateTime?> excluidoEm = const Value.absent(),
    String? id,
    String? json,
  }) => ArtefatoPersonalizadoRow(
    atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    excluidoEm: excluidoEm.present ? excluidoEm.value : this.excluidoEm,
    id: id ?? this.id,
    json: json ?? this.json,
  );
  ArtefatoPersonalizadoRow copyWithCompanion(
    ArtefatosPersonalizadosCompanion data,
  ) {
    return ArtefatoPersonalizadoRow(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      excluidoEm: data.excluidoEm.present
          ? data.excluidoEm.value
          : this.excluidoEm,
      id: data.id.present ? data.id.value : this.id,
      json: data.json.present ? data.json.value : this.json,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ArtefatoPersonalizadoRow(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('json: $json')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(atualizadoEm, excluidoEm, id, json);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ArtefatoPersonalizadoRow &&
          other.atualizadoEm == this.atualizadoEm &&
          other.excluidoEm == this.excluidoEm &&
          other.id == this.id &&
          other.json == this.json);
}

class ArtefatosPersonalizadosCompanion
    extends UpdateCompanion<ArtefatoPersonalizadoRow> {
  final Value<DateTime> atualizadoEm;
  final Value<DateTime?> excluidoEm;
  final Value<String> id;
  final Value<String> json;
  final Value<int> rowid;
  const ArtefatosPersonalizadosCompanion({
    this.atualizadoEm = const Value.absent(),
    this.excluidoEm = const Value.absent(),
    this.id = const Value.absent(),
    this.json = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ArtefatosPersonalizadosCompanion.insert({
    required DateTime atualizadoEm,
    this.excluidoEm = const Value.absent(),
    required String id,
    required String json,
    this.rowid = const Value.absent(),
  }) : atualizadoEm = Value(atualizadoEm),
       id = Value(id),
       json = Value(json);
  static Insertable<ArtefatoPersonalizadoRow> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? excluidoEm,
    Expression<String>? id,
    Expression<String>? json,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (excluidoEm != null) 'excluido_em': excluidoEm,
      if (id != null) 'id': id,
      if (json != null) 'json': json,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ArtefatosPersonalizadosCompanion copyWith({
    Value<DateTime>? atualizadoEm,
    Value<DateTime?>? excluidoEm,
    Value<String>? id,
    Value<String>? json,
    Value<int>? rowid,
  }) {
    return ArtefatosPersonalizadosCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      excluidoEm: excluidoEm ?? this.excluidoEm,
      id: id ?? this.id,
      json: json ?? this.json,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (excluidoEm.present) {
      map['excluido_em'] = Variable<DateTime>(excluidoEm.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (json.present) {
      map['json'] = Variable<String>(json.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ArtefatosPersonalizadosCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('excluidoEm: $excluidoEm, ')
          ..write('id: $id, ')
          ..write('json: $json, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $JogadoresTable jogadores = $JogadoresTable(this);
  late final $PersonagensTable personagens = $PersonagensTable(this);
  late final $HabilidadesAprendidasTable habilidadesAprendidas =
      $HabilidadesAprendidasTable(this);
  late final $ItensDoInventarioTable itensDoInventario =
      $ItensDoInventarioTable(this);
  late final $ArtefatosDoPersonagemTable artefatosDoPersonagem =
      $ArtefatosDoPersonagemTable(this);
  late final $LancamentosXpTable lancamentosXp = $LancamentosXpTable(this);
  late final $ItensPersonalizadosTable itensPersonalizados =
      $ItensPersonalizadosTable(this);
  late final $ArtefatosPersonalizadosTable artefatosPersonalizados =
      $ArtefatosPersonalizadosTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    jogadores,
    personagens,
    habilidadesAprendidas,
    itensDoInventario,
    artefatosDoPersonagem,
    lancamentosXp,
    itensPersonalizados,
    artefatosPersonalizados,
  ];
}

typedef $$JogadoresTableCreateCompanionBuilder =
    JogadoresCompanion Function({
      required DateTime atualizadoEm,
      Value<DateTime?> excluidoEm,
      required String id,
      required String nome,
      Value<int> rowid,
    });
typedef $$JogadoresTableUpdateCompanionBuilder =
    JogadoresCompanion Function({
      Value<DateTime> atualizadoEm,
      Value<DateTime?> excluidoEm,
      Value<String> id,
      Value<String> nome,
      Value<int> rowid,
    });

class $$JogadoresTableFilterComposer
    extends Composer<_$AppDatabase, $JogadoresTable> {
  $$JogadoresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JogadoresTableOrderingComposer
    extends Composer<_$AppDatabase, $JogadoresTable> {
  $$JogadoresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JogadoresTableAnnotationComposer
    extends Composer<_$AppDatabase, $JogadoresTable> {
  $$JogadoresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);
}

class $$JogadoresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JogadoresTable,
          JogadorRow,
          $$JogadoresTableFilterComposer,
          $$JogadoresTableOrderingComposer,
          $$JogadoresTableAnnotationComposer,
          $$JogadoresTableCreateCompanionBuilder,
          $$JogadoresTableUpdateCompanionBuilder,
          (
            JogadorRow,
            BaseReferences<_$AppDatabase, $JogadoresTable, JogadorRow>,
          ),
          JogadorRow,
          PrefetchHooks Function()
        > {
  $$JogadoresTableTableManager(_$AppDatabase db, $JogadoresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JogadoresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JogadoresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JogadoresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JogadoresCompanion(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                nome: nome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime atualizadoEm,
                Value<DateTime?> excluidoEm = const Value.absent(),
                required String id,
                required String nome,
                Value<int> rowid = const Value.absent(),
              }) => JogadoresCompanion.insert(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                nome: nome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JogadoresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JogadoresTable,
      JogadorRow,
      $$JogadoresTableFilterComposer,
      $$JogadoresTableOrderingComposer,
      $$JogadoresTableAnnotationComposer,
      $$JogadoresTableCreateCompanionBuilder,
      $$JogadoresTableUpdateCompanionBuilder,
      (JogadorRow, BaseReferences<_$AppDatabase, $JogadoresTable, JogadorRow>),
      JogadorRow,
      PrefetchHooks Function()
    >;
typedef $$PersonagensTableCreateCompanionBuilder =
    PersonagensCompanion Function({
      required DateTime atualizadoEm,
      Value<DateTime?> excluidoEm,
      required String id,
      required String jogadorId,
      required String nome,
      Value<String> ocupacao,
      required String raca,
      Value<String?> arquetipo,
      required int astuto,
      required int discreto,
      required int persuasivo,
      required int preciso,
      required int rapido,
      required int resoluto,
      required int vigilante,
      required int vigoroso,
      required int vitalidadeAtual,
      required int corrupcaoPermanente,
      required int corrupcaoTemporaria,
      required int dinheiroOrtegas,
      required String perfilJson,
      Value<Uint8List?> imagem,
      required String estigmasJson,
      required String regrasJson,
      Value<int> rowid,
    });
typedef $$PersonagensTableUpdateCompanionBuilder =
    PersonagensCompanion Function({
      Value<DateTime> atualizadoEm,
      Value<DateTime?> excluidoEm,
      Value<String> id,
      Value<String> jogadorId,
      Value<String> nome,
      Value<String> ocupacao,
      Value<String> raca,
      Value<String?> arquetipo,
      Value<int> astuto,
      Value<int> discreto,
      Value<int> persuasivo,
      Value<int> preciso,
      Value<int> rapido,
      Value<int> resoluto,
      Value<int> vigilante,
      Value<int> vigoroso,
      Value<int> vitalidadeAtual,
      Value<int> corrupcaoPermanente,
      Value<int> corrupcaoTemporaria,
      Value<int> dinheiroOrtegas,
      Value<String> perfilJson,
      Value<Uint8List?> imagem,
      Value<String> estigmasJson,
      Value<String> regrasJson,
      Value<int> rowid,
    });

final class $$PersonagensTableReferences
    extends BaseReferences<_$AppDatabase, $PersonagensTable, PersonagemRow> {
  $$PersonagensTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $HabilidadesAprendidasTable,
    List<HabilidadeAprendidaRow>
  >
  _habilidadesAprendidasRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.habilidadesAprendidas,
        aliasName: 'personagens__id__habilidades_aprendidas__personagem_id',
      );

  $$HabilidadesAprendidasTableProcessedTableManager
  get habilidadesAprendidasRefs {
    final manager = $$HabilidadesAprendidasTableTableManager(
      $_db,
      $_db.habilidadesAprendidas,
    ).filter((f) => f.personagemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _habilidadesAprendidasRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItensDoInventarioTable, List<ItemDoInventarioRow>>
  _itensDoInventarioRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.itensDoInventario,
        aliasName: 'personagens__id__itens_do_inventario__personagem_id',
      );

  $$ItensDoInventarioTableProcessedTableManager get itensDoInventarioRefs {
    final manager = $$ItensDoInventarioTableTableManager(
      $_db,
      $_db.itensDoInventario,
    ).filter((f) => f.personagemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _itensDoInventarioRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ArtefatosDoPersonagemTable,
    List<ArtefatoDoPersonagemRow>
  >
  _artefatosDoPersonagemRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.artefatosDoPersonagem,
        aliasName: 'personagens__id__artefatos_do_personagem__personagem_id',
      );

  $$ArtefatosDoPersonagemTableProcessedTableManager
  get artefatosDoPersonagemRefs {
    final manager = $$ArtefatosDoPersonagemTableTableManager(
      $_db,
      $_db.artefatosDoPersonagem,
    ).filter((f) => f.personagemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _artefatosDoPersonagemRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LancamentosXpTable, List<LancamentoXpRow>>
  _lancamentosXpRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lancamentosXp,
    aliasName: 'personagens__id__lancamentos_xp__personagem_id',
  );

  $$LancamentosXpTableProcessedTableManager get lancamentosXpRefs {
    final manager = $$LancamentosXpTableTableManager(
      $_db,
      $_db.lancamentosXp,
    ).filter((f) => f.personagemId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_lancamentosXpRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PersonagensTableFilterComposer
    extends Composer<_$AppDatabase, $PersonagensTable> {
  $$PersonagensTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get jogadorId => $composableBuilder(
    column: $table.jogadorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ocupacao => $composableBuilder(
    column: $table.ocupacao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raca => $composableBuilder(
    column: $table.raca,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arquetipo => $composableBuilder(
    column: $table.arquetipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get astuto => $composableBuilder(
    column: $table.astuto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get discreto => $composableBuilder(
    column: $table.discreto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get persuasivo => $composableBuilder(
    column: $table.persuasivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preciso => $composableBuilder(
    column: $table.preciso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rapido => $composableBuilder(
    column: $table.rapido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resoluto => $composableBuilder(
    column: $table.resoluto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vigilante => $composableBuilder(
    column: $table.vigilante,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vigoroso => $composableBuilder(
    column: $table.vigoroso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vitalidadeAtual => $composableBuilder(
    column: $table.vitalidadeAtual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get corrupcaoPermanente => $composableBuilder(
    column: $table.corrupcaoPermanente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get corrupcaoTemporaria => $composableBuilder(
    column: $table.corrupcaoTemporaria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dinheiroOrtegas => $composableBuilder(
    column: $table.dinheiroOrtegas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get perfilJson => $composableBuilder(
    column: $table.perfilJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get imagem => $composableBuilder(
    column: $table.imagem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estigmasJson => $composableBuilder(
    column: $table.estigmasJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get regrasJson => $composableBuilder(
    column: $table.regrasJson,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> habilidadesAprendidasRefs(
    Expression<bool> Function($$HabilidadesAprendidasTableFilterComposer f) f,
  ) {
    final $$HabilidadesAprendidasTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.habilidadesAprendidas,
          getReferencedColumn: (t) => t.personagemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HabilidadesAprendidasTableFilterComposer(
                $db: $db,
                $table: $db.habilidadesAprendidas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> itensDoInventarioRefs(
    Expression<bool> Function($$ItensDoInventarioTableFilterComposer f) f,
  ) {
    final $$ItensDoInventarioTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensDoInventario,
      getReferencedColumn: (t) => t.personagemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensDoInventarioTableFilterComposer(
            $db: $db,
            $table: $db.itensDoInventario,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> artefatosDoPersonagemRefs(
    Expression<bool> Function($$ArtefatosDoPersonagemTableFilterComposer f) f,
  ) {
    final $$ArtefatosDoPersonagemTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.artefatosDoPersonagem,
          getReferencedColumn: (t) => t.personagemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ArtefatosDoPersonagemTableFilterComposer(
                $db: $db,
                $table: $db.artefatosDoPersonagem,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> lancamentosXpRefs(
    Expression<bool> Function($$LancamentosXpTableFilterComposer f) f,
  ) {
    final $$LancamentosXpTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentosXp,
      getReferencedColumn: (t) => t.personagemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosXpTableFilterComposer(
            $db: $db,
            $table: $db.lancamentosXp,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonagensTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonagensTable> {
  $$PersonagensTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get jogadorId => $composableBuilder(
    column: $table.jogadorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ocupacao => $composableBuilder(
    column: $table.ocupacao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raca => $composableBuilder(
    column: $table.raca,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arquetipo => $composableBuilder(
    column: $table.arquetipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get astuto => $composableBuilder(
    column: $table.astuto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get discreto => $composableBuilder(
    column: $table.discreto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get persuasivo => $composableBuilder(
    column: $table.persuasivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preciso => $composableBuilder(
    column: $table.preciso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rapido => $composableBuilder(
    column: $table.rapido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resoluto => $composableBuilder(
    column: $table.resoluto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vigilante => $composableBuilder(
    column: $table.vigilante,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vigoroso => $composableBuilder(
    column: $table.vigoroso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vitalidadeAtual => $composableBuilder(
    column: $table.vitalidadeAtual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get corrupcaoPermanente => $composableBuilder(
    column: $table.corrupcaoPermanente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get corrupcaoTemporaria => $composableBuilder(
    column: $table.corrupcaoTemporaria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dinheiroOrtegas => $composableBuilder(
    column: $table.dinheiroOrtegas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get perfilJson => $composableBuilder(
    column: $table.perfilJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get imagem => $composableBuilder(
    column: $table.imagem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estigmasJson => $composableBuilder(
    column: $table.estigmasJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get regrasJson => $composableBuilder(
    column: $table.regrasJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonagensTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonagensTable> {
  $$PersonagensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get jogadorId =>
      $composableBuilder(column: $table.jogadorId, builder: (column) => column);

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get ocupacao =>
      $composableBuilder(column: $table.ocupacao, builder: (column) => column);

  GeneratedColumn<String> get raca =>
      $composableBuilder(column: $table.raca, builder: (column) => column);

  GeneratedColumn<String> get arquetipo =>
      $composableBuilder(column: $table.arquetipo, builder: (column) => column);

  GeneratedColumn<int> get astuto =>
      $composableBuilder(column: $table.astuto, builder: (column) => column);

  GeneratedColumn<int> get discreto =>
      $composableBuilder(column: $table.discreto, builder: (column) => column);

  GeneratedColumn<int> get persuasivo => $composableBuilder(
    column: $table.persuasivo,
    builder: (column) => column,
  );

  GeneratedColumn<int> get preciso =>
      $composableBuilder(column: $table.preciso, builder: (column) => column);

  GeneratedColumn<int> get rapido =>
      $composableBuilder(column: $table.rapido, builder: (column) => column);

  GeneratedColumn<int> get resoluto =>
      $composableBuilder(column: $table.resoluto, builder: (column) => column);

  GeneratedColumn<int> get vigilante =>
      $composableBuilder(column: $table.vigilante, builder: (column) => column);

  GeneratedColumn<int> get vigoroso =>
      $composableBuilder(column: $table.vigoroso, builder: (column) => column);

  GeneratedColumn<int> get vitalidadeAtual => $composableBuilder(
    column: $table.vitalidadeAtual,
    builder: (column) => column,
  );

  GeneratedColumn<int> get corrupcaoPermanente => $composableBuilder(
    column: $table.corrupcaoPermanente,
    builder: (column) => column,
  );

  GeneratedColumn<int> get corrupcaoTemporaria => $composableBuilder(
    column: $table.corrupcaoTemporaria,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dinheiroOrtegas => $composableBuilder(
    column: $table.dinheiroOrtegas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get perfilJson => $composableBuilder(
    column: $table.perfilJson,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get imagem =>
      $composableBuilder(column: $table.imagem, builder: (column) => column);

  GeneratedColumn<String> get estigmasJson => $composableBuilder(
    column: $table.estigmasJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get regrasJson => $composableBuilder(
    column: $table.regrasJson,
    builder: (column) => column,
  );

  Expression<T> habilidadesAprendidasRefs<T extends Object>(
    Expression<T> Function($$HabilidadesAprendidasTableAnnotationComposer a) f,
  ) {
    final $$HabilidadesAprendidasTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.habilidadesAprendidas,
          getReferencedColumn: (t) => t.personagemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$HabilidadesAprendidasTableAnnotationComposer(
                $db: $db,
                $table: $db.habilidadesAprendidas,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> itensDoInventarioRefs<T extends Object>(
    Expression<T> Function($$ItensDoInventarioTableAnnotationComposer a) f,
  ) {
    final $$ItensDoInventarioTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.itensDoInventario,
          getReferencedColumn: (t) => t.personagemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ItensDoInventarioTableAnnotationComposer(
                $db: $db,
                $table: $db.itensDoInventario,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> artefatosDoPersonagemRefs<T extends Object>(
    Expression<T> Function($$ArtefatosDoPersonagemTableAnnotationComposer a) f,
  ) {
    final $$ArtefatosDoPersonagemTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.artefatosDoPersonagem,
          getReferencedColumn: (t) => t.personagemId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ArtefatosDoPersonagemTableAnnotationComposer(
                $db: $db,
                $table: $db.artefatosDoPersonagem,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> lancamentosXpRefs<T extends Object>(
    Expression<T> Function($$LancamentosXpTableAnnotationComposer a) f,
  ) {
    final $$LancamentosXpTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lancamentosXp,
      getReferencedColumn: (t) => t.personagemId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LancamentosXpTableAnnotationComposer(
            $db: $db,
            $table: $db.lancamentosXp,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonagensTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonagensTable,
          PersonagemRow,
          $$PersonagensTableFilterComposer,
          $$PersonagensTableOrderingComposer,
          $$PersonagensTableAnnotationComposer,
          $$PersonagensTableCreateCompanionBuilder,
          $$PersonagensTableUpdateCompanionBuilder,
          (PersonagemRow, $$PersonagensTableReferences),
          PersonagemRow,
          PrefetchHooks Function({
            bool habilidadesAprendidasRefs,
            bool itensDoInventarioRefs,
            bool artefatosDoPersonagemRefs,
            bool lancamentosXpRefs,
          })
        > {
  $$PersonagensTableTableManager(_$AppDatabase db, $PersonagensTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonagensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonagensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonagensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> jogadorId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String> ocupacao = const Value.absent(),
                Value<String> raca = const Value.absent(),
                Value<String?> arquetipo = const Value.absent(),
                Value<int> astuto = const Value.absent(),
                Value<int> discreto = const Value.absent(),
                Value<int> persuasivo = const Value.absent(),
                Value<int> preciso = const Value.absent(),
                Value<int> rapido = const Value.absent(),
                Value<int> resoluto = const Value.absent(),
                Value<int> vigilante = const Value.absent(),
                Value<int> vigoroso = const Value.absent(),
                Value<int> vitalidadeAtual = const Value.absent(),
                Value<int> corrupcaoPermanente = const Value.absent(),
                Value<int> corrupcaoTemporaria = const Value.absent(),
                Value<int> dinheiroOrtegas = const Value.absent(),
                Value<String> perfilJson = const Value.absent(),
                Value<Uint8List?> imagem = const Value.absent(),
                Value<String> estigmasJson = const Value.absent(),
                Value<String> regrasJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonagensCompanion(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                jogadorId: jogadorId,
                nome: nome,
                ocupacao: ocupacao,
                raca: raca,
                arquetipo: arquetipo,
                astuto: astuto,
                discreto: discreto,
                persuasivo: persuasivo,
                preciso: preciso,
                rapido: rapido,
                resoluto: resoluto,
                vigilante: vigilante,
                vigoroso: vigoroso,
                vitalidadeAtual: vitalidadeAtual,
                corrupcaoPermanente: corrupcaoPermanente,
                corrupcaoTemporaria: corrupcaoTemporaria,
                dinheiroOrtegas: dinheiroOrtegas,
                perfilJson: perfilJson,
                imagem: imagem,
                estigmasJson: estigmasJson,
                regrasJson: regrasJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime atualizadoEm,
                Value<DateTime?> excluidoEm = const Value.absent(),
                required String id,
                required String jogadorId,
                required String nome,
                Value<String> ocupacao = const Value.absent(),
                required String raca,
                Value<String?> arquetipo = const Value.absent(),
                required int astuto,
                required int discreto,
                required int persuasivo,
                required int preciso,
                required int rapido,
                required int resoluto,
                required int vigilante,
                required int vigoroso,
                required int vitalidadeAtual,
                required int corrupcaoPermanente,
                required int corrupcaoTemporaria,
                required int dinheiroOrtegas,
                required String perfilJson,
                Value<Uint8List?> imagem = const Value.absent(),
                required String estigmasJson,
                required String regrasJson,
                Value<int> rowid = const Value.absent(),
              }) => PersonagensCompanion.insert(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                jogadorId: jogadorId,
                nome: nome,
                ocupacao: ocupacao,
                raca: raca,
                arquetipo: arquetipo,
                astuto: astuto,
                discreto: discreto,
                persuasivo: persuasivo,
                preciso: preciso,
                rapido: rapido,
                resoluto: resoluto,
                vigilante: vigilante,
                vigoroso: vigoroso,
                vitalidadeAtual: vitalidadeAtual,
                corrupcaoPermanente: corrupcaoPermanente,
                corrupcaoTemporaria: corrupcaoTemporaria,
                dinheiroOrtegas: dinheiroOrtegas,
                perfilJson: perfilJson,
                imagem: imagem,
                estigmasJson: estigmasJson,
                regrasJson: regrasJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PersonagensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                habilidadesAprendidasRefs = false,
                itensDoInventarioRefs = false,
                artefatosDoPersonagemRefs = false,
                lancamentosXpRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (habilidadesAprendidasRefs) db.habilidadesAprendidas,
                    if (itensDoInventarioRefs) db.itensDoInventario,
                    if (artefatosDoPersonagemRefs) db.artefatosDoPersonagem,
                    if (lancamentosXpRefs) db.lancamentosXp,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (habilidadesAprendidasRefs)
                        await $_getPrefetchedData<
                          PersonagemRow,
                          $PersonagensTable,
                          HabilidadeAprendidaRow
                        >(
                          currentTable: table,
                          referencedTable: $$PersonagensTableReferences
                              ._habilidadesAprendidasRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonagensTableReferences(
                                db,
                                table,
                                p0,
                              ).habilidadesAprendidasRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personagemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (itensDoInventarioRefs)
                        await $_getPrefetchedData<
                          PersonagemRow,
                          $PersonagensTable,
                          ItemDoInventarioRow
                        >(
                          currentTable: table,
                          referencedTable: $$PersonagensTableReferences
                              ._itensDoInventarioRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonagensTableReferences(
                                db,
                                table,
                                p0,
                              ).itensDoInventarioRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personagemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (artefatosDoPersonagemRefs)
                        await $_getPrefetchedData<
                          PersonagemRow,
                          $PersonagensTable,
                          ArtefatoDoPersonagemRow
                        >(
                          currentTable: table,
                          referencedTable: $$PersonagensTableReferences
                              ._artefatosDoPersonagemRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonagensTableReferences(
                                db,
                                table,
                                p0,
                              ).artefatosDoPersonagemRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personagemId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (lancamentosXpRefs)
                        await $_getPrefetchedData<
                          PersonagemRow,
                          $PersonagensTable,
                          LancamentoXpRow
                        >(
                          currentTable: table,
                          referencedTable: $$PersonagensTableReferences
                              ._lancamentosXpRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PersonagensTableReferences(
                                db,
                                table,
                                p0,
                              ).lancamentosXpRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personagemId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PersonagensTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonagensTable,
      PersonagemRow,
      $$PersonagensTableFilterComposer,
      $$PersonagensTableOrderingComposer,
      $$PersonagensTableAnnotationComposer,
      $$PersonagensTableCreateCompanionBuilder,
      $$PersonagensTableUpdateCompanionBuilder,
      (PersonagemRow, $$PersonagensTableReferences),
      PersonagemRow,
      PrefetchHooks Function({
        bool habilidadesAprendidasRefs,
        bool itensDoInventarioRefs,
        bool artefatosDoPersonagemRefs,
        bool lancamentosXpRefs,
      })
    >;
typedef $$HabilidadesAprendidasTableCreateCompanionBuilder =
    HabilidadesAprendidasCompanion Function({
      required String personagemId,
      required String habilidadeId,
      required String nivel,
      Value<bool> daRaca,
      Value<int> rowid,
    });
typedef $$HabilidadesAprendidasTableUpdateCompanionBuilder =
    HabilidadesAprendidasCompanion Function({
      Value<String> personagemId,
      Value<String> habilidadeId,
      Value<String> nivel,
      Value<bool> daRaca,
      Value<int> rowid,
    });

final class $$HabilidadesAprendidasTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $HabilidadesAprendidasTable,
          HabilidadeAprendidaRow
        > {
  $$HabilidadesAprendidasTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PersonagensTable _personagemIdTable(_$AppDatabase db) => db
      .personagens
      .createAlias('habilidades_aprendidas__personagem_id__personagens__id');

  $$PersonagensTableProcessedTableManager get personagemId {
    final $_column = $_itemColumn<String>('personagem_id')!;

    final manager = $$PersonagensTableTableManager(
      $_db,
      $_db.personagens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personagemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$HabilidadesAprendidasTableFilterComposer
    extends Composer<_$AppDatabase, $HabilidadesAprendidasTable> {
  $$HabilidadesAprendidasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get habilidadeId => $composableBuilder(
    column: $table.habilidadeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nivel => $composableBuilder(
    column: $table.nivel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get daRaca => $composableBuilder(
    column: $table.daRaca,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonagensTableFilterComposer get personagemId {
    final $$PersonagensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableFilterComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabilidadesAprendidasTableOrderingComposer
    extends Composer<_$AppDatabase, $HabilidadesAprendidasTable> {
  $$HabilidadesAprendidasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get habilidadeId => $composableBuilder(
    column: $table.habilidadeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nivel => $composableBuilder(
    column: $table.nivel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get daRaca => $composableBuilder(
    column: $table.daRaca,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonagensTableOrderingComposer get personagemId {
    final $$PersonagensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableOrderingComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabilidadesAprendidasTableAnnotationComposer
    extends Composer<_$AppDatabase, $HabilidadesAprendidasTable> {
  $$HabilidadesAprendidasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get habilidadeId => $composableBuilder(
    column: $table.habilidadeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nivel =>
      $composableBuilder(column: $table.nivel, builder: (column) => column);

  GeneratedColumn<bool> get daRaca =>
      $composableBuilder(column: $table.daRaca, builder: (column) => column);

  $$PersonagensTableAnnotationComposer get personagemId {
    final $$PersonagensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableAnnotationComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$HabilidadesAprendidasTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $HabilidadesAprendidasTable,
          HabilidadeAprendidaRow,
          $$HabilidadesAprendidasTableFilterComposer,
          $$HabilidadesAprendidasTableOrderingComposer,
          $$HabilidadesAprendidasTableAnnotationComposer,
          $$HabilidadesAprendidasTableCreateCompanionBuilder,
          $$HabilidadesAprendidasTableUpdateCompanionBuilder,
          (HabilidadeAprendidaRow, $$HabilidadesAprendidasTableReferences),
          HabilidadeAprendidaRow,
          PrefetchHooks Function({bool personagemId})
        > {
  $$HabilidadesAprendidasTableTableManager(
    _$AppDatabase db,
    $HabilidadesAprendidasTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HabilidadesAprendidasTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$HabilidadesAprendidasTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$HabilidadesAprendidasTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> personagemId = const Value.absent(),
                Value<String> habilidadeId = const Value.absent(),
                Value<String> nivel = const Value.absent(),
                Value<bool> daRaca = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabilidadesAprendidasCompanion(
                personagemId: personagemId,
                habilidadeId: habilidadeId,
                nivel: nivel,
                daRaca: daRaca,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personagemId,
                required String habilidadeId,
                required String nivel,
                Value<bool> daRaca = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HabilidadesAprendidasCompanion.insert(
                personagemId: personagemId,
                habilidadeId: habilidadeId,
                nivel: nivel,
                daRaca: daRaca,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$HabilidadesAprendidasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personagemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personagemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personagemId,
                                referencedTable:
                                    $$HabilidadesAprendidasTableReferences
                                        ._personagemIdTable(db),
                                referencedColumn:
                                    $$HabilidadesAprendidasTableReferences
                                        ._personagemIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$HabilidadesAprendidasTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $HabilidadesAprendidasTable,
      HabilidadeAprendidaRow,
      $$HabilidadesAprendidasTableFilterComposer,
      $$HabilidadesAprendidasTableOrderingComposer,
      $$HabilidadesAprendidasTableAnnotationComposer,
      $$HabilidadesAprendidasTableCreateCompanionBuilder,
      $$HabilidadesAprendidasTableUpdateCompanionBuilder,
      (HabilidadeAprendidaRow, $$HabilidadesAprendidasTableReferences),
      HabilidadeAprendidaRow,
      PrefetchHooks Function({bool personagemId})
    >;
typedef $$ItensDoInventarioTableCreateCompanionBuilder =
    ItensDoInventarioCompanion Function({
      required String id,
      required String personagemId,
      required String itemId,
      required int quantidade,
      required bool equipado,
      Value<int> rowid,
    });
typedef $$ItensDoInventarioTableUpdateCompanionBuilder =
    ItensDoInventarioCompanion Function({
      Value<String> id,
      Value<String> personagemId,
      Value<String> itemId,
      Value<int> quantidade,
      Value<bool> equipado,
      Value<int> rowid,
    });

final class $$ItensDoInventarioTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ItensDoInventarioTable,
          ItemDoInventarioRow
        > {
  $$ItensDoInventarioTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PersonagensTable _personagemIdTable(_$AppDatabase db) => db
      .personagens
      .createAlias('itens_do_inventario__personagem_id__personagens__id');

  $$PersonagensTableProcessedTableManager get personagemId {
    final $_column = $_itemColumn<String>('personagem_id')!;

    final manager = $$PersonagensTableTableManager(
      $_db,
      $_db.personagens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personagemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensDoInventarioTableFilterComposer
    extends Composer<_$AppDatabase, $ItensDoInventarioTable> {
  $$ItensDoInventarioTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get equipado => $composableBuilder(
    column: $table.equipado,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonagensTableFilterComposer get personagemId {
    final $$PersonagensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableFilterComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDoInventarioTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensDoInventarioTable> {
  $$ItensDoInventarioTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get equipado => $composableBuilder(
    column: $table.equipado,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonagensTableOrderingComposer get personagemId {
    final $$PersonagensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableOrderingComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDoInventarioTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensDoInventarioTable> {
  $$ItensDoInventarioTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get quantidade => $composableBuilder(
    column: $table.quantidade,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get equipado =>
      $composableBuilder(column: $table.equipado, builder: (column) => column);

  $$PersonagensTableAnnotationComposer get personagemId {
    final $$PersonagensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableAnnotationComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDoInventarioTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensDoInventarioTable,
          ItemDoInventarioRow,
          $$ItensDoInventarioTableFilterComposer,
          $$ItensDoInventarioTableOrderingComposer,
          $$ItensDoInventarioTableAnnotationComposer,
          $$ItensDoInventarioTableCreateCompanionBuilder,
          $$ItensDoInventarioTableUpdateCompanionBuilder,
          (ItemDoInventarioRow, $$ItensDoInventarioTableReferences),
          ItemDoInventarioRow,
          PrefetchHooks Function({bool personagemId})
        > {
  $$ItensDoInventarioTableTableManager(
    _$AppDatabase db,
    $ItensDoInventarioTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensDoInventarioTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensDoInventarioTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItensDoInventarioTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personagemId = const Value.absent(),
                Value<String> itemId = const Value.absent(),
                Value<int> quantidade = const Value.absent(),
                Value<bool> equipado = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItensDoInventarioCompanion(
                id: id,
                personagemId: personagemId,
                itemId: itemId,
                quantidade: quantidade,
                equipado: equipado,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personagemId,
                required String itemId,
                required int quantidade,
                required bool equipado,
                Value<int> rowid = const Value.absent(),
              }) => ItensDoInventarioCompanion.insert(
                id: id,
                personagemId: personagemId,
                itemId: itemId,
                quantidade: quantidade,
                equipado: equipado,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ItensDoInventarioTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personagemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personagemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personagemId,
                                referencedTable:
                                    $$ItensDoInventarioTableReferences
                                        ._personagemIdTable(db),
                                referencedColumn:
                                    $$ItensDoInventarioTableReferences
                                        ._personagemIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ItensDoInventarioTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensDoInventarioTable,
      ItemDoInventarioRow,
      $$ItensDoInventarioTableFilterComposer,
      $$ItensDoInventarioTableOrderingComposer,
      $$ItensDoInventarioTableAnnotationComposer,
      $$ItensDoInventarioTableCreateCompanionBuilder,
      $$ItensDoInventarioTableUpdateCompanionBuilder,
      (ItemDoInventarioRow, $$ItensDoInventarioTableReferences),
      ItemDoInventarioRow,
      PrefetchHooks Function({bool personagemId})
    >;
typedef $$ArtefatosDoPersonagemTableCreateCompanionBuilder =
    ArtefatosDoPersonagemCompanion Function({
      required String id,
      required String personagemId,
      required String artefatoId,
      required String vinculo,
      Value<int> rowid,
    });
typedef $$ArtefatosDoPersonagemTableUpdateCompanionBuilder =
    ArtefatosDoPersonagemCompanion Function({
      Value<String> id,
      Value<String> personagemId,
      Value<String> artefatoId,
      Value<String> vinculo,
      Value<int> rowid,
    });

final class $$ArtefatosDoPersonagemTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ArtefatosDoPersonagemTable,
          ArtefatoDoPersonagemRow
        > {
  $$ArtefatosDoPersonagemTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PersonagensTable _personagemIdTable(_$AppDatabase db) => db
      .personagens
      .createAlias('artefatos_do_personagem__personagem_id__personagens__id');

  $$PersonagensTableProcessedTableManager get personagemId {
    final $_column = $_itemColumn<String>('personagem_id')!;

    final manager = $$PersonagensTableTableManager(
      $_db,
      $_db.personagens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personagemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ArtefatosDoPersonagemTableFilterComposer
    extends Composer<_$AppDatabase, $ArtefatosDoPersonagemTable> {
  $$ArtefatosDoPersonagemTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artefatoId => $composableBuilder(
    column: $table.artefatoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vinculo => $composableBuilder(
    column: $table.vinculo,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonagensTableFilterComposer get personagemId {
    final $$PersonagensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableFilterComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtefatosDoPersonagemTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtefatosDoPersonagemTable> {
  $$ArtefatosDoPersonagemTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artefatoId => $composableBuilder(
    column: $table.artefatoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vinculo => $composableBuilder(
    column: $table.vinculo,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonagensTableOrderingComposer get personagemId {
    final $$PersonagensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableOrderingComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtefatosDoPersonagemTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtefatosDoPersonagemTable> {
  $$ArtefatosDoPersonagemTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get artefatoId => $composableBuilder(
    column: $table.artefatoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get vinculo =>
      $composableBuilder(column: $table.vinculo, builder: (column) => column);

  $$PersonagensTableAnnotationComposer get personagemId {
    final $$PersonagensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableAnnotationComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ArtefatosDoPersonagemTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtefatosDoPersonagemTable,
          ArtefatoDoPersonagemRow,
          $$ArtefatosDoPersonagemTableFilterComposer,
          $$ArtefatosDoPersonagemTableOrderingComposer,
          $$ArtefatosDoPersonagemTableAnnotationComposer,
          $$ArtefatosDoPersonagemTableCreateCompanionBuilder,
          $$ArtefatosDoPersonagemTableUpdateCompanionBuilder,
          (ArtefatoDoPersonagemRow, $$ArtefatosDoPersonagemTableReferences),
          ArtefatoDoPersonagemRow,
          PrefetchHooks Function({bool personagemId})
        > {
  $$ArtefatosDoPersonagemTableTableManager(
    _$AppDatabase db,
    $ArtefatosDoPersonagemTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtefatosDoPersonagemTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ArtefatosDoPersonagemTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ArtefatosDoPersonagemTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> personagemId = const Value.absent(),
                Value<String> artefatoId = const Value.absent(),
                Value<String> vinculo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtefatosDoPersonagemCompanion(
                id: id,
                personagemId: personagemId,
                artefatoId: artefatoId,
                vinculo: vinculo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String personagemId,
                required String artefatoId,
                required String vinculo,
                Value<int> rowid = const Value.absent(),
              }) => ArtefatosDoPersonagemCompanion.insert(
                id: id,
                personagemId: personagemId,
                artefatoId: artefatoId,
                vinculo: vinculo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ArtefatosDoPersonagemTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personagemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personagemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personagemId,
                                referencedTable:
                                    $$ArtefatosDoPersonagemTableReferences
                                        ._personagemIdTable(db),
                                referencedColumn:
                                    $$ArtefatosDoPersonagemTableReferences
                                        ._personagemIdTable(db)
                                        .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ArtefatosDoPersonagemTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtefatosDoPersonagemTable,
      ArtefatoDoPersonagemRow,
      $$ArtefatosDoPersonagemTableFilterComposer,
      $$ArtefatosDoPersonagemTableOrderingComposer,
      $$ArtefatosDoPersonagemTableAnnotationComposer,
      $$ArtefatosDoPersonagemTableCreateCompanionBuilder,
      $$ArtefatosDoPersonagemTableUpdateCompanionBuilder,
      (ArtefatoDoPersonagemRow, $$ArtefatosDoPersonagemTableReferences),
      ArtefatoDoPersonagemRow,
      PrefetchHooks Function({bool personagemId})
    >;
typedef $$LancamentosXpTableCreateCompanionBuilder =
    LancamentosXpCompanion Function({
      Value<int> id,
      required String personagemId,
      required int ordem,
      required String descricao,
      required int valor,
      required DateTime data,
    });
typedef $$LancamentosXpTableUpdateCompanionBuilder =
    LancamentosXpCompanion Function({
      Value<int> id,
      Value<String> personagemId,
      Value<int> ordem,
      Value<String> descricao,
      Value<int> valor,
      Value<DateTime> data,
    });

final class $$LancamentosXpTableReferences
    extends
        BaseReferences<_$AppDatabase, $LancamentosXpTable, LancamentoXpRow> {
  $$LancamentosXpTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PersonagensTable _personagemIdTable(_$AppDatabase db) => db
      .personagens
      .createAlias('lancamentos_xp__personagem_id__personagens__id');

  $$PersonagensTableProcessedTableManager get personagemId {
    final $_column = $_itemColumn<String>('personagem_id')!;

    final manager = $$PersonagensTableTableManager(
      $_db,
      $_db.personagens,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personagemIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LancamentosXpTableFilterComposer
    extends Composer<_$AppDatabase, $LancamentosXpTable> {
  $$LancamentosXpTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonagensTableFilterComposer get personagemId {
    final $$PersonagensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableFilterComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosXpTableOrderingComposer
    extends Composer<_$AppDatabase, $LancamentosXpTable> {
  $$LancamentosXpTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descricao => $composableBuilder(
    column: $table.descricao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get data => $composableBuilder(
    column: $table.data,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonagensTableOrderingComposer get personagemId {
    final $$PersonagensTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableOrderingComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosXpTableAnnotationComposer
    extends Composer<_$AppDatabase, $LancamentosXpTable> {
  $$LancamentosXpTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  GeneratedColumn<String> get descricao =>
      $composableBuilder(column: $table.descricao, builder: (column) => column);

  GeneratedColumn<int> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get data =>
      $composableBuilder(column: $table.data, builder: (column) => column);

  $$PersonagensTableAnnotationComposer get personagemId {
    final $$PersonagensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personagemId,
      referencedTable: $db.personagens,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonagensTableAnnotationComposer(
            $db: $db,
            $table: $db.personagens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LancamentosXpTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LancamentosXpTable,
          LancamentoXpRow,
          $$LancamentosXpTableFilterComposer,
          $$LancamentosXpTableOrderingComposer,
          $$LancamentosXpTableAnnotationComposer,
          $$LancamentosXpTableCreateCompanionBuilder,
          $$LancamentosXpTableUpdateCompanionBuilder,
          (LancamentoXpRow, $$LancamentosXpTableReferences),
          LancamentoXpRow,
          PrefetchHooks Function({bool personagemId})
        > {
  $$LancamentosXpTableTableManager(_$AppDatabase db, $LancamentosXpTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LancamentosXpTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LancamentosXpTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LancamentosXpTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> personagemId = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<String> descricao = const Value.absent(),
                Value<int> valor = const Value.absent(),
                Value<DateTime> data = const Value.absent(),
              }) => LancamentosXpCompanion(
                id: id,
                personagemId: personagemId,
                ordem: ordem,
                descricao: descricao,
                valor: valor,
                data: data,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String personagemId,
                required int ordem,
                required String descricao,
                required int valor,
                required DateTime data,
              }) => LancamentosXpCompanion.insert(
                id: id,
                personagemId: personagemId,
                ordem: ordem,
                descricao: descricao,
                valor: valor,
                data: data,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$LancamentosXpTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personagemId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personagemId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.personagemId,
                                referencedTable: $$LancamentosXpTableReferences
                                    ._personagemIdTable(db),
                                referencedColumn: $$LancamentosXpTableReferences
                                    ._personagemIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LancamentosXpTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LancamentosXpTable,
      LancamentoXpRow,
      $$LancamentosXpTableFilterComposer,
      $$LancamentosXpTableOrderingComposer,
      $$LancamentosXpTableAnnotationComposer,
      $$LancamentosXpTableCreateCompanionBuilder,
      $$LancamentosXpTableUpdateCompanionBuilder,
      (LancamentoXpRow, $$LancamentosXpTableReferences),
      LancamentoXpRow,
      PrefetchHooks Function({bool personagemId})
    >;
typedef $$ItensPersonalizadosTableCreateCompanionBuilder =
    ItensPersonalizadosCompanion Function({
      required DateTime atualizadoEm,
      Value<DateTime?> excluidoEm,
      required String id,
      required String json,
      Value<int> rowid,
    });
typedef $$ItensPersonalizadosTableUpdateCompanionBuilder =
    ItensPersonalizadosCompanion Function({
      Value<DateTime> atualizadoEm,
      Value<DateTime?> excluidoEm,
      Value<String> id,
      Value<String> json,
      Value<int> rowid,
    });

class $$ItensPersonalizadosTableFilterComposer
    extends Composer<_$AppDatabase, $ItensPersonalizadosTable> {
  $$ItensPersonalizadosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItensPersonalizadosTableOrderingComposer
    extends Composer<_$AppDatabase, $ItensPersonalizadosTable> {
  $$ItensPersonalizadosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItensPersonalizadosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItensPersonalizadosTable> {
  $$ItensPersonalizadosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$ItensPersonalizadosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItensPersonalizadosTable,
          ItemPersonalizadoRow,
          $$ItensPersonalizadosTableFilterComposer,
          $$ItensPersonalizadosTableOrderingComposer,
          $$ItensPersonalizadosTableAnnotationComposer,
          $$ItensPersonalizadosTableCreateCompanionBuilder,
          $$ItensPersonalizadosTableUpdateCompanionBuilder,
          (
            ItemPersonalizadoRow,
            BaseReferences<
              _$AppDatabase,
              $ItensPersonalizadosTable,
              ItemPersonalizadoRow
            >,
          ),
          ItemPersonalizadoRow,
          PrefetchHooks Function()
        > {
  $$ItensPersonalizadosTableTableManager(
    _$AppDatabase db,
    $ItensPersonalizadosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensPersonalizadosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensPersonalizadosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ItensPersonalizadosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItensPersonalizadosCompanion(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                json: json,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime atualizadoEm,
                Value<DateTime?> excluidoEm = const Value.absent(),
                required String id,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => ItensPersonalizadosCompanion.insert(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItensPersonalizadosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItensPersonalizadosTable,
      ItemPersonalizadoRow,
      $$ItensPersonalizadosTableFilterComposer,
      $$ItensPersonalizadosTableOrderingComposer,
      $$ItensPersonalizadosTableAnnotationComposer,
      $$ItensPersonalizadosTableCreateCompanionBuilder,
      $$ItensPersonalizadosTableUpdateCompanionBuilder,
      (
        ItemPersonalizadoRow,
        BaseReferences<
          _$AppDatabase,
          $ItensPersonalizadosTable,
          ItemPersonalizadoRow
        >,
      ),
      ItemPersonalizadoRow,
      PrefetchHooks Function()
    >;
typedef $$ArtefatosPersonalizadosTableCreateCompanionBuilder =
    ArtefatosPersonalizadosCompanion Function({
      required DateTime atualizadoEm,
      Value<DateTime?> excluidoEm,
      required String id,
      required String json,
      Value<int> rowid,
    });
typedef $$ArtefatosPersonalizadosTableUpdateCompanionBuilder =
    ArtefatosPersonalizadosCompanion Function({
      Value<DateTime> atualizadoEm,
      Value<DateTime?> excluidoEm,
      Value<String> id,
      Value<String> json,
      Value<int> rowid,
    });

class $$ArtefatosPersonalizadosTableFilterComposer
    extends Composer<_$AppDatabase, $ArtefatosPersonalizadosTable> {
  $$ArtefatosPersonalizadosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ArtefatosPersonalizadosTableOrderingComposer
    extends Composer<_$AppDatabase, $ArtefatosPersonalizadosTable> {
  $$ArtefatosPersonalizadosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get json => $composableBuilder(
    column: $table.json,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ArtefatosPersonalizadosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ArtefatosPersonalizadosTable> {
  $$ArtefatosPersonalizadosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get excluidoEm => $composableBuilder(
    column: $table.excluidoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get json =>
      $composableBuilder(column: $table.json, builder: (column) => column);
}

class $$ArtefatosPersonalizadosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ArtefatosPersonalizadosTable,
          ArtefatoPersonalizadoRow,
          $$ArtefatosPersonalizadosTableFilterComposer,
          $$ArtefatosPersonalizadosTableOrderingComposer,
          $$ArtefatosPersonalizadosTableAnnotationComposer,
          $$ArtefatosPersonalizadosTableCreateCompanionBuilder,
          $$ArtefatosPersonalizadosTableUpdateCompanionBuilder,
          (
            ArtefatoPersonalizadoRow,
            BaseReferences<
              _$AppDatabase,
              $ArtefatosPersonalizadosTable,
              ArtefatoPersonalizadoRow
            >,
          ),
          ArtefatoPersonalizadoRow,
          PrefetchHooks Function()
        > {
  $$ArtefatosPersonalizadosTableTableManager(
    _$AppDatabase db,
    $ArtefatosPersonalizadosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ArtefatosPersonalizadosTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ArtefatosPersonalizadosTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ArtefatosPersonalizadosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> atualizadoEm = const Value.absent(),
                Value<DateTime?> excluidoEm = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> json = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ArtefatosPersonalizadosCompanion(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                json: json,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime atualizadoEm,
                Value<DateTime?> excluidoEm = const Value.absent(),
                required String id,
                required String json,
                Value<int> rowid = const Value.absent(),
              }) => ArtefatosPersonalizadosCompanion.insert(
                atualizadoEm: atualizadoEm,
                excluidoEm: excluidoEm,
                id: id,
                json: json,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ArtefatosPersonalizadosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ArtefatosPersonalizadosTable,
      ArtefatoPersonalizadoRow,
      $$ArtefatosPersonalizadosTableFilterComposer,
      $$ArtefatosPersonalizadosTableOrderingComposer,
      $$ArtefatosPersonalizadosTableAnnotationComposer,
      $$ArtefatosPersonalizadosTableCreateCompanionBuilder,
      $$ArtefatosPersonalizadosTableUpdateCompanionBuilder,
      (
        ArtefatoPersonalizadoRow,
        BaseReferences<
          _$AppDatabase,
          $ArtefatosPersonalizadosTable,
          ArtefatoPersonalizadoRow
        >,
      ),
      ArtefatoPersonalizadoRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$JogadoresTableTableManager get jogadores =>
      $$JogadoresTableTableManager(_db, _db.jogadores);
  $$PersonagensTableTableManager get personagens =>
      $$PersonagensTableTableManager(_db, _db.personagens);
  $$HabilidadesAprendidasTableTableManager get habilidadesAprendidas =>
      $$HabilidadesAprendidasTableTableManager(_db, _db.habilidadesAprendidas);
  $$ItensDoInventarioTableTableManager get itensDoInventario =>
      $$ItensDoInventarioTableTableManager(_db, _db.itensDoInventario);
  $$ArtefatosDoPersonagemTableTableManager get artefatosDoPersonagem =>
      $$ArtefatosDoPersonagemTableTableManager(_db, _db.artefatosDoPersonagem);
  $$LancamentosXpTableTableManager get lancamentosXp =>
      $$LancamentosXpTableTableManager(_db, _db.lancamentosXp);
  $$ItensPersonalizadosTableTableManager get itensPersonalizados =>
      $$ItensPersonalizadosTableTableManager(_db, _db.itensPersonalizados);
  $$ArtefatosPersonalizadosTableTableManager get artefatosPersonalizados =>
      $$ArtefatosPersonalizadosTableTableManager(
        _db,
        _db.artefatosPersonalizados,
      );
}
