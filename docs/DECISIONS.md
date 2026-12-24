# DECISIONS — registro de decisões de design e arquitetura

_Decisões que não devem ser revertidas sem discussão. Adicione novas no fim,
numeradas. Se uma decisão for substituída, marque como **Substituída por #N**._

1. **Motor decide, UI exibe, IA narra.** IA nunca gera números de jogo.
2. **Livro-razão de XP imutável** como fonte de verdade do estado do herói.
3. **Atributos começam em 10**; modificador = ⌊(score−10)/2⌋.
4. **Custo de atributo:** 300 × (S−9)^1.5 XP para S→S+1.
5. **XP por nível:** round(150 × (L−1)² × 1.2 + 200 × (L−1)), níveis 1–20.
6. **XP base:** 1 min focado = 1 XP × intensidade (0.75 / 1.0 / 1.25);
   série efetiva = 4 XP × intensidade; PR = +25 XP.
7. **Retornos decrescentes diários por atributo:** 0–60 min 100%, 60–120 75%,
   120–180 50%, 180+ 25%.
8. **Classe emerge** dos 2 atributos com mais XP (tabela em `class_resolver.dart`);
   Aventureiro se dispersão < 60 XP ou < 12%.
9. **3 missões diárias determinísticas** (seed = AAAAMMDD): Superação, Dever da
   Classe, Desafio Diário. Recompensa: XP + Inspiração.
10. **Nome desacoplado** em `lib/app/brand.dart`; pacote `package:app`.
11. **Offline-first** com Drift/SQLite em todas as plataformas.
12. **Origem do herói é só narrativa** — nenhuma origem dá bônus numérico.
    Forma de tratamento (Herói/Heroína/Lenda) existe porque o pt-BR é flexionado.
13. **Missões avançam só por ações registradas**, nunca por botão manual.
    Séries contam para missões em séries; minutos do treino são divididos entre
    atributos pela proporção de séries (teto 180 min/treino); sono ≥ 8h conclui
    a missão de CON; o "XP de sono" não conta como minutos.
14. **Missões do dia são sorteadas antes do XP da primeira ação do dia.**
15. **Inspiração = nº de missões diárias cumpridas** (derivado do livro-razão).
16. **Modularidade > velocidade**: catálogos como dados, features isoladas
    (ver AGENTS.md §2).
17. **Idiomas pt-BR + en** desde a Fase 1; conteúdo de jogo também é traduzido.
18. **Comentários de código em inglês.**
19. **Rotinas**: 4 modelos fixos (Push, Pull, Legs, Cardio & Mobilidade) como
    ponto de partida + rotinas personalizadas criadas pelo usuário com
    exercícios do catálogo.
20. **Visual pixel art (revamp)**: fonte **Jersey 10** (títulos, números,
    botões, rótulos) + **Inter** (texto corrido). Molduras com cantos em
    degrau, barras segmentadas, ícones em pixel. Fontes empacotadas como
    assets (offline), sem baixar do Google em runtime.
    Referência aprovada: `docs/design/prototype-pixel-v1.png`.
21. **Sequência semanal** em vez de diária: meta padrão **3 treinos/semana**
    (ajustável no perfil); a sequência conta semanas seguidas com a meta
    cumprida. Calendário do mês mostra os dias treinados (sem contador que zera).
22. **Bônus por consistência** (valores em `xp_rules.dart`, ajustáveis):
    - *Meta Cumprida*: +50 XP ao atingir a meta da semana.
    - *Além do Dever*: cada treino acima da meta na semana: +15, +20, +25…
      (até 7 treinos/semana).
    - *Chama da Constância*: +10% nos bônus semanais por semana seguida com
      meta cumprida (máx. +50%).
    - Toda recompensa aparece **com o motivo** na tela "Treino Concluído",
      linha por linha, para reforçar a sensação de conquista.
23. **Configurações**: idioma (aparelho / pt / en) e estilo de fonte de
    destaque (Pixel = Jersey 10 / Clássica = Cinzel). Texto corrido sempre Inter.
    Idioma do aparelho não suportado → inglês.
24. **Créditos**: tela em Configurações › Créditos, lista em
    `lib/features/settings/domain/credits.dart`. Primeiro nome: Leonardo Heck
    (Apoio e ideias).
25. **Constituição = saúde**: além de cardio e sono, CON passa a incluir
    hidratação (meta diária de água) e adesão à dieta (check-in diário).
    Implementar junto do registro de atividades (item 4 do STATUS). Sem
    alegações médicas; metas ajustáveis pelo usuário.
26. **Catálogo de exercícios sincronizado** a cada inicialização a partir de
    `exercise_seed.dart` (upsert), com taxonomia normalizada
    (`MuscleGroup`, `Equipment`, `SetTracking`).
27. **Rotinas**: modelos fixos são dados em `lib/data/seed/routine_seed.dart`
    (nomes traduzidos via `routine.<id>.*`); rotinas personalizadas ficam no
    banco (`routines` + `routine_exercises`). A UI só vê `Routine`.
    Modelos podem ser **copiados** para "Minhas Rotinas" e editados.
28. **Séries por tipo** (`SetTracking`): peso×reps, só reps ou tempo.
    XP de série por tempo = 1 XP/min, mínimo de uma série comum (4 XP).
29. **Recorde Pessoal**: a primeira marca de um exercício é só *baseline*
    (sem bônus). Bônus de PR só ao bater marca existente, no máximo **1 por
    exercício por treino**. Todo XP (séries e PRs) é concedido **ao finalizar**
    o treino — desmarcar séries ou descartar o treino nunca deixa XP órfão.
