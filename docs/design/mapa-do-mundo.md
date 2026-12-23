# O mapa do mundo

> **Status: aprovado pelo usuário e implementado** (2026-12-23). Continuação de
> `mundo-do-jogador.md`. Como ficou no código: decisões #64 a #66 e seção 9.

![Rascunho do mapa](mapa-do-mundo-rascunho.png)

O desenho sai de `tool/art/map_sketch.py`, que também gera o fundo usado no jogo
(`assets/map/realm.png`).

## 1. O problema
As seis regiões existem no motor (`WorldRegion`), mas não têm posição, vizinhos,
estradas nem distância. A IA pode levar o herói de uma ponta à outra em qualquer
cena, e "ir para algum lugar" não custa nada.

## 2. A forma do mundo
- **No centro, o Altar dos Soberanos:** a montanha da primeira Fornalha, apagada.
- **Em volta da montanha, seis cidades** (pedido do usuário: o meio estava vazio).
  É onde gente comum vive e onde cada herói começa.
- **Nas pontas, as outras cinco regiões de poder.** A leste, o lado da Coroa:
  Portão, Ponte e Santuário. A oeste, o lado escondido: Acampamento e Cripta.
- **O rio de metal frio** desce da montanha e passa sob a Ponte.
- **Nas bordas, a Noite.** Lugares novos entram por ali, sem refazer o mapa.

### As seis cidades
| Cidade | Onde | Como é |
|---|---|---|
| **Última Lenha** | Sul, no cruzamento | A maior que resta. Todo caminho passa por ela, e todo mundo tem um preço |
| **Vigia Torta** | Junto à muralha | Vila de guarnição. Metade serve à Coroa, metade enterra quem serviu |
| **Bigorna Fria** | Leste, à beira do rio | Cidade de forjas. A Coroa encomenda quase tudo |
| **Pena Quebrada** | Norte | Vila de copistas. Copiam os registros da Coroa e aprendem a não ler |
| **Sino Afundado** | Oeste, à beira do pântano | O templo afundou. O sino ainda toca debaixo d'água |
| **Alto Brasão** | Ao pé da montanha | Terras de uma família apagada da história |

## 3. As 18 Fornalhas
Cada Flagelo guardava uma Fornalha: 18 no total, três por região. A do Altar é a
primeira, a mãe das outras, e não conta entre elas. Só **três** ainda ardem, todas
na estrada da Coroa. As carroças lacradas passam pelas três.

Hoje o motor espalha os chefes pelas regiões na ordem da lista. Proposta com
sentido (três por região):

| Região | Flagelos |
|---|---|
| Portão de Obsidiana | Ferrhold (muralha), Brannoc (juramento), Morgrave (ferrugem) |
| Acampamento dos Cinzentos | Ossoryn (cinzas), Dubhan (dúvidas), Velkor (desespero) |
| Cripta Submersa | Vel'Morrow (névoa), Solenne (sombras), Zyrrha (enxame) |
| Ponte de Escória | Lúdrigo (apostas), Grothmaw (gula), Gorhul (ganchos) |
| Santuário das Runas | Envyra (rostos), Kaelith (insônia), Hrimvald (inverno) |
| Altar dos Soberanos | Valdrak (ego), Thargûn (montanha), Rhazz (rancor) |

## 4. Caminhos e viagem (aprovado)
- Só dá para ir a um lugar vizinho. Cada trecho custa de 1 a 3 cenas (no mapa, sem
  número é 1). O motor sabe o trecho; a IA narra.
- Durante o trecho o herói está **na estrada**. É onde cabem emboscada,
  perseguição e tempestade (os imprevistos da etapa 4).
- **Estrada da Coroa:** rápida e vigiada. **Trilha escondida:** alguém precisa
  mostrar. **Caminho fechado:** só abre com a história.
- Há dois jeitos de chegar ao Altar: por Pena Quebrada, com a Coroa, ou pelo Sino
  Afundado, com a Vigília. O escolhido diz de quem o herói ficou perto.
- O mapa começa coberto pela Noite. Um lugar aparece quando alguém fala dele ou
  quando o herói chega.
- Lugares, trechos e tipos ficam num catálogo do motor, como dados.

## 5. A Fornalha de um Flagelo caído (as três escolhas, aprovado)
| Escolha | O que dá | O que cobra |
|---|---|---|
| **Acender com a própria Brasa** | Luz sem vítima. A região fica segura e confia no herói | Seção 6 |
| **Deixar apagada** | Nada é cobrado do herói. A Vigília respeita | A região esfria: gente foge ou vira Escória, e quem ficou lembra |
| **Entregar a uma facção** | Favor de quem recebe, e luz | Depende de quem recebe (abaixo) |

- **Coroa:** luz forte, e a Contagem chega à região.
- **Casa do Sal:** luz para quem paga.
- **Cinzentos:** luz fraca, abrigo para todos, e a Coroa vem atrás.
- **Vigília:** promete cuidar dela, e a apaga.

