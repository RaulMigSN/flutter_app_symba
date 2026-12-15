# Regras de domínio: o que o app calcula e por quê

Fontes: **LB** = Livro Básico; **GAJ** = Guia Avançado do Jogador (tradução final).
As páginas são as impressas nos livros.

## Para que serve o app

O app é a **ficha do jogador**: guarda os personagens e o que acontece com eles.
Ele **não rola dados e não faz testes**; as rolagens ficam na mesa. O mestre
escreve a história e não usa o app.

Por isso, uma regra só entra no app quando muda algo que fica escrito na ficha:
um número calculado (Defesa, Proteção, Vitalidade...), um custo (Experiência,
corrupção, dinheiro) ou uma escolha permitida ou proibida. Regras que dependem
de uma rolagem ou da situação do momento ficam no texto da habilidade, com a
página do livro.

## Nomes

Os nomes seguem a tradução final do GAJ, que chama a regra opcional de
**Dádivas e Fardos**. Uma versão anterior da tradução usava outros nomes. Só os
nomes mudaram; as regras são as mesmas:

| Versão anterior | Versão final |
|---|---|
| Benefício | Dádiva |
| Denunciante | Fofoqueiro |
| Explorador | Desbravador |
| Profeta | Áugure |
| Verdenato | Dedo Verde |
| Maníaco (fardo) | Sanguinário (fardo) |

## Onde está o código

O domínio fica em `lib/features/personagem/domain` e `lib/features/compendio/domain`.
Ele não depende de Flutter nem do banco.

- Fórmulas gerais: `RegrasSymbaroum` (`domain/rules/regras_symbaroum.dart`).
- Efeitos das habilidades: `EfeitosDeHabilidades` (`domain/rules/efeitos_de_habilidades.dart`).
- Ações e valores calculados: `Personagem` (`domain/entities/personagem.dart`).

Cada ação devolve `Sucesso` ou `Falha`, com a mensagem que o jogador vê. Cada
regra abaixo tem teste em `test/features`.

---

## 1. Regras opcionais

A campanha usa só **Dádivas e Fardos** (GAJ p. 50), sempre ligada. As outras
regras alternativas do GAJ (Sobrecarga, Talentos e as demais) não são usadas por
enquanto e foram tiradas do app.

### Combinações proibidas

O capítulo de Dádivas e Fardos não traz uma lista de combinações proibidas. O
app bloqueia os pares em que uma regra anula a outra, para que o jogador não
pague por algo que não funciona:

| Não podem ficar juntos | Motivo |
|---|---|
| Pés Leves e Lento | Uma dá mais deslocamento; a outra tira. |
| Durável e Enfermo | Uma melhora os Testes de Morte e a cura; a outra piora. |
| Privilegiado e Pária | Uma é status e riqueza na sociedade; a outra é exclusão. |

Também há exigências do próprio texto do GAJ:

| Regra | Como o app aplica |
|---|---|
| Sangue Negro exige Bestial | "O sangue negro sempre vem com" o fardo Bestial (GAJ p. 55): sem Bestial, o app não deixa comprar. |
| Traços monstruosos | Só pela raça, por Sangue Negro (Arma Natural, Armadurado, Asas, Regeneração, Robusto) ou por Laço de Sangue (traços de outra raça). |
| Exclusivos de ocupação ou arquétipo | As entradas marcadas "Apenas X" nas tabelas 3, 4 e 5 do GAJ só podem ser aprendidas por quem tem aquele arquétipo ou ocupação. A ocupação é texto livre; o app aceita variações de gênero e acento ("Templária" vale para "Templário"). |

No seletor, uma entrada bloqueada aparece apagada com o motivo.

---

## 2. Implementado

