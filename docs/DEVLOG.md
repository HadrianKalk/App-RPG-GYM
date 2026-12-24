# DEVLOG — diário de desenvolvimento compartilhado

_Entradas mais recentes no topo. Todo agente (e humano) registra aqui o que fez
ao fim de cada sessão. Formato definido em `AGENTS.md` §0._

## 2026-12-24 — Claude Code — Folha base do herói novo (protótipo, ainda fora do jogo)
- O usuário mandou o herói careca de Couraça nas 9 poses: `tool/art/imported/heroi/couraca.jpg`.
  Grade de ~10,06 px por pixel (imagem de 2576×1449); herói de 36 px, cabeça de 17 px.
- Cabeça e pernas ficam no mesmo lugar em todas as poses (no arco e no espadão, a arma cobre uma parte).
  Uma mesma peça de cabelo encaixou nas 9. Cor de pele e de roupa aplicada por código também funcionou.
- Pedidos 2 a 6 de `docs/design/prompts-de-arte.md` agora são edições desta folha, trocando só a roupa.
- Primeira folha de cabeças (`heroi/cabecas-referencia.jpg`): desenho bom, mas com pixel fino demais (cabeça de 36 px,
  o corpo pede 17). Serve de referência. Os pedidos 7 a 10 agora editam gabaritos (`docs/design/gabaritos/`),
  com o herói repetido em pixels de 8×8.
- Com o gabarito, a IA acertou lugar e tamanho (`heroi/cabecas.webp`). `tool/art/forge/import_hero.py` compara
  a folha com o herói careca e grava só a peça, um pixel por bloco (`heroi/hair_*.png`; magenta = esconder o corpo).
  Os 8 cabelos/elmos encaixam nas 9 poses, com a arma na frente, e aceitam cor por código.
  Uso para as próximas: `import_hero.py <folha> <colunas>x<linhas> <nomes>` (`-` pula a figura sem mudança).
- Calças e botas (`heroi/pernas.webp` → `legs_*.png`, `boots_*.png`): 6 de cada, na mesma ordem dos enums
  `LegsStyle` e `BootsStyle`. `tool/art/forge/hero_preview.py` veste o herói em qualquer pose e tem as regras que
  o `HeroPaperDoll` vai precisar: no espadão e no arco, as pernas têm posição diferente da cabeça.
- **Falta:** olhares, barbas, capas e os outros 5 torsos. Só depois trocar o `HeroPaperDoll`,
  com a aprovação do usuário. O flex tem os olhos fechados; decidir se mantém.

