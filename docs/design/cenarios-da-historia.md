# Cenários da História

> Checklist dos lugares em que o herói pode aparecer no palco da tela **Cena**.
> Todos os 80 estão desenhados. Decisão #84.
> Pranchas: [1](cenarios-1.png), [2](cenarios-2.png), [3](cenarios-3.png), [4](cenarios-4.png).

Cada lugar é um desenho de 240×100 pixels, na mesma escala do herói, com 3 quadros
de luz. As pessoas do fundo ficam em uma camada separada, que some nas lutas e nas
regiões que caíram.

## Como o jogo escolhe o lugar

1. O que o próprio jogo sabe: a pista seguida, o covil do chefe, a abertura da origem.
2. O nome do lugar no título da cena.
3. O lugar sugerido pela IA (`scenery`), só se existir naquela região.
4. O lugar da cena anterior, se nada diz que o herói saiu dali.
5. O lugar padrão da região para aquele tipo de cena.

Na estrada valem só os lugares sem região. Sem parada, aparece o tipo do caminho.

## Como acrescentar um lugar

1. Desenhar a função em `tool/art/forge/places_*.py` e pôr no `PLACES` do arquivo.
2. Rodar `python3 tool/art/forge/build.py`.
3. Acrescentar o id em `lib/core/game/world/scene_places.dart`.
4. Acrescentar o nome em `lib/l10n/content/place_content_pt.dart` e `_en.dart`.

A coluna "Quando aparece" lista só o que é automático. A IA pode usar qualquer
lugar da região atual e qualquer um dos lugares sem região.


## Portão de Obsidiana (9)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Portão de Obsidiana** `obsidianGate` | A fortaleza vista da estrada, com o portão fechado | cena de rua, estrada; pistas: `gonnirDago` |
| ✅ | **Taverna do Último Turno** `lastShiftTavern` | Balcão e guardas saindo do turno | cena de taverna |
| ✅ | **Pátio da Contagem** `countingYard` | Pátio onde a Coroa mede a Brasa de cada um | cena de salão, mercado; pistas: `gonnirNames`, `reinorList`; chegada ao Portão |
| ✅ | **Celas da Guarnição** `garrisonCells` | Celas com grades, tochas e riscos na parede | quando a história levar até lá |
| ✅ | **Vila do Repouso** `reposeVillage` | Todos parados, e o ferro sangrando ferrugem | luta com Morgrave; pistas: `vadricNoemia`, `vadricMother`, `vadricSmith`, `vadricDancer`, `vadricBearers`, `vadricRamp` |
| ✅ | **Recinto** `enclosure` | O lado de dentro da muralha que se fechou sobre oito famílias | pistas: `reinorJonas`, `reinorAmparo`, `reinorMirela`, `reinorPact`, `reinorThreat`, `reinorVoice`, `boarTell` |
| ✅ | **Muralha do Recinto** `enclosureWall` | A face norte, do lado de fora: marcas de batalha e uma fresta | luta com Ferrhold; pistas: `reinorWall` |
| ✅ | **Forte Sem-Voto** `votelessFort` | Pátio dos homens que não juraram a ninguém | luta com Brannoc |
| ✅ | **Palácio de Obsidiana** `obsidianPalace` | O salão da Coroa, com o trono, acima da Fornalha | quando a história levar até lá |

## Acampamento dos Cinzentos (5)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Acampamento dos Cinzentos** `ashenCamp` | Tendas escondidas entre árvores mortas | cena de acampamento, rua, mata |
| ✅ | **Fogueira Comum** `commonFire` | A fogueira onde ninguém pergunta quem está esfriando | cena de taverna |
| ✅ | **Forja de Eldon** `eldonForge` | Bigorna debaixo de um toldo de lona | cena de mercado |
| ✅ | **Tendas Fechadas** `closedTents` | Onde ficam os que estão esfriando | cena de templo |
| ✅ | **Ponte Nova** `newBridge` | A obra de Alda, com uma marca em cada pedra | pistas: `reinorBridge`, `reinorAlda`, `reinorReturn` |

## Cripta Submersa (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Cripta Submersa** `sunkenCrypt` | Catedral afundando no brejo | cena de rua, mata |
| ✅ | **Nave Alagada** `floodedNave` | Bancos debaixo d'água | cena de templo, salão |
| ✅ | **Escada dos Afogados** `drownedStairs` | Degraus que descem para a água preta | cena de ruína |
| ✅ | **Ossário** `ossuary` | Paredes feitas com quem sobrou | quando a história levar até lá |

