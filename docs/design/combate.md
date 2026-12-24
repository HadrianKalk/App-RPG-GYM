# Combate: ler, responder e derrubar

Regras em vigor (decisões #85 a #87). Código: `lib/core/game/enemy_moves.dart` (tabela de
respostas e escolha do inimigo), `combat_turn.dart` (o turno), `class_skills.dart` (técnicas),
`enemy_repertoires.dart` (golpes de cada inimigo) e as constantes em `xp_rules.dart`.

![Telas do combate](combate.png)

## A ideia

O inimigo sempre avisa o que vai fazer. O jogador lê o aviso, descobre o tipo do golpe e
responde. Bater sem olhar quase sempre perde: contra a Sentinela, só golpear ganha 2% das
lutas; ler e responder, 68%.

## Os sete tipos de golpe

| Tipo | O que é | Resposta certa | Resposta ruim |
|---|---|---|---|
| Rápido | Curto, sem aviso longo | Aparar | — |
| Brutal | Lento, com o corpo todo | Esquivar | Aparar, Golpe Pesado |
| Varredura | Toma o chão inteiro | Defender | Aparar, Esquivar |
| Agarrão | Passa pela defesa | Golpe, Esquivar | Aparar, Defender |
| Preparação | Junta força para o turno seguinte | Golpe Pesado, Técnicas (interrompem) | — |
| Guarda | Fecha-se e recupera vida | Golpe Pesado | Golpe |
| Contragolpe | Espera o ataque | Defender, ou magia | Golpe, Golpe Pesado |

- **Golpe novo:** na primeira vez, a tela mostra só a frase do aviso. Depois de visto uma vez,
  o golpe ganha nome, tipo e ícone.
- **Chefe da história não estudado:** o tipo fica escondido até o herói estudar o chefe.
- **Finta:** cinco golpes têm aviso igual ao de outro. Depois de cair uma vez, a tela passa a
  avisar "Pode ser finta".

## O que o herói faz

| Ação | Efeito |
|---|---|
| Golpe | Dano comum, +3 de Foco |
| Golpe Pesado | 1,5× de dano, abre guardas, −2 para acertar, custa 4 de Foco e deixa o herói exposto |
| Defender | Metade do dano, +8 de Foco, cura um pouco; na hora certa, só 15% do dano |
| Esquivar / Aparar | Rola o d20 contra 8 + nível do inimigo ÷ 4; +5 de Foco ao acertar |
| Técnicas | Três por classe, nos níveis 1, 3 e 6 (48 no total) |
| Inspiração | Crítico garantido, uma vez por luta |
| Golpe Final | Só com o inimigo caído: não erra, é crítico e ignora armadura |

- **Abertura:** a resposta perfeita faz o próximo ataque doer 1,5×.
- **Postura:** golpes fortes, aparadas e interrupções enchem a barra do inimigo. Cheia, ele cai
  e perde o turno. A cada queda, a barra cresce 30%. Quem não pressiona a vê baixar.
- **Condições:** sangramento, queimadura, medo, armadura rachada e lentidão, dos dois lados.
- **Cansaço:** a partir do turno 10, todo golpe dói 8% a mais por turno, e o inimigo se cura menos.

## O que torna cada inimigo diferente

São 154 golpes. Cada inimigo da arena, das masmorras e da história tem o próprio repertório, com:

- **golpes e avisos** só dele, em pt-BR e inglês;
- **segunda fase**, com golpes novos ao perder vida;
- **postura** própria, de leve a muralha;
- **astúcia** de 0 a 3: quanto ele aprende com o que o herói repete. Alto, pune o hábito;
- **sequência fixa** em alguns: quem decora sabe o que vem.

As mecânicas antigas dos chefes (barreira, placas, selos, Travas, dados) continuam valendo.

## Equilíbrio medido

Simulação com heróis realistas; "só golpe" repete o ataque, "atento" lê e responde.

| Luta | Só golpe | Atento |
|---|---|---|
| Arena (seis inimigos) | 2% a 37% | 68% a 98% |
| Masmorras (três) | 1% a 30% | 73% a 96% |
| História comum, nível 1 | 31% | 66% |
| História comum, nível 8 | 85% | 97% |
| Chefe semanal com 3 selos, nível 4 / 6 / 9 / 14 | 0 / 1 / 8 / 27% | 16 / 55 / 88 / 95% |

Chefes da história, com Preparo no nível pedido, sem estudo → estudado: Brannoc 55 → 96%,
Morgrave 57 → 86%, Lúdrigo 41 → 90%. Ferrhold fica em 61% nos dois casos: a
medição já parte da Trava aberta, e as pistas que a abrem são quase todo o estudo dele. Os outros 14 têm golpes
prontos, mas ainda não têm capítulo na história.

São números de simulação: um jogador de verdade fica entre as duas colunas.

## Como adicionar

- **Um golpe:** acrescentar o `EnemyMove` em `enemy_repertoires.dart` e, em
  `l10n/content/foe_content_pt.dart` e `_en.dart`, as chaves `foe.<id>.name` e `foe.<id>.tell`.
- **Um inimigo:** uma entrada em `EnemyRepertoires.byEnemy` e a frase da segunda fase. Sem
  entrada, ele usa o repertório comum.
- **Uma técnica:** `class_skills.dart` e `technique_content_*.dart`.

Os testes falham se faltar texto. A tela não precisa mudar.
