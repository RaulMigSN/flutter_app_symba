# Análise de usabilidade

Data: 13/12/2026. Feita sobre o app como está na `main`, com capturas de
cada tela num celular de 360 × 780 (tema claro).

O app é para o **jogador**: guardar e manter a ficha. O uso real tem dois
momentos:

- **Entre sessões:** criar o personagem, gastar Experiência e comprar
  equipamento. Pode ser devagar e com leitura.
- **Durante a sessão:** consultar atributos e registrar dano, cura,
  corrupção e anotações. Precisa ser rápido, com uma mão e sem procurar.

Cada problema tem uma prioridade:

- **Alta:** atrapalha o uso na mesa.
- **Média:** confunde ou exige passos a mais.
- **Baixa:** acabamento.

## O que já funciona bem

- **A ficha tem a cara do livro.** O losango, as caixas chanfradas e os
  rótulos em maiúsculas são reconhecidos por quem conhece a ficha impressa.
- **A regra aparece onde ela vale.** Defesa e Proteção explicam de onde vem
  cada número, a lista de habilidades mostra o motivo do bloqueio e a
  criação explica cada passo.
- **O app impede o inválido em vez de avisar depois.** Combinações
  proibidas, Experiência insuficiente e atributos fora da regra são barrados
  antes de salvar.
- **A tela inicial mostra quem está em perigo.** Vitalidade e o estado
  (desmaiado, morto) aparecem antes de abrir a ficha.
- **O movimento é coerente.** Todo o app agora segue o mesmo padrão
  (`lib/core/movimento.dart`).

## Problemas encontrados

### 1. Dano e cura levam cinco toques — Alta · resolvido

**Onde:** Atributos → Dano/Curar.

O caminho é: Dano, apagar o 1, digitar o número, motivo (opcional), OK. É a
ação mais repetida em combate e acontece com o jogo andando.

**Sugestão:** botões rápidos de −1 e +1 ao lado da Vitalidade atual, que
registram no histórico com o motivo "Dano" ou "Cura". O diálogo continua
para valores maiores. O jogador pode errar o toque, então um aviso com
"Desfazer" cobre esse risco.

**Feito:** −1 e +1 dos dois lados da Vitalidade atual. Não há aviso com
"Desfazer": o botão do lado oposto desfaz o toque errado.

### 2. Os oito atributos ficam abaixo da dobra — Alta · resolvido

**Onde:** aba Atributos.

O topo mostra o losango, a vida, os botões de vida e a corrupção. Os oito
atributos, que são o que mais se consulta na mesa para dizer ao mestre o
valor de um teste, só aparecem rolando.

**Sugestão:** pôr os atributos logo abaixo do losango, ou numa faixa fixa,
e a seção de vida e corrupção depois.

**Feito:** a ordem agora é losango, atributos, Vitalidade com os atalhos,
depois vida, corrupção e Defesa. Num celular de 360 × 780, os atributos e a
Vitalidade aparecem sem rolar.

### 3. Cada aba adiciona de um jeito — Média · resolvido

**Onde:**

| Aba | Como adiciona |
|---|---|
| Habilidades | Botão flutuante "Aprender" e um "+" em Dádivas e outro em Fardos |
| Armas | Botão flutuante "Adicionar" |
| Itens | "+" na barra do topo |
| Artefatos | Botão flutuante só com ícone |
| Notas | Botão flutuante "Nova" |

O jogador precisa reaprender o lugar do botão em cada aba.

**Sugestão:** sempre um botão flutuante com ícone e texto no canto
inferior direito. Em Habilidades, os "+" das seções podem continuar como
atalho, mas abrindo a mesma lista já filtrada.

**Feito:** todas as abas usam o mesmo botão flutuante, só com o "+" (`BotaoAdicionar`). O título da aba já diz o que ele adiciona; o nome completo aparece ao segurar o botão e é lido pelo leitor de tela. Em Itens, o dinheiro subiu para o topo para o botão não cobrir nada.

### 4. Nomes diferentes para a mesma aba — Média · resolvido

**Onde:** a aba de itens se chama "Itens" na barra, "Equipamentos" no
leitor de tela e "Equipamentos Comuns" no título. A de habilidades aparece
como "Habil." na barra e "Habilidades" no título.