## 2026-12-24 — Claude Code — Arte nova dos chefes e inimigos
- 23 desenhos novos do usuário no jogo (decisão #94): 18 chefes, 4 inimigos e o Javali do Cerco.
- **Importador** `tool/art/forge/import_sheet.py`: descobre a grade de pixels da folha, recorta cada
  desenho e grava `tool/art/imported/<id>.png`. A folha e o recorte (`chefes-1.webp`/`.json`) ficam junto.
- `build.py` usa o PNG no lugar do desenho de `creatures.py`. Sem `<id>_attack.png`, o ataque é o mesmo
  desenho inclinado para a frente (`lunge`). O build agora precisa do Pillow.
- Descrições físicas (`look.<id>`) reescritas para seguir os desenhos novos, em pt e en.
- 410 testes passando; `flutter analyze` limpo.
- **Pedidos para a IA de imagens** em `docs/design/prompts-de-arte.md`: herói (6 torsos × 9 poses e peças),
  ataques, feras, ícones, cenários, mapa e retratos. A ordem das figuras de cada folha é a ordem para importar.
- **Falta:** poses de ataque; Recruta, Duelista, Inquisidor, Iria e Mirela, que ainda usam as peças do herói.

## 2026-12-24 — Claude Code — Aparência de quem aparece na história
- **Regra** (decisão #93): quem aparece pela primeira vez, ou volta depois de 12 cenas
  (`npcReturnScenes`), ganha um cartão com nome e aparência. Inimigos também, antes da luta.
- **Textos** em `lib/l10n/content/look_content_pt.dart` e `_en.dart` (`look.<id>`): elenco fixo, pessoas do
  começo, inimigos, feras e os 18 chefes, estes seguindo os sprites. O teste de conteúdo cobra todos.
- **Pessoas criadas pela IA:** ela manda `npcs[].look`; o motor guarda em `WorldNpc.look` e nunca troca.
  O elenco fixo ignora o que a IA mandar.
- **Correção junto:** quem aparecia na cena antes de um dado só era guardado se a IA o repetisse depois.
  Agora passa por `StoryCheckNeeded.people`.
- **Tela:** `appearance_card.dart`; a aba Pessoas mostra a aparência sem precisar abrir a ficha.
- Testado com o Gemini em seis situações, três rodadas. Na última, as seis cenas descreveram quem
  aparecia, e quem voltou manteve os traços. Em uma rodada uma resposta veio vazia e o offline contou.
- 410 testes passando; `flutter analyze` limpo.
- **Artes novas a caminho:** o usuário recebeu todas as artes em PNG (tamanho original e ampliado) e vai
  refazê-las em uma IA de imagens. Personagens e ícones hoje são código gerado por `tool/art/forge`;
  para receber PNG será preciso um importador ou trocar `PixelSprite` por imagem. Nomes = ids do jogo.
- **Aviso:** mudou o sprite de um inimigo? Mudar também o `look` dele nos dois idiomas.

## 2026-12-24 — Claude Code — Dias, fome, provisões e moeda
- **Regras** (decisão #92) em `core/game/world/survival.dart`, constantes em `xp_rules.dart`, salvas no
  registro do mundo (sem migração). Manhã, tarde e noite: quatro cenas curtas ou uma longa gastam um
  período; cada cena de viagem também. Virar a noite cansa. Uma refeição por dia basta.
- **Bolsa:** dois contadores, moedas e provisões. Comer e comprar não gastam cena; trabalhar gasta.
  Quem vence uma luta da História ganha moedas (feras dão comida).
- **IA:** responde `time`, `ate` e `goods` só com o tamanho (`small`/`fair`/`large`); o motor diz o número.
  Falha não rende nada e, sem dado, o ganho é sempre pequeno. Testado com o Gemini em 9 cenas:
  não vendeu a quem não tinha dinheiro, cobrou o suborno e contou a vigia longa.
- "Descansar" virou "Dormir até o dia seguinte": à noite, ou a qualquer hora com o corpo cansado.
  `isResting` virou `routine` (`StoryRoutine.sleep`/`work`), para caber outras rotinas depois.
- **Tela:** barra do dia sob o palco e ficha "Dia e bolsa" (`survival_bag.dart`).
- 405 testes passando; `flutter analyze` limpo.
- **Aviso:** campanhas antigas começam no dia 1 com 10 moedas e 3 provisões.

## 2026-12-24 — Claude Code — Falha não é luta, cansaço e volta da IA
- **Falhas** (decisão #89): catálogo `core/game/world/setbacks.dart` com 15 consequências e regras em
  `setback_rules.dart`. O motor sorteia três que combinam com a tentativa, a IA escolhe uma. Só vira
  luta se o próprio ato era um ataque (`risksFight`), nunca logo depois de outra luta. Se a IA
  desobedecer, a luta é ignorada.
- **Cansaço** (decisão #90): `core/game/world/fatigue.dart`. Vale nas lutas da História, chefes
  incluídos. Aviso na Cena, ficha na aba Marcas e a ação "Descansar".
- **Voltar para online** (decisão #91): cena contada offline guarda o motivo e o que o jogador fez.
  O botão pede o mesmo turno de novo à IA (`StoryTurnService.retryOnline`); dado e consequência não
  mudam. Antes o botão sumia ao reabrir o app.
- Testado com o Gemini de verdade em 8 falhas (interrogar, mentir, invadir, apunhalar): nenhuma
  virou luta. Sete foram narradas pela IA; em uma a resposta veio vazia e o offline contou.
- Cansaço medido por simulação (nível 5): contra o Inquisidor, a vitória cai de 81% descansado
  para 22% em exaustão; os inimigos fracos seguem vencíveis.
- **Aviso:** a IA gosta demais de "alarme". A memória das 3 últimas consequências evita a
  repetição seguida; se incomodar, aumentar `setbackMemory` exige mais itens no catálogo.
- 387 testes passando; `flutter analyze` limpo.

## 2026-12-24 — Claude Code — O site percebe quando há versão nova
- **Problema:** logo após publicar, o celular do usuário seguia na versão antiga (sem som e sem
  palco). O GitHub Pages deixa o navegador guardar cada arquivo por 10 minutos.
- **Solução** (decisão #88): `web/index.html` compara o `version.json` publicado com o guardado e
  baixa de novo o que precisa combinar. Com o app aberto, `UpdateNotice` avisa e o jogador
  decide quando atualizar. Código em `lib/core/update/`.
- O número da publicação aparece no fim das Configurações ("#23"). Vem do workflow, por
  `--build-number` e `--dart-define=APP_BUILD`.
- Saiu o service worker do Flutter: ele só se removia, e recarregava a página na abertura.
- Conferido no Chromium em modo celular, trocando três versões, com e sem rede. Não testado no
  Safari do iPhone.
- 368 testes passando; `flutter analyze` limpo.

## 2026-12-24 — Claude Code — Combate novo: leitura de golpes, postura e técnicas
- **Regras** (decisões #85 a #87, `docs/design/combate.md`): sete tipos de golpe com resposta
  certa, postura e Golpe Final, abertura, fintas, condições, segunda fase e três técnicas por
  classe. Motor em `combat_turn.dart`, `enemy_moves.dart`, `enemy_repertoires.dart` e
  `class_skills.dart`.
- **154 golpes** com nome e aviso em pt e en (`l10n/content/foe_content_*.dart`) e 32 técnicas
  novas (`technique_content_*.dart`).
- **Tela** nova em `features/arena/presentation/fight/`: palco e barras fixos, aviso do golpe,
  ajuda "Como lutar" e botões por grupo. O palco anima cada tipo de golpe, a queda e a
  preparação. Oito ícones e cinco efeitos sonoros novos.
- **Equilíbrio refeito** por simulação: vida e ataque da arena, das masmorras e dos chefes da
  história mudaram. Mexeu em golpe ou constante, meça de novo.
- 367 testes passando; `flutter analyze` limpo. Conferido no Chromium em pt (390 px) e en
  (330 px). Não testado num celular de verdade nem por um jogador: as chances são de simulação.
- Aviso: os 14 chefes sem capítulo já têm golpes, mas só aparecem como chefe semanal.

## 2026-12-24 — Claude Code — Janela do vencido e palco da História com 80 cenários
- **Janela depois da vitória** (decisão #83): `core/game/world/aftermath.dart`,
  `victory_fate_dialog.dart` e `StoryTurnService.decideFate`.
- **Palco da Cena** (decisão #84): `features/story/presentation/scene_stage.dart` mostra o herói
  no lugar da história. Catálogo e regra de escolha em `core/game/world/scene_places.dart`; o
  lugar é salvo no JSON da cena (`place`), sem mudar o banco. Cena antiga cai no padrão da região.
- **80 cenários** em `assets/stages/places/`, gerados por `tool/art/forge/places_*.py` com as
  ferramentas de `scenery.py`. Checklist e pranchas em `docs/design/cenarios-da-historia.md`.
- O contrato da IA ganhou `scenery`. Testado com o Gemini real em 5 ações.
- `StageBackdrop` virou `SceneBackdrop` em `lib/app/ui/`, usado pela luta e pela Cena.

## 2026-12-24 — Claude Code — Som no celular, música e efeitos novos
- **Por que o jogo estava mudo:** só existia som no Windows. O site/PWA usava um
  substituto vazio. Agora há `audio_backend_web.dart` (Web Audio, sem dependência nova):
  destrava no primeiro toque, toca vários sons juntos e dorme com o app escondido.
- **Música** (decisão #82): `realm` (história, 74 bpm) e `battle` (lutas, 108 bpm), compostas
  por `tool/audio/build_music.py` (Python com numpy e ffmpeg) em `assets/music/`.
  `MusicTrack` guarda a duração do laço: mudou a música, copie o valor que o script imprime.
- **Quem toca:** cada tela pede a trilha com `MusicZone`; `MusicController` escolhe a última.
  Tela aberta por cima da História com `MaterialPageRoute` precisa da sua `MusicZone`, ou a
  música para.
- **12 efeitos novos** em `wav_synth.dart`: botões (`TapSound`), cenas (`story_sounds.dart`),
  resposta do inimigo, vitória e derrota (`fight_sounds.dart`), mesa de dados.
- Configurações: Música e Efeitos têm chaves separadas, e a da música entra no backup.
- 319 testes passando; `flutter analyze` limpo. Conferido no Chromium medindo a saída de som.
  Não testado num celular de verdade. **O app nativo de Android/iOS segue sem som** (só o
  clique do sistema) e o Windows segue sem música: vai exigir um plugin de áudio.
- Aviso: não rodar `flutter build web` junto com `flutter test`. O shader dos testes sai
  errado e fica guardado; se acontecer, apagar `build/unit_test_assets`.

## 2026-12-23 — Claude Code — Os chefes entram na história
- Ficha de Lúdrigo fechada e o combinado implementado (decisões #67 a #74), publicado
  na `main` a pedido do usuário, que vai testar antes de seguir com os outros chefes.
- **Motor** (`core/game/world/campaign/`, `core/game/dice_match.dart`): Preparo por dia
  de treino, estudo, Travas e Chaves, aliados, relíquia, destinos e a partida de dados.
  Conteúdo em `campaign_catalog.dart`; textos em `l10n/content/campaign_*.dart`.
- **História:** `StoryTurnService` conduz pistas, confronto, mesa de dados e destino. A
  IA recebe sinais, a verdade a narrar e boatos, e não inicia luta de chefe.
- **Telas:** `presentation/campaign/` (ficha do chefe, mesa de dados), chefes e alvo no
  mapa, aliada no palco. O grupo Chefe saiu da História; o chefe semanal ficou só no
  Combate. O Javali de Cerco, Iria e Mirela têm sprite próprio.
- **Protótipo do quarto do herói:** `docs/design/quarto-prototipo.gif`, fora do app, à
  espera de aprovação. Não desenhar o resto antes.
- 314 testes passando; `flutter analyze` limpo. Conferido no navegador em pt (390 px),
  com o mapa e a ficha do chefe também em en (330 px), e em 12 turnos com a IA real.
  Não testado: Android, iOS, Windows, uma campanha inteira jogada do começo ao fim.
- Achado: o narrador offline nunca entrega pistas do segredo, e isso segurava os
  boatos para sempre. Agora o boato vem primeiro.
- Depois da entrega, o usuário decidiu que Ferrhold virou pedra de verdade (decisão
  #75) e criou a regra do juramento (#76). Só documentos. A ficha de Grothmaw está
  escrita como proposta (`chefes-da-historia.md`, seção 11), a aprovar.
- Direção do usuário para quebrar juramentos (#77), sempre com consequência (#78), e nem
  todo chefe tem salvação (#79). Alda assume o lugar de Ferrhold e
  só governa (#80). Aliado de combate é raro (#81). Aprovado por enquanto, só nos documentos. O usuário quer
  retomar esses pontos antes de mexer nos textos do jogo.
- Pendências: 14 fichas de chefe (a próxima é Grothmaw), o segredo novo, e a
  classificação de idade nas lojas por causa do jogo de dados.

## 2026-12-23 — Claude Code — Nova base da história (proposta)
- O mapa foi para a `main` (pedido do usuário) e o site de teste foi publicado.
- `docs/design/historia-base.md`: o fogo é racionado pela Coroa, chefes que romperam
  com ela, um herói que reforja o reino e um final aberto. O usuário quer se afastar
  do drama de sacrifício, parecido com Dark Souls.
- Achado: chefe vencido volta vivo 18 semanas depois e pode ser enfrentado de novo na
  mesma semana. A proposta tem uma regra para isso (seção 5).
- Só documentos; nenhum código mudou.
- O usuário aprovou por enquanto a regra do chefe morto e pediu um jogo quase
  infinito, com herdeiros e mais chefes (decisão #68, seção 6 da proposta).
- Ideia do usuário: chefe semanal só no Combate, sem impacto na história (decisão
  #69). Proposta de ligação pelo treino na seção 5.
- Preparo aprovado, com estudo próprio de cada chefe (decisão #70):
  `docs/design/chefes-da-historia.md`, com a ficha de Brannoc
  aprovada e o aliado que luta junto (Iria). Ficha de Ferrhold
  aprovada; a de Morgrave também, com o contrato amaldiçoado e
  Noêmia (ideias do usuário). Portão fechado. A de Lúdrigo está escrita, a aprovar. Achado: o
  visual ganho no chefe semanal só muda a cor do brilho do herói.
- Estrelas, Travas, quarto do herói, relíquias e feras lendárias (decisões #71 a #73). Simulação: com a força
  atual, o herói vence 0% dos chefes no primeiro mês sem Selos.
- Aviso: não implementar antes de o usuário fechar a seção 8. O segredo e as pistas
  que estão no jogo ainda são os antigos.

## 2026-12-23 — Claude Code — Mapa no jogo, viagens, começos e Fornalhas
- Proposta aprovada pelo usuário e implementada inteira, com um pedido a mais: o
  mapa aparece no jogo para acompanhar o andamento (`docs/design/mapa-do-mundo.md`).
- **Motor** (`core/game/world/`): `world_map.dart` (12 lugares, 15 caminhos, a
  Fornalha de cada Flagelo), `world_travel.dart` (viagem custa cenas, trilhas e
  passagens), `world_furnaces.dart` (as escolhas, limite, meta semanal, pausa).
- **História:** `StoryTurnService.travel` e `decideFurnace`. A IA pede viagem com
  `travelTo` e revela lugares com `places` (antes trocava de `region` na hora).
  Um começo por origem em `story_opening.dart`; a antiga abertura virou a primeira
  chegada ao Portão. O juramento agora chega à IA e aparece no começo.
- **Telas:** `presentation/map/` e novo `realm_section.dart`; origem própria
  escolhe a cidade na criação. Fundo `assets/map/realm.png`, de
  `tool/art/map_sketch.py`.
- **Correções:** o pop-up da Fornalha e o prompt diziam "sem vítima" e a IA
  entregava o segredo; a cena offline ainda oferecia o chefe semanal.
- Sem migração de banco: tudo entra no registro do mundo. Campanha antiga
  continua de onde está e já conhece os lugares por onde passou.
- 254 testes passando; `flutter analyze` limpo. Conferido no navegador em pt
  (390 px) e en (330 px), e com a IA real: viagem, imprevisto na estrada, chegada
  e Fornalha. Não testado: Android, iOS, Windows.
- Pendência: a pausa congela só as Fornalhas, não a sequência semanal.

## 2026-12-23 — Claude Code — Proposta do mapa do mundo
- Etapa 4 e o grupo Chefe foram para a `main` (pedido do usuário).
- Proposta em discussão: `docs/design/mapa-do-mundo.md`, com rascunho desenhado
  por `tool/art/map_sketch.py`. Nenhum código do app mudou.
- 2ª versão, com as respostas do usuário: seis cidades no meio, um começo por
  origem e o peso de acender uma Fornalha com a própria Brasa.
- Achado: o juramento do herói é guardado, mas nunca chega à IA, embora a criação
  prometa isso. Está na proposta (seção 7).
- Aviso: não implementar antes de o usuário fechar as decisões da seção 8.

## 2026-12-23 — Claude Code — Chefe semanal fora da tela da cena
- Pedido do usuário: o chefe da semana não divide mais a tela com a cena. Virou o
  grupo **Chefe** da aba História (`boss_section.dart`, `/story?section=boss`),
  com ícone novo de caveira no gerador.
- A luta continua sendo da campanha: `StorySceneController` liga o grupo à cena.
  Decidida a luta, o app volta para a Cena, onde o desfecho é narrado. Se a cena
  já tem uma luta pendente, o botão espera e explica por quê.
- Barra de grupos: nomes compridos encolhem em vez de serem cortados.
- 232 testes passando; `flutter analyze` limpo; telas conferidas no navegador em
  pt e en (390 px) e em 330 px. Não testado: Android, iOS, Windows.

## 2026-12-23 — Claude Code — Mundo do jogador (etapa 4): conteúdo e imprevistos
- **Imprevistos:** `WorldEngine.planTwist` decide se algo interrompe a cena e
  oferece à IA três opções que cabem no lugar (`StoryEventKind`, 32 tipos em
  `core/game/world/world_events.dart`). A IA escolhe a que combina com o que o
  jogador faz e só ela conta como usada. A cena ganha a etiqueta "Imprevisto".
- **Segredo:** sete pistas (`SecretClue`), liberadas uma a uma pelo motor. A IA
  só recebe as já descobertas e a da vez. Aparecem na aba Reino.
- **Conteúdo:** 12 pessoas fixas (`CastMember`), três lugares por região e
  abertura escrita à mão (`story_opening.dart`), com um parágrafo por origem.
  Só campanhas novas veem a abertura.
- Dicas que só a IA lê ficam em `story_hints.dart` (inglês); o que o jogador lê
  fica no conteúdo traduzido. As ordens da vez vão no **fim** do prompt: no
  começo, a IA deixava o evento só como clima de fundo.
- **Correção importante:** quatro telas vigiavam o banco com o mesmo texto
  `SELECT 1`, e o Drift junta consultas de texto igual. Só as tabelas da primeira
  tela valiam, e as outras ficavam desatualizadas (a aba Pessoas aparecia vazia).
  Usar sempre `AppDatabase.changesOf({...})`.
- Oponentes de luta não viram mais "pessoas conhecidas". Temperamentos em pt sem
  gênero ("Inflexível", "Sem piedade", "Atrás de lucro").
- 232 testes passando; `flutter analyze` limpo. Conferido com o Gemini real
  (taverna, rua, estrada, ameaça com dado e pista) e no navegador em pt e en.
- Aviso: em texto livre que pede dado, a IA às vezes já começa o imprevisto antes
  da rolagem. O prompt manda continuar o mesmo depois do resultado.
- Não testado: Android, iOS, Windows. Offline não há imprevistos nem pistas
  (etapa 5).

## 2026-12-23 — Claude Code — Mundo do jogador (etapa 3): as telas
- A aba História ganhou grupos (`StorySection`, dados como em Atividades):
  **Cena, Marcas, Pessoas, Reino e Crônica**, com `/story?section=…`. A cena
  continua viva atrás dos outros grupos (texto digitado e chamada à IA não se
  perdem).
- **Marcas:** barra por eixo, com a parte secreta apagada; o que muda nos testes
  (só o que as pessoas sabem); feridas com progresso de cura, cicatrizes e
  segredos. **Pessoas:** perto, longe e mortos; tocar mostra do que lembram.
  **Reino:** regiões, ameaça da semana, poderes e fatos. **Crônica:** todas as
  semanas, carregada aos poucos (`watchChronicle`).
- Tocar numa mudança sob a cena abre o grupo que a explica. A ficha do herói
  mostra o atributo ferido ("10 · 8 ferido").
- `WorldRepository.watch()` + `playerWorldProvider`: as telas só leem.
  `FactionStanding`, `threatenedRegion` e `markWeight` ficaram no motor, e o
  prompt da IA usa os mesmos limites que a tela.
- Três ícones novos no gerador (`brand`, `people`, `map`) e a cor
  `AppTheme.dangerRed` para texto (o carmesim era escuro demais para ler).
- 217 testes passando; `flutter analyze` limpo; telas conferidas no navegador
  em pt e en (390 px, e Marcas em 330 px) com um mundo de exemplo
  (`test/helpers/lived_world.dart`), sem erro no console.
- Não testado: Android, iOS, Windows.

## 2026-12-23 — Claude Code — Mundo do jogador (etapa 2): a IA ligada ao motor
- Os turnos saíram da tela: `StoryTurnService`
  (`features/story/application/`) junta os fatos, chama o narrador, aplica a
  resposta e salva. Nada é salvo antes de o turno ter um resultado.
- Contrato novo (`WorldProposal`): a IA devolve `region`, `npcs`, `deeds`,
  `facts`, `bonds` e `settledBonds`, sempre com nomes das listas fechadas.
  `WorldEngine.applyProposal` calcula o peso. `StoryNpcMemory` só serve para
  importar campanhas antigas.
- Bíblia de A Última Fornalha em `world_lore_prompt.dart`; `WorldBriefing`
  limita o que vai em cada cena. A IA recebe palavras, nunca pontos.
- Testes da história: cinco resultados, bônus de Marca, dois dados e
  Inspiração **antes** de narrar. Depois de lançado, o dado não pode ser evitado
  (tocar fora da janela cancelava a rolagem, também no Combate).
- A cena fica salva: reabrir o app volta nela, sem nova chamada à IA. Luta
  pendente espera no botão "Entrar na luta".
- Derrota na história gera Ferida; `WorldChangesList` mostra o que mudou.
- Ajuste "Intensidade da história" (Sombrio/Brutal, padrão Brutal), no backup.
- Conferido com o Gemini real (3.1 Flash-Lite): tortura, furto, romance com
  corte e recusa de cena explícita. No navegador, sem erro no console.
- Não testado: Android, iOS, Windows, consequência que volta e luta narrada com
  o Gemini real (essas têm teste automático).
- Pendências: o narrador offline ainda não reage às Marcas (etapa 5); inimigos
  comuns podem aparecer como pessoa com o id do oponente e se misturar.

## 2026-12-23 — Claude Code — Mundo do jogador (etapa 1) e aviso de recusa da IA
- Escopo aprovado pelo usuário: decisões #58 e #59 e
  `docs/design/mundo-do-jogador.md`.
- Motor em `lib/core/game/world/`: catálogos (`world_catalog.dart`), registros
  (`world_state.dart`) e regras (`world_engine.dart`). Números em `xp_rules.dart`.
- `WorldRepository.update((w) => WorldEngine.…)` é a única porta de gravação:
  vira a semana, cura Feridas e grava só o que mudou. Schema **v11**, no backup.
- **Ainda não ligado ao jogo.** Nada na tela usa Marcas, Feridas ou regiões. Isso
  é a etapa 2 (contrato novo da IA) e a 3 (telas).
- Pop-up quando a IA recusa um comando ou uma cena (`ai_refusal_dialog.dart`);
  o prompt manda responder `{"refused": true}`.
- 193 testes. No navegador: dados da versão anterior abriram na v11 e o pop-up
  foi conferido com uma resposta simulada do Gemini, não com uma recusa real.
- Não testado: Android, iOS e Windows.
- Para a etapa 2: o d20 da tela rola um dado só; vantagem precisa de dois.

## 2026-12-23 — Claude Code — Treino dentro de Atividades e aba História
- Barra: Herói · Atividades · História · Missões · Combate (decisão #57).
- Atividades agora tem grupos (`ActivitySection`): Treino, Saúde, Foco e
  Hábitos. `WorkoutScreen` virou `WorkoutSection`; `PixelSectionBar` é a barra
  de grupos reutilizável. O endereço guarda o grupo
  (`/activities?section=health`) e o antigo `/workout` redireciona.
- O "Ir" das missões abre o grupo certo; a de Carisma também ganhou o botão e o
  texto antigo ("chega em breve") foi corrigido.
- Aba História (`StoryScreen`) com ícone próprio (`PixelIcons.grimoire`). A luta
  da história abre `ArenaScreen(storyCombat: …)` por cima e devolve o resultado;
  `storyPendingCombatOutcomeProvider` foi removido. Não dá para sair no meio da
  luta pelo voltar do aparelho.
- Corrigido: equipar a recompensa ao vencer uma luta da história descartava o
  resultado, e o narrador nunca contava a vitória.
- 159 testes; conferido no navegador. Não testado em Android/iOS/Windows.
- **Proposta, não implementada:** `docs/design/mundo-do-jogador.md` (mundo
  persistente, Marcas, consequências). Usuário fechou o contexto (A Última
  Fornalha) e a regra do dado; semana, perda de status e tom esperam confirmação.

## 2026-12-23 — Claude Code — Atualização das bibliotecas
- Riverpod 2.6 → 3.5, go_router 14.8 → 18.2, drift 2.35 → 2.36, material_ui
  1.11 → 1.14, cupertino_icons 1 → 2 e dependências indiretas.
- `TesterModeNotifier` e `storyPendingCombatOutcomeProvider` usam `Notifier`
  (nada de `legacy.dart`); `valueOrNull` virou `value`.
- `main.dart`: repetição automática do Riverpod 3 **desligada** (`retry`), para
  erro do banco local aparecer na hora em vez de carregar sem fim.
- Riverpod 3 **pausa** provedores de telas escondidas. Em testes, descartar o
  container **antes** de `db.close()`, senão o teste trava.
- `web/sqlite3.wasm` (3.9.4, hash conferido) e `web/drift_worker.js` (2.36.0)
  atualizados: `flutter pub upgrade` não mexe neles.
- 157 testes. No navegador: dados criados na versão anterior abriram na nova;
  abas, missões, histórico, idioma e duelo conferidos.
- Não testado: Android, iOS e Windows (sem SDK neste ambiente).
- Já existia antes: na web, o voltar do navegador não fecha telas abertas por
  `Navigator.push` (ex.: Histórico); a seta do app funciona.

## 2026-12-23 — Claude Code — README
- `README.md` reescrito (antes era o template do Flutter): o que o app faz,
  como rodar, narrador com IA, comandos e estrutura.

## 2026-12-23 — Claude Code — Estudo de modelos para a narração
Mesmos prompts do app (abertura, risco, combate). Preços por 1M tokens
(entrada/saída) de sites de terceiros, **não** da página oficial.

| Modelo | Sucesso | Tempo | Preço | ~US$/1000 cenas |
|---|---|---|---|---|
| 3.1-flash-lite | 11/12 | 2 s | 0,25/1,50 | 1,30 |
| 3.5-flash-lite | 6/12 (503) | 6 s | 0,30/2,50 | 1,80 |
| 3.8-flash | 2/7 (503/cota) | 25 s | 0,75/3,75 | 4,50 |
| 4-hydrogen (thinking low) | 5/6 | 6 s | 1,50/7,50 | 9 |

- **Aplicado** (a pedido do usuário): padrão `3.1-flash-lite`, reservas
  `3.5-flash-lite` e `4-hydrogen` com `thinkingLevel: low`.
- Um site informa desligamento do 3.1-flash-lite em 07/05/2027 (não confirmado).

## 2026-12-23 — Claude Code — Falhas na narração com Gemini
- Causa provável: `maxOutputTokens` 900 (o "raciocínio" do modelo conta nesse
  limite) cortava o JSON; prazo de 18 s; resposta ruim não trocava de modelo.
- Agora: 8192 tokens, 45 s por modelo (para de tentar após 60 s), resposta
  cortada/ilegível/lenta passa para o próximo modelo, partes de texto unidas e
  "thought" ignoradas, erro mostrado é o do modelo preferido. 155 testes.
- **Validado contra a API real** (chave salva como *network secret* no ambiente
  `App-RPG-GYM`). Causas vistas: `3.8-flash` (padrão) com 503 e timeout, 429 de
  cota, e `2.5-flash`/`2.5-flash-lite` desativados (404).
- Padrão agora `gemini-3.5-flash-lite`; reservas `3.1-flash-lite`, `4-hydrogen`,
  `3.8-flash`; prazo 30 s. O `3.8-flash` salvo no aparelho migra sozinho.
- 8 de 8 cenas geradas, de 2 a 12 s. 156 testes.
- Aviso: modelos mudam. Se voltar a falhar, listar os modelos da API antes.

## 2026-12-23 — Claude Code — Conferência visual das telas restantes
- Treino Concluído e cartão do chefe no Modo História conferidos no navegador:
  sem problemas de layout. Nada mudou no código.
- Observações: a pose `flex` na vista lateral parece mais um punho erguido que
  uma flexão; no Chrome sem GPU, abrir/finalizar um treino levou alguns
  segundos (conferir num celular real).

## 2026-12-23 — Claude Code — Carniçal como chefe da Cripta
- `DungeonMonsterCatalog` (em `combat.dart`): criaturas só de masmorra, fora
  dos duelos (o contador de Campeões não muda). `npc_crypt_ghoul` virou o
  chefe da Cripta Submersa no lugar da Sentinela, que segue nos duelos.
- Textos pt/en, sprite `npc_crypt_ghoul` e testes. 154 testes.
- Jogado no navegador (Modo Tester, d20 forçado em 20): 3 salas e início da luta
  contra o chefe na cripta.

## 2026-12-23 — Claude Code — Cenários do palco e ícones no app
- Usuário aprovou o protótipo abaixo. Decisão #56.
- Cenários: `tool/art/forge/backdrops.py` → `assets/stages/*.png` (3 cenários ×
  3 fases das chamas). Catálogo em `features/arena/presentation/stage_backdrop.dart`:
  duelo/torneio = coliseu, masmorra = cripta, chefe da semana = catedral.
- Palco limitado a 480 px de largura e centralizado em telas grandes.
- Ícones: `tool/art/forge/icons.py` → `icon_sprites.g.dart`. `PixelIcon` usa a
  arte 20×20 a partir de 18 px e o traço 8×8 (tingível) abaixo disso;
  `muted: true` dá a versão apagada. Aba Herói agora é um elmo.
- `CreatureSprite` virou `ColorSprite` (serve para criaturas e ícones).
- 154 testes. Verificado no navegador: ficha, Central, duelo e chefe. A cripta
  foi vista só no protótipo, não dentro de uma masmorra jogada.

## 2026-12-23 — Claude Code — Protótipo de cenários do palco e ícones
- Usuário mandou a arte nova para a `main` e pediu para começar pelo palco.
- `tool/art/prototypes/stages.py`: 3 cenários de 240×100 (coliseu para duelos e
  torneios, cripta para masmorras, catedral para os chefes da semana) e 14
  ícones de 20×20 coloridos, com versão apagada para aba não selecionada.
- **Só protótipo, nada mudou no app.** Aguardando aprovação (decisão #54).

## 2026-12-23 — Claude Code — Arte nova no app inteiro (lateral 3/4, 64 px) + Flagelos
- Usuário aprovou o trio ("Pode fazer para tudo já"). A arte chibi foi
  substituída em todas as telas (decisão #54).
- `tool/art/forge/`: gerador novo. `doll.py` = herói em 166 camadas
  recoloríveis (11 categorias, 7 arquétipos, 9 poses); `creatures.py` = 22
  criaturas com corpo próprio (18 chefes, 3 chefões da Arena, carniçal), cada
  uma parada e atacando; `build.py` gera `lib/app/ui/paper_doll/*.g.dart`.
- `pixel_sprite.dart` reescrito: paleta de 5 tons derivada das rampas do motor,
  cache das composições, pixels alinhados à tela, catálogo `OpponentSprites.looks`
  (aparência + tipo de ataque por oponente) e `OpponentPortrait` para listas.
- Palco (`combat_stage_widget.dart`): 200 px de altura, constantes de geometria,
  clarão curto e sincronizado com o impacto (`_impactOf`).
- Cartão de duelo reorganizado; abas do combate não quebram mais a palavra
  (`PixelButton.singleLine`).
- Chefes: textos trocados pelos 18 Flagelos em pt/en (decisão #55), em commit
  próprio (e472ccb). Ids iguais, sem migração. Arquétipo "Espadachim Negro"
  virou "Espadachim Errante".
- Teste novo `test/app/ui/sprites_test.dart`. Um teste do Modo História dependia
  da altura da lista e agora rola até o banner. Protótipos e gerador chibi removidos.
- Verificado no navegador: onboarding, ficha, aparência, listas e palco; os 9
  golpes quadro a quadro. Não conferido visualmente: "Treino Concluído" e o
  cartão do chefe no Modo História.
- Pendência: o carniçal (`ghoul`) tem sprite, mas nenhum oponente o usa ainda.

## 2026-12-23 — Claude Code — Protótipo de herói detalhado (vista lateral 3/4)
- O usuário não gostou da arte chibi 28×36 e enviou duas referências (arqueiro
  e mago): vista lateral 3/4, contorno preto grosso, 4–6 tons por cor, dithering.
- `tool/art/prototypes/side_hero.py`: um herói original 50×62 nesse estilo.
  **Só protótipo, nada mudou no app.**
- Feedback: "muito duro, queria algo mais relaxado". Nova versão em
  `tool/art/prototypes/relaxed_hero.py` (54×62): peso numa perna, joelho dobrado,
  braço solto, mais tecido; pose A apoiado na espada, pose B espada nas costas.
- Usuário escolheu a **pose B** (espada nas costas, braço solto) como padrão.
  `tool/art/prototypes/trio.py` (54×64): guerreiro, bruxa e carniçal, para
  validar o estilo com silhuetas bem diferentes.
- Pendência: aprovação do usuário antes de redesenhar qualquer peça (decisão #53).

## 2026-11-17 — Claude Code — Arte chibi aplicada a todo o paper-doll
- Usuário aprovou o protótipo chibi e pediu o redesenho completo (decisão #53).
- `tool/art/chibi_gen.py` (moldes do corpo + 65 peças: 2 poses de corpo,
  6 torsos × 2 poses, 6 pernas, 6 botas, 5 olhos, 5 barbas, 8 cabelos,
  6 costas + 6 frentes de capa, 7 armas, aura) e `tool/art/chibi_preview.py`.
- `lib/app/ui/paper_doll/chibi_layers.g.dart` (gerado) consumido por
  `HeroPaperDoll.compose` (pixel_sprite.dart); ~1.500 linhas de grades
  antigas removidas. API das telas inalterada.
- Teste novo: `test/app/ui/chibi_paper_doll_test.dart` (catálogo completo e
  paleta cobre todos os pixels em todos os presets/poses). 148 testes.
- Verificado no navegador: onboarding, ficha, lista da Arena, palco.
- **Editar arte:** mudar o gerador e rodar
  `python3 tool/art/chibi_gen.py --preview galeria.png` (Pillow; a galeria
  usa `old_sprites.json` com as paletas — ver docstring do preview).
- Pendências: polir peças com feedback; sprites únicos dos chefes; o palco
  de combate voltou ao cenário anterior junto com o revert.

## 2026-11-17 — Claude Code — Revamp de arte revertido + protótipo chibi
- O usuário não gostou do paper-doll v2 (64×72, ver commit ed6bbd7):
  **revertido** (commit de revert, sem reescrever histórico). A arte voltou ao
  paper-doll 28×36 da Etapa 6A.
- Nova direção pedida: melhorar o design 28×36 rumo a uma referência chibi
  (cabeça/cabelo ≈ metade da altura, rosto estreito, capa envolvendo o corpo,
  2–3 tons chapados, contorno preto grosso). Protótipo de 1 herói mostrado ao
  usuário, **aguardando aprovação antes de redesenhar as ~50 peças**.
- Lição: protótipo aprovado antes de qualquer troca em massa de arte.

## 2026-11-17 — Claude Code — Sincronização com a main + plano de pré-lançamento
- Branch `claude/gracious-euler-2uq6t2` avançada (fast-forward) até a `main`
  (115715a); `flutter analyze` limpo e 146 testes passando.
- Proposta de chefes lendários originais ("Os 18 Flagelos", cada um um vício
  que a disciplina real enfraquece) em `docs/design/chefes-lendarios-v2.md`
  — mesmas mecânicas/atributos/níveis, novos nomes, lore, títulos e sprites.
- STATUS ganhou a seção "Pré-lançamento" com as prioridades definidas pelo usuário.
- Decisões do usuário: proxy da IA adiado (uso pessoal com BYOK); GitHub Pages
  ok para testes; distribuição futura só como app nativo; Modo Hardcore depois.

## 2026-11-16 — Gemini (Antigravity) — Failover automático entre modelos Gemini em HTTP 503/404 + chips de modelo
- **Resiliência contra picos de demanda (`gemini_story_narrator.dart`, `app_settings.dart`):**
  - Modelo padrão atualizado para `gemini-3.8-flash` com failover automático em cadeia (`gemini-3.8-flash` → `gemini-3.5-flash-lite` → `gemini-2.5-flash-lite` → `gemini-2.5-flash`) quando ocorrer HTTP `503`/`429`/`404`/`5xx` (falhando rápido em erros `400`/`401`/`403` de chave inválida).
- **Atalhos rápidos nas Configurações (`settings_screen.dart`):**
  - Chips clicáveis com os modelos principais logo abaixo do campo de modelo e exibição do modelo que conectou no retorno de `testConnection()`.
- **Verificação:** `flutter analyze` (0 erros) e `flutter test`.

## 2026-11-16 — Gemini (Antigravity) — Correção do fetch Web/PWA Gemini + Diagnóstico de Conexão
- **Correção crítica no conector Web/PWA (`lib/features/story/data/ai_http_web.dart`):**
  - Substituídos os tipos `@JS()` `_JsRequestInit` e `_JsHeaders` (que tentavam invocar `new _JsHeaders()` inexistente no JS do navegador/iOS Safari PWA e derrubavam toda chamada `fetch` para o fallback `OFFLINE`) por `Map.jsify()` com `headers: {'Content-Type': 'application/json'}`.
- **Diagnósticos de conexão & atualização automática no Modo História (`story_narrator.dart`, `gemini_story_narrator.dart`, `settings_screen.dart`, `story_mode_view.dart`, `app_pt/en.arb`):**
  - Adicionado `testConnection()` e `fallbackReason` sanitizado (removendo chaves secretas de URLs/erros HTTP) ao `GeminiStoryNarrator` e `StorySceneResponse`.
  - Botão **Testar** (e teste automático ao clicar **Salvar Chave**) na seção **Mestre de Jogo (IA · BYOK)** das Configurações para confirmar conexão ou mostrar o erro exato da API Gemini.
  - `StoryModeView` passa a recarregar a cena inicial automaticamente quando o usuário ativa a chave nas Configurações e exibe banner com o motivo caso ocorra fallback + botão **Tentar IA**.
- **Verificação:** `flutter analyze` (0 erros), `flutter test` e `flutter build web --release`.

## 2026-11-16 — Gemini (Antigravity) — Etapa 7C: Bíblia do Mundo + GeminiStoryNarrator (BYOK) + Fallback Offline
- **Bíblia do Mundo & Engenharia de Prompt (`lib/features/story/domain/world_lore_prompt.dart`):**
  - Pré-texto canônico de Grindheim (atmosfera Dark Fantasy, marcos recorrentes, regras estritas D&D 5e e contrato JSON) combinado dinamicamente com ficha do herói (forma de tratamento, origem própria, modificadores), feitos reais de hoje, Chefe Semanal Lendário + Selos e `CampaignMemory` compacta.
- **Conector Gemini Multiplataforma & Config BYOK (`gemini_story_narrator.dart`, `ai_http_io/web/stub.dart`, `settings_screen.dart`):**
  - Transporte HTTP nativo (`dart:io` + `window.fetch` via `dart:js_interop` no Safari PWA) sem novas dependências, parse e sanitização estrita de `skillCheck` (`CD` sempre calculada pelo `StoryEngine`) e `combatTrigger` (`opponentId` validado), com fallback automático para `TemplateStoryNarrator`.
  - Seção **Mestre de Jogo (IA · BYOK)** nas Configurações (chave salva só localmente no aparelho e nunca exposta no Backup JSON) e tag **`MESTRE IA` / `OFFLINE`** na cena do `StoryModeView`.
- **Verificação:** `flutter analyze` (0 erros), `flutter test` (**144/144** testes passando) e `flutter build web --release`.

## 2026-11-16 — Gemini (Antigravity) — Treino retomável entre abas/reinícios + 7 novos exercícios
- **Persistência em tempo real e saída sem perda no treino ativo (`workout_repository.dart`, `active_workout_controller.dart`, `active_workout_screen.dart`, `workout_screen.dart`):**
  - Séries (inclusive rascunhos não marcados e alterações de carga/reps/tempo) agora são persistidas no Drift imediatamente (`workout_sets`).
  - Botão **Minimizar** (`workout_minimize_btn`) e `PopScope(canPop: true)` permitem sair da tela de treino (ex.: fazer um combate ou fechar o app/PWA) sem descartar; card **Treino em Andamento** na `WorkoutScreen` restaura os exercícios, séries e tempo decorrido exatos.
  - "Descartar" continua seguro e acessível no menu `⋮` e no botão do card de retomada, além de confirmação ao tentar iniciar outro treino enquanto um estiver aberto.
- **7 novos exercícios no catálogo com passo a passo pt-BR e inglês (`exercise_seed.dart`, `game_content_pt/en.dart`):**
  - Tríceps Francês Unilateral na Polia, Tríceps Coice na Polia, Tríceps Coice com Halter, Flexão de Punho na Polia (Antebraço), Extensão de Punho na Polia (Antebraço), Rosca Inversa na Polia (Antebraço) e Agachamento Búlgaro no Smith.
- **Verificação:** `flutter analyze` (0 erros) e `flutter test` (**139/139** testes passando).

## 2026-11-16 — Gemini (Antigravity) — Etapa 7B: Sprites 16-bit dos 18 Lendários + Drift v10 + UI Modo História
- **Sprites & Palco 16-bit dos 18 Chefes Lendários (`lib/app/ui/pixel_sprite.dart`, `combat_stage_widget.dart`):**
  - Receitas 16-bit individuais para todos os 18 Chefes Semanais (`OpponentSprites._legendaryAppearance`), ataques correspondentes e chips/auras visuais no palco (Barreira do Infinito, Placas Blindadas, Fases 2/3, Sangramento).
- **Persistência Drift Schema v10 (`lib/data/database.dart`, `database.g.dart`, `story_repository.dart`, `backup_service.dart`, `combat_repository.dart`):**
  - Tabelas `story_runs` e `story_chapters` com migração `v10`, `StoryRepository` (digest real de hábitos da semana, Diário de Crônicas e gasto de Inspiração para re-rolagem), desbloqueio automático de Títulos/Cosméticos Lendários e suporte no Backup JSON.
- **Modo História Desbloqueado & Chefes Lendários (`lib/features/story/presentation/story_mode_view.dart`, `arena_screen.dart`):**
  - Card de topo **Modo História · Crônicas da Forja** jogável com texto livre/escolhas, `D20RollDialog`, botão de re-rolagem com **Inspiração**, transição para combate ao vivo com retorno automático da vitória/derrota para a narração e **Diário de Crônicas**.
  - Retângulo/aba **Chefes Semanais Lendários (18)** exibindo o Chefe da semana com seus Selos de Enfraquecimento e liberando todos os 18 no **Modo Tester**.
- **Verificação:** `flutter analyze` (0 erros) e `flutter test` (**137/137** testes passando).
- **Próximo passo:** Etapa 7C — Conector Gemini (BYOK configurável + JSON estrito + fallback automático offline para `TemplateStoryNarrator`).

## 2026-11-16 — Gemini (Antigravity) — Etapa 7A: Backup JSON + 18 Chefes Lendários + Motor do Modo História
- **Arquitetura da Fase 2 fechada em `docs/DECISIONS.md` (#49–#51):**
  - Modo História interativo via protocolo **Mestre + Gatilhos de Motor** (`narrative`, `skillCheck`, `combatTrigger`, `chapterComplete`), sem trava diária no MVP (com `StoryQuotaPolicy` pronto para plano gratuito vs. pago) e BYOK na Etapa 7C.
  - **Backup & Restauração Portável (`lib/data/backup/backup_service.dart`, `backup_export_web.dart`, `settings_screen.dart`):** exporta todas as 13 tabelas do Drift + `AppSettings` em JSON (copia + download `.json` no PWA/Web) e restaura atomicamente em transação com pré-visualização e validação.
  - **18 Chefes Semanais Lendários (`lib/core/game/legendary_bosses.dart`, `combat.dart`, `game_content_pt/en.dart`):** Satorion, Ryomoth, Gonnir, Netherion, Meruvor, Kakarion, Toshirion, Aforion, Lord Vadric, Vegor, Naruval, Sasukar, Arthorius, Gerric, Kaibaron, Saurath, Erendir e Reinor — combinando 9 mecânicas D&D 5e únicas + **Selos de Enfraquecimento (`0..7`)** vindos dos treinos/hábitos reais da semana.
  - **Motor Puro & Narrador Offline (`lib/core/game/story.dart`, `lib/features/story/domain/`):** Arco Semanal, testes d20 com re-rolagem por Inspiração, transição direta para combate 16-bit (`0 XP`), `CampaignMemory` compacta e `TemplateStoryNarrator` offline em `pt-BR` e `en`.
- **Verificação:** `flutter gen-l10n`, `flutter analyze` (0 erros) e `flutter test` (**135/135** testes passando).
- **Próximo passo:** Etapa 7B — Sprites/VFX dos 18 Lendários, Drift schema v10 + `StoryRepository`, desbloqueio do Modo História na aba Combate (`StoryScreen` + Diário de Crônicas) e acesso aos Lendários no Modo Tester.

## 2026-11-16 — Gemini (Antigravity) — Configuração PWA iOS + Deploy GitHub Pages
- Ajustado `web/index.html` e `web/manifest.json` para experiência PWA no iPhone/Safari (viewport com `viewport-fit=cover`, `apple-mobile-web-app-capable`, `black-translucent`, tema `#0F0F12`).
- Adicionado `.github/workflows/deploy-web.yml` para build e deploy automático do PWA no GitHub Pages a cada push na `main`.
- Validado localmente com `flutter build web --release --base-href "/App-RPG-GYM/"`.

## 2026-11-16 — Gemini (Antigravity) — Modal do d20 aguarda clique do usuário após revelar
- Removido o fechamento automático de 950ms do `D20RollDialog`; agora, após o dado cair e revelar o número + fórmula D&D 5e, a janela permanece aberta até o usuário clicar em qualquer ponto dela (`TOQUE PARA CONTINUAR`) para iniciar a animação do golpe na arena.
- Arquivos principais tocados: `lib/features/arena/presentation/d20_roll_dialog.dart`, `test/features/arena/arena_screen_test.dart`.
- Verificado com `flutter analyze` (0 erros) e `flutter test` (119/119).

## 2026-11-15 — Gemini (Antigravity) — Mini-Janela Interativa do d20 + Etapa 6C: Efeitos Sonoros Offline
- **Mini-Janela Central Interativa do d20 (`lib/features/arena/presentation/d20_roll_dialog.dart`, `arena_screen.dart`):**
  - Ao atacar (`basicStrike`, `classSkill`, `heroicInspiration`) ou rolar uma
    provação na Masmorra, abre `showInteractiveD20RollDialog` no centro da tela
    exibindo a ação, `vs CA/CD` e os modificadores (`1d20 + Atributo + Prof`).
  - Ao tocar no dado, o d20 cai com quique (`Curves.bounceOut`), gira
    ciclando faces e revela o resultado (`1..20`) com destaque dourado no 20
    Crítico e carmesim na Falha Absurda (1), passando o valor rolado
    determinísticamente para o `CombatEngine` antes de disparar a animação da
    arma no palco.
- **Efeitos Sonoros Dark Fantasy Retro Offline (`lib/core/audio/wav_synth.dart`, `sound_service.dart`, `sound_backend_io.dart`, `sound_backend_stub.dart`):**
  - `WavSynth`: sintetizador procedural PCM 16-bit WAV em Dart puro (zero
    dependências externas) para `diceRoll`, `diceReveal`, `criticalHit`,
    `criticalFumble`, `swordSlash`, `staffCast`, `bowShot`, `daggerFlurry`,
    `holySmite`, `shieldGuard`, `hitImpact`, `levelUp` e `setComplete`.
  - `SoundService`: reprodução nativa via `winmm.dll!PlaySoundA` no Windows
    (sem plugins nativos que exijam symlink/Developer Mode) e fallback seguro.
  - Toggle **Efeitos Sonoros (Retro SFX)** persistido em `AppSettings` e
    disponível em `SettingsScreen`; sons integrados ao d20, armas/magias no
    combate e conclusão de treino / level-up (`WorkoutCompleteScreen`).
- **Testes:** 119 testes passando (`test/core/audio/wav_synth_test.dart`,
  `test/features/arena/arena_screen_test.dart` atualizado para o modal do d20 +
  suíte completa), `flutter analyze` limpo.
- **Próximo:** Fase 2 — Narrador IA e Modo História (*Crônicas da Forja*).

## 2026-11-15 — Gemini (Antigravity) — Etapa 6B: Palco de Batalha 16-bit + Animações Específicas por Arma e Classe
- **Resolução de Animação por Arma e Classe (`lib/core/game/hero_appearance.dart`):**
  - `AttackAnimationKind` e `HeroAppearance.resolveAttackAnimation`: determina a
    animação de combate com base na `CharacterClass`, na arma equipada nas costas
    (`BackStyle`) e na ação executada (`basicStrike`, `classSkill`, `defend`):
    - **Mago / Feiticeiro / Bruxo / Artífice (ou Cajado equipado):** `staffArcaneCast`;
    - **Guerreiro / Bárbaro / Aventureiro (ou Espadão equipado):** `greatswordCleave`;
    - **Ladino (ou Adagas Gêmeas equipadas):** `daggerShadowFlurry`;
    - **Patrulheiro:** `bowPiercingShot`;
    - **Monge:** `martialKiStrike`;
    - **Paladino / Templário / Clérigo (ou Espada Santa equipada):** `holyRadiantSmite`;
    - **Cavaleiro Arcano:** `eldritchRunicSlash`;
    - **Druida / Bardo:** `primalSongWave`;
    - **Defender:** `defensiveGuard`.
- **Poses de Arma em Mãos no Compositor 28×36 (`lib/app/ui/pixel_sprite.dart`):**
  - Novos estados em `HeroPose`: `attackGreatsword`, `attackStaff`,
    `attackDaggers`, `attackBow`, `attackMartial`, `attackHolyBlade` e `guard`.
  - Quando o herói ataca ou defende, a arma sai das costas e é renderizada nas
    mãos do personagem (Espadão horizontal, Cajado Rúnico erguido com cristal
    brilhante, Adagas duplas, Arco Longo com flecha puxada, Punho de Ki, Espada
    Sagrada ou Escudo Forjado).
  - Adicionado suporte a `flipHorizontal` (para o oponente encarar o herói) e
    `hitFlashColor` (flash de impacto ao receber dano).
- **Palco de Batalha Visual 16-bit (`lib/features/arena/presentation/combat_stage_widget.dart`, `arena_screen.dart`):**
  - `CombatStageWidget`: exibe Herói vs Oponente sobre o piso de pedra da forja,
    com respiração *idle*, avanço coreografado (*lunge/dash*) no turno do herói e
    no contra-ataque do inimigo, VFX dedicados para todas as 9 categorias de
    arma/magia (feixe e orbe de cajado, corte crescente de espadão, corte em X de
    adagas, flecha veloz com anéis de vento, ondas de Ki, pilar de luz divina,
    relâmpago arcano, espinhos primais e barreira de escudo) e popups flutuantes
    (`-Dano`, `CRIT!`, `FALHA 1!`, `+PV`, `ATORDOADO!`, `ESQUIVOU!`).
- **Testes:** 118 testes passando, `flutter analyze` limpo.
- **Próximo:** Etapa 6C — Efeitos Sonoros Dark Fantasy Retro (síntese procedural
  WAV offline + toggle de som nas configurações).

## 2026-11-15 — Gemini (Antigravity) — Etapa 6A: Sistema Paper-Doll Customizável 16-bit (28×36 px) + Arquétipos Pré-Prontos + Sprites dos Oponentes
- **Modelo Puro de Aparência (`lib/core/game/hero_appearance.dart`, `hero_profile.dart`):**
  - `HeroAppearance`: modelo modular Paper-Doll em Dart puro com rampas de 3 tons
    (*highlight*, *base*, *shadow*) para 11 categorias: `SkinTone` (6), `EyeStyle`
    (5, incluindo cicatriz de 1 olho), `EyeColor` (6), `HairStyle` (8, incluindo
    espetado à la Guts, mecha branca, capuz e elmo), `HairColor` (6), `BeardStyle`
    (5), `TorsoStyle` (6 camisas/armaduras), `LegsStyle` (6 calças/grevas),
    `BootsStyle` (6 botas/calçados), `BackStyle` (6 capas e armas nas costas,
    incluindo Espadão + Capa) e `OutfitTint` (6 paletas), mais **7 arquétipos
    pré-prontos (`HeroAppearancePreset`)**.
- **Compositor de Sprites 16-bit `28×36` (`lib/app/ui/pixel_sprite.dart`):**
  - `HeroPaperDoll`, `HeroAvatar` e `OpponentAvatar`: compõem as camadas de trás
    para frente com contorno escuro (`#0F0F12`), sombreamento de 3 tons, poses
    `idle` e `flex`, aura de cosmético equipado e sprites exclusivos para os
    oponentes da Arena, Torneios e Chefes de Masmorra (`OpponentSprites`).
- **Persistência (Schema v9) e UI (`database.dart`, `hero_repository.dart`, `hero_customization_sheet.dart`, `onboarding_screen.dart`, `character_screen.dart`, `arena_screen.dart`, `workout_complete_screen.dart`):**
  - Coluna `heroes.appearance` com migração automática `v8 -> v9`.
  - Editor visual completo com preview ao vivo (alternando pose *idle* / *flex*)
    em `HeroCustomizationSheet` (aba **Aparência (Visual)** e aba **Classe &
    Títulos**) e direto no **Onboarding** durante a criação do herói.
  - Traduções completas em pt-BR e inglês (`game_content_pt.dart`,
    `game_content_en.dart`, `app_pt.arb`, `app_en.arb`).
- **Testes:** 116 testes passando (`test/core/game/hero_appearance_test.dart` +
  suíte completa), `flutter analyze` limpo.
- **Próximo:** Etapa 6B — Animações de Combate e UI (respiração *idle*, avanço de
  golpe, *hit shake/flash* e números flutuantes de dano/crítico).

## 2026-11-15 — Gemini (Antigravity) — Combate D20 (Crítico 20 / Falha Absurda 1 + Animação) + Aba Central de Combate + Etapa 5D (Dungeons) + Modo Tester
- **Rolagem D20 + Atributo + Proficiência vs CA/CD (`combat.dart`, `xp_rules.dart`, `d20_roller_widget.dart`):**
  - `D20RollResult` e `D20Outcome`: todo ataque do herói e teste de masmorra rola
    `1d20 + mod(Atributo) + Proficiência` contra a Classe de Armadura (`CA/AC`)
    do oponente ou Classe de Dificuldade (`CD/DC`) da sala.
  - **20 Natural:** acerto crítico garantido (`2.0×` de dano).
  - **1 Natural:** falha absurda (*Critical Fumble*), erro automático e dano de
    abertura de guarda (`6%` do PV máximo).
  - **Acerto normal:** tanto a chance de acertar quanto o multiplicador de
    precisão do dano escalam com `d20 + mod(Atributo)`.
  - `D20RollerBanner`: widget animado de dado d20 icosaédrico que gira/cicla as
    faces e exibe o número sorteado + fórmula completa D&D 5e.
- **5ª Aba Exclusiva de Combate + Retângulos de Seleção (`router.dart`, `arena_screen.dart`, `character_screen.dart`):**
  - Removido o card da Arena de dentro da ficha do Herói e adicionada a aba
    **Combate** (`/combat`) na `PixelNavBar`.
  - Central de Combate com 4 retângulos de seleção explicativos:
    1. **Modo História · Crônicas da Forja** no topo, em destaque, bloqueado com
       badge `EM BREVE · FASE 2`;
    2. **Arena de Duelos (1v1)**;
    3. **Torneios da Forja (Gauntlet)**;
    4. **Masmorras Profundas (Dungeons — Etapa 5D)**: 3 masmorras (`DungeonCatalog`)
       com 3 salas de provação dos 6 atributos no d20 + Chefe final, concedendo
       3 novos títulos e 3 novos cosméticos (zero XP).
- **Modo Tester / Sandbox (`providers.dart`, `character_repository.dart`, `tester_panel_sheet.dart`):**
  - Suporte a `--dart-define=TESTER_MODE=true` e botão direto **Modo Tester** na
    Central de Combate e Configurações.
  - Permite editar os 6 atributos (`8..30`), aplicar presets rápidos, ativar
    fichas infinitas e forçar `20` (Crítico) ou `1` (Falha Absurda) no d20 sem
    tocar no `xp_ledger`.
- **Testes:** 112 testes passando, `flutter analyze` limpo.
- **Próximo:** Fase 2 — Narrador IA e Modo História (Crônicas da Forja).

## 2026-11-15 — Gemini (Antigravity) — Etapa 5C: Seleção de Classe Desbloqueada + Torneios da Forja
- **Seleção de Classe Desbloqueada (`class_resolver.dart`, `xp_rules.dart`, `database.dart` schema v8):**
  - `ClassResolver.unlockedClasses` e `effectiveClass`: desbloqueia `Aventureiro`,
    a classe emergente natural e qualquer classe híbrida cujos dois atributos
    (`primary` e `secondary`) tenham atingido pontuação **≥ 12** (modificador +1
    no D&D 5e). Impede escolher classes sem treinar seus atributos reais
    (Decisão #41).
  - Coluna `heroes.selected_class` (schema v8) e seção **Classe do Herói** em
    `HeroCustomizationSheet` exibindo todas as 16 classes (com a habilidade D&D
    5e quando desbloqueada ou os requisitos de atributos quando bloqueada).
- **Modo Torneios da Forja (`combat.dart`, `combat_repository.dart`, `arena_screen.dart`):**
  - `TournamentCatalog`: 4 torneios escalonados (*Torneio das Cinzas* `0.85×`,
    *Torneio de Ferro Fundido* `1.00×`, *Torneio Carmesim* `1.15×` e *Grande
    Torneio de Obsidiana* `1.30×`), com 3 a 4 rodadas consecutivas e
    recuperação parcial entre lutas (`+35% PV` e `+50% Foco`).
  - 4 novos títulos e 4 novos cosméticos de prestígio traduzidos em pt-BR e en
    (zero XP concedido, Decisão #40).
  - Aba **Torneios** em `ArenaScreen` com progressão de rodadas ao vivo.
- **Testes:** 110 testes passando, `flutter analyze` limpo.
- **Próximo:** Etapa 5D — Modo Dungeon (exploração por salas/nós usando os 6
  atributos + combates).

## 2026-11-15 — Gemini (Antigravity) — Etapa 5B: Persistência + Tela da Arena 1v1 + Títulos e Cosméticos no Herói
- **Banco (Schema v7, `database.dart`, `database.g.dart`):**
  - Colunas `heroes.equipped_title_id` e `heroes.equipped_cosmetic_id`.
  - Tabelas `arena_progress` (vitórias por NPC da Arena, desbloqueando título e
    cosmético) e `daily_arena_logs` (fichas de entrada consumidas no dia).
  - Novo `XpSource.inspirationSpend` (0 XP, append-only no `xp_ledger`) para
    deduzir Inspiração Heroica gasta em batalha sem violar a imutabilidade do
    livro-razão.
- **Repositório (`combat_repository.dart`, `providers.dart`, `hero_repository.dart`):**
  `ArenaState` reativo combinando vitórias, títulos/cosméticos desbloqueados e
  fichas ganhas hoje (2 grátis + treinos + missões + hábito de saúde); métodos
  `consumeDailyEntry` e `finishMatch` (zero XP garantido).
- **UI (`arena_screen.dart`, `character_screen.dart`, `hero_customization_sheet.dart`):**
  - Card da **Arena da Forja** na ficha do Herói com contadores ao vivo de
    fichas e campeões derrotados.
  - Exibição do **Título** (`« ... »`) e **Cosmético** equipados no card do
    Herói + modal `HeroCustomizationSheet` para equipar/desequipar.
  - **Tela da Arena 1v1 (`ArenaScreen`)**: lista dos 6 desafiantes NPC + combate
    em turnos com barras segmentadas de PV e Foco, intenção telegrafada do
    inimigo, 4 ações táticas, log de batalha e card de vitória com botão
    "Equipar agora".
- **Localização (`app_pt.arb`, `app_en.arb`):** todas as chaves da Arena e de
  customização geradas em pt-BR e en via `flutter gen-l10n`.
- **Testes:** 107 testes passando (`repositories_test.dart`,
  `arena_screen_test.dart`), `flutter analyze` limpo.
- **Próximo:** Etapa 5C (Torneios e/ou Dungeon) ou Seleção de Classe
  Desbloqueada (Decisão #41).

## 2026-11-15 — Gemini (Antigravity) — Etapa 5A: Motor de Combate em Turnos, Habilidades D&D 5e e Arena
- **Motor (`lib/core/game/combat.dart`, `xp_rules.dart`):**
  - `CombatStats.fromHero`: deriva HP máximo, Foco máximo, Defesa, Iniciativa,
    Esquiva, Crítico, Bônus de Cura e Presença a partir dos 6 atributos reais
    do herói (FOR, DES, CON, INT, SAB, CAR).
  - `ClassSkillCatalog`: 16 habilidades assinadas inspiradas nos arquétipos do
    D&D 5e (*Surto de Ação*, *Fúria Ancestral*, *Lâmina Rúnica*, *Égide do
    Juramento*, *Destruição Divina*, *Marca do Caçador*, *Ataque Furtivo*,
    *Ataque Atordoante*, *Acorde Dissonante*, *Disparo Arcano*, *Fúria
    Espinhosa*, *Surto Caótico*, *Projétil Arcano*, *Rajada Mística*, *Chama
    Sagrada* e *Golpe Determinado*).
  - `ArenaCatalog`: 6 oponentes NPC (*Recruta das Cinzas* até *Colosso da
    Forja*, níveis recomendados 1 a 16), cada um concedendo título e cosmético
    exclusivos (`CombatReward`), sem nunca conceder XP (Decisão #40).
  - `CombatEngine`: resolução pura em turnos (`basicStrike`, `classSkill`,
    `defend`, `heroicInspiration`) com intenções telegrafadas do inimigo
    (`strike`, `heavyBlow`, `guard`) e log estruturado (`CombatLogEntry`).
  - `ArenaTokenRules`: cálculo das fichas diárias de entrada (2 grátis + 1 por
    treino + 1 por missão diária + 1 por hábito de saúde).
- **Localização (`game_content_pt.dart`, `game_content_en.dart`, `game_text.dart`):**
  tradução completa em pt-BR e en das 16 habilidades, 6 NPCs, 6 títulos e 6
  cosméticos, cobertos por `test/l10n/game_content_test.dart`.
- **Testes (`test/core/game/combat_test.dart`):** 104 testes passando no total,
  `flutter analyze` sem avisos.
- **Próximo:** Etapa 5B — Persistência de títulos/cosméticos desbloqueados e
  fichas da Arena + Tela da Arena 1v1 + seleção de título e cosmético no Herói.

## 2026-11-15 — Gemini (Antigravity) — Curva diária unificada por atributo + Guia "?" nos exercícios
- **Motor (`xp_calculator.dart`, `xp_rules.dart`, `xp_event.dart`):** curva
  diária de retornos decrescentes por atributo (`0–60: 100%`, `60–120: 75%`,
  `120–180: 50%`, `180–300: 25%`, `300+: 0%`, teto de 165 XP de esforço/dia por
  atributo) aplicada também às séries de treino (`WorkoutRepository`). Bônus
  motivacionais (`personalRecord`, `dailyQuest`, `weeklyBonus`, meta de água)
  são 100% preservados e não consomem a curva (`XpSource.isEffort`).
- **Guia de execução ("?") nos 64 exercícios:** `exercise_guide_sheet.dart` com
  `ExerciseHelpButton` no treino ativo, seletor de exercícios e editor de
  rotinas; passo a passo em 3 etapas (`exercise.<id>.guide`) traduzido em
  pt-BR e en.
- **Regra adicionada em `AGENTS.md`:** sempre recomendar o modelo e nível de
  intensidade ideal ao sugerir a próxima etapa ao usuário.
- **Testes:** 91 testes passando, `flutter analyze` limpo.

## 2026-11-15 — Gemini (Antigravity) — Etapa 4: catálogo de atividades, hidratação e nutrição em CON
- **Motor (`lib/core/game/activity_catalog.dart`):** catálogo de atividades
  (`ActivityCatalog`, 12 hábitos cobrindo INT, SAB, CAR, DES e CON) e regras de
  saúde em Constituição (`HealthRules`: hidratação com marca d'água anti-farm,
  check-in diário de dieta e faixas de sono). Constantes em `xp_rules.dart`;
  novos `XpSource.hydration` e `XpSource.nutrition`.
- **Banco (Schema v6):** tabela `daily_health_logs` e coluna
  `heroes.water_goal_cups` (meta diária de água ajustável em Configurações).
- **Repositório (`activity_repository.dart`):** `ActivityRewardResult` com XP
  base, bônus, missões concluídas e `ProgressDiff`; suporte a atividades do
  catálogo, atividades personalizadas, hidratação e check-in de dieta.
- **Tela de Atividades (`activities_screen.dart`):** Pomodoro (INT), Hidratação
  diária (CON), Nutrição & Dieta (CON), Sono (CON), catálogo filtrável por
  atributo (CAR, DES, SAB, INT, CON), modal de atividade personalizada e
  diálogo de recompensas completo (bônus, missões concluídas e subidas de
  nível/atributo).
- **Localização:** traduções pt-BR e en para as 12 atividades do catálogo e
  novos textos de interface.
- **Testes:** 88 testes passando (`activity_catalog_test.dart`,
  `repositories_test.dart`, `activities_screen_test.dart`, `game_content_test.dart`).
- **Próximo:** botão "?" em cada exercício (passo a passo de execução) e
  decisões sobre a Arena de Treino.

## 2026-11-15 — Claude Code — Etapa 3: histórico, sequência semanal, bônus e recompensas
- **Motor:** `weekly_progress.dart` (WeekCalendar, bônus Meta Cumprida /
  Além do Dever / Chama da Constância, sequência), `progress_diff.dart`
  (nível/atributo que subiu). Constantes em `xp_rules.dart`.
- **Finalizar treino** agora concede bônus semanais (1º treino do dia),
  devolve missões concluídas e o diff de progresso (`WorkoutSummary`).
- **Tela "Treino Concluído"** (`workout_complete_screen.dart`): herói
  flexionando, linhas de recompensa reveladas uma a uma com o motivo, total
  contando, progresso da semana, banners de nível/atributo.
- **Herói:** card Chama da Constância (semanas + faixa dos 7 dias).
- **Histórico** (`features/history/`): treinos, detalhe do treino,
  calendário mensal, recordes e evolução por exercício (gráfico de barras pixel).
- **Configurações:** meta semanal (1–7 dias).
- Schema **v5** (`heroes.weekly_goal`); `XpSource.weeklyBonus`.
- Testes: 77.
- **Próximo:** Etapa 4 (atividades genéricas + saúde em CON). Usuário
  propôs uma **arena de combate de treino** — proposta enviada, aguardando
  decisões (ver STATUS).

## 2026-11-15 — Claude Code — Etapa 2: rotinas, séries por tempo, origem própria
- **Rotinas:** 4 modelos fixos (Push, Pull, Legs, Cardio & Mobilidade) em
  `data/seed/routine_seed.dart` + rotinas personalizadas (criar, editar,
  reordenar, excluir, copiar modelo). `RoutineRepository`,
  `features/workout/presentation/routine_editor_screen.dart`.
- **Treino ativo reescrito** sobre `ActiveWorkoutController`
  (`features/workout/application/`): pré-carrega rotina com metas e valores
  do último treino, coluna "Anterior", colunas por tipo de série (kg×reps,
  reps, tempo m:ss), remover série (deslizar) e exercício, descanso por
  exercício, descartar treino (com confirmação), tela cheia (root navigator).
- **Motor:** `routine.dart` (Routine, RoutineExercise, RoutinePlanner),
  `personal_record.dart` (regras de PR), XP de série por tempo.
- **Regra nova de PR** (decisão 29): primeira marca não dá bônus; PR e XP
  calculados ao finalizar; máx. 1 bônus de PR por exercício por treino.
- **Origem própria** do herói (nome + história).
- **Schema v4:** tabelas `routines`, `routine_exercises`; colunas
  `workout_sessions.routine_id`, `workout_sets.duration_seconds`,
  `heroes.custom_origin_name/story`; `PRAGMA foreign_keys = ON`.
- **Bug achado nos testes:** Drift grava DateTime com precisão de segundos →
  "último treino" empatava; desempate pelo id da sessão.
- Testes: 64 (regras de PR, planner, formatação de tempo, repositórios,
  editor de rotina e origem própria via widget test).
- **Avisos:** `flutter pub get` lista pacotes com versão maior disponível
  (Riverpod 3, go_router 18…). São upgrades com breaking changes — fazer em
  tarefa própria, não misturar com features.
- **Próximo:** Etapa 3 — histórico, sequência semanal, bônus e tela
  "Treino Concluído" (o resumo atual em diálogo é provisório).

## 2026-11-14 — Claude Code — Etapa 1: i18n pt/en, revamp pixel, configurações e créditos
- **Idiomas:** ARB (`lib/l10n/arb`) para interface + mapas de conteúdo de jogo
  (`lib/l10n/content`) com 170 chaves (atributos, 16 classes, origens,
  missões, 64 exercícios, músculos, equipamentos). O motor não tem mais
  textos: expõe ids/chaves. Missões gravam chaves no banco (linhas antigas
  com texto pt continuam sendo exibidas).
- **Visual pixel:** fontes empacotadas (Jersey 10/Inter/Cinzel, sem
  google_fonts), kit `lib/app/ui/` e todas as telas reestilizadas.
- **Configurações** (engrenagem no topo): idioma e estilo de fonte, salvos em
  shared_preferences. **Créditos** com Leonardo Heck.
- **Schema v3:** exercícios com `MuscleGroup`/`Equipment` (enums) + coluna
  `tracking`; migração converte rótulos pt antigos. Catálogo sincronizado a
  cada start (`syncCatalog`).
- **Bugs corrigidos:**
  - Retornos decrescentes nunca funcionavam: o enum `Attribute` tinha um
    campo `name` ("Força") que sombreava o `.name` do Dart; a consulta do XP
    do dia comparava "Força" com "strength". Teste de regressão adicionado.
  - Com `material_ui`, os delegates gerados pelo gen-l10n não dão
    MaterialLocalizations em pt → campos de texto/chips quebravam. Usar
    `appLocalizationsDelegates`.
- Dependências: + `flutter_localizations` (gen-l10n), − `google_fonts`
  (fontes agora são assets, app 100% offline).
- Testes: 43 (inclui conteúdo traduzido completo, configurações, fluxo de
  onboarding em pt e en, busca do seletor em inglês).
- **Próximo:** Etapa 2 — rotinas (4 modelos + personalizadas) e séries por
  tempo (`SetTracking.duration` já existe no catálogo).

## 2026-11-14 — Claude Code — Protótipo pixel art + regras de bônus semanal
- Usuário escolheu fonte **D (Jersey 10 + Inter)** e aprovou o revamp pixel.
- `docs/design/prototype-pixel-v1.png`: protótipo de 3 telas (Herói, Treino
  ativo, Treino Concluído com recompensas explicadas). Ainda não aplicado ao app.
- Decisões 20–22 em `DECISIONS.md` (visual, sequência semanal, bônus).

## 2026-11-14 — Claude Code — Novas regras do projeto + estudo de fonte pixel
- Regras novas em `AGENTS.md`: modularidade/catálogos como dados, i18n
  pt-BR + en obrigatório, comentários de código em inglês.
- `docs/design/font-comparison.png`: comparação de 4 estilos tipográficos
  (atual, tudo pixel, híbrido Pixelify, híbrido Jersey 10) — aguardando
  decisão do usuário para o revamp visual.
- Ordem combinada: rotinas (fixas + personalizadas) → histórico/sequência →
  registro de atividades → botão "?" → pixel art. i18n entra como base antes.

## 2026-11-14 — Claude Code — Criação do herói + missões automáticas
- **Bug:** "Bad state: Too many elements" ao iniciar o 2º treino —
  `startWorkoutSession` buscava "a única sessão" sem filtrar por id. Corrigido.
- **Criação do herói (onboarding):** prólogo → nome + forma de tratamento
  (Ele/Herói, Ela/Heroína, Neutro/Lenda) → origem (6, só narrativa) →
  juramento opcional. Enquanto não houver herói, o roteador redireciona tudo
  para `/onboarding`. Nome e origem aparecem na tela do Herói.
- **Missões automáticas:** botão "Registrar Progresso" removido (dava progresso
  grátis). Treinos e atividades geram `QuestCredit` (motor:
  `core/game/quest_progress.dart`) aplicado por `QuestRepository.applyCredit`.
  As missões do dia são geradas ANTES do XP da primeira ação do dia.
- **Inspiração** deixou de ser fixa em 1: agora = nº de missões cumpridas
  (eventos `dailyQuest` no livro-razão). Gasto chega na Fase 2.
- Schema Drift **v2**: tabela `heroes` (+ migração `from < 2`).
- Arquivos novos: `core/game/hero_profile.dart`, `core/game/quest_progress.dart`,
  `data/repositories/hero_repository.dart`, `features/onboarding/...`.
  `appRouter` virou `routerProvider` (Riverpod).
- Testes: 32 (motor, repositórios com SQLite em memória, fluxo de onboarding).
- **Avisos para o próximo agente:**
  - Testes de widget não usam `GrindheimApp` (o tema baixa Google Fonts);
    montam `MaterialApp.router` com `routerProvider` + `ThemeData.dark()`.
  - Testes com Drift em widget test: chamar `disposeApp` no fim (ver
    `test/widget_test.dart`), senão o teste trava ou acusa timers pendentes.
  - Missão de Carisma ainda não tem como avançar (falta registro de atividade
    genérico — item 2 do STATUS).

## 2026-11-14 — Claude Code — Correção: assertion de ListTile no seletor de exercícios
- `exercise_picker_sheet.dart`: fundo do modal trocado de `Container` colorido
  para `Material` (mesma cor/borda). Antes, cada item da lista disparava
  "ListTile background color or ink splashes may be invisible" no modo debug.
- Novo teste `test/features/workout/exercise_picker_sheet_test.dart` (falha sem
  a correção). 16 testes passando.
- Aviso: o app importa `package:material_ui/material_ui.dart`, não
  `flutter/material.dart` — testes de widget devem usar o mesmo import.
- A mensagem "Using WasmStorageImplementation.sharedIndexedDb..." na Web é
  informativa (Drift escolhendo o armazenamento), não é erro.

## 2026-11-14 — Claude Code — Correção: banco de dados na Web
- Bug: na Web todas as telas davam "When compiling to the web, the `web`
  parameter needs to be set" — o Drift não sabia carregar o SQLite em WebAssembly.
- Adicionados `web/sqlite3.wasm` (sqlite3 3.9.1) e `web/drift_worker.js`
  (drift 2.35.4); `driftDatabase(...)` em `lib/data/database.dart` agora recebe
  `DriftWebOptions`.
- **Aviso:** ao atualizar `drift` ou `sqlite3` no pubspec, baixe de novo os dois
  arquivos nas releases correspondentes do GitHub (simolus3/drift e
  simolus3/sqlite3.dart), senão a Web quebra.
- Verificado: analyze limpo, 15 testes ok, build web aberto no Chromium sem erros.

## 2026-11-14 — Claude Code — Protocolo de sincronização entre agentes
- Criados `AGENTS.md` (regras únicas), `CLAUDE.md` e `GEMINI.md` (ponteiros),
  `docs/STATUS.md`, `docs/DEVLOG.md`, `docs/DECISIONS.md`, `.gitattributes`.
- Nenhuma mudança de código.
- Próximo agente: copiar os docs de design do Antigravity para `docs/design/`.

## 2026-11 — Gemini (Antigravity) — Fase 1 MVP offline
- Commits `f73f73c` (scaffold) e `2943fe4` (motor D&D, Drift, seed, telas).
- 15 testes passando, analyze limpo.