## Santuário das Runas (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Santuário das Runas** `runedSanctum` | Terraços de estantes sob a torre das runas | cena de rua, templo |
| ✅ | **Sala das Lacunas** `hallOfGaps` | Estantes onde ficavam as páginas arrancadas | cena de salão |
| ✅ | **Pátio dos Copistas** `copyistsYard` | Mesas ao ar livre e páginas penduradas para secar | cena de mercado |
| ✅ | **Porão Selado** `sealedCellar` | O que o arquivo não lista | cena de ruína |

## Ponte de Escória (7)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Ponte de Escória** `slagBridge` | Casas empilhadas sobre o metal frio | cena de rua; pistas: `kaibaronCounter` |
| ✅ | **Mercado de Ferro Frio** `coldIronMarket` | Bancas onde tudo tem preço | cena de mercado; pistas: `kaibaronOlavo`, `kaibaronDice` |
| ✅ | **Casa de Penhores** `pawnHouse` | O que as pessoas deixam para trás, Brasas inclusive | quando a história levar até lá |
| ✅ | **Estalagem do Anzol** `hookInn` | Redes no teto e nenhuma pergunta | cena de taverna |
| ✅ | **Última Rodada** `lastRound` | O salão de Lúdrigo, pendurado em correntes, sem relógio | luta com Lúdrigo; pistas: `kaibaronTable` |
| ✅ | **Debaixo da Ponte** `underBridge` | A travessia de Rasgo, sobre o rio de metal | cena de ruína; pistas: `kaibaronRasgo` |
| ✅ | **Escritório de Dona Perpétua** `perpetuaOffice` | As dívidas de todos em um livro só | cena de salão; pistas: `kaibaronLedger` |

## Altar dos Soberanos (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Altar dos Soberanos** `sovereignAltar` | Templo com dezoito lugares vazios | cena de rua |
| ✅ | **Degraus Varridos** `sweptSteps` | Os degraus que Zélia varre todo dia, para ninguém | quando a história levar até lá |
| ✅ | **Boca da Fornalha** `furnaceMouth` | Uma boca de fogo onde cabe gente | cena de ruína |
| ✅ | **Galeria dos Dezoito** `galleryOfEighteen` | Os guardiões antes de virarem Flagelos | cena de templo, salão |

## Última Lenha (5)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Última Lenha** `lastKindling` | A rua onde toda estrada termina | cena de rua |
| ✅ | **Estalagem da Berta** `bertaInn` | O balcão por onde toda estrada passa | cena de taverna; abertura: Andarilho |
| ✅ | **Quarto da Estalagem** `bertaRoom` | Uma cama, uma janela, uma tranca | quando a história levar até lá |
| ✅ | **Praça das Quatro Estradas** `fourRoadsSquare` | O poste que aponta para todo lado | cena de salão |
| ✅ | **Feira da Cinza** `ashFair` | Barracas, bandeirinhas e cinza caindo como neve | cena de mercado |

## Vigia Torta (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Vigia Torta** `crookedWatch` | Mais túmulos que casas | cena de rua, mercado |
| ✅ | **Muro Torto** `crookedWall` | O muro que entorta enquanto desce | cena de ruína; abertura: Soldado; pistas: `gonnirSmugglers` |
| ✅ | **Cemitério das Lanças** `spearCemetery` | Uma lança para cada nome que ninguém veio buscar | cena de templo; pistas: `gonnirIria`, `gonnirPact`, `reinorSpear` |
| ✅ | **Cantina da Guarda** `guardCanteen` | Cerveja barata e muitas versões da mesma noite | cena de taverna, salão; pistas: `gonnirCanteen`, `vadricFighter` |

## Bigorna Fria (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Bigorna Fria** `coldAnvil` | Chaminés ao longo do rio de metal frio | cena de rua |
| ✅ | **Forja de Olga** `olgaForge` | A fornalha com a grade estreita demais para lenha | cena de salão; abertura: Ferreiro |
| ✅ | **Cais do Metal** `metalDock` | Barcaças em um rio que esqueceu como correr | quando a história levar até lá |
| ✅ | **Pátio das Encomendas** `ordersYard` | Carroças que saem cheias, sem destino anotado | cena de mercado |

