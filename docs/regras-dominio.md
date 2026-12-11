# Regras de domínio: o que o app já calcula e o que falta

Fontes: **LB** = Livro Básico; **GAJ** = Guia Avançado do Jogador.
Números de página são do PDF quando marcados "PDF".

Os nomes seguem a tradução final do GAJ, que chama a regra opcional de
**Dádivas e Fardos**. Uma versão anterior da tradução usava "Benefícios" e outros
nomes para cinco entradas. Só os nomes mudaram; as regras são as mesmas:

| Versão anterior | Versão final |
|---|---|
| Benefício | Dádiva |
| Denunciante | Fofoqueiro |
| Explorador | Desbravador |
| Profeta | Áugure |
| Verdenato | Dedo Verde |
| Maníaco (fardo) | Sanguinário (fardo) |

O domínio fica em `lib/features/personagem/domain` e `lib/features/compendio/domain`.
Ele não depende de Flutter nem do banco. As fórmulas estão em
`RegrasSymbaroum` (`domain/rules/regras_symbaroum.dart`) e as ações em
`Personagem` (`domain/entities/personagem.dart`). Cada ação devolve `Sucesso` ou
`Falha`, e cada regra abaixo tem teste em `test/features/personagem/domain`.

---

## 1. Implementado

### Criação do personagem

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Atributos de criação | Oito atributos entre 5 e 15, apenas um em 15, soma exatamente 80 (`Atributos.validarCriacao`). | LB |
| Nome obrigatório | A criação falha se o nome estiver vazio. | — |
| Experiência inicial | 50 XP para escolher habilidades. Cobre as duas formas do LB (duas em Novato e uma em Adepto, ou cinco em Novato) e o "início com Experiência livre" do GAJ. | LB, GAJ |
| Vitalidade inicial cheia | Começa com a Vitalidade máxima. | LB |
| Dinheiro inicial | 5 táleres (500 ortegas). | LB |
| Raça e arquétipo | Enum `Raca` (10 raças do LB e do GAJ) e `Arquetipo` opcional. | LB, GAJ |
| O que a raça dá de graça | O que a raça concede sem custo, mais uma dádiva à escolha quando houver. Fardo da raça dá +5 XP. | LB, GAJ |
| O que a raça deixa comprar | Opcionais da raça, comprados na criação por 10 XP cada, o custo de uma habilidade. | LB, GAJ |

### Valores calculados (nunca salvos)

| Regra | Fórmula | Fonte |
|---|---|---|
| Vitalidade máxima | Vigoroso, com mínimo de 10 | LB |
| Limiar de Dor | Vigoroso ÷ 2, arredondado para cima (usa o Vigoroso real, mesmo abaixo de 10) | LB |
| Limiar de Corrupção | Resoluto ÷ 2, arredondado para cima | LB |
| Marcado (recebe Estigma) | Corrupção permanente ≥ Limiar de Corrupção | LB |
| Abominação | Corrupção total > Resoluto | LB |
| Morrendo | Vitalidade atual = 0 | LB |
| Defesa | Rápido − Obstrutiva da armadura vestida + bônus de escudo e de qualidades − Sobrecarga (se ligada) | LB, GAJ |
| Mãos ocupadas | Soma das mãos dos itens equipados (arma pesada, longa e à distância: 2; uma mão, curta e escudo: 1) | LB |
| Tradições do personagem | Tradições concedidas pelas habilidades aprendidas (Feitiçaria, Bruxaria, Teurgia, Simbolismo, Trovadorismo, Cajado e as do GAJ) | LB, GAJ |

