# Ficha Symbaroum

**Ficha Symbaroum** é um app para o jogador de **Symbaroum** guardar as fichas
dos seus personagens no próprio celular. Tudo fica no aparelho: não tem conta,
não tem servidor e não precisa de internet.

O app é a ficha, não a mesa. Ele **não rola dados e não faz testes**: as
rolagens continuam com o grupo, e o jogador anota no app o que aconteceu (dano,
cura, corrupção, Experiência). O mestre conta a história e não precisa do app.

## Funcionalidades

### Personagens
- Tela inicial com todos os personagens. Cada cartão mostra retrato,
  Vitalidade, estado (consciente, desmaiado ou morto), Experiência para gastar
  e dinheiro.
- **Criação em cinco passos**: conceito, raça, arquétipo, atributos e revisão.
  Cada passo explica a regra do livro e só deixa avançar quando ela está
  cumprida.
- Retrato pela câmera ou pela galeria.

### A ficha, em sete abas
| Aba | O que tem |
|---|---|
| Ficha | Raça, ocupação, arquétipo, Experiência e retrato. |
| Atributos | Os oito atributos, Vitalidade, Limiar de Dor, corrupção, Defesa e Proteção, cada número com a explicação de onde ele vem. |
| Habilidades | Habilidades, poderes, rituais, dádivas e fardos, com nível (Novato, Adepto, Mestre) e o texto de cada nível. |
| Armas | Armas e armaduras: equipar respeitando o número de mãos e uma armadura só. O dano já inclui o bônus das habilidades. |
| Itens | Inventário com quantidades e dinheiro (táleres, xelins, ortegas). |
| Artefatos | Artefatos com seus poderes e a forma de vínculo. |
| Notas | Anotações livres: nomes, pistas, promessas. |

### Vida e corrupção
- Dano, cura e ajuste, cada um com motivo, guardados num histórico com data.
- Chegar a 0 de Vitalidade desmaia o personagem. Ele também pode ser marcado
  como desmaiado ou morto, e um personagem morto não recebe dano nem cura.
- Corrupção temporária e permanente, com o estigma ao atingir o limiar e o
  aviso de abominação.

### Regras aplicadas
O app calcula o que fica escrito na ficha e impede o que o livro não permite:

- Experiência: o custo para aprender e evoluir, num livro-caixa de ganhos e
  gastos.
- Raças: os traços, dádivas e fardos que cada raça recebe, e os traços que
  ela pode comprar.
- **Dádivas e Fardos** (Guia Avançado): dádivas custam 5 de Experiência e
  fardos dão +5.
  - Combinações contraditórias não podem ser escolhidas juntas.
  - Passar do número recomendado pelo livro gera um aviso, sem bloquear.
- Habilidades que mudam a ficha: os valores de Atributo Excepcional (um por
  atributo), Robusto, Armadurado, Homem-de-Armas, Combatente de Escudo e
  outras já entram calculados.
- Habilidades exclusivas de um arquétipo ou ocupação só podem ser aprendidas
  por quem tem esse arquétipo ou ocupação.
- Poderes e rituais fora da tradição do personagem dão corrupção permanente.

A lista completa, com a página de cada regra e o que ficou de fora (e por
quê), está em [docs/regras-dominio.md](docs/regras-dominio.md).

### Catálogo
Habilidades, poderes, rituais, dádivas, fardos, traços, armas, armaduras,
qualidades, elixires, itens e artefatos ficam guardados no próprio celular, na
tela **Catálogo** (ícone de livro na tela inicial). O catálogo chega ao app de
três jeitos:

- **Importar um arquivo** JSON ou XML. Nada é duplicado: uma entrada com o
  mesmo id, ou com o mesmo nome e tipo de uma que já existe, atualiza a
  existente. O formato está em
  [docs/formato-do-catalogo.md](docs/formato-do-catalogo.md).
- **Cadastrar à mão** uma habilidade, poder, ritual, traço, dádiva, fardo,
  item ou artefato. Itens e artefatos também podem ser criados direto na
  ficha; por ali, já entram no personagem.
- **Embutido no app**, quando ele é gerado com o catálogo completo. Na
  primeira vez que o app abre, o catálogo é copiado para o banco do celular e
  fica lá, mesmo que uma versão futura do app venha sem ele. O que o jogador
  importou ou cadastrou não é apagado.

O catálogo completo do Livro Básico e do Guia Avançado do Jogador **não fica
neste repositório**. Quem tem os arquivos coloca `habilidades.json`,
`itens.json` e `artefatos.json` em `assets/compendio/`, pasta que o Git
ignora, para gerar o app com ele embutido. Sem eles, o app começa com o
catálogo vazio.

O catálogo traz o nome, os números de jogo, um resumo curto e a página do livro
onde está a regra. **Não reproduz o texto dos livros**: para as regras completas
é preciso ter os livros.

## Privacidade

- As fichas ficam num banco SQLite dentro do app, no celular.
- O app não pede permissão de internet e não envia nada para lugar nenhum.
- Câmera e galeria só são usadas quando o jogador toca no retrato para
  escolher uma imagem.
- Desinstalar o app apaga as fichas.

## Como rodar

Requisitos: [Flutter](https://docs.flutter.dev/get-started/install) 3.38 ou
mais novo.

```sh
flutter pub get
flutter run
```

Para rodar os testes:

```sh
flutter test
```

Os testes usam um catálogo mínimo escrito para eles, em `test/fixtures/`. Sem
o catálogo completo em `assets/compendio/`, os testes que conferem o conteúdo
dos livros aparecem como pulados.

O código gerado do banco (`*.g.dart`) já está no repositório. Se você mudar as
tabelas, gere de novo:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Organização do código

```
lib/
  core/                 tema, padrão de animações, banco, utilitários
  features/
    compendio/          catálogo (habilidades, itens, artefatos)
    personagem/
      domain/           entidades e regras do jogo, sem Flutter
      data/             banco local (Drift)
      presentation/     telas e componentes
assets/compendio/       catálogo completo em JSON, quando houver (fora do Git)
assets/icone/           ícone do app (desenhado em tool/icone)
docs/                   regras aplicadas e análises
test/                   testes de regras, banco e telas
```

As regras do jogo ficam em `domain/`, separadas das telas, e são testadas sem
abrir o app. O código e os nomes do domínio estão em português, como nos
livros.

## Contribuindo

Contribuições são bem-vindas. Antes de abrir um pull request:

- rode `flutter analyze` e `flutter test`;
- cite o livro e a página de toda regra nova, como em `docs/regras-dominio.md`;
- **não copie texto dos livros**: escreva um resumo com suas palavras e indique
  a página.

## Segurança

Encontrou uma falha? Use o
[aviso privado de vulnerabilidade](https://github.com/RaulMigSN/flutter_app_symba/security/advisories/new)
do GitHub em vez de uma issue pública.

O repositório não guarda segredos: chaves de assinatura, arquivos `.env`,
bancos de dados, PDFs e o catálogo completo estão no `.gitignore`.

## Licença

O código está sob a [licença MIT](LICENSE): pode usar, copiar, modificar e
distribuir, desde que mantenha o aviso de direitos autorais.

A licença vale só para o código deste repositório. Symbaroum, seus nomes e suas
regras pertencem aos seus donos (veja o aviso abaixo).

## Aviso

Projeto de fã, sem fins lucrativos e **não oficial**. Symbaroum é uma marca da
Free League Publishing. Este app não é afiliado nem endossado pela Free League
nem pelas editoras do jogo. Os nomes de regras e itens são usados só para
referência; compre os livros para jogar. O ícone do app é um desenho original
e não usa o logotipo do jogo.