### Criação do personagem

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Atributos | Oito atributos entre 5 e 15, só um em 15, soma exatamente 80. | LB |
| Nome | Obrigatório. | — |
| Experiência inicial | 50 XP para escolher habilidades. | LB, GAJ |
| Vitalidade inicial | Começa cheia. | LB |
| Dinheiro inicial | 5 táleres. Pária começa com 5 xelins e Privilegiado com 50 táleres. | LB |
| Raça e arquétipo | Raças vêm do catálogo (embutido, importado ou cadastrado à mão); o app não traz nenhuma no código. Arquétipo opcional. | LB, GAJ |
| Passo a passo | Cinco passos (conceito, raça, arquétipo, atributos, revisão), cada um com a regra explicada; só avança quando o passo está válido. | — |
| O que a raça dá de graça | O que a raça do catálogo lista em `fixas`, mais uma dádiva de `escolha_entre`, se houver. Fardo da raça dá +5 XP. | LB, GAJ |
| O que a raça deixa comprar | Os `opcionais` da raça, traços ou habilidades, comprados na criação por 10 XP cada, o custo de uma habilidade. | LB, GAJ |
| Raça caseira | Cadastrada pela mesa e marcada como caseira. O app aplica o que ela diz, sem garantir que funcione com as regras como o conteúdo oficial. | — |

### Vida

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Dano, cura e ajuste | Cada mudança pede um motivo opcional ("golpe do troll") e fica no **histórico de vida**, com data e Vitalidade resultante. A Vitalidade fica entre 0 e o máximo. | LB |
| Desmaiado | Chegar a 0 de Vitalidade desmaia o personagem; a ficha lembra do Teste de Morte. Curar acorda. O jogador também pode marcar desmaiado à mão. | LB p. 160 |
| Morto | O jogador marca a morte (o app não rola o Teste de Morte). Morto não sofre dano nem cura; "Trazer de volta" desfaz. Com Herança Natural, o app marca sozinho quando o Limiar de Dor chega a 0. | LB, GAJ p. 48 |
| Acordar | Volta com pelo menos 1 de Vitalidade. | LB |

### Anotações

Uma aba de notas livres do jogador (título, texto e data), para pistas, nomes e
dívidas. Fica no banco local junto do personagem.

### Valores calculados (nunca salvos)

| Valor | Fórmula | Fonte |
|---|---|---|
| Atributos efetivos | Atributos + Atributo Excepcional. Todos os valores abaixo usam estes. | LB p. 116 |
| Vitalidade máxima | Vigoroso, mínimo 10. Façanha de Força: [Vigoroso +5]. | LB, GAJ p. 66 |
| Limiar de Dor | Vigoroso ÷ 2, para cima. Herança Natural: −1 a cada 2 de corrupção permanente. Morto-Vivo: não usa (a ficha mostra "—"). | LB, GAJ p. 48, LB p. 200 |
| Limiar de Corrupção | Resoluto ÷ 2, para cima. | LB |
| Marcado e Abominação | Corrupção permanente ≥ limiar; corrupção total > Resoluto. | LB |
| Defesa | Atributo de Defesa − Robusto − Obstrutiva + escudo + qualidades + habilidades (detalhes na seção 3). | LB, GAJ |
| Proteção | Armadura vestida + proteções de habilidades e traços (seção 3). | LB |
| Mãos ocupadas | Pesada, longa e à distância: 2; uma mão, curta e escudo: 1; broquel: 0. | LB |
| Tradições | As que as habilidades aprendidas concedem. | LB, GAJ |

### Experiência

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Livro-caixa | Cada ganho ou gasto é um lançamento com descrição e data. | — |
| Habilidade, poder, ritual ou traço | Novato 10, Adepto +20, Mestre +30. | LB |
| Dádiva | 5 XP; as acumuláveis custam 5 a cada compra, até +3. | GAJ p. 50–55 |
| Fardo | Dá +5 XP, na criação ou depois. O GAJ não limita fardos à criação: diz só que a regra afeta "principalmente" a criação e o desenvolvimento, e alguns fardos surgem da história (ex.: perder o Protegido traz "um fardo adequado"). | GAJ p. 50, 56–57 |
| Limite recomendado | Aviso (não bloqueia) acima de 3 dádivas ou 2 fardos. | GAJ p. 50 |
| Sem XP suficiente | A ação falha e nada muda. | LB |

### Corrupção

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Temporária e permanente | Somadas no total; a temporária zera ao encerrar a cena. | LB |
| Aprender poder ou ritual | +1 permanente, exceto se for de uma tradição do personagem. Poderes de várias tradições contam todas. | LB |
| Poderes da raça sem corrupção | O que a raça lista em `sem_corrupcao` não corrompe ao aprender. | GAJ |
| Estigmas | Lista livre; a ficha avisa quando o personagem fica marcado. | LB |