30. **Pré-preenchimento**: ao iniciar rotina/adicionar exercício, cada série
    copia a série correspondente do último treino finalizado com aquele
    exercício; sem histórico, usa a meta da rotina.
31. **Origem personalizada** do herói: opção "Origem própria" com nome
    (obrigatório, até 32) e história (opcional, até 240). Só narrativa.
32. **Meta semanal conta DIAS de treino**, não sessões (evita farm com vários
    treinos curtos no mesmo dia). Bônus semanais só no **primeiro treino de
    cada dia**; a tela de recompensas explica quando não houve bônus.
    Semanas começam na segunda-feira (ISO).
33. **Meta semanal fica no herói** (tabela `heroes.weekly_goal`, 1–7, padrão 3),
    não nas preferências: é estado de jogo que afeta XP.
34. **Bônus semanal no livro-razão** (`XpSource.weeklyBonus`) é dividido
    entre os atributos treinados naquele treino, na proporção do XP das séries.
35. **Chama da Constância** conta a semana atual a partir do momento em que a
    meta é batida; semana em andamento nunca quebra a sequência.
36. **Catálogo de atividades (`ActivityCatalog`)**: hábitos fora da musculação
    (CAR, DES, SAB, INT, CON) são dados em `lib/core/game/activity_catalog.dart`,
    traduzidos via `activity.<id>.name`/`.description`, além de atividade
    personalizada com título, atributo, duração e intensidade.
37. **Saúde em Constituição (Hidratação & Dieta)**:
    - Hidratação em copos de 250 ml (`heroes.water_goal_cups`, 4–16, padrão 8).
      Cada copo novo até a meta concede +2 XP de CON; atingir a meta diária
      concede +10 XP bônus e +10 min na missão de CON. A marca d'água
      (`rewarded_water_cups` em `daily_health_logs`) impede farm com `-1/+1`
      preservando o livro-razão append-only.
    - Check-in diário de nutrição (1× por dia): Plano cumprido (+25 XP base,
      +10 min na missão de CON) ou Parcial (+12 XP base, +5 min na missão).
38. **Curva diária unificada por atributo (anti-burla sem frustrar):**
    - Todas as fontes de esforço (`workoutSet`, `pomodoroStudy`, `sleep`,
      `activity`, `hydration`, `nutrition`) passam pela curva diária do
      atributo: `0–60: 100%`, `60–120: 75%`, `120–180: 50%`, `180–300: 25%`,
      `300+: 0%` (teto diário de 165 XP de esforço por atributo).
    - Bônus motivacionais (`personalRecord`, `dailyQuest`, `weeklyBonus`,
      bônus de meta de água) **nunca** sofrem redução e **não** consomem a
      curva de esforço diário.
39. **Guia de execução ("?") em cada exercício:** passo a passo de execução e
    postura em `exercise.<id>.guide` (pt-BR e en) exibido em modal pixel a
    partir do treino ativo, seletor de exercícios e editor de rotinas.
40. **Combate sem XP (regras-base da Arena / Dungeon / Torneios):**
    - Nenhum modo de combate concede XP. Toda evolução numérica (nível e
      atributos) vem exclusivamente de hábitos e esforço no mundo real.
    - Recompensas dos modos de combate: **itens cosméticos e títulos**.
    - Pilares: **Arena** (duelos 1v1 contra NPCs), **Torneios** (chaves de
      múltiplos adversários com fator de escala `statScale` de `0.85×` a `1.30×`
      conforme o nível do torneio e recuperação parcial de `+35% PV` e `+50% Foco`
      entre rodadas) e **Dungeon** (exploração por salas/nós usando todos os 6
      atributos).
41. **Seleção de classe com pré-requisito de atributos (`ClassResolver`):**
    - `Aventureiro` e a classe emergente natural (`resolveClass`) estão sempre
      desbloqueados.
    - Qualquer uma das 15 classes híbridas é desbloqueada assim que seus dois
      atributos (`primary` e `secondary`) atingem pelo menos pontuação **12**
      (modificador **+1** no D&D 5e).
    - O jogador pode alternar livremente entre suas classes desbloqueadas (ou
      manter no modo Automático/Emergente) na ficha do herói, alterando também
      sua habilidade assinada na Arena e nos Torneios.
42. **Motor de Combate Tático em Turnos e Habilidades Inspiradas no D&D 5e (`combat.dart`):**
    - Combate 1v1 em turnos onde todos os 6 atributos têm função clara:
      - **FOR**: poder de golpe físico e penetração de guarda;
      - **DES**: iniciativa, chance de esquiva, chance de crítico e poder ágil;
      - **CON**: HP máximo e defesa física;
      - **INT**: reserva máxima de Foco (energia de habilidade) e poder arcano;
      - **SAB**: eficiência de cura, recuperação ao defender e leitura de intenção;
      - **CAR**: chance de crítico, multiplicador de presença e poder da Inspiração Heroica.
    - As 16 classes possuem habilidades assinadas inspiradas nos arquétipos do
      D&D 5e (*Surto de Ação*, *Fúria Ancestral*, *Destruição Divina*, *Ataque
      Furtivo*, *Ataque Atordoante*, *Rajada Mística*, *Chama Sagrada*, etc.).
    - O oponente telegrafa sua intenção (*Ataque*, *Golpe Pesado*, *Guarda*),
      premiando o uso tático de **Defender** ou **Atordoar**.
    - Fichas de entrada da Arena (`ArenaTokenRules`): 2 entradas grátis/dia + 1
      por treino concluído + 1 por missão diária cumprida + 1 por hábito de
      saúde (meta de água ou check-in de dieta).
