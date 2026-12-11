import 'package:uuid/uuid.dart';

import 'relogio_e_ids.dart';

/// IDs UUID v4: podem ser criados offline sem colidir com os do servidor.
class GeradorUuid implements GeradorDeId {
  static const _uuid = Uuid();

  const GeradorUuid();

  @override
  String novo() => _uuid.v4();
}
