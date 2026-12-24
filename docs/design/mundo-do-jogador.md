# O mundo do jogador — proposta de escopo

> **Status: escopo aprovado pelo usuário em 2026-12-23** (decisões #58 e #59).
> Etapas 1 (motor e salvamento), 2 (IA ligada ao motor), 3 (telas) e 4 (conteúdo
> e imprevistos) prontas. Próxima: 5 (narrador offline).

> **A premissa da seção 3 está sendo revista** em `historia-base.md` (decisão #67).

## 1. O que o usuário pediu
- Mundo sombrio, adulto, como história principal do jogo.
- Toda ação gera uma consequência e um teste de dado.
- O mundo muda conforme o jogador age, e isso fica salvo. Quem é agressivo passa
  a ser tratado como agressivo pelos NPCs.
- A IA costura tudo e sempre responde ao jogador.

## 2. O que existe hoje e o que falta
| Já existe | Falta |
|---|---|
| Narrador com IA e narrador offline | Registro de **como** o jogador age |
| Teste de d20 com atributos reais | Resultado além de "passou / falhou" |
| Memória com até 8 NPCs, 8 lugares e 6 resumos | Memória que não esquece quem importa |
| Atitude do NPC (aliado, neutro, hostil) | Motivo da atitude, medo, dívidas, morte |
| Campo `flags` para fatos do mundo | Alguém que preencha esse campo |
| Arco semanal com o Flagelo da semana | História que atravessa as semanas |

## 3. Contexto do mundo: três opções

### A. A Última Fornalha (recomendada)
O sol morreu há gerações. O que segura a noite são as Fornalhas, e quase todas
já apagaram. Toda pessoa nasce com uma Brasa no peito. Quem desiste esfria e
vira **Escória**: o corpo continua andando, a pessoa não está mais lá.

Os 18 Flagelos eram os guardiões das Fornalhas. Cada um desistiu do seu jeito, e
a desistência virou o vício que ele espalha.

**O segredo:** as Fornalhas que restam não queimam lenha. Queimam gente. O reino
sabe, e finge que não.

O herói é uma anomalia: a Brasa dele cresce com o próprio esforço. **O treino do
jogador é o único fogo que não precisa de vítima.** Por isso todos querem usá-lo,
e a pergunta da campanha é o que ele aceita sacrificar para manter a luz acesa.

*Por que recomendo:* explica o treino, os Flagelos e as brasas que já existem no
jogo, e coloca uma escolha moral no centro.

### B. O Reino dos Devedores
Toda força é emprestada de algo que vive debaixo da terra, e a cobrança vem em
lembranças, anos de vida ou filhos. Os Flagelos são os cobradores. O herói é o
único que não deve nada.

*Forte em:* pactos e tentação. *Fraco em:* exige reexplicar as brasas e a forja.

### C. A Estrada sem Rei
O rei morreu sem herdeiro. Vinte anos de guerra, fome e mercenários. Quase nada
de sobrenatural: o monstro é gente.

*Forte em:* política e traição. *Fraco em:* os Flagelos ficam deslocados.

### Facções (na opção A)
| Facção | Quer | Faz |
|---|---|---|
| **Coroa de Ferro** | Manter as Fornalhas acesas | Queima condenados, e condena quando falta gente |
| **Cinzentos** | Salvar quem está esfriando | Escondem pessoas que podem virar Escória a qualquer hora |
| **Casa do Sal** | Lucro | Compra e vende Brasas arrancadas |
| **Vigília Muda** | Apagar tudo | Acredita que a noite é misericórdia |

Nenhuma é boa. Ajudar uma sempre custa algo com outra.

## 4. Como o mundo guarda o jogador

Regra que não muda: **o motor decide, a IA narra.** A IA diz *o que* aconteceu,
escolhendo de uma lista fechada de feitos. O motor calcula quanto isso pesa.

### 4.1 Marcas (o caráter do herói)
Cinco eixos, movidos pelos feitos:

| Eixo | De um lado | Do outro |
|---|---|---|
| Sangue | Piedoso | Cruel |
| Palavra | Honrado | Traiçoeiro |
| Risco | Destemido | Cauteloso |
| Posse | Generoso | Ganancioso |
| Poder | Leal à ordem | Rebelde |

Cada lado tem três graus. Exemplo em Sangue: *Mão Pesada → Carrasco → Monstro*.
A Marca muda o teste (o Carrasco intimida com vantagem e pede confiança com
desvantagem), abre escolhas próprias e muda como o NPC recebe o herói. Ela não
some com o tempo: só feitos contrários a desfazem.

| Grau | Pontos no eixo | Efeito no teste ligado à Marca |
|---|---|---|
| 1 | 20 | +1 ou −1 |
| 2 | 50 | Vantagem ou desvantagem (dois dados) |
| 3 | 80 | Vantagem ou desvantagem, e +2 ou −2 |

Só muda o teste a Marca que as pessoas conhecem; ato secreto não conta.

### 4.2 Testemunhas
Um feito só vira fama se alguém viu e sobreviveu. Sem testemunha, vira
**segredo**, e segredo pode ser descoberto depois.

### 4.3 Pessoas
Cada NPC importante guarda: confiança, medo, o que viu o herói fazer, promessas e
dívidas, onde está e se está vivo. **Morte é permanente.** O mesmo ato pesa
diferente em cada um: a crueldade que afasta o ferreiro atrai a Casa do Sal.

Também guarda a **aparência**, contada quando a pessoa surge na história e fixa dali
em diante (decisão #93).

### 4.4 Fatos e regiões
"A ponte caiu", "a vila de Orsk queimou". Fato registrado não é desfeito nem
contradito pela IA. Cada região tem um estado (segura, tensa, tomada, em ruínas)
e uma facção no comando.

### 4.5 Sementes (a consequência que volta)
Todo feito sério planta uma semente com gatilho: daqui a algumas cenas, ao voltar
ao lugar ou na virada da semana. **É o motor que cobra, não a memória da IA.**
Assim a consequência acontece mesmo semanas depois.

## 5. O dado
Toda ação com intenção rola `1d20 + atributo + Marca`. Só olhar em volta ou
conversar sem querer nada não rola, para o dado não virar burocracia.

| Resultado | O que acontece |
|---|---|
| 1 natural | Desastre: o pior plausível, e fica registrado |
| Falha | Não consegue, e a situação piora |
| Falha por pouco | Consegue, **pagando um preço** |
| Sucesso | Consegue, com consequência normal |
| 20 natural | Consegue mais do que pediu |

Falhar nunca trava a história; leva para outro lugar. E falhar **não é sinônimo de luta**: a
consequência sai do catálogo `setbacks.dart` (decisão #89).

### Quando o herói cai
Pedido do usuário: cair fora do Hardcore deve custar status. Como fazer sem
apagar treino real (o `xp_ledger` é imutável, e atributo é esforço de verdade):

- **Ferida:** −2 no atributo ligado à queda, valendo nos testes e lutas da
  História. A ficha mostra os dois valores, por exemplo "Força 16 (14 ferido)".
- **Cura:** três atividades reais daquele atributo, em qualquer dia, ou sete
  dias corridos. O prazo existe para ninguém treinar machucado só para curar.
- No máximo três Feridas ao mesmo tempo.
- **Cicatriz:** fica para sempre depois da cura. Não tira status; os NPCs notam e
  a história lembra de onde veio.

Os números são ponto de partida e ficam junto das outras constantes de
balanceamento.

### O dia e a bolsa

O tempo e o corpo do herói cabem em quatro contadores (decisão #92, `survival.dart`):

| O quê | Como muda |
|---|---|
| **Dia** (manhã, tarde, noite) | Quatro cenas curtas, uma cena longa ou uma cena de viagem gastam um período |
| **Fome** | Sobe a cada período. Com fome: −10% de vida e −5% de dano. Dias sem comer: −20% e −15% |
| **Provisões** | Até 9. Uma é uma refeição; o herói janta antes de dormir, se tiver |
| **Moedas** | Lutas, um trabalho por dia e a própria história. Uma provisão custa 3 |

Virar a noite sem dormir cansa. Comprar e trabalhar só onde há gente.

## 6. Um exemplo
1. *Semana 1.* Um ladrão se rende. O jogador escreve "corto a mão dele". Rola
   Força e passa. Feito: *mutilou um rendido*, com testemunha (a filha do
   estalajadeiro). Sangue vai a **Mão Pesada**. Semente plantada: o ladrão vive.
2. *Semana 2.* Na estalagem, ninguém senta perto. O pai serve calado e cobra o
   dobro. Um recrutador da Coroa de Ferro oferece trabalho: "ouvi falar de você".
3. *Semana 4.* A semente vence. O ladrão, agora da Vigília Muda, reconhece o
   herói pela voz. E a menina é quem abre o portão para ele.

A IA escreveu as cenas. Quem lembrou, cobrou e pesou foi o motor.

## 7. O treino real dentro do mundo
- Atributos reais continuam sendo o bônus do dado.
- Treinos, missões e hábitos seguem enfraquecendo o Flagelo da semana.
- A Brasa do herói ilumina a região: semana ativa abre lugares e pessoas novas.
- **Descansar não é punido.** O mundo só avança quando o jogador joga; ninguém
  morre na história porque alguém ficou doente ou tirou folga.

### A semana dentro da campanha
A história é uma só e não recomeça na segunda-feira. O Flagelo da semana é o
problema do momento, sempre ligado a uma região:

| O que aconteceu | O que muda no mundo |
|---|---|
| Venceu | A região fica livre, e quem mora lá lembra |
| Lutou e perdeu | A região cai: gente foge ou morre, lojas fecham, inimigos ficam. Dá para retomar depois |
| Não jogou naquela semana | Nada se perde; a região só fica tensa |

## 8. "Sem censura": o que dá e o que não dá
- **Entra:** violência gráfica, horror, crueldade, tortura, traição, fanatismo,
  escravidão, decisões sem saída boa e finais ruins.
- **Entra com corte de cena:** romance, sedução, desejo, bordéis e amantes que
  viram aliados ou inimigos, sempre entre adultos. O ato em si não é descrito: a
  cena corta e volta com as consequências.
- **Fica fora:** sexo explícito, violência sexual mostrada em cena, qualquer
  conteúdo sexual com menores, e incentivo a automutilação, suicídio ou transtorno
  alimentar (o app cuida de treino e dieta).
- **Quando a IA recusa:** o jogador sempre vê um pop-up. Se o comando dele foi
  recusado, nada acontece na história e o texto fica no campo para ser reescrito.
  Se a recusa foi só para narrar um resultado, o dado ou a luta vale e o narrador
  offline conta a cena.
- **Lojas:** esse tom pede classificação adulta. Sugiro um ajuste de intensidade
  (*Sombrio* / *Brutal*) nas configurações.

## 9. IA: custo e confiança
- O estado completo fica no aparelho. A cada cena vão só as Marcas, os fatos do
  lugar, as 4 a 6 pessoas presentes e as sementes vencidas. O texto enviado não
  cresce com os meses de campanha.
- Botões de escolha já trazem o teste. Dá para rolar **antes** e chamar a IA uma
  vez, já com o resultado (hoje são duas chamadas). Texto livre continua com duas.
- Feito, NPC ou facção fora da lista é ignorado pelo motor.
- Sem internet, o narrador offline usa o mesmo estado, com textos mais simples.

## 10. Etapas
1. **(Pronta) Motor:** Marcas, feitos, pessoas, fatos, sementes e o dado em cinco
   resultados, em Dart puro e com testes. Banco v11, backup incluído.
2. **(Pronta) IA:** novo contrato de resposta, bíblia do mundo, filtros e recusa.
3. **(Pronta) Telas:** ficha de Marcas, pessoas conhecidas, regiões e crônica contínua.
4. **(Pronta) Conteúdo e imprevistos:** 12 pessoas fixas, lugares por região,
   abertura, segredo em sete pistas e eventos aleatórios que combinam com o que o
   jogador faz (decisão #62).
5. **Narrador offline** no mesmo nível de reação, com imprevistos e pistas.

As etapas 1 a 4 já entregam o que foi pedido; a última dá o mesmo sem rede.

## 11. Decisões
| # | Pergunta | Decisão do usuário |
|---|---|---|
| 1 | Qual contexto? | A Última Fornalha |
| 2 | Campanha contínua ou recomeço semanal? | Contínua, com a tabela "A semana dentro da campanha" (seção 7) |
| 3 | O herói pode morrer? | Não, fora do Hardcore. Cair abre uma Ferida que cura e vira cicatriz (seção 5) |
| 4 | Toda ação rola dado? | Toda ação com intenção; olhar e conversar à toa, não |
| 5 | Até onde vai o tom? | Violência, horror e crueldade; sexo só com corte de cena (seção 8) |
| 6 | E quando a IA recusa? | Sempre avisar o jogador com um pop-up (seção 8) |