43. **Rolagem `1d20 + Atributo + Proficiência` vs Classe de Armadura (`CA/AC`) e Classe de Dificuldade (`CD/DC`):**
    - Todo ataque do herói (`basicStrike`, `classSkill`) e toda provação de sala
      de masmorra rola `1d20 + mod(Atributo) + Bônus de Proficiência` contra a
      `CA` do oponente (ou `CD` da sala).
    - **20 Natural (ou Inspiração Heroica):** acerto crítico automático (`2.0×`
      de dano) com destaque dourado no dado d20 animado.
    - **1 Natural (Falha Absurda / *Critical Fumble*):** erro automático e o
      herói abre a guarda, sofrendo `6%` do PV máximo como dano de recuo.
    - **Acerto (`total >= CA`):** tanto a chance de acerto quanto o multiplicador
      de precisão do dano escalam com `d20 + mod(Atributo)`.
44. **Aba exclusiva de Combate (`PixelNavBar`) + Central de Modos + Dungeons (Etapa 5D):**
    - O combate vive na 5ª aba da barra inferior (`/combat`), mantendo a aba do
      Herói limpa e dedicada à ficha.
    - A Central de Combate apresenta 4 retângulos de seleção empilhados:
      1. **Modo História · Crônicas da Forja** (no topo, em destaque, bloqueado
         com badge `EM BREVE · FASE 2`);
      2. **Arena de Duelos (1v1)**;
      3. **Torneios da Forja (Gauntlet)**;
      4. **Masmorras Profundas (Dungeons — `DungeonCatalog`)**: 3 masmorras de
         múltiplas salas que testam todos os 6 atributos no d20 antes do Chefe
         final, concedendo títulos e cosméticos exclusivos (zero XP).
45. **Modo Tester / Sandbox (`TesterModeState` / `TesterPanelSheet`):**
    - Pode ser ativado por `--dart-define=TESTER_MODE=true` ou diretamente pelo
      botão **Modo Tester** na Central de Combate e nas Configurações.
    - Sobrescreve os 6 atributos (`8..30`), fichas de combate infinitas,
      Inspiração e permite forçar `20` (Crítico) ou `1` (Falha Absurda) no d20
      em memória (`CharacterState.fromOverrideScores`), sem jamais violar a
      imutabilidade do `xp_ledger`.
46. **Sistema Paper-Doll Customizável 16-bit (`28×36 px`) + Sprites de Oponentes (Etapa 6A):**
    - Estilo visual adotado: **Action-RPG 16-bit intermediário (`28×36` pixels)**,
      inspirado na referência do *Espadachim Negro (Berserk)* com contorno escuro
      (`#0F0F12`) e sombreamento automático de 3 tons (*highlight*, *base*,
      *shadow*) por camada.
    - Modelo puro no motor (`lib/core/game/hero_appearance.dart`): `HeroAppearance`
      configura independentemente `SkinTone` (6 tons), `EyeStyle` (5 estilos,
      incluindo cicatriz de 1 olho), `EyeColor` (6 cores), `HairStyle` (8 estilos,
      incluindo espetado com mecha branca, capuz e elmo), `HairColor` (6 cores),
      `BeardStyle` (5 estilos), `TorsoStyle` (6 camisas/armaduras), `LegsStyle`
      (6 calças/grevas), `BootsStyle` (6 botas/calçados), `BackStyle` (6 capas e
      armas nas costas, incluindo Espadão + Capa) e `OutfitTint` (6 paletas),
      além de **7 arquétipos pré-prontos (`HeroAppearancePreset`)**.
    - Persistido em `heroes.appearance` (schema v9) no formato extensível
      `chave=valor;...` e editável tanto no Onboarding quanto a qualquer momento
      na Ficha do Herói (`HeroCustomizationSheet`).
    - Oponentes da Arena, Torneios e Chefes de Masmorra possuem sprites próprios
      em `OpponentSprites` / `OpponentAvatar`.
47. **Palco de Batalha 16-bit e Animações Específicas por Arma/Classe (`AttackAnimationKind` + `CombatStageWidget`, Etapa 6B):**
    - Em combate (`ArenaScreen`), um palco visual 16-bit (`CombatStageWidget`)
      posiciona o Herói à esquerda e o Oponente à direita (espelhado
      horizontalmente) sobre o piso de pedra da forja sob o céu noturno.
    - `HeroAppearance.resolveAttackAnimation` resolve deterministicamente a
      animação do turno com base na `CharacterClass`, na arma equipada em
      `BackStyle` e na ação (`basicStrike`, `classSkill`, `defend`):
      1. `greatswordCleave`: Espadão Colossal em mãos (`HeroPose.attackGreatsword`) + arco cortante carmesim/aço;
      2. `staffArcaneCast`: Cajado Rúnico erguido (`HeroPose.attackStaff`) + círculo rúnico + orbe/feixe arcano que viaja até o inimigo e explode (Mago, Feiticeiro, Bruxo, Artífice ou Cajado equipado);
      3. `daggerShadowFlurry`: Adagas Gêmeas em mãos (`HeroPose.attackDaggers`) + investida rápida com rastro de sombra e corte duplo em `X` (Ladino);
      4. `bowPiercingShot`: Arco Longo esticado (`HeroPose.attackBow`) + disparo de flecha veloz com anéis de vento (Patrulheiro);
      5. `martialKiStrike`: Palma/Punho de Ki (`HeroPose.attackMartial`) + ondas de choque concêntricas douradas/jade (Monge);
      6. `holyRadiantSmite`: Espada Sagrada erguida (`HeroPose.attackHolyBlade`) + pilar vertical de luz divina e cruz radiante (Paladino, Templário, Clérigo);
      7. `eldritchRunicSlash`: Lâmina Rúnica + relâmpago arcano azul (Cavaleiro Arcano);
      8. `primalSongWave`: Ondas de ressonância e espinhos primais brotando sob o alvo (Druida, Bardo);
      9. `defensiveGuard`: Escudo forjado erguido (`HeroPose.guard`) + barreira protetora dourada.
    - Inclui respiração *idle* contínua, *hit flash/shake* ao receber dano,
      recuo de esquiva e popups flutuantes (`-Dano`, `CRIT!`, `FALHA 1!`,
      `+PV`, `ATORDOADO!`, `ESQUIVOU!`).