### Experiência

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Livro-caixa de XP | Cada ganho ou gasto é um lançamento com descrição e data; total ganho e não gasto são somas. | — |
| Aprender habilidade, poder, ritual ou traço | 10 XP (Novato) | LB |
| Evoluir | Adepto +20, Mestre +30 (acumulado: 10, 30, 60) | LB |
| Sem XP suficiente | A ação falha e nada muda. | LB |
| Dádiva | 5 XP | GAJ p. 50 |
| Dádiva acumulável (marcada com * no livro) | Cada compra extra custa 5 XP, até +3 | GAJ p. 50–55 |
| Fardo | Dá +5 XP | GAJ p. 56 |
| Limite recomendado | Aviso (não bloqueia) acima de 3 dádivas ou 2 fardos | GAJ p. 50 |
| Dádivas e Fardos desligados | Se a campanha desliga a regra opcional, não é possível adquiri-los. | GAJ |

### Corrupção

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Temporária e permanente | Somadas no total; a temporária é zerada ao "Encerrar cena". | LB |
| Aprender poder místico ou ritual | +1 de Corrupção permanente, exceto quando pertence a uma tradição que o personagem já tem | LB |
| Estigmas | Lista livre no personagem; a ficha mostra quando ele fica marcado. | LB |

### Combate e dano (o que a ficha registra)

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Sofrer dano e curar | A Vitalidade fica entre 0 e o máximo. | LB |
| Mudar atributos | Ajusta a Vitalidade atual se o máximo cair. | LB |

### Equipamento e dinheiro

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Inventário | O mesmo item soma a quantidade; remover em parte ou tudo. | — |
| Equipar | Respeita duas mãos e uma armadura só, com mensagem de erro explicando o motivo. | LB |
| Qualidades | Catálogo com bônus de Defesa e marcação de qualidade mística. | LB |
| Escudo | +1 na Defesa | LB |
| Sobrecarga (opcional) | Cada item acima do Vigoroso dá −1 na Defesa. | GAJ |
| Dinheiro | Uma conta em ortegas: 1 táler = 10 xelins = 100 ortegas. Não deixa gastar além do que tem. | LB |

### Artefatos

| Regra | Como funciona no app | Fonte |
|---|---|---|
| Vínculo | Custa 1 XP ou 1 de Corrupção permanente, escolhido pelo jogador; não vincula duas vezes. | LB |
| Poderes do artefato | Catálogo com ação, requisito e corrupção de uso. | LB |

### Catálogo (compêndio)

O catálogo está em `assets/compendio/*.json` e é carregado no banco local.

- **Habilidades:** 93 entradas no total.
  - 14 habilidades, 7 traços, 6 traços monstruosos, 4 poderes místicos e 1 ritual.
  - As 44 dádivas e os 17 fardos do GAJ.
- **Itens:** 43 itens e 10 qualidades.
  - 25 armas, 11 armaduras, 4 elixires e 3 itens comuns.

Dádivas e fardos trazem só nome, tipo e referência de página. O texto completo é do livro.

---

## 2. Falta implementar

A lista está em ordem de impacto na ficha: primeiro o que muda números que o jogador vê, depois o que é só registro.

### 2.1 Efeitos de habilidades e traços nos valores calculados

Hoje uma habilidade aprendida não altera nenhuma fórmula. Os livros pedem:

| Regra | Efeito esperado | Fonte |
|---|---|---|
| Atributo Excepcional | +1, +2 ou +3 em um atributo escolhido (Novato, Adepto, Mestre). Precisa guardar qual atributo. | LB (PDF p. 114) |
| Robusto (traço) | Proteção e dano extras e penalidade na Defesa, por nível. | LB (PDF p. 109) |
| Homem-de-Armas | Melhora a armadura vestida (proteção e obstrução) conforme o nível. | LB |
| Combatente de Escudo | Aumenta o bônus do escudo. | LB |
| Acrobacias, Inabalável e similares | Efeitos situacionais: só texto, sem cálculo. | LB |
| Dádivas acumuláveis | Somar o +N ao teste correspondente (ex.: Apostador +2 em Astuto ao apostar). | GAJ p. 52–55 |
| Fardos com efeito numérico | Aplicar a penalidade descrita. | GAJ p. 56–58 |

