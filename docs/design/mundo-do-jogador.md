# O mundo do jogador — proposta de escopo

> **Status: proposta (2026-12-23). Nada disto está implementado.** Depende das
> cinco decisões do final. Quando aprovadas, viram item em `DECISIONS.md`.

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

### 4.2 Testemunhas
Um feito só vira fama se alguém viu e sobreviveu. Sem testemunha, vira
**segredo**, e segredo pode ser descoberto depois.

### 4.3 Pessoas
Cada NPC importante guarda: confiança, medo, o que viu o herói fazer, promessas e
dívidas, onde está e se está vivo. **Morte é permanente.** O mesmo ato pesa
diferente em cada um: a crueldade que afasta o ferreiro atrai a Casa do Sal.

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

Falhar nunca trava a história; leva para outro lugar.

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

## 8. "Sem censura": o que dá e o que não dá
- **Entra:** violência gráfica, horror, crueldade, tortura, traição, fanatismo,
  escravidão, decisões sem saída boa e finais ruins.
- **Fica fora:** sexo explícito, qualquer conteúdo sexual com menores, e incentivo
  a automutilação, suicídio ou transtorno alimentar (o app cuida de treino e dieta).
- **Limite externo:** o Gemini permite afrouxar os filtros, mas ainda pode recusar
  uma cena. Nesse caso, a cena é pedida de novo em tom mais contido, sem perder o
  resultado do dado.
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
1. **Motor:** Marcas, feitos, pessoas, fatos, sementes e o dado em cinco
   resultados, em Dart puro e com testes. Banco v11, backup incluído.
2. **IA:** novo contrato de resposta, bíblia do mundo, filtros e recusa.
3. **Telas:** ficha de Marcas, pessoas conhecidas, regiões e crônica contínua.
4. **Conteúdo:** facções, regiões, NPCs fixos, abertura e segredo revelado aos poucos.
5. **Narrador offline** no mesmo nível de reação.

As etapas 1 e 2 já entregam o que foi pedido; as outras dão profundidade.

## 11. Decisões
| # | Pergunta | Sugestão |
|---|---|---|
| 1 | Qual contexto? | **A Última Fornalha** |
| 2 | Campanha contínua ou recomeço semanal? | **Contínua**; o Flagelo da semana vira a crise do momento, e perder para ele deixa uma região cair |
| 3 | O herói pode morrer? | **Não**: cair custa uma cicatriz permanente e algo do mundo. Morte de verdade fica para o modo Hardcore |
| 4 | Toda ação rola dado? | **Toda ação com intenção**; olhar e conversar à toa, não |
| 5 | Até onde vai o tom? | Os limites da seção 8, com ajuste **Sombrio / Brutal** |