48. **Mini-Janela Interativa do d20 + Efeitos Sonoros Dark Fantasy Offline (Etapa 6C):**
    - Ao atacar na Arena/Torneio ou rolar uma provação de Masmorra, uma
      mini-janela central (`showInteractiveD20RollDialog`) solicita o toque do
      jogador no dado d20; ao tocar, o dado cai quicando na mesa de pedra, gira
      e revela o número natural (`1..20`) com a fórmula completa antes de
      disparar a animação da arma no palco. O número rolado é passado
      determinísticamente para `CombatEngine` (`forcedD20`).
    - Áudio 100% offline via síntese procedural PCM WAV 16-bit (`WavSynth` +
      `SoundService`), com reprodução nativa sem plugins extras no Windows
      (`winmm.dll!PlaySoundA` via `dart:ffi`) e fallback seguro em outras
      plataformas/testes, controlado por `settings.soundEnabled`.
49. **Arquitetura da Fase 2 — Modo História Interativo ("Mestre + Gatilhos de Motor"):**
    - O Modo História é uma campanha narrativa aberta conduzida pelo Mestre
      (`StoryNarrator`), conectada diretamente ao motor de regras (`story.dart`
      e `combat.dart`) por um protocolo estruturado de gatilhos:
      - `narrative`: diálogo/exploração livre;
      - `skillCheck`: pedido de teste em `Attribute` com dificuldade decidida
        pelo motor, resolvido na mini-janela `D20RollDialog` com opção de gastar
        **Inspiração** (`XpSource.inspirationSpend`) para re-rolar;
      - `combatTrigger`: transição direta para o palco 16-bit (`CombatStageWidget`
        + `CombatEngine`) com resultado devolvido ao Mestre após Vitória/Derrota.
    - Ritmo: **1 Arco Semanal com Capítulos livres (sem trava diária por enquanto)**,
      estruturado atrás de uma política (`StoryQuotaPolicy`) pronta para aplicar
      limites no futuro plano gratuito vs. ilimitado no plano pago.
    - Offline-first: `TemplateStoryNarrator` funciona 100% sem rede;
      `RemoteAiStoryNarrator` usará **BYOK** (chave Gemini própria salva
      localmente nas Configurações do dispositivo) por enquanto, com interface
      pronta para migrar para proxy/Edge Function no futuro e fallback automático
      para o narrador offline.
50. **18 Chefes Semanais Lendários (Catálogo Seguro + Mecânicas D&D 5e):**
    - Nova categoria de oponentes (`LegendaryBossSpec` em `combat.dart`) como
      Chefes Semanais do Modo História (e acessíveis para treino no Modo Tester).
    - **Nomes e habilidades Dark Fantasy originais** com inspiração reconhecível
      mas sem marcas/nomes literais de terceiros (Satorion, Ryomoth, Gonnir,
      Netherion, Meruvor, Kakarion, Toshirion, Aforion, Lord Vadric, Vegor,
      Naruval, Sasukar, Arthorius, Gerric, Kaibaron, Saurath, Erendir, Reinor).
    - Combinam 9 blocos mecânicos modulares no motor (`infinityBarrier`,
      `bleedSanctuary`, `telegraphedTriad`, `counterStance`, `tacticalAdaptation`,
      `multiPhaseAwakening`, `armorPlates`, `focusDrainAndBurn`,
      `powerStealOrSurge`).
    - **Disciplina real enfraquece o Chefe:** metas cumpridas na semana (treinos,
      hidratação, dieta, sono, missões) acumulam **Selos de Enfraquecimento**
      que reduzem PV, CA ou severidade das passivas do Chefe Lendário no Dia 7.
      Recompensas seguem Decisão #40 (**0 XP**; Títulos e Cosméticos Lendários).
51. **Backup & Restauração Portável (JSON):**
    - Para proteger o progresso dos usuários (especialmente no PWA do Safari/iOS),
      as Configurações oferecem Exportar e Importar snapshot JSON completo de
      treinos, rotinas, atividades, saúde, livro-razão de XP, herói e campanha.
