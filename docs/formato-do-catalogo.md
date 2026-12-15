# Formato do arquivo de catálogo

O app importa o catálogo de um arquivo **JSON** ou **XML**, na tela
**Catálogo** (ícone de livro na tela inicial). Um arquivo pode trazer só
habilidades, só itens ou tudo junto.

## Nada é duplicado

Cada raça, habilidade, traço, dádiva, item, qualidade ou artefato existe uma
vez só no catálogo:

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

O `id` liga a entrada às fichas: um personagem que aprendeu
`olho_de_rastreador` usa a entrada de id `olho_de_rastreador`. Use os ids do catálogo do app (o nome em minúsculas,
sem acento, com `_` no lugar dos espaços). Se o id vier diferente, os efeitos
automáticos da ficha, como o dano de Atirador, ainda valem quando o nome é o
do livro: "Atirador" com id `atirador_novato` conta como Atirador.

Escreva as descrições com suas palavras. Não copie o texto dos livros.

## Arquivos de exemplo

Há um catálogo de exemplo completo nos dois formatos, com uma entrada de cada
tipo (habilidade, poder místico, dádiva, fardo, qualidade, arma, armadura,
elixir, item comum, artefato e raça):

- [exemplos/catalogo-da-mesa.json](exemplos/catalogo-da-mesa.json)
- [exemplos/catalogo-da-mesa.xml](exemplos/catalogo-da-mesa.xml)

**Todo o conteúdo dos exemplos é inventado**: nomes, números e textos não vêm
dos livros. Copie um deles, troque pelas entradas da sua mesa e importe no app.

## JSON

Um objeto com qualquer uma das listas `habilidades`, `qualidades`, `itens`,
`artefatos` e `racas`. Um arquivo só com `itens`, por exemplo, também vale.

```json
{
  "habilidades": [
    {
      "id": "olho_de_rastreador",
      "nome": "Olho de Rastreador",
      "tipo": "habilidade",
      "descricao_geral": "Segue pegadas e sinais na floresta.",
      "descricoes": [
        { "nivel": "novato", "acao": "passiva", "texto": "+1 em Vigilante para seguir rastros." }
      ]
    }
  ],
  "qualidades": [
    { "id": "serrilhada", "nome": "Serrilhada", "descricao": "Lâmina dentada." }
  ],
  "itens": [
    { "id": "machadinha_de_osso", "tipo": "arma", "nome": "Machadinha de Osso",
      "categoria": "uma_mao", "dano": "1D8", "qualidades": ["serrilhada"], "preco_ortegas": 300 }
  ],
  "artefatos": [
    {
      "id": "amuleto_da_lua_velha",
      "titulo": "Amuleto da Lua Velha",
      "menor": true,
      "poderes": [{ "nome": "Luar", "acao": "livre", "corrupcao": "1D4", "descricao": "Ilumina como uma vela." }]
    }
  ],
  "racas": [
    {
      "id": "povo_do_brejo",
      "nome": "Povo do Brejo",
      "descricao": "Gente das terras alagadas, de poucas palavras.",
      "caseira": true,
      "fixas": ["amigo_dos_corvos", "divida_com_o_bando"],
      "opcionais": ["olho_de_rastreador"]
    }
  ]
}
```

## XML

Tudo dentro de `<catalogo>`. Cada entrada é uma tag (`<habilidade>`,
`<qualidade>`, `<item>`, `<artefato>`, `<raca>`), soltas ou agrupadas em
`<habilidades>`, `<itens>`, `<racas>` e assim por diante. Os campos podem ser
atributos ou tags de texto, com os mesmos nomes do JSON. Os níveis vão em
`<nivel>`, os poderes de artefato em `<poder>`, e as listas (`tradicoes`,
`qualidades`, `fixas`, `escolha_entre`, `opcionais`, `sem_corrupcao`) são
separadas por espaço ou vírgula.

```xml
<catalogo>
  <habilidade id="olho_de_rastreador" nome="Olho de Rastreador" tipo="habilidade">
    <descricao_geral>Segue pegadas e sinais na floresta.</descricao_geral>
    <nivel nivel="novato" acao="passiva">+1 em Vigilante para seguir rastros.</nivel>
  </habilidade>
  <qualidade id="serrilhada" nome="Serrilhada" descricao="Lâmina dentada."/>
  <item id="machadinha_de_osso" tipo="arma" nome="Machadinha de Osso" categoria="uma_mao"
        dano="1D8" qualidades="serrilhada" preco_ortegas="300"/>
  <artefato id="amuleto_da_lua_velha" titulo="Amuleto da Lua Velha" menor="true">
    <poder nome="Luar" acao="livre" corrupcao="1D4">Ilumina como uma vela.</poder>
  </artefato>
  <raca id="povo_do_brejo" nome="Povo do Brejo" caseira="true"
        fixas="amigo_dos_corvos divida_com_o_bando" opcionais="olho_de_rastreador">
    <descricao>Gente das terras alagadas, de poucas palavras.</descricao>
  </raca>
</catalogo>
```

## Campos

| Entrada | Obrigatórios | Opcionais |
|---|---|---|
| Habilidade | `id`, `nome`, `tipo` | `descricao_geral`, `descricoes` (`nivel`, `acao`, `texto`), `tradicoes`, `concede_tradicao`, `acumulavel`, `restrito_a`, `comum_para`, `fonte`, `pagina` |
| Qualidade | `id`, `nome` | `descricao`, `mistica`, `bonus_defesa` |
| Item | `id`, `nome`, `tipo` | `descricao`, `preco_ortegas`, `qualidades` (ids); arma: `categoria`, `dano`, `maos`; armadura: `peso`, `protecao`, `obstrutiva`; elixir: `efeito` |
| Artefato | `id`, `titulo` | `descricao`, `menor`, `poderes` (`nome`, `acao`, `corrupcao`, `requisito`, `descricao`) |
| Raça | `id`, `nome` | `descricao`, `fonte`, `pagina`, `fixas`, `escolha_entre`, `opcionais`, `sem_corrupcao`, `caseira` |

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
- Raça: as listas guardam ids de habilidades do catálogo. `fixas` vêm de graça
  na criação (fardos dão +5 de Experiência); de `escolha_entre`, o jogador
  escolhe uma dádiva de graça; `opcionais` são traços ou habilidades que o
  jogador pode comprar na criação por 10 de Experiência cada, o custo de uma
  habilidade; `sem_corrupcao` são poderes que a raça aprende sem ganhar
  corrupção. Laço de Sangue deixa comprar os `opcionais` de qualquer raça.

## Conteúdo oficial e conteúdo caseiro

As regras automáticas do app são feitas para o conteúdo oficial dos livros.
Conteúdo caseiro (homebrew) entra na ficha e o app aplica o que foi
cadastrado, mas não garante que funcione junto com as regras como o oficial.
Marque uma raça caseira com `caseira: true`; as raças cadastradas no app já
vêm marcadas.

Se uma entrada estiver errada, nada do arquivo é importado, e o app diz qual
entrada e qual campo corrigir.