### Equipamento, dinheiro e artefatos

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Equipar | Duas mãos e uma armadura só, com o motivo quando falha. Robusto só veste armadura leve; Armadurado não veste armadura. | LB p. 111, p. 198 |
| Qualidades | Bônus de Defesa (Equilibrada), Obstrutiva pela categoria, Flexível e Desajeitada, Reforçada já somada ao dado de proteção. | LB p. 152, GAJ p. 118 |
| Escudo | +1 na Defesa. | LB |
| Dinheiro | 1 táler = 10 xelins = 100 ortegas; não gasta além do que tem. | LB |
| Vínculo de artefato | 1 XP ou 1 de Corrupção permanente, à escolha. | LB |
| Herança (dádiva) | O jogador adiciona a arma ou armadura escolhida e responde "não" à pergunta de pagar. | GAJ p. 53 |

### Catálogo

Fica no banco do celular (tabela `entradas_do_catalogo`, schema 5). Entra por
três caminhos: o catálogo embutido no app (`assets/compendio/*.json`, fora do
repositório público), um arquivo JSON ou XML importado pelo jogador
([formato](formato-do-catalogo.md)) e o cadastro manual. O embutido é copiado
quando o arquivo muda numa versão do app e nunca sobrescreve o que o jogador
importou ou cadastrou. Os textos são resumos ou referências de página, para o
jogador conferir no livro; o app não copia o texto dos livros.

A tabela abaixo descreve o catálogo completo do Livro Básico e do Guia Avançado.

| Parte | Conteúdo |
|---|---|
| Habilidades | 67 da Tabela 3 do GAJ (LB + GAJ), cada uma com os arquétipos para os quais é comum. |
| Poderes místicos | 49 da Tabela 4, com todas as tradições de cada poder. |
| Rituais | 66 da Tabela 5. |
| Dádivas e fardos | 44 dádivas e 17 fardos do GAJ. |
| Traços | 7 traços raciais e 7 monstruosos (os que um personagem pode ter: pela raça, Sangue Negro ou Laço de Sangue). |
| Armas | 49: todas do LB e as das tabelas 13 e 14 do GAJ. Armas de cerco ficam de fora (não são carregadas). |
| Armaduras | 20, do LB e da Tabela 16 do GAJ. |
| Qualidades | 30, das quais 9 místicas. |
| Elixires | 43, do LB e da Tabela 17 do GAJ. |
| Itens comuns | 86: equipamento, recipientes, munição especial, ferramentas e armadilhas. |
| Artefatos menores | 31, da Tabela 18 do GAJ. |

Quando a tradução final muda o nome de uma arma do LB (Espada de Duelo →
Espada de Esgrima, Bordão → Cajado), o item mantém o nome do LB e cita o do GAJ.
Laço de Sangue é dádiva e também ritual; por isso o ritual tem o id
`laco_de_sangue_ritual`.

---

## 3. Efeitos das habilidades

### Aplicados pelo app

| Habilidade | Nível | O que muda na ficha | Fonte |
|---|---|---|---|
| Atributo Excepcional | Novato a Mestre | +1/+2/+3 no atributo escolhido ao aprender. Pode ser comprado uma vez para cada atributo, e cada compra tem seu próprio nível. | LB p. 116 |
| Façanha de Força | Novato | Vitalidade máxima [Vigoroso +5]; Limiar de Dor igual. | GAJ p. 66 |
| Herança Natural | — | Limiar de Dor −1 a cada 2 de corrupção permanente; em 0 o personagem morre. | GAJ p. 48 |
| Morto-Vivo | — | Não usa Limiar de Dor. | LB p. 200 |
| Sexto Sentido | Adepto | Defesa com Vigilante, se for maior que Rápido. | LB p. 124 |
| Tático | Adepto | Defesa com Astuto, se for maior. | LB p. 124 |
| Robusto | Novato a Mestre | Defesa [Rápido −2/−3/−4]; +1D4/1D6/1D8 de Proteção; mostra o dano extra corpo a corpo; só armadura leve. | LB p. 111 |
| Homem-de-Armas | Novato | Armadura um passo acima (leve 1D6, média 1D8, pesada 1D10). | LB p. 120 |
| Homem-de-Armas | Adepto | A armadura não penaliza mais a Defesa. | LB p. 120 |
| Combatente de Escudo | Novato | Escudo dá +2 em vez de +1; armas de uma mão 1D10 e Curtas 1D8. Não vale com broquel. | LB p. 116 |
| Luta de Cajado | Novato | +1 de Defesa com arma Longa; +2 com cajado. | GAJ p. 67 |
| Dança do Manto | Novato | +1 de Defesa com uma mão livre (o manto). | GAJ p. 64 |
| Armadurado | Novato a Mestre | Proteção natural 2/3/4; não veste armadura. | LB p. 198 |
| Instinto de Sobrevivência | Adepto | +1D4 permanente na Proteção. | LB p. 108 |
| Atirador | Novato | Arcos e bestas um passo acima (1D10 e 1D12). Não vale para funda nem tubo de fogo. | LB p. 116 |
| Arremessar Aço | Novato | Armas de arremesso um passo acima (1D8). Não vale para granada alquímica. | LB p. 114 |
| Força da Empunhadura Dupla | Novato | Armas pesadas um passo acima (1D12). | LB p. 119 |
| Maestria em Armas de Haste | Novato | Armas longas, e as de qualidade Longa, um passo acima (lanças 1D10, cajados 1D8). | LB p. 121 |
| Guerreiro Natural | Novato | Ataque desarmado um passo acima (1D6). Soma com Arma Natural. | LB p. 119 |
| Arma Natural (traço monstruoso) | I a III | Ataque desarmado um passo acima por nível (1D6/1D8/1D10). Chega ao personagem pela raça, por Sangue Negro ou por Laço de Sangue. | LB p. 198 |

