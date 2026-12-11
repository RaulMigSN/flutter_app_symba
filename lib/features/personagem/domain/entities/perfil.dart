import 'dart:typed_data';

/// Informações descritivas do personagem, sem efeito nas regras.
class Perfil {
  final int? idade;
  final double? altura;
  final double? peso;
  final String aparencia;
  final String historico;
  final String sombra;
  final String citacao;
  final String objetivoPessoal;
  final String amigosECompanheiros;
  final String outrasRiquezas;
  final Uint8List? imagem;

  const Perfil({
    this.idade,
    this.altura,
    this.peso,
    this.aparencia = '',
    this.historico = '',
    this.sombra = '',
    this.citacao = '',
    this.objetivoPessoal = '',
    this.amigosECompanheiros = '',
    this.outrasRiquezas = '',
    this.imagem,
  });

  Perfil copyWith({
    int? idade,
    double? altura,
    double? peso,
    String? aparencia,
    String? historico,
    String? sombra,
    String? citacao,
    String? objetivoPessoal,
    String? amigosECompanheiros,
    String? outrasRiquezas,
    Uint8List? imagem,
  }) =>
      Perfil(
        idade: idade ?? this.idade,
        altura: altura ?? this.altura,
        peso: peso ?? this.peso,
        aparencia: aparencia ?? this.aparencia,
        historico: historico ?? this.historico,
        sombra: sombra ?? this.sombra,
        citacao: citacao ?? this.citacao,
        objetivoPessoal: objetivoPessoal ?? this.objetivoPessoal,
        amigosECompanheiros: amigosECompanheiros ?? this.amigosECompanheiros,
        outrasRiquezas: outrasRiquezas ?? this.outrasRiquezas,
        imagem: imagem ?? this.imagem,
      );

  /// Mesmo perfil sem imagem (copyWith não consegue limpar campos).
  Perfil semImagem() => Perfil(
        idade: idade,
        altura: altura,
        peso: peso,
        aparencia: aparencia,
        historico: historico,
        sombra: sombra,
        citacao: citacao,
        objetivoPessoal: objetivoPessoal,
        amigosECompanheiros: amigosECompanheiros,
        outrasRiquezas: outrasRiquezas,
      );
}