**Sugestão de modelo:** um campo `efeitos` na `Habilidade` do catálogo, com alvo, valor por nível e condição. `Personagem` somaria esses efeitos nas fórmulas. Assim o Django pode validar com a mesma tabela.

### 2.2 Morte e recuperação

| Regra | O que falta | Fonte |
|---|---|---|
| Teste de Morte | Ao chegar a 0, rolar 1d20 a cada turno: 1 acorda com 1 de Vitalidade, 20 morre, 11 a 19 contam uma falha, e três falhas matam. Guardar as falhas na ficha. | LB (PDF p. 159) |
| Estabilizar | Cura herbal, Médico ou cura mística param os testes. | LB |
| Recuperação natural | Vitalidade recuperada por dia de descanso. | LB |
| Limiar de Dor em uso | Avisar quando um golpe único ultrapassa o Limiar de Dor (o alvo cai ou é derrubado). | LB |

### 2.3 Corrupção ao usar poderes

| Regra | O que falta | Fonte |
|---|---|---|
| Usar poder místico | 1d4 de Corrupção temporária a cada uso, ou só 1 se for de uma tradição do personagem. | LB (PDF p. 117–124) |
| Ritual | 1d4 de Corrupção temporária, ou 1 com a tradição; alguns rituais dão corrupção permanente. | LB |
| Artefatos | A corrupção de uso do poder (já no catálogo) ainda não é aplicada pelo app. | LB |
| Tabela de Estigmas | Sortear ou escolher um Estigma do livro em vez de texto livre. | LB, GAJ |

### 2.4 Regras do GAJ ainda não ligadas

| Regra | O que falta | Fonte |
|---|---|---|
| Talentos | A flag existe em `RegrasDaCampanha`, mas não há ação. Falta gastar 1 XP ou 1 de corrupção numa ação heroica. | GAJ |
| Habilidades arquetípicas | Exigem três habilidades da lista do arquétipo antes de aprender. | GAJ |
| Profissões | Exigem todas as habilidades listadas, uma delas em Mestre. | GAJ |
| Reputação | Valor que cresce com feitos e modifica Discreto e Persuasivo em testes sociais. | LB (PDF p. 107), GAJ |
| Dádivas com pré-requisito | Algumas dádivas do GAJ são restritas a certas raças ou origens. O app ainda não verifica isso. | GAJ p. 52–55 |
| Combinações incompatíveis | Dádivas e fardos que o livro proíbe juntos. | GAJ p. 56–58 |

### 2.5 Combate (se o app for usado durante o jogo)

Hoje o app é uma ficha, e as rolagens ficam na mesa. Se ele passar a rolar dados, faltam:

| Regra | O que falta | Fonte |
|---|---|---|
| Teste de atributo | 1d20 ≤ atributo ± modificador | LB |
| Ataque e Defesa | Ataque com Preciso contra a Defesa do alvo; o dano é o da arma menos a proteção da armadura | LB |
| Iniciativa | Rápido, com Vigilante para desempatar | LB |
| Qualidades de arma | Precisa, Balanceada, Longa e as demais aplicadas no teste ou no dano | LB |

### 2.6 Catálogo incompleto

| O que | Hoje | Falta |
|---|---|---|
| Habilidades do LB e do GAJ | 14 | Dezenas, com os três níveis cada. |
| Poderes místicos e rituais | 4 | A lista de cada tradição. |
| Traços raciais e monstruosos | 5 | Completar. |
| Armas, armaduras, elixires e equipamento | 43 itens | Completar. |
| Artefatos | Só os do jogador | Catálogo do livro. |

O catálogo é dado, não código: crescer o JSON não exige mudar o domínio.

---

## 3. Fora do escopo do domínio

- **Aventuras, NPCs e monstros:** são do mestre, não da ficha do jogador.
- **Campanha e grupo:** ficam para quando existir o servidor Django, que vai guardar as regras opcionais por campanha em vez de por personagem.
