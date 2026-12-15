# Formato do arquivo de catálogo

O app importa o catálogo de um arquivo **JSON** ou **XML**, na tela
**Catálogo** (ícone de livro na tela inicial). Um arquivo pode trazer só
habilidades, só itens ou tudo junto.

## Nada é duplicado

Cada habilidade, traço, dádiva, item, qualidade ou artefato existe uma vez só
no catálogo:

- Uma entrada com o `id` de uma que já existe **atualiza** essa entrada.
- Uma entrada com outro `id`, mas com o **mesmo nome e o mesmo tipo** de uma
  que já existe (sem diferença de maiúsculas ou acentos), também atualiza a
  existente, que **mantém o id dela**. Assim as fichas que já usam a entrada
  continuam ligadas a ela.
- Entradas repetidas no **mesmo arquivo** viram uma só: vale a última.
- Nomes iguais com tipos diferentes são entradas diferentes. Laço de Sangue,
  por exemplo, existe como dádiva e como ritual.

Depois de importar, o app mostra quantas entradas eram novas, quantas foram
atualizadas e quantas estavam repetidas no arquivo.

O `id` liga a entrada às fichas: um personagem que aprendeu `atirador` usa a
entrada de id `atirador`. Use os ids do catálogo do app (o nome em minúsculas,
sem acento, com `_` no lugar dos espaços). Se o id vier diferente, os efeitos
automáticos da ficha, como o dano de Atirador, ainda valem quando o nome é o
do livro: "Atirador" com id `atirador_novato` conta como Atirador.

Escreva as descrições com suas palavras. Não copie o texto dos livros.

## JSON

Um objeto com qualquer uma das listas `habilidades`, `qualidades`, `itens` e
`artefatos`.

```json
{
  "habilidades": [
    {
      "id": "atirador",
      "nome": "Atirador",
      "tipo": "habilidade",
      "fonte": "LB",
      "pagina": 116,
      "descricao_geral": "Especialista em arco e besta.",
      "descricoes": [
        { "nivel": "novato", "acao": "passiva", "texto": "O dado de dano sobe um passo." }
      ]
    }
  ],
  "qualidades": [
    { "id": "equilibrada", "nome": "Equilibrada", "bonus_defesa": 1 }
  ],
  "itens": [
    { "id": "arco", "tipo": "arma", "nome": "Arco", "categoria": "projetil", "dano": "1D8", "preco_ortegas": 500 }
  ],
  "artefatos": [
    {
      "id": "amuleto_de_exemplo",
      "titulo": "Amuleto de exemplo",
      "menor": true,
      "poderes": [{ "nome": "Brilho", "acao": "livre", "corrupcao": "1D4", "descricao": "Ilumina." }]
    }
  ]
}
```

## XML

Tudo dentro de `<catalogo>`. Cada entrada é uma tag (`<habilidade>`,
`<qualidade>`, `<item>`, `<artefato>`), soltas ou agrupadas em `<habilidades>`,
`<itens>` e assim por diante. Os campos podem ser atributos ou tags de texto,
com os mesmos nomes do JSON. Os níveis vão em `<nivel>`, os poderes de
artefato em `<poder>`, e as listas `tradicoes` e `qualidades` são separadas
por espaço ou vírgula.

```xml
<catalogo>
  <habilidade id="atirador" nome="Atirador" tipo="habilidade" fonte="LB" pagina="116">
    <descricao_geral>Especialista em arco e besta.</descricao_geral>
    <nivel nivel="novato" acao="passiva">O dado de dano sobe um passo.</nivel>
  </habilidade>
  <qualidade id="equilibrada" nome="Equilibrada" bonus_defesa="1"/>
  <item id="arco" tipo="arma" nome="Arco" categoria="projetil" dano="1D8" preco_ortegas="500"/>
  <artefato id="amuleto_de_exemplo" titulo="Amuleto de exemplo" menor="true">
    <poder nome="Brilho" acao="livre" corrupcao="1D4">Ilumina.</poder>
  </artefato>
</catalogo>
```

## Campos

| Entrada | Obrigatórios | Opcionais |
|---|---|---|
| Habilidade | `id`, `nome`, `tipo` | `descricao_geral`, `descricoes` (`nivel`, `acao`, `texto`), `tradicoes`, `concede_tradicao`, `acumulavel`, `restrito_a`, `comum_para`, `fonte`, `pagina` |
| Qualidade | `id`, `nome` | `descricao`, `mistica`, `bonus_defesa` |
| Item | `id`, `nome`, `tipo` | `descricao`, `preco_ortegas`, `qualidades` (ids); arma: `categoria`, `dano`, `maos`; armadura: `peso`, `protecao`, `obstrutiva`; elixir: `efeito` |
| Artefato | `id`, `titulo` | `descricao`, `menor`, `poderes` (`nome`, `acao`, `corrupcao`, `requisito`, `descricao`) |

Valores aceitos:

- `tipo` da habilidade: `habilidade`, `poder_mistico`, `ritual`, `traco`,
  `traco_monstruoso`, `dadiva`, `fardo`, `arquetipica`.
- `nivel`: `novato`, `adepto`, `mestre`. `acao`: `ativa`, `livre`, `passiva`,
  `reacao`, `especial`.
- `tradicoes`: `bruxaria`, `feiticaria`, `magismo`, `teurgia`, `simbolismo`,
  `magia_do_cajado`, `canto_do_troll`.
- `tipo` do item: `arma`, `armadura`, `elixir`, `comum`. `categoria`:
  `desarmado`, `curta`, `uma_mao`, `longa`, `pesada`, `arremesso`, `projetil`,
  `escudo`. `peso`: `leve`, `media`, `pesada`.
- Dados como `1D8`, `1D6+1`. Preço em ortegas (1 táler = 100 ortegas).

Se uma entrada estiver errada, nada do arquivo é importado, e o app diz qual
entrada e qual campo corrigir.