53. **Arte dos personagens: estilo chibi 28×36** (aprovado pelo usuário; a
    tentativa 64×72 da #52 foi revertida):
    - Proporção chibi (cabelo/cabeça ≈ metade da altura), contorno preto
      grosso, 2–3 tons chapados por material, capas envolvendo o corpo.
    - **Fonte de verdade:** `tool/art/chibi_gen.py` → gera
      `lib/app/ui/paper_doll/chibi_layers.g.dart`. Cada peça é feita sobre
      **moldes do corpo** (poses parado/flexionando) para tudo se alinhar;
      cabelo espetado e rosto do herói vêm direto do protótipo aprovado.
      `tool/art/chibi_preview.py` gera a galeria PNG (paletas reais).
    - Nova camada `backFront.<estilo>` (parte da frente da capa, sobre o tronco).
    - Mesmas 11 categorias, tamanho e paleta de antes; inimigos herdam o estilo.
    - **Regra:** nenhuma troca de arte em massa sem protótipo aprovado.
54. **Arte dos personagens: vista lateral 3/4 de 64 px** (substitui a #53;
    aprovada pelo usuário a partir do trio guerreiro/bruxa/carniçal):
    - Todos olham para a direita (inimigos são espelhados), postura relaxada,
      contorno preto, 5 tons por material, dithering.
    - **Fonte de verdade:** `tool/art/forge/`. Rodar
      `python3 tool/art/forge/build.py` (`--preview DIR` gera galerias PNG).
      Nunca editar os `.g.dart`.
    - Herói: camadas pintadas com (material, tom); o app aplica as cores do
      jogador. Ordem das camadas: `HeroPaperDoll.compose` = `compose()` do gerador.
    - Criaturas: sprite inteiro com cores fixas, 64–84 px de largura.
    - Novo oponente = desenho em `creatures.py` (ou uma aparência) + uma linha em
      `OpponentSprites.looks`.
    - Continua valendo: nenhuma troca de arte em massa sem protótipo aprovado.
55. **Os 18 chefes são os Flagelos** (nomes, história, títulos e cosméticos
    originais; atualiza os nomes da #50): cada um encarna um vício que afasta a
    pessoa do treino. Mecânicas e números não mudaram. Os ids internos
    (`boss_satorion`…) ficam, porque o progresso salvo aponta para eles.
56. **Cenários e ícones seguem a arte da #54** (protótipo aprovado):
    - Cenários de 240×100 px sem contorno preto e com pouco contraste, para os
      lutadores se destacarem. São PNG (redesenhar 24 mil pixels por quadro
      pesaria); a fase 0 é a imagem inteira e as outras só o que muda.
    - O cenário vem do tipo de batalha (`StageBackdrops.bySetting`), com exceção
      possível por oponente (`byOpponent`).
    - Ícones têm dois níveis: arte 20×20 (18 px ou mais) e traço 8×8 (menores).
57. **Navegação: tudo que evolui o herói fica em Atividades; a história tem aba
    própria** (pedido do usuário; atualiza a #44 e a #49):
    - Abas: Herói · Atividades · História · Missões · Combate.
    - Grupos de Atividades são dados (`ActivitySection`): novo grupo = um valor
      no enum + seu conteúdo. `ActivitySection.forAttribute` diz onde cada
      atributo evolui.
    - A Central de Combate fica só com batalhas avulsas. Lutas da história são
      abertas e narradas pela aba História.
58. **O mundo do jogador é persistente e pertence ao motor** (escopo completo em
    `docs/design/mundo-do-jogador.md`, aprovado pelo usuário):
    - Contexto **A Última Fornalha**; uma campanha só, sem recomeço semanal. O
      Flagelo da semana ameaça uma região fixa (`WorldRegion.forBoss`).
    - A IA só diz *o que* aconteceu, com nomes de listas fechadas (`DeedKind`,
      `Faction`, `WorldRegion`). Pontos, confiança, medo, fama e sementes são
      calculados em `WorldEngine`. Nome fora da lista é ignorado.
    - Marcas (quem o herói é) e fama (o que sabem dele) são separadas: ato sem
      testemunha viva é segredo.
    - **Ferida:** −2 no atributo só na História, até 3 abertas. Cura com 3
      atividades reais do atributo (um treino conta uma vez) ou 7 dias, e vira
      cicatriz. O atributo real e o `xp_ledger` nunca mudam.
    - Salvamento em `world_records` (schema v11): um registro JSON por pessoa,
      feito, fato, semente e ferida. Tipo ou campo novo não exige migração. Os
      nomes dos enums são gravados: nunca renomear nem remover.
59. **Recusa da IA sempre avisa o jogador com pop-up** (pedido do usuário; vale
    para qualquer IA do jogo, atual ou futura):
    - Comando recusado: nada muda, nenhum dado rola, o texto fica no campo.
    - Resultado recusado: o dado ou a luta vale e o narrador offline conta.
    - Recusa não é falha: não tenta outro modelo. O narrador devolve
      `aiRefused` e a tela chama `showAiRefusalDialog`.
60. **Como a IA conversa com o mundo** (etapa 2 da #58):
    - A IA **não recebe a resposta do segredo** das Fornalhas, só a ordem de
      deixar sinais. Com a resposta no texto, ela a entregou na segunda cena. Quem
      decide a hora de revelar será o motor (etapa 4).
    - Escolha com teste rola primeiro e chama a IA uma vez. Texto livre usa duas
      chamadas: a primeira diz o que testar, a segunda conta o resultado.
    - A Inspiração é gasta antes de a cena ser contada, porque a cena já traz
      consequências. Dado lançado não pode ser evitado.
    - Vítima que não percebeu (`targetUnaware`) só reage quando o ato é revelado.
    - Semente vencida só é gasta quando a IA narra; offline ela espera.
    - Perder para o Flagelo fere o atributo dele; para outro oponente, o atributo
      com que o herói ataca.
61. **O que o jogador vê do próprio mundo** (etapa 3 da #58):
    - A aba História usa grupos definidos como dados (`StorySection`), no mesmo
      padrão de Atividades (#57).
    - O jogador vê os próprios segredos e quanto falta para o próximo grau de uma
      Marca. De pessoas e poderes vê só palavras ("desconfia de você"), nunca os
      pontos de confiança, medo ou reputação.
    - Sementes não aparecem: a consequência deve surpreender.
62. **Imprevistos, segredo e pessoas fixas** (etapa 4 da #58; imprevistos são
    pedido do usuário):
    - O motor decide **se** e **quais** eventos cabem (lugar, fama, inimigos, os
      últimos usados); a IA escolhe um entre três e o narra. Nunca há dois
      seguidos, e a chance sobe a cada cena calma.
    - Por cena entra uma coisa só, nesta ordem: consequência que volta, pista,
      imprevisto. Nada interrompe uma luta que o jogador pediu.
    - Oferta que a IA não usou volta depois. O evento para no momento em que o
      herói precisa reagir; a IA não decide por ele.
    - O segredo tem sete pistas em ordem, cada uma ligada a uma região ou a uma
      espera máxima. A IA nunca recebe a pista seguinte.
    - Temperamento e poder das pessoas fixas vêm do catálogo, não da IA.
    - A abertura é escrita à mão, igual com ou sem IA, e muda um parágrafo pela
      origem do herói.
63. **Chefe semanal em grupo próprio** (pedido do usuário): a Cena mostra só a
    história. O Flagelo da semana fica no grupo "Chefe" da aba História, e não na
    aba Combate, porque a luta com ele pertence à campanha e muda o mundo.
64. **Mapa e viagens** (`docs/design/mapa-do-mundo.md`, aprovado pelo usuário):
    - Lugares, caminhos e posições são dados. O motor guarda vizinhança e custo;
      as coordenadas do desenho ficam só na tela (`realm_map_layout.dart`).
    - Uma viagem de N cenas são N cenas na estrada, e a seguinte já é a chegada.
      A IA pode propor a viagem, nunca pular a estrada.
    - O mapa começa coberto. Trilhas escondidas aparecem para quem fica no lugar;
      as passagens do Altar dependem da reputação com quem as guarda, mas a saída
      é sempre livre, para ninguém ficar preso.
    - Cada Flagelo passou a morar na região do seu tema (antes era a ordem da
      lista).
65. **Um começo por origem:** cidade, pessoa, problema e primeiro rumo próprios,
    escritos à mão e iguais com ou sem IA. A origem própria escolhe a cidade na
    criação. O juramento entra no começo e vai para a IA.
66. **O peso da própria Brasa:**
    - Cada Fornalha mantida tira 5% da vida máxima só nas lutas da história; no
      máximo três ao mesmo tempo. XP e atributos nunca são tirados.
    - Uma semana abaixo da meta enfraquece, duas seguidas apagam. A semana em que
      foi acesa e a da volta de uma pausa não são julgadas. A meta não aumenta com
      mais Fornalhas.
    - A pausa por lesão, doença ou viagem congela as Fornalhas e não zera uma
      semana já perdida.
    - Nem o pop-up nem o prompt dizem do que as outras Fornalhas vivem: é o
      segredo da história.
67. **Nova base da história** (direção do usuário; `docs/design/historia-base.md`):
    - O fogo é racionado pela Coroa, em vez de estar morrendo. Alguns chefes vieram
      do círculo da chama, romperam com ela e fundaram poderes rivais. O herói
      reforja e unifica o reino com a Brasa do próprio esforço.
    - O final é aberto e nasce das ações do jogador, de pacifista a novo rei.
    - Motivo: a base anterior, de sacrifício para manter o fogo, ficou parecida com
      Dark Souls. Substitui a premissa da #58; as mecânicas continuam.
    - Ainda em aberto: o novo segredo, quais chefes eram da corte e quem é a Coroa.
68. **Chefe resolvido e jogo quase infinito** (aprovado "por enquanto" pelo usuário):
    - Na história, chefe morto nunca volta, e não lutar não custa nada. A parte do
      calendário foi trocada pela #69.
    - O jogo deve ser quase infinito e difícil de zerar: mais chefes podem ser
      criados, e haverá herdeiros. Como eles nascem, e as Eras, ainda são sugestão
      (`historia-base.md`, seção 6).
    - Implementado na #74, menos herdeiros e Eras.
69. **Chefe semanal só no Combate** (ideia do usuário; substitui a #63 e a tabela "A
    semana dentro da campanha" da #58 quando for implementada):
    - O modo semanal é igual para todos e não muda a história. A história é
      individual, com os chefes no mapa.
    - O que liga o treino à história é o **Preparo** (#70).
    - Implementado na #74.
70. **Preparo e estudo de cada chefe** (aprovado pelo usuário):
    - Um ponto por dia de treino, até a meta semanal do jogador, abre o confronto. Não
      vence nem diminui com descanso (`historia-base.md`, seção 5).
    - Cada chefe é estudado na história, com pessoas e lugares, e cada um tem a sua
      mecânica e a sua dificuldade de extrair informação. As fichas são definidas uma
      a uma com o usuário (`chefes-da-historia.md`).
    - **Aliado na luta** (ideia do usuário): investigar bem pode render uma pessoa que
      luta ao lado do herói contra aquele chefe. Ela age sozinha e dá um dano pequeno.
      A primeira é Iria, escudeira de Brannoc. Só na história.
    - **Caminho escondido** (ideia do usuário): quem explora pode vencer sem matar. A
      filha de Ferrhold está viva; levá-la até ele conquista a amizade dele.
    - **Nem todo chefe tem aliado** (decisão do usuário): só quando a história pede.
      Morgrave não tem.
    - **Quem sabe conduz** (ideia do usuário): a informação que decide um chefe está com
      uma pessoa do lugar, e a IA conduz a conversa até ela. O motor guarda o que é
      sabido e em que passo está. Com Morgrave, é Noêmia, que recusou o contrato.
    - **Confronto próprio** (ideia do usuário): Lúdrigo pode ser vencido numa partida de
      dados no lugar do combate, com os dados honestos de Olavo. Não é garantido. Sem
      dinheiro, moeda, XP nem item em jogo. Lutar continua viável, e mais difícil: os
      dados viciados dão efeitos a ele em cada turno.
    - A recompensa do chefe semanal fica separada da história. Qual será, em aberto.
    - Implementado na #74 para os quatro primeiros chefes.
71. **Estrelas e Travas dos chefes da história** (pedido do usuário):
    - Chefes têm de uma a cinco estrelas, mais fracos longe da Coroa e mais fortes perto
      dela. O estudo facilita qualquer um, até o de uma estrela.
    - Alguns têm uma **Trava**, quase impossível sem estudo, e uma **Chave** que o
      jogador descobre na história.
    - A distribuição, os números e as sete Travas são sugestão, com simulação do motor
      atual (`chefes-da-historia.md`, seções 2 a 4).
72. **Quarto do herói** (ideia do usuário): a tela do personagem vira uma sala de
    treinamento, com o herói animado e os troféus dos chefes na parede. Só visual.
    Primeiro um protótipo para aprovar (`chefes-da-historia.md`, seção 10).
73. **Itens e tipos de ataque nas lutas de chefe** (ideia do usuário, para depois):
    inimigos largam itens que, equipados, deixam certo chefe vulnerável; alguns chefes
    são fracos a um tipo de ataque. Regras sugeridas em `chefes-da-historia.md`, seção 3.
    A força continua vindo do treino. Inclui **feras lendárias**: monstros épicos no
    mundo cujo item permite enfrentar certo chefe. Os aldeões falam delas, elas
    aparecem no mapa, e o item necessário nunca fica disponível só depois do chefe.
74. **Campanha dos chefes no jogo** (pedido do usuário: implementar o combinado). Escolhas
    feitas na implementação, que ele pode mudar:
    - Só chefe com ficha escrita pode ser escolhido. Os outros 14 aparecem no mapa com
      estrelas, e o aviso de Trava onde houver.
    - Luta contra chefe ou fera só começa por escolha do jogador. A IA não inicia essas
      lutas nem recebe o que o herói ainda não descobriu.
    - Não existe luta impossível de verdade: com a Trava fechada passa 10% do dano, e o
      20 natural atravessa.
    - Decisões sobre um chefe podem esperar ("Pensar mais um pouco"), mas a história
      só segue depois delas.
    - Boatos dos chefes vêm antes das pistas do segredo, para o jogador sem rede
      também encontrar os chefes.
    - Só uma Trava funciona (a muralha de Ferrhold) e só uma fera existe (Javali de Cerco).
    - De fora por enquanto: chefe aliado ajudando em outras lutas, herdeiros e o bônus de
      persuasão de Brannoc pela meta semanal.
75. **Ferrhold virou pedra de verdade** (decisão do usuário): nasceu humano, o medo o
    transformou, e ele não volta a ser homem nem com a filha. O arco lembra Darth Vader.
    Alda é humana. Os textos do jogo já combinam com isso. O que muda no reencontro
    ainda está em aberto; a causa da transformação é a #76.
76. **Regra do juramento** (ideia do usuário): os juramentos feitos à Brasa determinam o
    destino de quem jura. Ferrhold jurou que nada mais entraria e virou uma muralha viva.
    **Não vale para o herói** (decisão do usuário): a Brasa dele é outra, alimentada pela
    evolução pessoal, e a dos chefes vem do juramento.
    **A Coroa entrega Brasa em troca de um juramento** (aprovado pelo usuário): é assim que
    ela raciona o fogo.
    A aplicação aos outros chefes é sugestão, e os limites da regra estão em aberto
    (`historia-base.md`, seção 2). Ainda não está no jogo nem no texto que a IA recebe.
77. **Quebra do juramento** (direção do usuário): juramento só tem força diante de quem tem
    Brasa, e a Coroa divide a dela com poucos. O herói é o único com Brasa que não vem dela,
    então pode receber o juramento de um chefe e anulá-lo. Isso não dá poder: a pessoa volta
    ao normal. Antes é preciso estudar como e por que ela jurou (inspiração: as maldições de
    The Witcher 3).
    - Detalhes e efeitos nas fichas em `historia-base.md`, seção 2. Ainda não está no jogo.
78. **A quebra tem consequência** (decisão do usuário): todo chefe que se livra do juramento
    sofre pelos anos que passou sob ele. É inevitável, e definida chefe por chefe.
    - Ferrhold passou anos demais assim: ao quebrar, o corpo pode não suportar e ele morre. A
      alternativa é mantê-lo na forma de pedra. Completa a #75.
    - No lugar do juramento antigo, o chefe faz um novo com o herói.
    - A tabela com a consequência dos cinco foi aprovada por enquanto (`historia-base.md`,
      seção 2). O usuário quer retomar esses pontos depois.
79. **Nem todo chefe tem salvação** (regra do usuário): se todos pudessem ser salvos, a
    história ficaria monótona e previsível. Quais não têm ainda está em aberto; cada ficha
    nova decide isso de propósito.
80. **Alda assume o lugar de Ferrhold** (ideia do usuário): se o juramento é quebrado, ele
    morre na frente da filha, e ela passa a cuidar do Recinto como aliada do herói. Os
    detalhes são sugestão (`chefes-da-historia.md`, seção 6). Ainda não está no jogo.
    - Alda **governa e nunca luta** (decisão do usuário): recusa o poder e governa pelo povo e
      para o povo.
81. **Poucos aliados de combate** (regra do usuário): o número de personagens que lutam ao
    lado do herói é minúsculo. Hoje são Iria e Mirela. Ficha nova não ganha aliado de
    combate por padrão. Reforça a #70.
82. **Música só onde o jogo acontece**: a trilha toca na História, no Combate e nas lutas. Nas
    outras abas há silêncio, porque o jogador treina com a música dele. No iPhone o som é do
    tipo "ambiente": não interrompe outro app e obedece à chave de silencioso.
    - Trilhas e efeitos são sintetizados por nós, sem amostras de terceiros.
    - Música em arquivo (cerca de 1 MB no total); efeitos gerados na hora pelo `WavSynth`.
83. **Quem vence decide o que fazer com o vencido** (ideia do usuário): depois de ganhar uma luta
    comum da história, uma janela oferece Poupar, Executar, Humilhar, Ir embora ou escrever.
    - O motor registra a ação (`AftermathRules`); a IA narra a reação de quem viu e a consequência.
    - Chefes da história mantêm a janela de destino própria (#70). Chefe semanal, arena e
      masmorra não perguntam.
84. **A Cena tem um palco com o herói no lugar onde ele está** (ideia do usuário): 80 cenários
    desenhados por código, listados em `docs/design/cenarios-da-historia.md`.
    - O motor escolhe o lugar (`ScenePlaces.resolve`). A IA só sugere, e uma sugestão de outra
      região é ignorada.
    - A luta da história acontece no mesmo cenário. O chefe semanal segue na catedral.
85. **Combate de leitura** (pedido do usuário: o antigo era monótono e previsível): o inimigo
    anuncia cada golpe, são sete tipos e cada um pede uma resposta. Repetir a mesma ação deve
    perder para inimigos do nível do herói. Regras e números em `docs/design/combate.md`.
    - Golpe nunca visto aparece só como descrição; chefe da história não estudado esconde o tipo.
    - As mecânicas próprias dos chefes, os selos e as Travas continuam valendo.
86. **Cada inimigo tem repertório próprio**, com segunda fase, postura e astúcia. Repertório é
    dado (`enemy_repertoires.dart`); inimigo novo não exige mexer em tela nem em regra.
87. **Três técnicas por classe**, nos níveis 1, 3 e 6. A primeira é a habilidade antiga da classe.
88. **Atualização do site é escolha do jogador**: ao abrir, o app busca a versão publicada. Se já
    estiver aberto, mostra um aviso com botão e nunca recarrega sozinho, para não derrubar um
    treino ou uma luta.
89. **Falhar não é lutar** (pedido do usuário): uma falha piora a situação de outro jeito, tirado de
    um catálogo (porta fechada, pista falsa, rancor, alarme, culpa em outro…).
    - Só pode virar luta quando o ato já era um ataque a alguém armado, e nem sempre. Nunca logo
      depois de outra luta (`storyFightRestScenes`).
    - O motor escolhe as opções e aplica o efeito (confiança, cansaço, segredo exposto). A IA só
      escolhe entre elas e narra. Sucesso com preço também nunca é luta.
90. **Lutas seguidas cansam** (pedido do usuário), na História e contra os chefes dela. Quatro
    níveis; cada um tira vida inicial e dano.
    - O fôlego volta com cenas sem luta, com as horas, dormindo na história ou registrando sono
      real, que zera tudo.
    - Arena, torneios, masmorras e chefe semanal ficam de fora: os dois do meio já têm desgaste próprio.
91. **A IA que caiu pode ser chamada de volta** (pedido do usuário): a cena offline diz o motivo e
    tem um botão que pede o mesmo turno de novo. O que o dado decidiu continua valendo, e nada muda
    enquanto a IA não responder.
92. **Dias, fome, provisões e uma moeda só** (ideia do usuário, "bem simples"): contadores leves, sem
    inventário de itens e sem lojas.
    - O dia passa sozinho com as cenas; dormir é o jeito de fechá-lo. Sede não existe à parte: a
      provisão já inclui água.
    - Fome é uma penalidade leve nas lutas da História. Nunca mata nem trava o jogador.
    - A IA diz o que mudou de mãos e o tamanho (pequeno, médio, grande). O valor é do motor.
    - Comida e sono reais do app não mexem na fome do herói; o sono real continua zerando o cansaço.
93. **Todo personagem que aparece é descrito fisicamente** (pedido do usuário): uma ou duas frases curtas,
    só com o que os olhos veem, sem revelar segredo.
    - Vale na primeira vez, na volta depois de muito tempo sem aparecer e para inimigos antes da luta.
    - A narração descreve com as próprias palavras; o cartão garante a descrição se a IA esquecer.
    - A aparência não muda depois de definida. A do elenco fixo e a dos inimigos é escrita pelo jogo.
94. **Arte dos inimigos vem do usuário** (feita em uma IA de imagens; muda a #54 para as criaturas):
    - A fonte de verdade é `tool/art/imported/<id>.png`; `creatures.py` só vale para quem não tem PNG.
    - Um pixel do desenho é um pixel do jogo: nunca encolher nem suavizar. Fundo transparente, pés na
      última linha, olhando para a direita.
    - `<id>_attack.png` é opcional. Trocou o desenho, trocar também o `look.<id>`.