O jogo não avisa o preço de entregar à Coroa. Quem achou as pistas já desconfia.

## 6. O peso de usar a própria Brasa
A Brasa do herói cresce com treino, então a Fornalha acesa passa a viver do
treino dele.

1. **Pedaço da Brasa:** cada Fornalha acesa tira **5% da vida máxima** nas lutas da
   história. Volta inteira se ela apagar ou for entregue.
2. **Limite de três ao mesmo tempo.** Com 18 no mundo, o herói não salva todo
   mundo. Para acender a quarta, precisa abrir mão de uma.
3. **Presa à meta semanal** que o jogador já escolheu:
   - Bateu a meta: ela segue acesa.
   - Uma semana abaixo: ela enfraquece, e a região comenta.
   - Duas seguidas: ela apaga. Quem confiou no herói sofre e lembra.
4. **O risco na história:** foi assim que os 18 guardiões começaram. Cada um
   acendeu uma Fornalha com a própria Brasa e um dia desistiu.

Cuidados: a meta é a mesma para uma ou três Fornalhas, então o jogo nunca pede
treino a mais. Há uma **pausa por lesão, doença ou viagem**, que congela as
Fornalhas sem punição (a sequência semanal de treinos ainda não tem pausa). XP e atributos conquistados nunca são tirados.

## 7. O começo de cada herói
Cada origem começa na sua cidade, com alguém conhecido, um problema e um primeiro
rumo. Os começos têm um ponto em comum: a Contagem chega, a vara estala na Brasa
do herói, e a registradora abre o segundo livro. Daí em diante ele precisa sair.

| Origem | Cidade | O que acontece | Quem | Primeiro rumo |
|---|---|---|---|---|
| Ex-Soldado | Vigia Torta | A antiga tropa faz a Contagem e pede que você segure a fila, como antes. Na fila está quem salvou a sua vida | Um companheiro de tropa | Portão |
| Erudito Exilado | Pena Quebrada | Você vive de copiar listas. Hoje copiou o próprio nome, com a data de amanhã | Quem lhe dá trabalho escondido | Santuário |
| Andarilho sem Nome | Última Lenha | Quem ia pagar a sua entrega amanhece sem vida, e a última pessoa vista com ele foi você | A dona da estalagem | Ponte |
| Acólito Desgarrado | Sino Afundado | O sino tocou debaixo d'água. Quem lhe ensinou a rezar esfriou de joelhos e se levantou | Seu mestre, já Escória | Cripta |
| Aprendiz de Ferreiro | Bigorna Fria | A Coroa encomenda uma grelha para a Fornalha. Você tira as medidas e elas não servem para lenha | Quem lhe ensinou o ofício | Portão |
| Herdeiro Caído | Alto Brasão | Você volta a uma casa com outro brasão na porta. Uma criada velha reconhece o seu rosto | A criada | Acampamento |
| Origem própria | O jogador escolhe | O começo comum, e a IA usa a história escrita por ele | Alguém da cidade | Livre |

- **Juramento:** a criação promete que "o narrador lembrará" dele, mas hoje ele é
  só guardado. Passa a ir para a IA e aparece no começo.
- A cena atual (Bento, Nara e Ilva na fila) não se perde: vira a chegada ao Portão.
- Os começos são escritos à mão em pt e en, iguais com ou sem IA. Campanhas já
  começadas continuam de onde estão.

## 8. Decisões
| # | Pergunta | Situação |
|---|---|---|
| 1 | Forma do mundo | Aprovado, com seis cidades no meio |
| 2 | Viajar custa de 1 a 3 cenas, só para vizinhos | Aprovado |
| 3 | O mapa começa coberto | Aprovado |
| 4 | Fornalha do Flagelo caído: as três escolhas | Aprovado |
| 5 | O peso da própria Brasa (seção 6) | Aprovado |
| 6 | Uma cidade inicial por origem (seção 7) | Aprovado |

## 9. O mapa dentro do jogo
Pedido do usuário: ver no jogo como está o andamento. O grupo **Mapa** da aba
História mostra:
- o desenho do mundo, que se arrasta e amplia, coberto pela Noite onde ninguém
  falou nada ao herói;
- onde o herói está, ou em que ponto da estrada;
- cada Fornalha acesa ou apagada, com moldura nas que vivem da Brasa dele;
- ao tocar num lugar: descrição, quem manda, fatos, Fornalhas e o botão Viajar;
- lugares descobertos, Fornalhas acesas de 18, pistas do segredo, poderes e o
  cartão "A sua Brasa no mundo", com a pausa.

A Fornalha pode ser decidida de qualquer lugar, a partir do aviso na Cena ou do
mapa. O texto da escolha **não diz** do que as outras Fornalhas vivem: isso é o
segredo.
