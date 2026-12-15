# Ficha Symbaroum

**Ficha Symbaroum** é um app Android para o jogador de **Symbaroum** guardar as
fichas dos seus personagens no próprio celular. Tudo fica no aparelho: não tem
conta, não tem servidor e não precisa de internet.

- [Sobre o projeto](#sobre-o-projeto)
- [Funcionalidades](#funcionalidades)
- [Como usar na sua mesa](#como-usar-na-sua-mesa)
  - [1. Gerar o APK](#1-gerar-o-apk)
  - [2. Instalar no celular](#2-instalar-no-celular)
  - [3. Montar o catálogo da sua mesa](#3-montar-o-catálogo-da-sua-mesa)
- [Arquitetura](#arquitetura)
- [Desenvolvimento](#desenvolvimento)
- [Privacidade](#privacidade) · [Contribuindo](#contribuindo) ·
  [Segurança](#segurança) · [Licença](#licença) · [Aviso](#aviso)

## Sobre o projeto

Este é um projeto **feito para estudos**. A ideia foi praticar
desenvolvimento mobile com Flutter num problema real da minha mesa de
Symbaroum: a ficha de papel.

O intuito:

- **Para a mesa:** para o jogador que esquece a ficha em casa ou que não gosta
  de usar muito papel, a ficha fica sempre no celular. O app também facilita a
  criação de personagens, com um passo a passo que explica cada etapa. Ele não
  substitui as contas da mesa: várias delas continuam sendo feitas pelo
  jogador, como na ficha de papel.
- **Para estudo:** exercitar arquitetura em camadas, regras de negócio
  testáveis sem interface, banco local, gerenciamento de estado e testes
  automatizados.
- **Para outras mesas:** o código é aberto. Qualquer grupo pode gerar o
  próprio APK e montar o catálogo de raças, habilidades e itens que usa (veja
  [Como usar na sua mesa](#como-usar-na-sua-mesa)).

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
  cumprida. As raças vêm do catálogo; se não houver nenhuma, o passo da raça
  oferece cadastrar uma ali mesmo.
- No passo da raça, o jogador vê o que ela dá de graça, escolhe a dádiva
  quando a raça dá uma à escolha e decide quais traços ou habilidades da raça
  quer comprar com a Experiência inicial.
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

### Regras aplicadas
O app calcula o que fica escrito na ficha e impede o que o livro não permite:

- Experiência: o custo para aprender e evoluir, num livro-caixa de ganhos e
  gastos.
- Vida e corrupção: dano, cura e ajuste com histórico; desmaio ao chegar a 0;
  corrupção temporária e permanente, com estigma e aviso de abominação.
- Raças: o que a raça dá de graça na criação e o que ela deixa comprar por
  10 de Experiência. As raças vêm do catálogo, não do código.
- **Dádivas e Fardos** (Guia Avançado): dádivas custam 5 de Experiência e
  fardos dão +5; combinações contraditórias são bloqueadas.
- Habilidades que mudam a ficha, como Atributo Excepcional, Robusto,
  Armadurado, Homem de Armas e as que sobem o dado de dano um passo.
- Habilidades exclusivas de um arquétipo ou ocupação, e corrupção para poderes
  fora da tradição do personagem.

A lista completa, com a página de cada regra e o que ficou de fora (e por
quê), está em [docs/regras-dominio.md](docs/regras-dominio.md).

### Catálogo
Raças, habilidades, poderes, rituais, dádivas, fardos, traços, armas,
armaduras, qualidades, elixires, itens e artefatos ficam guardados no celular,
na tela **Catálogo** (ícone de livro na tela inicial). Dali o jogador importa
um arquivo JSON ou XML, ou cadastra entradas à mão. Nada é duplicado: uma
entrada com o mesmo id, ou com o mesmo nome e tipo, atualiza a que já existe.

### Conteúdo oficial e conteúdo caseiro
O app foi feito para funcionar com o conteúdo oficial dos livros: as regras
automáticas (custos, corrupção, dano, o que cada raça recebe) são pensadas e
testadas para ele. Conteúdo **caseiro** (homebrew), como uma raça ou uma
habilidade inventada pela mesa, também entra na ficha, e o app aplica o que
foi cadastrado. Mas ele **não garante** que esse conteúdo funcione junto com
as regras como o oficial funciona. Raças cadastradas no app ficam marcadas
como caseiras.

## Como usar na sua mesa

O repositório traz o app completo, mas **não traz o conteúdo dos livros**. O
catálogo do Livro Básico e do Guia Avançado não fica aqui, porque o texto e os
números pertencem às editoras. Isso vale também para as raças: o código não
traz nenhuma, nem o que cada uma recebe. Por isso o app gerado a partir deste
repositório começa com o catálogo vazio, sem raças, e cada mesa monta o seu.

O caminho é: gerar o APK, instalar nos celulares do grupo e montar um arquivo
de catálogo com o que a mesa usa.

### 1. Gerar o APK

**Requisitos**

- [Flutter](https://docs.flutter.dev/get-started/install) 3.38 ou mais novo.
- Android SDK e JDK 17 (o jeito mais simples é instalar o
  [Android Studio](https://developer.android.com/studio), que traz os dois).
- Rode `flutter doctor` e resolva o que ele apontar na parte do Android.

**Gerar**

```sh
git clone https://github.com/RaulMigSN/flutter_app_symba.git
cd flutter_app_symba
flutter pub get
flutter build apk --release
```

O APK fica em `build/app/outputs/flutter-apk/app-release.apk`. É esse arquivo
que vai para os celulares.

**Assinatura (recomendado)**

Todo APK é assinado com uma chave. Sem configurar nada, o build usa a chave de
depuração do seu computador e avisa no terminal. Funciona para testar, mas,
para distribuir ao grupo, crie uma chave própria: o Android só aceita
atualizar o app por cima se a nova versão tiver **a mesma chave** da anterior.

1. Crie a chave numa pasta fora do repositório
   (`~/.chaves/ficha-symbaroum/`, por padrão):

   ```sh
   mkdir -p ~/.chaves/ficha-symbaroum
   keytool -genkey -v -keystore ~/.chaves/ficha-symbaroum/ficha-symbaroum.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias ficha-symbaroum
   ```

2. Crie nessa mesma pasta o arquivo `key.properties`:

   ```properties
   storePassword=SUA_SENHA
   keyPassword=SUA_SENHA
   keyAlias=ficha-symbaroum
   storeFile=ficha-symbaroum.jks
   ```

3. Gere o APK de novo. Para guardar a chave em outro lugar, aponte a variável
   de ambiente `FICHA_SYMBAROUM_KEY_PROPERTIES` para o `key.properties`.

Guarde uma cópia da chave e da senha. Se perder a chave, quem já tem o app
precisa desinstalar (e perder as fichas) para instalar uma versão nova.

**Catálogo embutido (opcional)**

Se você já tem os arquivos do catálogo da sua mesa, coloque-os em
`assets/compendio/` com estes nomes antes de gerar o APK:

| Arquivo | Listas |
|---|---|
| `habilidades.json` | `habilidades` |
| `itens.json` | `qualidades` e `itens` |
| `artefatos.json` | `artefatos` |
| `racas.json` | `racas` |

Assim o catálogo já vem dentro do app e é copiado para o celular na primeira
vez que ele abre. A pasta está no `.gitignore`, então esses arquivos nunca vão
para o GitHub. Nenhum deles é obrigatório: o que faltar fica de fora.

### 2. Instalar no celular

1. Mande o APK para o celular (cabo USB, WhatsApp, Drive, e-mail).
2. Abra o arquivo no celular. Na primeira vez, o Android pede para permitir
   a instalação de apps daquela origem (o navegador, o gerenciador de
   arquivos ou o app de mensagens). Permita e volte para instalar.
3. Com o celular ligado ao computador por USB e a depuração USB ativada, dá
   para instalar direto: `flutter install` ou
   `adb install build/app/outputs/flutter-apk/app-release.apk`.

**Atualizar:** instale o APK novo por cima do antigo. As fichas e o catálogo
continuam no celular, desde que a chave de assinatura seja a mesma.
**Desinstalar apaga as fichas.**

### 3. Montar o catálogo da sua mesa

O catálogo pode ser montado de três jeitos, e eles se somam:

- **Cadastrar à mão no app:** tela inicial → ícone de livro (**Catálogo**) →
  **Cadastrar habilidade**, **Cadastrar item**, **Cadastrar artefato** ou
  **Cadastrar raça**. Bom para poucas entradas. Na raça, você diz o que ela dá
  de graça (traços, dádivas e fardos), uma dádiva à escolha, se houver, e os
  traços ou habilidades que ela deixa comprar por 10 de Experiência, o custo
  de uma habilidade. Sem nenhuma raça no catálogo, a criação de personagem
  pede para cadastrar ou importar uma.
- **Importar um arquivo JSON ou XML:** tela **Catálogo** → **Importar
  arquivo**. Bom para o grupo todo: uma pessoa monta o arquivo e manda para os
  outros.
- **Embutir no APK**, como no passo 1.

#### Comece pelos exemplos

Há um catálogo de exemplo nos dois formatos, com uma entrada de cada tipo
(habilidade, poder místico, dádiva, fardo, qualidade, arma, armadura, elixir,
item comum, artefato e raça):

- [docs/exemplos/catalogo-da-mesa.json](docs/exemplos/catalogo-da-mesa.json)
- [docs/exemplos/catalogo-da-mesa.xml](docs/exemplos/catalogo-da-mesa.xml)

**Todo o conteúdo dos exemplos é inventado.** Nenhum nome, número ou texto
vem dos livros. Copie um deles, apague as entradas e escreva as da sua mesa.

Use qualquer editor de texto (Bloco de Notas, VS Code) e salve em **UTF-8**,
para os acentos saírem certos. O nome do arquivo precisa terminar em `.json`
ou `.xml`.

#### Em JSON

Um objeto com qualquer uma das listas `habilidades`, `qualidades`, `itens`,
`artefatos` e `racas`. Um arquivo só com `itens` também vale.

```json
{
  "habilidades": [
    {
      "id": "olho_de_rastreador",
      "nome": "Olho de Rastreador",
      "tipo": "habilidade",
      "descricao_geral": "Segue pegadas e sinais na floresta.",
      "descricoes": [
        { "nivel": "novato", "acao": "passiva", "texto": "+1 em Vigilante para seguir rastros." },
        { "nivel": "adepto", "acao": "livre", "texto": "Sabe quantas criaturas passaram." }
      ]
    },
    { "id": "amigo_dos_corvos", "nome": "Amigo dos Corvos", "tipo": "dadiva" }
  ],
  "itens": [
    { "id": "machadinha_de_osso", "tipo": "arma", "nome": "Machadinha de Osso",
      "categoria": "uma_mao", "dano": "1D8", "preco_ortegas": 300 },
    { "id": "gibao_de_javali", "tipo": "armadura", "nome": "Gibão de Couro de Javali",
      "peso": "leve", "protecao": "1D4", "obstrutiva": -2 }
  ],
  "artefatos": [
    {
      "id": "amuleto_da_lua_velha",
      "titulo": "Amuleto da Lua Velha",
      "menor": true,
      "poderes": [
        { "nome": "Luar", "acao": "livre", "corrupcao": "1D4", "descricao": "Ilumina como uma vela." }
      ]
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

#### Em XML

Tudo dentro de `<catalogo>`, uma tag por entrada. Os campos são os mesmos do
JSON e podem ser atributos ou tags de texto. Os níveis de uma habilidade vão
em `<nivel>` e os poderes de um artefato em `<poder>`.

```xml
<catalogo>
  <habilidade id="olho_de_rastreador" nome="Olho de Rastreador" tipo="habilidade">
    <descricao_geral>Segue pegadas e sinais na floresta.</descricao_geral>
    <nivel nivel="novato" acao="passiva">+1 em Vigilante para seguir rastros.</nivel>
    <nivel nivel="adepto" acao="livre">Sabe quantas criaturas passaram.</nivel>
  </habilidade>
  <habilidade id="amigo_dos_corvos" nome="Amigo dos Corvos" tipo="dadiva"/>

  <item id="machadinha_de_osso" tipo="arma" nome="Machadinha de Osso"
        categoria="uma_mao" dano="1D8" preco_ortegas="300"/>
  <item id="gibao_de_javali" tipo="armadura" nome="Gibão de Couro de Javali"
        peso="leve" protecao="1D4" obstrutiva="-2"/>

  <artefato id="amuleto_da_lua_velha" titulo="Amuleto da Lua Velha" menor="true">
    <poder nome="Luar" acao="livre" corrupcao="1D4">Ilumina como uma vela.</poder>
  </artefato>

  <raca id="povo_do_brejo" nome="Povo do Brejo" caseira="true"
        fixas="amigo_dos_corvos divida_com_o_bando" opcionais="olho_de_rastreador">
    <descricao>Gente das terras alagadas, de poucas palavras.</descricao>
  </raca>
</catalogo>
```

#### Valores que o app entende

| Campo | Valores |
|---|---|
| `id` | O nome em minúsculas, sem acento, com `_` no lugar dos espaços: "Olho de Rastreador" vira `olho_de_rastreador`. |
| `tipo` da habilidade | `habilidade`, `poder_mistico`, `ritual`, `traco`, `traco_monstruoso`, `dadiva`, `fardo`, `arquetipica` |
| `nivel` | `novato`, `adepto`, `mestre` |
| `acao` | `ativa`, `livre`, `passiva`, `reacao`, `especial` |
| `tradicoes` | `bruxaria`, `feiticaria`, `magismo`, `teurgia`, `simbolismo`, `magia_do_cajado`, `canto_do_troll` |
| `tipo` do item | `arma`, `armadura`, `elixir`, `comum` |
| `categoria` da arma | `desarmado`, `curta`, `uma_mao`, `longa`, `pesada`, `arremesso`, `projetil`, `escudo` |
| `peso` da armadura | `leve`, `media`, `pesada` |
| Dados | `1D4`, `1D8`, `1D6+1` |
| Preço | `preco_ortegas`, em ortegas: 1 táler = 10 xelins = 100 ortegas |
| Raça | `fixas` (de graça), `escolha_entre` (dádivas, uma de graça), `opcionais` (traços ou habilidades por 10 XP cada) e `sem_corrupcao` (poderes que ela aprende sem corrupção): ids de habilidades do catálogo. `caseira: true` marca conteúdo caseiro. |

Todos os campos, os obrigatórios e os opcionais, estão em
[docs/formato-do-catalogo.md](docs/formato-do-catalogo.md).

#### Dicas

- **Use os nomes do livro para as regras automáticas.** A ficha reconhece
  algumas habilidades pelo nome (por exemplo, as que sobem o dado de dano) e
  aplica o efeito sozinha. Uma habilidade com outro nome entra na ficha, mas
  sem efeito automático.
- **Escreva com suas palavras.** Descreva o efeito resumido e cite a página
  (`fonte` e `pagina`); não copie o texto dos livros.
- **Importar de novo não duplica.** Uma entrada com o mesmo id, ou com o
  mesmo nome e tipo, atualiza a que já existe. Dá para corrigir o arquivo e
  importar quantas vezes quiser, e as fichas continuam ligadas às entradas.
- **Se der erro, nada é importado.** O app diz qual entrada e qual campo
  corrigir.
- **Para o grupo:** uma pessoa monta o arquivo e manda pelo grupo da mesa.
  Cada jogador salva o arquivo no celular e importa em **Catálogo → Importar
  arquivo**.

## Arquitetura

O app é organizado por funcionalidade (`features/`), e cada funcionalidade é
dividida em camadas, no estilo da Clean Architecture:

```
lib/
  core/                 tema, animações, banco, injeção de dependências, utilitários
  features/
    compendio/          catálogo: raças, habilidades, itens, artefatos, importação
      domain/           entidades e contratos dos repositórios
      data/             leitura de JSON e XML, repositório no banco
      presentation/     telas do catálogo e formulários de cadastro
    personagem/
      domain/           entidades e regras do jogo, sem Flutter
      data/             persistência das fichas (Drift)
      presentation/     telas da ficha, controladores e componentes
assets/compendio/       catálogo embutido, quando houver (fora do Git)
docs/                   regras aplicadas, formato do catálogo e exemplos
test/                   testes de regras, banco, importação e telas
test/local/             conferências do catálogo completo (fora do Git)
```

- **`domain`** tem as regras do jogo em Dart puro: criar personagem, gastar
  Experiência, sofrer dano, equipar armas, calcular Defesa. Não depende de
  Flutter nem do banco, e por isso é testado sem abrir o app.
- **`data`** implementa os repositórios: as fichas e o catálogo ficam num banco
  SQLite local, via [Drift](https://drift.simonbinder.eu/). O catálogo embutido
  é copiado para o banco na primeira execução e só de novo quando o arquivo
  muda; o que o jogador importou ou cadastrou nunca é sobrescrito.
- **`presentation`** tem as telas, ligadas ao domínio por provedores do
  [Riverpod](https://riverpod.dev/).

Outras escolhas:

- **Só local:** sem servidor, sem login e sem permissão de internet.
- **Domínio em português**, com os termos dos livros, para o código ler como
  as regras.
- **Regras com fonte:** cada regra implementada cita livro e página em
  [docs/regras-dominio.md](docs/regras-dominio.md).

Tecnologias: Flutter, Dart, Riverpod, Drift (SQLite), `xml`, `file_picker`,
`image_picker` e `shared_preferences`.

## Desenvolvimento

```sh
flutter pub get
flutter run            # roda num celular ou emulador conectado
flutter analyze        # análise estática
flutter test           # testes
```

Os testes usam um catálogo mínimo e inventado, em `test/fixtures/`, com
raças inventadas, e também importam os exemplos de `docs/exemplos/`. Nenhum
teste do repositório traz nomes, números ou páginas dos livros.

Os testes que conferem o seu catálogo completo (quantidades, dano e preço dos
itens, o que cada raça recebe) ficam em `test/local/`, que está no
`.gitignore`, como o catálogo. `flutter test` roda esses também quando a pasta
existe na sua máquina.

O código gerado do banco (`*.g.dart`) já está no repositório. Se mudar as
tabelas, gere de novo:

```sh
dart run build_runner build --delete-conflicting-outputs
```

## Privacidade

- As fichas ficam num banco SQLite dentro do app, no celular.
- O app não pede permissão de internet e não envia nada para lugar nenhum.
- Câmera e galeria só são usadas quando o jogador toca no retrato para
  escolher uma imagem.
- Desinstalar o app apaga as fichas.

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
bancos de dados, PDFs, o catálogo completo (inclusive as raças) e os testes
de `test/local/` estão no `.gitignore`.

## Licença

O código está sob a [licença MIT](LICENSE): pode usar, copiar, modificar e
distribuir, desde que mantenha o aviso de direitos autorais.

A licença vale só para o código deste repositório. Symbaroum, seus nomes e suas
regras pertencem aos seus donos (veja o aviso abaixo).

## Aviso

Projeto de fã, feito para estudos, sem fins lucrativos e **não oficial**.
Symbaroum é uma marca da Free League Publishing. Este app não é afiliado nem
endossado pela Free League nem pelas editoras do jogo. Os nomes de regras e
itens são usados só para referência; compre os livros para jogar. O ícone do
app é um desenho original e não usa o logotipo do jogo.