**Sugestão:** um nome só por aba, igual na barra e no título. Por exemplo,
"Itens" e "Habilidades". Se "Habilidades" não couber na barra, encurtar
para "Poderes" ou usar só o ícone com o nome no título.

**Feito:** um nome só por aba (`AbasDaFicha`): Ficha, Atributos, Habilidades, Armas, Itens, Artefatos e Notas. O nome aparece no título da página e no leitor de tela. A barra de baixo mostra só os ícones, porque "Habilidades" não cabe nos cerca de 51 dp de cada aba; segurar o ícone mostra o nome.

### 5. Na ficha, só a primeira aba mostra de quem é a ficha — Média · resolvido

**Onde:** a aba Ficha tem o nome do personagem no título. As outras mostram
"Atributos", "Habilidades" e assim por diante.

Quem joga com mais de um personagem (ou empresta o celular) perde a
referência.

**Sugestão:** o nome do personagem como título em todas as abas e o nome
da aba numa linha menor abaixo, como já é feito no detalhe de habilidade.

**Feito:** todas as abas mostram o nome do personagem no título e o nome da aba numa linha menor (`TituloDaFicha`).

### 6. Excluir personagem está escondido — Média · resolvido

**Onde:** Ficha → ícone de perfil → Excluir.

Na tela inicial não há como excluir nem arquivar. Personagens mortos ficam
na lista para sempre, misturados com os vivos.

**Sugestão:** pressionar e segurar o cartão na tela inicial para excluir,
com confirmação. Mortos podem ir para uma seção "Caídos" no fim da lista,
recolhida, em vez de sumirem: o jogador costuma querer guardar a ficha.

**Feito:** segurar o cartão na tela inicial abre "Abrir a ficha" e "Excluir personagem" (com confirmação); a tela avisa "Segure um personagem para mais opções". Os mortos ficam numa seção "Caídos", recolhida, no fim da lista.

### 7. "Experiência / Não gasto" quebra em duas linhas — Baixa · resolvido

**Onde:** aba Ficha, caixa de Experiência.

O rótulo é longo para meia largura e o valor "50 / 50" não diz qual número
é qual.

**Sugestão:** dois campos ("Experiência 50", "Para gastar 50"), ou só
"Para gastar" com o total no detalhe.

**Feito:** a caixa virou "Para gastar: 50 de 50 XP".

### 8. A Experiência aparece duas vezes, e uma é um botão escondido — Baixa · resolvido

**Onde:** aba Habilidades. O "50 XP" do topo é o botão do histórico de
Experiência, mas parece só um número. A caixa logo abaixo repete
"Experiência 50, Não gasta 50".

**Sugestão:** tirar o número do topo e pôr um botão "Histórico" na caixa,
ao lado do "+ XP".

**Feito:** o número saiu do topo; ficou só o ícone de histórico, com o nome ao segurar.

### 9. "Encerrar cena" parece desativado — Baixa · resolvido

**Onde:** aba Atributos, abaixo da corrupção.

É um botão de texto sem borda, em cor clara, e lê-se como texto apagado.
Ele zera a corrupção temporária, então é uma ação que importa.

**Sugestão:** o mesmo estilo dos botões de corrupção (contorno), e uma
confirmação curta se houver corrupção temporária a zerar.

**Feito:** botão com contorno e ícone, como os de corrupção, e confirmação mostrando quanto será zerado.

### 10. A ficha vazia ocupa a tela com traços — Baixa · resolvido

**Onde:** aba Ficha de um personagem recém-criado.

Sombra, Aparência, Histórico, Citação e Idade/Altura/Peso aparecem com "—".
É muita caixa vazia antes do que interessa.

**Sugestão:** esconder os campos vazios e mostrar um único "Completar
perfil" que leva à edição. Quando preenchidos, voltam a aparecer.

**Feito:** campos vazios não aparecem. Um botão "Completar perfil" leva à edição enquanto faltar algo.

## O que não é problema

Nas capturas, os botões flutuantes aparecem com uma borda preta grossa. É
efeito do ambiente de teste, que troca a sombra por uma borda; no aparelho
a sombra é normal.

## Ordem sugerida

1. Itens 1 e 2: são os que mais pesam durante a sessão.
2. Itens 3, 4 e 5: deixam a navegação previsível.
3. Item 6.
4. Itens 7 a 10: acabamento.
