/// Id do catálogo a partir do nome: minúsculas, sem acento e com `_` no
/// lugar de espaços e sinais. "Força da Empunhadura Dupla" vira
/// `forca_da_empunhadura_dupla`, o mesmo id do catálogo, para os efeitos
/// automáticos da ficha também valerem no que for cadastrado à mão.
String idDoNome(String nome) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const para = 'aaaaaeeeeiiiiooooouuuuc';
  final b = StringBuffer();
  for (final c in nome.toLowerCase().trim().split('')) {
    final i = de.indexOf(c);
    b.write(i < 0 ? c : para[i]);
  }
  return b.toString().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
}