## Pena Quebrada (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Pena Quebrada** `brokenQuill` | Vila onde toda janela é uma escrivaninha | cena de rua, mercado |
| ✅ | **Oficina dos Copistas** `copyistWorkshop` | Tudo é copiado, nada é lido | cena de salão; abertura: Estudioso |
| ✅ | **Beco da Tinta** `inkAlley` | A sarjeta corre azul | quando a história levar até lá |
| ✅ | **Depósito de Papel** `paperDepot` | Pilhas de papel até o teto, a uma faísca do fim | quando a história levar até lá |

## Sino Afundado (5)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Sino Afundado** `sunkenBell` | Só o telhado do templo ainda está acima da água | cena de rua, mercado |
| ✅ | **Degraus do Templo** `templeSteps` | Os degraus descem, e quem reza também | quando a história levar até lá |
| ✅ | **Templo do Sino Afundado** `templeHall` | O altar com a porta trancada por fora | cena de templo; abertura: Acólito |
| ✅ | **Passarelas Podres** `rottenWalkways` | Tábuas sobre o brejo, algumas só parecem inteiras | cena de mata, ruína |
| ✅ | **Casa dos Barqueiros** `ferrymenHouse` | Remos na parede e água debaixo do piso | cena de taverna, salão |

## Alto Brasão (4)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Alto Brasão** `highCrest` | A casa da colina, ainda com as luzes acesas | cena de rua, mata |
| ✅ | **Casa do Alto Brasão** `crestHouse` | Outra família come na mesa antiga | cena de salão; abertura: Herdeiro caído |
| ✅ | **Pátio das Terras** `landsYard` | A fila debaixo do carvalho velho | cena de mercado |
| ✅ | **Capela Raspada** `scrapedChapel` | Os nomes da família foram raspados das pedras | cena de templo |

## Estradas e lugares sem região (21)

| | Lugar | Desenho | Quando aparece |
|---|---|---|---|
| ✅ | **Estrada da Coroa** `crownRoad` | Estrada rápida, vigiada e conhecida | cena de estrada; viagem pela estrada |
| ✅ | **Trilha Escondida** `hiddenTrail` | Alguém precisa mostrar o caminho | viagem por trilha |
| ✅ | **Caminho Fechado** `closedRoad` | Passagem com portão, entre paredões | viagem por caminho fechado |
| ✅ | **Riacho da Estrada** `boarStream` | Onde algo com sede vem beber | pistas: `boarTrail`, `boarHunt`, `boarWater` |
| ✅ | **Taverna de Estrada** `roadsideInn` | Taverna qualquer, à beira da estrada | cena de taverna |
| ✅ | **Rua Escura** `backStreet` | Rua qualquer, tarde da noite | cena de rua, mercado |
| ✅ | **Mata Morta** `deadForest` | As árvores esfriaram primeiro | cena de mata |
| ✅ | **Planície de Cinza** `ashPlain` | Nove dias de nada entre duas cidades | quando a história levar até lá |
| ✅ | **Ruínas** `ruins` | A cidade de alguém, antes do frio | cena de ruína |
| ✅ | **Capela de Estrada** `roadShrine` | Lugar para rezar, para quem ainda consegue | cena de templo |
| ✅ | **Salão de Audiências** `audienceHall` | Tapetes, estandartes e ninguém sentado | cena de salão |
| ✅ | **Acampamento na Estrada** `roadCamp` | Um fogo, um vigia, nenhum nome | cena de acampamento |
| ✅ | **Casa Humilde** `humbleHouse` | Um cômodo só para tudo | pistas: `vadricCandle` |
| ✅ | **Porão** `cellar` | O que ninguém quer lá em cima | quando a história levar até lá |
| ✅ | **Túnel** `tunnel` | A outra saída que toda cidade tem | quando a história levar até lá |
| ✅ | **Caverna** `cave` | Caverna | quando a história levar até lá |
| ✅ | **Campo de Batalha** `battlefield` | O campo de batalha de ontem | quando a história levar até lá |
| ✅ | **Praça da Forca** `gallows` | A Coroa escreve suas sentenças em madeira | quando a história levar até lá |
| ✅ | **Passo Gelado** `mountainPass` | O vento lê nomes em voz alta | quando a história levar até lá |
| ✅ | **Telhados** `rooftops` | A cidade de onde os ladrões a veem | quando a história levar até lá |
| ✅ | **Enfermaria** `sickroom` | Fileiras de camas e uma vela para cada | quando a história levar até lá |