A tela de Atributos mostra de onde vem cada parte: o atributo usado na
Defesa, o bônus das habilidades e as fontes da Proteção.

Dos passos no dado de dano vale só um por arma, com uma exceção: no ataque
desarmado, Arma Natural e Guerreiro Natural se somam. Na aba Armas, o dano de
cada arma aparece já aumentado, com o nome da habilidade que o aumentou.

### Não aplicados, e por quê

| Tipo de efeito | Exemplos | Por que não |
|---|---|---|
| Bônus em teste ou segunda chance | Dádivas acumuláveis (Apostador, Cartógrafo...), Inabalável, Façanha de Força Adepto, Sanguinário | O app não faz testes. O bônus está no texto da dádiva ou habilidade. |
| Efeitos de rolagem | Durável e Enfermo (Testes de Morte), Regeneração, Recuperação, Médico | Dependem de rolagem na mesa. |
| Ativos e reações em combate | Ataque Furtivo, Finta, Amoque, Ataque Gêmeo, Tiro Rápido, a maioria dos poderes | Acontecem num turno específico; não mudam a ficha. Ataque Gêmeo também não mexe na Defesa no LB. |
| Dado de dano que depende do ataque | Ataque Gêmeo Mestre, Espada Abençoada, Mangualeiro Adepto (dano secundário) | Dependem da combinação de armas ou do tipo de acerto. O texto da habilidade lembra o passo a mais. |
| Condicionais à situação | Amoque (Defesa como se Rápido fosse 5 enquanto dura), Sexto Sentido no escuro, Equestre | Valem só por um tempo; anotar na aba de Anotações se preciso. |
| Ataque e iniciativa | Sexto Sentido Novato (Vigilante para atacar), Tático (Iniciativa), Guerreiro Natural, Arma Natural | Atributo de ataque e iniciativa só servem para testes. |
| Poderes de artefato | Corrupção de uso | O jogador registra a corrupção quando usa. |
| Místico Blindado | Armadura não atrapalha poderes | O app não aplica penalidade de armadura em poderes, porque não faz testes de poder. |
| Homem-de-Armas com Armadurado | "Aumenta ainda mais a proteção" | O texto não diz quanto; o mestre decide. |
| Herança Natural com corrupção temporária | A corrupção temporária vira sangramento | Depende da cena; o jogador registra o dano. |
| Reputação, profissões e pré-requisitos de habilidades arquetípicas | — | Ficam para depois; não são pedidas hoje. |

---

## 4. Fora do escopo

- **Rolagens e testes:** atributo, ataque, dano, Teste de Morte, iniciativa,
  corrupção de uso de poderes. O app registra o resultado que o jogador informa.
- **Aventuras, NPCs e monstros:** são do mestre.
- **Campanha, grupo e contas:** o app é local, no celular do jogador. Não há
  login, servidor nem envio de dados.
- **Regras alternativas do GAJ além de Dádivas e Fardos:** desligadas por
  enquanto.
