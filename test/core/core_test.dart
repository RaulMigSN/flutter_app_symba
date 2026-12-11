import 'package:flutter_app_symba/core/dado.dart';
import 'package:flutter_app_symba/core/dinheiro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Dado', () {
    test('lê formatos comuns', () {
      expect(Dado.ler('1D8'), const Dado(1, 8));
      expect(Dado.ler('d6'), const Dado(1, 6));
      expect(Dado.ler('2d4 + 1'), const Dado(2, 4, bonus: 1));
      expect(Dado.ler('1D10-2'), const Dado(1, 10, bonus: -2));
      expect(Dado.tentarLer('espada'), isNull);
    });

    test('sobe um passo na escada D4 → D12', () {
      expect(const Dado.d4().subirUmPasso(), const Dado.d6());
      expect(const Dado.d10().subirUmPasso(), const Dado.d12());
      expect(const Dado.d12().subirUmPasso(), const Dado.d12());
    });

    test('formata e calcula extremos', () {
      const d = Dado(1, 4, bonus: 1);
      expect(d.toString(), '1D4+1');
      expect(d.minimo, 2);
      expect(d.maximo, 5);
    });
  });

  group('Dinheiro', () {
    test('1 táler = 10 xelins = 100 ortegas', () {
      const d = Dinheiro.de(taleres: 2, xelins: 3, ortegas: 4);
      expect(d.ortegas, 234);
      expect(d.taleres, 2);
      expect(d.xelins, 3);
      expect(d.ortegasAvulsas, 4);
    });

    test('começa com 5 táleres', () {
      expect(Dinheiro.inicial, const Dinheiro.de(taleres: 5));
    });

    test('formata no singular e no plural', () {
      expect(const Dinheiro.de(taleres: 1, xelins: 2).formatar(), '1 táler, 2 xelins');
      expect(const Dinheiro(1).formatar(), '1 ortega');
      expect(const Dinheiro.zero().formatar(), '0 ortegas');
    });

    test('soma, subtrai e compara', () {
      const a = Dinheiro.de(taleres: 1);
      const b = Dinheiro.de(xelins: 5);
      expect((a - b).ortegas, 50);
      expect(a + b, const Dinheiro(150));
      expect(b < a, isTrue);
    });
  });
}
