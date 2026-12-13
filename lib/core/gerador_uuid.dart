import 'package:uuid/uuid.dart';

import 'relogio_e_ids.dart';

/// IDs UUID v4: únicos mesmo entre aparelhos diferentes.
class GeradorUuid implements GeradorDeId {
  static const _uuid = Uuid();

  const GeradorUuid();

  @override
  String novo() => _uuid.v4();
}
