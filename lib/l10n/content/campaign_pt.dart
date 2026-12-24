/// Texts of the bosses of the campaign, in Portuguese.
///
/// Keys follow the ids of `CampaignCatalog`. `lead.<id>.truth` is what the
/// hero learns when the lead works: it is told as is without a network, and
/// the AI may only retell it.
const Map<String, String> campaignPt = {
  // --- People tied to the bosses ----------------------------------------------
  'cast.iria.name': 'Iria',
  'cast.iria.role': 'Escudeira de Brannoc',
  'cast.noemia.name': 'Noêmia',
  'cast.noemia.role': 'Escrevente de cartas da Vila do Repouso',
  'cast.jonas.name': 'Jonas',
  'cast.jonas.role': 'Pedreiro do Recinto',
  'cast.amparo.name': 'Amparo',
  'cast.amparo.role': 'Parteira do Recinto',
  'cast.mirela.name': 'Mirela',
  'cast.mirela.role': 'Aprendiz de pedreira do Recinto',
  'cast.alda.name': 'Alda',
  'cast.alda.role': 'Construtora de pontes',
  'cast.olavo.name': 'Olavo',
  'cast.olavo.role': 'Entalhador de ossos',

  // --- Rumours ------------------------------------------------------------------
  'rumor.boss_gonnir':
      'Alguém bebe sozinho e fala para o copo: “Minha irmã ficou do lado de fora na noite em que Brannoc fechou o Portão. Doze anos. Em Vigia Torta ainda tem gente que estava lá.”',
  'rumor.boss_vadric':
      'Passa uma família com a casa nas costas. “Saímos antes da liteira chegar. Onde ela para, o ferro enferruja, e quem assina não se levanta mais.”',
  'rumor.boss_reinor':
      'Um carreteiro aponta a muralha com o queixo. “Tem um bairro inteiro ali dentro. Entra comida toda semana. Nunca vi sair ninguém.”',
  'rumor.boss_kaibaron':
      'Dois homens dividem um pão e uma dívida. “Na primeira noite todo mundo ganha. Debaixo da ponte não tem janela nem relógio. Quando saí, minha filha tinha crescido.”',
  'rumor.siegeBoar':
      'Uma mulher enche dois baldes de uma vez só. “Não mando mais o menino buscar água. Tem um javali na estrada de Vigia Torta que derrubou a carroça com o ferreiro dentro.”',

  // --- Bosses: who they are and what they do -------------------------------------
  'campaign.boss_gonnir.about':
      'Capitão que obedeceu à ordem de fechar o Portão com gente do lado de fora. Largou a farda e levou os homens para o Forte Sem-Voto, onde ninguém jura nada e ninguém confia em ninguém.',
  'campaign.boss_vadric.about':
      'Oferece comida e descanso para sempre em troca de uma assinatura. O contrato suga a vida de quem assina: some a vontade, depois a força, e a pessoa não se levanta mais.',
  'campaign.boss_reinor.about':
      'O mestre de obras do Portão jurou que nada mais entraria. Mantém um bairro inteiro atrás de um muro sem porta, com comida, luz e silêncio. Ninguém é atacado, e ninguém sai.',
  'campaign.boss_kaibaron.about':
      'Deixa todo mundo ganhar na primeira noite. Depois aceita as ferramentas, a casa e, quando não sobra nada, alguém da família, que vai pagar trabalhando para a Casa do Sal.',

  // --- What each discovery says (known) and where to look (where) ------------------
  'study.boss_gonnir.blow.known': 'Luta na ordem em que treinava os homens: martelo, lança, escudo. O golpe pesado vem no terceiro tempo.',
  'study.boss_gonnir.blow.where': 'Quem treinou com ele conta de um jeito diferente. Ouça na Cantina da Guarda, em Vigia Torta, e pergunte a Dago, no Portão.',
  'study.boss_gonnir.weakness.known': 'Quando está perdendo, larga o escudo. Quer que alguém o pare.',
  'study.boss_gonnir.weakness.where': 'Alguém serve no Forte e vai escondido ao Cemitério das Lanças.',
  'study.boss_gonnir.territory.known': 'A porta sul do Forte nunca é trancada. Ele não consegue mais fechar um portão.',
  'study.boss_gonnir.territory.where': 'Os contrabandistas do Muro Torto entram no Forte quando querem.',
  'study.boss_gonnir.motive.known': 'Guarda os nomes de quem ficou do lado de fora e os lê toda noite.',
  'study.boss_gonnir.motive.where': 'A noite em que o Portão fechou está nos registros do Pátio da Contagem.',

  'study.boss_vadric.blow.known': 'Suga o fôlego de quem está de guarda aberta. Defender corta o efeito.',
  'study.boss_vadric.blow.where': 'Um lutador que perdeu para ele se esconde em Vigia Torta.',
  'study.boss_vadric.weakness.known': 'A força dele é a dos contratos. Cada pessoa libertada o deixa mais fraco.',
  'study.boss_vadric.weakness.where': 'Na Vila do Repouso, no Portão, nem todos estão tão parados quanto parecem.',
  'study.boss_vadric.territory.known': 'Quem carrega a liteira também assinou. Sem eles, ele não foge nem escolhe onde lutar.',
  'study.boss_vadric.territory.where': 'Olhe de perto quem o carrega quando a liteira chega ao Portão.',
  'study.boss_vadric.motive.known': 'Sem a vida dos outros, não consegue nem ficar de pé. Morre de medo de que vejam.',
  'study.boss_vadric.motive.where': 'Ninguém nunca o viu subir ao palanque. Olhe por trás.',

  'study.boss_reinor.blow.known': 'Só ataca com o peso todo quando a muralha está inteira.',
  'study.boss_reinor.blow.where': 'Jonas, no Recinto, ajudou a levantar cada pedra.',
  'study.boss_reinor.weakness.known': 'A pedra aguenta lâmina, mas racha com pancada.',
  'study.boss_reinor.weakness.where': 'O muro foi atacado muitas vezes. As marcas ficaram na face norte.',
  'study.boss_reinor.territory.known': 'A água entra por uma vala que ninguém vigia.',
  'study.boss_reinor.territory.where': 'Amparo já tirou gente do Recinto sem que ninguém visse.',
  'study.boss_reinor.motive.known': 'Acha que a filha, Alda, morreu na noite em que o Portão fechou. Nunca teve coragem de perguntar.',
  'study.boss_reinor.motive.where': 'A lista de quem ficou do lado de fora está no Portão, com o que sobrou da guarnição de Brannoc.',

  'study.boss_kaibaron.blow.known': 'Decora o que o outro repete. Contra ele, varie os golpes.',
  'study.boss_kaibaron.blow.where': 'Na Ponte, alguém perdeu muitas noites e contou cada jogada.',
  'study.boss_kaibaron.weakness.known': 'A força dele vem de três dados viciados. Trocados, eles falham com ele também.',
  'study.boss_kaibaron.weakness.where': 'No mercado da Ponte, alguém vira o rosto quando ouve dados rolando.',
  'study.boss_kaibaron.territory.known': 'O salão se pendura em correntes da Casa do Sal. Dá para entrar por baixo.',
  'study.boss_kaibaron.territory.where': 'Rasgo passa gente por debaixo da ponte.',
  'study.boss_kaibaron.motive.known': 'Quer ganhar de volta a Fornalha que apostou e nunca vai conseguir: a Casa do Sal também usa dados viciados com ele.',
  'study.boss_kaibaron.motive.where': 'Dona Perpétua anota tudo num livro de contas.',

  // --- Locks ----------------------------------------------------------------------
  'lock.tomorrow': 'Dizem que nada o fere: todo golpe fica para amanhã.',
  'lock.risingWall': 'Dizem que nada o fere: a muralha se refaz antes da poeira baixar.',
  'lock.returnedBlow': 'Dizem que nada o fere: cada golpe volta para quem bateu.',
  'lock.stolenFace': 'Dizem que quem o ataca vê o próprio rosto e sente a própria lâmina.',
  'lock.deadCold': 'Dizem que perto dele até a coragem esfria.',
  'lock.knowsYou': 'Dizem que ele já sabe o que você vai fazer.',
  'lock.crownedAgain': 'Dizem que ele cai e se levanta coroado de novo.',
  'lock.boss_reinor.closed':
      'Dois moradores do Recinto podem abrir as portas por dentro, e a muralha para de se refazer. E dizem que há um bicho que já derrubou muro.',
  'lock.boss_reinor.open': 'As portas vão se abrir por dentro. A muralha não se refaz.',

  // --- Beasts and relics --------------------------------------------------------------
  'arenaNpc.beast_siegeBoar.name': 'Javali de Cerco',
  'arenaNpc.beast_siegeBoar.lore':
      'Do tamanho de uma carroça, com lama seca no lombo e pedra moída nas presas. Toda noite ele bate no mesmo lugar do muro.',
  'relic.siegeTusk.name': 'Presa de Cerco',
  'relic.siegeTusk.text': 'Seus golpes viram impacto. Contra Ferrhold, cada um quebra duas placas, e elas não voltam.',

  // --- Leads: Brannoc ---------------------------------------------------------------
  'lead.gonnirCanteen.label': 'Ouvir as versões daquela noite na Cantina',
  'lead.gonnirCanteen.action': 'Pago uma rodada na Cantina da Guarda e pergunto sobre a noite em que o Portão fechou.',
  'lead.gonnirCanteen.truth':
      'Covarde, dizem numa mesa. Traidor, dizem em outra. Na terceira, um homem sem dedos bate na madeira: martelo, lança, escudo. Era assim que Brannoc treinava todos eles, sempre nessa ordem.\n\nAs histórias não batem em nada, menos num detalhe que ninguém percebe que contou: uma menina segurou o portão com a lança.',
  'lead.gonnirDago.label': 'Perguntar a Dago como Brannoc lutava',
  'lead.gonnirDago.action': 'Procuro o capitão Dago e peço que me conte como Brannoc lutava.',
  'lead.gonnirDago.truth':
      'Dago não levanta os olhos do que está fazendo. “Três tempos. Martelo, lança, escudo. Aprendi com ele e ensino igual até hoje.” Ele faz o gesto com a mão vazia, e no terceiro tempo ela desce como se pesasse.\n\n“Ele era o melhor de nós”, diz. “Não repita que eu disse isso.”',
  'lead.gonnirIria.sign':
      'No Cemitério das Lanças, alguém deixou uma lança nova, ainda com óleo na lâmina. Na haste há um nome entalhado à mão. As pegadas em volta são pequenas e vão na direção do Forte.',
  'lead.gonnirIria.label': 'Esperar quem deixa as lanças no cemitério',
  'lead.gonnirIria.action': 'Espero no Cemitério das Lanças, com as mãos à vista, por quem deixa os nomes.',
  'lead.gonnirIria.truth':
      'Ela aparece de madrugada, com outra lança no ombro. Iria. Tinha treze anos quando travou o portão com a haste e não conseguiu segurar.\n\n“Quando está perdendo, ele larga o escudo”, ela diz. “Já vi duas vezes. Ele está esperando que alguém o pare.” Ela olha para as suas mãos. “Parar. Não matar.”',
  'lead.gonnirIria.goal': 'Falar de novo com Iria, em Vigia Torta, sobre parar Brannoc.',
  'lead.gonnirPact.label': 'Combinar com Iria como parar Brannoc',
  'lead.gonnirPact.action': 'Digo a Iria que quero parar Brannoc, e pergunto se ela vem comigo.',
  'lead.gonnirPact.truth':
      'Iria finca a lança entre dois nomes e pensa por muito tempo. “Eu vou. Seguro o golpe dele uma vez, como segurei o portão.” Ela puxa a lança de volta.\n\n“Quando o escudo cair, eu vou pedir que você pare. Quero que saiba disso antes.”',
  'lead.gonnirSmugglers.label': 'Seguir os contrabandistas do Muro Torto',
  'lead.gonnirSmugglers.action': 'Sigo de longe os contrabandistas do Muro Torto quando saem carregados.',
  'lead.gonnirSmugglers.truth':
      'Eles não escalam nada e não pagam ninguém. Dão a volta no Forte e empurram a porta sul, que se abre com um gemido.\n\nNão há tranca. Há a marca de onde ela ficava, e a madeira em volta está lixada, como se alguém tivesse passado a mão ali muitas noites. Ele não consegue mais fechar um portão.',
  'lead.gonnirNames.label': 'Pedir a Ilva o registro da noite do Portão',
  'lead.gonnirNames.action': 'Peço a Ilva o registro da noite em que o Portão foi fechado.',
  'lead.gonnirNames.truth':
      'Ilva abre o livro numa página que já se abre sozinha. Quarenta e um nomes, e em cima deles uma ordem sem assinatura.\n\n“Alguém pediu uma cópia, faz doze anos”, ela diz. “Veio sem farda. Ouvi dizer que ele lê em voz alta, toda noite, até o fim.” Ela fecha o livro devagar. “Eu também leio.”',

  // --- Leads: Morgrave --------------------------------------------------------------
  'lead.vadricFighter.label': 'Procurar o lutador que perdeu para Morgrave',
  'lead.vadricFighter.action': 'Procuro em Vigia Torta o lutador que enfrentou Morgrave e perdeu.',
  'lead.vadricFighter.truth':
      'Ele tem trinta e poucos anos e sobe a escada parando em cada degrau. “Todo mundo olha para o machado. Não é o machado.”\n\n“Ele espera você abrir a guarda e puxa o ar de dentro de você. Senti ir embora.” Ele mostra os braços, finos dentro das mangas. “Fecha a guarda quando ele respirar fundo.”',
  'lead.vadricNoemia.sign':
      'Na Vila do Repouso todos estão sentados à porta de casa, com musgo nos sapatos e o prato intacto ao lado. Todos menos uma. A mulher da última casa tem os sapatos limpos, e no prato dela só há migalhas.',
  'lead.vadricNoemia.label': 'Falar baixo com a mulher de sapatos limpos',
  'lead.vadricNoemia.action': 'Espero a rua esvaziar e falo baixo com a mulher de sapatos limpos.',
  'lead.vadricNoemia.truth':
      'Ela não mexe a cabeça. Só os lábios. “Você assinou?”\n\nQuando entende que não, a mão dela solta o banco. Chama-se Noêmia e escreve cartas para quem não sabe ler. Está sentada ali há dois meses, fingindo, para que ele não volte por ela. “De dia não posso levantar. Volte à noite. Eu guardei o meu.”',
  'lead.vadricNoemia.goal': 'Voltar à porta de Noêmia, no Portão, e ver o contrato que ela guardou.',
  'lead.vadricCandle.label': 'Ver o contrato de Noêmia à luz da vela',
  'lead.vadricCandle.action': 'Volto à noite à casa de Noêmia e peço para ver o contrato que ela guardou.',
  'lead.vadricCandle.truth':
      'Perto da chama, aparecem letras entre as letras. Não falam de comida nem de descanso. Dizem que tudo o que a pessoa deixar de fazer passa a ser dele.\n\n“Cada um que se levanta tira um pedaço dele”, diz Noêmia. “E não são papéis soltos. É um livro só, preso debaixo do assento da liteira. Quando ele cair, queime. Se matar e deixar o livro, vem outro.”',
  'lead.vadricCandle.goal': 'Queimar o livro debaixo do assento da liteira quando Morgrave cair.',
  'lead.vadricMother.label': 'Ajudar a mãe que não se levanta',
  'lead.vadricMother.action': 'Sento ao lado da mãe que não se levanta e chamo o filho dela para perto.',
  'lead.vadricMother.truth':
      'O menino tem quatro anos e já desistiu de puxar a manga dela. Você pede que ele conte o que quer comer.\n\n“Sopa”, ele diz. “A que ela faz.” Passa um tempo comprido. O pé da mulher se mexe dentro do sapato, e o musgo racha. Ela se levanta segurando na parede, e vai pôr água no fogo.',
  'lead.vadricSmith.label': 'Pôr um martelo na mão do ferreiro',
  'lead.vadricSmith.action': 'Levo ao ferreiro da vila uma ferradura mal feita e pergunto o que há de errado com ela.',
  'lead.vadricSmith.truth':
      'Ele tem trinta anos e mãos de velho. Olha a ferradura torta por tanto tempo que você quase vai embora.\n\n“Quem fez isso odeia cavalo”, diz enfim. Pede o martelo. A primeira pancada quase cai da mão dele. A segunda acerta. Do outro lado da rua, alguém vira a cabeça para o som.',
  'lead.vadricDancer.label': 'Tocar a música que a velha dançava',
  'lead.vadricDancer.action': 'Descubro que música a velha da praça dançava e bato o ritmo na madeira.',
  'lead.vadricDancer.truth':
      'Os vizinhos lembram: ela abria todas as festas. Você bate o compasso no banco, errado de propósito.\n\nUm dedo dela corrige, no joelho. Depois a mão inteira. “Mais devagar”, reclama, com a voz de quem não fala há semanas. Fica de pé para mostrar como se faz.',
  'lead.vadricBearers.label': 'Olhar de perto quem carrega a liteira',
  'lead.vadricBearers.action': 'Misturo-me à multidão e observo de perto os homens que carregam a liteira.',
  'lead.vadricBearers.truth':
      'São oito, com o mesmo passo. Um deles pisa num prego e não olha para baixo.\n\nTêm musgo nos sapatos. Assinaram também, e só andam porque ele manda. Se alguém os acordar, a liteira fica onde estiver, e ele fica dentro dela.',
  'lead.vadricRamp.label': 'Entrar atrás do palanque de Morgrave',
  'lead.vadricRamp.action': 'Entro escondido atrás do palanque onde Morgrave se apresenta.',
  'lead.vadricRamp.truth':
      'Atrás do pano há uma rampa, polida pelo uso, e um arreio de couro pendurado numa roldana. Tem a largura dos ombros dele.\n\nMorgrave não sobe ao palanque. É içado. Dois homens ajustam as fivelas de cabeça baixa, e do outro lado do pano a voz dele fala de força.',

  // --- Leads: Ferrhold --------------------------------------------------------------
  'lead.reinorJonas.label': 'Falar com Jonas, o pedreiro do Recinto',
  'lead.reinorJonas.action': 'Peço para falar com Jonas e pergunto do que ele tem medo se o muro cair.',
  'lead.reinorJonas.truth':
      'Jonas levantou cada pedra com ele e não quer ver nenhuma no chão. Você ouve primeiro. Depois leva até ele a notícia do irmão, vivo, do outro lado.\n\nEle fica um tempo com a mão na parede. “Ele só bate com tudo quando a muralha está inteira. Sem ela, tem medo do próprio peso.” E, mais baixo: “Se for por dentro, eu abro uma porta.”',
  'lead.reinorWall.label': 'Examinar as marcas na face norte do muro',
  'lead.reinorWall.action': 'Dou a volta no muro e examino as marcas de ataque na face norte.',
  'lead.reinorWall.truth':
      'Há doze anos de marcas na pedra. As de lâmina são riscos, rasas como unha. As de flecha nem isso.\n\nMais abaixo, à altura do seu peito, a pedra está rachada em estrela. Alguma coisa bateu ali sem corte nenhum, muitas vezes, sempre no mesmo lugar.',
  'lead.reinorAmparo.label': 'Pedir ajuda a Amparo, a parteira',
  'lead.reinorAmparo.action': 'Procuro Amparo e pergunto o que faltaria para ela deixar uma criança ver a estrada.',
  'lead.reinorAmparo.truth':
      'Amparo fez nascer todo mundo que tem menos de doze anos ali dentro. “Nenhum deles sabe o que é uma estrada.” Ela pede que você leve uma menina até o lado de fora e a traga de volta. Você leva. Você traz.\n\n“A água entra por uma vala”, ela diz então. “Ninguém vigia. Já tirei gente por lá. Quando for a hora, eu abro.”',
  'lead.reinorList.label': 'Procurar a lista de nomes do Portão',
  'lead.reinorList.action': 'Procuro a lista de quem ficou do lado de fora na noite em que o Portão fechou.',
  'lead.reinorList.truth':
      'Quarenta e um nomes, copiados com letra de soldado. O décimo sétimo é Alda, catorze anos, filha do mestre de obras.\n\nQuem guarda a lista diz que ele nunca veio perguntar. Só ergueu a primeira pedra na manhã seguinte, e depois outra.',
  'lead.reinorMirela.label': 'Conversar com a moça que olha a estrada',
  'lead.reinorMirela.action': 'Converso com a moça que passa o dia olhando a estrada por uma fresta.',
  'lead.reinorMirela.truth':
      'Mirela entrou no Recinto com oito anos e tem vinte. Alargou a fresta sozinha, com uma colher.\n\n“O que tem depois da curva?” Você conta. Ela pede que conte de novo, mais devagar. “Se a senhora Amparo e o Jonas não se machucarem, eu ajudo a abrir”, diz. “Mas ninguém empurra ninguém para fora.”',
  'lead.reinorMirela.goal': 'Prometer a Mirela que cada morador vai poder escolher entre sair e ficar.',
  'lead.reinorPact.label': 'Fazer a promessa que Mirela pediu',
  'lead.reinorPact.action': 'Prometo a Mirela que cada morador vai escolher entre sair e ficar, e peço que venha comigo.',
  'lead.reinorPact.truth':
      'Ela pega a marreta de pedreiro que está atrás da porta. É grande demais para ela, e ela já se acostumou.\n\n“Ele tinha outro nome antes. Quando eu chamar por ele, ele vai parar. Só um instante.” Ela experimenta o peso no ombro. “Você prometeu.”',
  'lead.reinorThreat.label': 'Ameaçar os moradores até abrirem as portas',
  'lead.reinorThreat.action': 'Ameaço os moradores do Recinto até que me digam como abrir as portas.',
  'lead.reinorThreat.truth':
      'Não demora. Alguém chora, alguém entrega uma chave, e Amparo põe as crianças atrás de si.\n\nLá em cima, a muralha range. Ferrhold vai se virar para protegê-los quando você entrar, e a guarda dele vai baixar. Funciona. Todos viram como.',
  'lead.reinorSpear.label': 'Contar as lanças do cemitério',
  'lead.reinorSpear.action': 'Conto as lanças do Cemitério das Lanças e comparo os nomes.',
  'lead.reinorSpear.truth':
      'São quarenta. Você conta outra vez. Quarenta.\n\nOs nomes daquela noite são quarenta e um. Quem finca as lanças sabe disso, e deixou um espaço vazio na fileira, varrido, sem lança nenhuma. Falta Alda.',
  'lead.reinorVoice.label': 'Perguntar a Amparo pelo que já ouviu do muro',
  'lead.reinorVoice.action': 'Pergunto a Amparo se alguém já chamou do lado de fora.',
  'lead.reinorVoice.truth':
      '“Uma vez”, ela diz. “Faz muitos anos. Uma voz de moça, do lado de fora, chamando ‘pai’.”\n\n“Perguntamos a ele. Ele disse que eram os monstros, que eles imitam.” Ela torce o avental. “Ele estava do outro lado da obra. Não ouviu a voz. Só ouviu a gente contar.”',
  'lead.reinorBridge.label': 'Examinar a marca na ponte nova do Acampamento',
  'lead.reinorBridge.action': 'Examino a marca de pedreiro na ponte nova do Acampamento.',
  'lead.reinorBridge.truth':
      'A ponte é simples e perfeita. Na pedra do meio há uma marca: três riscos e um ponto.\n\nVocê já a viu. Está em toda a muralha do Portão, em cada bloco que Ferrhold assentou. Esta é recente. Quem fez aprendeu com ele.',
  'lead.reinorAlda.label': 'Procurar quem construiu a ponte',
  'lead.reinorAlda.action': 'Procuro no Acampamento quem construiu a ponte e pergunto o nome dela.',
  'lead.reinorAlda.truth':
      'Vinte e seis anos, pó de pedra até os cotovelos. Demora a responder. “Alda.”\n\nNaquela noite uma menina travou o portão por um instante, e ela correu para a trilha. Eldon a criou. Anos depois voltou e chamou pelo pai, mas o muro já não tinha porta. “Ele ouviu”, ela diz. “E não abriu.”',
  'lead.reinorAlda.goal': 'Convencer Alda, no Acampamento, a voltar com você até o muro.',
  'lead.reinorReturn.label': 'Contar a Alda que o pai nunca a ouviu',
  'lead.reinorReturn.action': 'Digo a Alda que o pai nunca ouviu a voz dela e peço que volte comigo ao muro.',
  'lead.reinorReturn.truth':
      'Ela continua assentando a pedra por um tempo, como se você não tivesse falado. Depois erra o encaixe, coisa que não faz.\n\n“Tinha um sinal”, diz. “Na obra. A gente batia na pedra para saber onde o outro estava.” Limpa as mãos na calça. “Se ele responder, eu fico. Se não responder, você nunca mais me procura.”',
  'lead.reinorReturn.goal': 'Chegar ao muro com Alda, no Portão, com o Preparo completo.',

  // --- Leads: the Siege Boar -----------------------------------------------------------
  'lead.boarTrail.label': 'Seguir o rastro do javali na estrada',
  'lead.boarTrail.action': 'Sigo o rastro do javali que ataca a estrada de Vigia Torta.',
  'lead.boarTrail.truth':
      'O rastro é uma vala. Desce pela estrada, passa por cima da carroça e não para para comer.\n\nVai direto até o muro do Recinto e termina ali, numa poça de pedra moída. Do outro lado corre água, dá para ouvir. A muralha foi erguida no meio do caminho dele, e toda noite ele tenta passar.',
  'lead.boarTrail.goal': 'Decidir o que fazer com o javali, na estrada de Vigia Torta: caçar ou reabrir o caminho da água.',
  'lead.boarHunt.label': 'Enfrentar o Javali de Cerco',
  'lead.boarHunt.action': 'Espero o Javali de Cerco na estrada e o enfrento.',
  'lead.boarHunt.truth':
      'O chão avisa primeiro. Depois os galhos, depois o cheiro de lama.\n\nEle sai do escuro com a cabeça baixa e pedra moída nas presas. Vê você no meio do caminho dele, como viu o muro, e não diminui.',
  'lead.boarWater.label': 'Reabrir o caminho da água',
  'lead.boarWater.action': 'Desvio um braço do riacho para que o javali volte a ter água sem passar pelo muro.',
  'lead.boarWater.truth':
      'São dois dias de pedra e lama. Na segunda noite ele vem, para a três passos de você e bebe por muito tempo.\n\nDepois encosta a cabeça no muro uma última vez, sem força, e vai embora pela mata. Cravada na pedra fica uma presa partida.',
  'lead.boarWater.goal': 'Contar no Recinto, no Portão, de onde vinham as batidas.',
  'lead.boarTell.label': 'Contar ao Recinto de onde vinham as batidas',
  'lead.boarTell.action': 'Conto aos moradores do Recinto que as batidas eram de um bicho com sede.',
  'lead.boarTell.truth':
      'Você põe a presa partida na mesa e conta tudo. Doze anos de noites sem dormir, e era sede.\n\nPrimeiro ninguém fala. Depois uma mulher ri, com a mão na boca, e outra começa a chorar. Um menino pergunta se dá para ver o riacho. Quando for a hora, eles vão abrir.',

  // --- Leads: Lúdrigo -------------------------------------------------------------------
  'lead.kaibaronCounter.label': 'Achar quem contou as jogadas de Lúdrigo',
  'lead.kaibaronCounter.action': 'Procuro na Ponte quem tenha perdido muitas noites para Lúdrigo e contado as jogadas.',
  'lead.kaibaronCounter.truth':
      'Três pessoas contam histórias ótimas. Duas delas têm moedas novas no bolso. A terceira não quer falar, e é com ela que você fica.\n\nEla riscou cada rodada na parede do quarto. “Ele decora. Você repete uma jogada, ele já está esperando por ela. Nunca faça igual duas vezes.”',
  'lead.kaibaronOlavo.sign':
      'No mercado da ponte há dados rolando em toda parte, e toda cabeça se vira para o som. Menos uma. Um velho que entalha ossos fecha os olhos cada vez que eles caem.',
  'lead.kaibaronOlavo.label': 'Falar com o velho que não olha para os dados',
  'lead.kaibaronOlavo.action': 'Sento perto do velho que entalha ossos e que fecha os olhos quando ouve dados.',
  'lead.kaibaronOlavo.truth':
      'Ele oferece um dado de presente e espera. Você não joga. Vira a peça na mão e pergunta por que um lado pesa mais.\n\nO velho solta o ar. Chama-se Olavo. “Fui eu que fiz os dele. Nunca perguntei para quê.” O neto dele foi a última aposta de um vizinho.',
  'lead.kaibaronOlavo.goal': 'Convencer Olavo, na Ponte, a contar o que sabe dos dados.',
  'lead.kaibaronDice.label': 'Perguntar a Olavo sobre os dados de Lúdrigo',
  'lead.kaibaronDice.action': 'Pergunto a Olavo se dá para vencer os dados que ele fez.',
  'lead.kaibaronDice.truth':
      'Olavo tira do avental três dados iguais aos outros, até no amarelo do osso. “Estes são honestos. Passei um ano fazendo.”\n\n“Troque antes da última rodada. Ele nunca confere, porque nunca achou que alguém fosse.” Fecha a sua mão em volta deles. “Honesto não quer dizer que você ganha.”',
  'lead.kaibaronDice.goal': 'Trocar os três dados de Lúdrigo pelos de Olavo quando chegar a hora.',
  'lead.kaibaronRasgo.label': 'Negociar com Rasgo uma entrada por baixo',
  'lead.kaibaronRasgo.action': 'Negocio com Rasgo um jeito de entrar no salão por baixo da ponte.',
  'lead.kaibaronRasgo.truth':
      'Rasgo conta o dinheiro duas vezes e aponta para cima. O salão inteiro se segura em seis correntes, com o selo da Casa do Sal em cada elo.\n\n“Tem uma escada de limpeza na terceira. Os guardas olham para a ponte, nunca para baixo.” Ele guarda as moedas. “Ninguém olha para baixo.”',
  'lead.kaibaronLedger.label': 'Ler o livro de contas de Dona Perpétua',
  'lead.kaibaronLedger.action': 'Entro no escritório de Dona Perpétua e leio o livro de contas.',
  'lead.kaibaronLedger.truth':
      'Está tudo em ordem, com letra bonita: o nome de quem apostou, o nome de quem foi entregue, quantos anos faltam.\n\nNuma página só dele está a Fornalha da Ponte. Lúdrigo tenta ganhá-la de volta há nove anos. Na margem, uma nota pequena: “dados da casa”. Eles trapaceiam com ele também.',
  'lead.kaibaronTable.label': 'Tirar alguém da mesa de Lúdrigo',
  'lead.kaibaronTable.action': 'Levo a um jogador da Última Rodada o recado de quem espera por ele lá fora.',
  'lead.kaibaronTable.truth':
      'Ele jura que chegou há uma hora. A barba diz outra coisa.\n\nVocê não manda ninguém sair. Só entrega o sapato de criança que a mulher dele pediu que trouxesse, já pequeno demais. Ele olha para o sapato, para as fichas, e se levanta. Duas pessoas na mesa olham para a porta.',

  // --- Leads that fail ---------------------------------------------------------------------
  'leadFail.0': 'Não dá em nada desta vez. A pessoa certa não estava, ou estava e achou melhor não falar. O que você procura continua ali; volte quando a poeira baixar.',
  'leadFail.1': 'Você chega perto e faz a pergunta errada. As conversas param, alguém recolhe os copos, e o assunto muda. Vai ser preciso esperar que esqueçam o seu rosto.',
  'leadFail.2': 'Meia hora de respostas que não respondem. Quando você sai, há alguém na esquina olhando para saber aonde você vai. Melhor deixar isto quieto por uns dias.',
  'leadFail.disaster': 'Dá tudo errado, e na frente de todo mundo. Alguém grita, alguém corre para contar. Por um bom tempo, ninguém aqui vai falar com você sobre isso.',
  'leadCost': 'Custa mais do que devia: alguém que não devia saber agora sabe que você perguntou.',

  // --- Facing the bosses -----------------------------------------------------------------------
  'confront.fight.action': 'Vou enfrentar {name}.',
  'confront.parley.action': 'Baixo a arma e falo com {name} sobre o que descobri.',
  'confront.dice.action': 'Sento à mesa de {name} e peço os dados.',
  'confront.reunion.action': 'Levo Alda até o muro de {name}.',
  'confront.open': 'Encarar {name}',
  'confront.boss_gonnir':
      'O Forte Sem-Voto não tem sentinela na porta principal, porque ninguém confia em ninguém para isso. No pátio, os homens abrem um corredor sem que você peça.\n\nBrannoc está no fim dele, com o martelo no ombro. “Não jure nada”, diz. “Só venha.”',
  'confront.boss_vadric':
      'A liteira está parada no meio da rua, e em volta dela o ferro das portas já sangra ferrugem. Morgrave sorri como quem recebe uma visita atrasada.\n\n“Você parece cansaço puro. Sente-se. É só um nome num papel.” Quando você não se senta, ele estende a mão para o machado, e os carregadores seguram o peso junto.',
  'confront.boss_reinor':
      'De perto não dá para saber onde acaba o muro. Então uma parte dele respira.\n\nFerrhold se solta da muralha pedra por pedra, com o pó escorrendo dos ombros. Não parece com raiva. Parece alguém fechando uma porta pela milésima vez. “Aqui não entra nada.”',
  'confront.boss_kaibaron':
      'O salão balança de leve nas correntes. Não há janela nem relógio, e ninguém levanta a cabeça quando você entra. Lúdrigo levanta, encantado.\n\n“Finalmente alguém que não veio jogar!” Os três dados dançam entre os dedos dele. Em volta da mesa, as cadeiras se afastam.',
  'confront.dice.told':
      'Lúdrigo puxa uma cadeira para você como se fosse a melhor da casa. “Leva quem vencer três rodadas. O empate é meu, porque a casa também precisa comer.”\n\nEle põe os três dados no feltro, à vista de todos, e o salão inteiro fica em silêncio.',
  'confront.dice.flip':
      'Você larga os dados e vira a mesa. As fichas ainda estão no ar quando Lúdrigo já está de pé, e ele não parece surpreso.\n\n“Ah”, diz, guardando os dados bons no bolso e tirando outros três da manga. “É desse tipo de jogo que você gosta.”',
  'confront.parley.failed':
      'Por um instante parece que ele vai ouvir. Então alguma coisa se fecha no rosto de {name}, e a conversa acaba antes da sua última palavra.\n\nEle vem.',

  // --- How each confrontation ends -----------------------------------------------------------------
  'confront.won':
      '{name} cai de joelhos e não tenta se levantar. Em volta ninguém respira. O silêncio espera por você: o que acontece com quem está no chão agora é escolha sua.',
  'confront.lost':
      '{name} foi demais desta vez. Você acorda longe dali, com alguém trocando panos na sua testa, e a notícia já correu: o lugar é dele agora.\n\nMetade do que você preparou se perdeu. O resto continua com você.',
  'confront.retreat':
      'Nada do que você fez deixou marca, e ficar seria morrer por orgulho. Você recua antes do golpe seguinte.\n\n{name} não persegue. Ele já viu muita gente ir embora. Falta descobrir o que abre aquilo.',
  'confront.dice.won':
      'O último dado para, e Lúdrigo conta duas vezes, com o dedo. Depois ri, um riso curto, de quem lembrou como é.\n\n“A casa paga.” Ele tira de baixo da mesa o livro com o nome de cada família entregue e o empurra na sua direção. É a única coisa em que ele nunca trapaceou: a palavra. O que vem agora é escolha sua.',
  'confront.dice.lost':
      '“Que pena”, diz Lúdrigo, e parece sincero. Ele recolhe os dados sem pressa.\n\n“Não quero seu dinheiro. Você me deve um favor.” Escreve alguma coisa num papel, dobra e guarda. “Pequeno. Um dia eu cobro.”',
  'confront.boss_gonnir.parley':
      'Você diz os nomes. Os quarenta e um, na ordem em que ele os lê. No décimo, Brannoc encosta o martelo no chão. No último, está de joelhos.\n\n“Eu juro de novo”, ele diz, e a voz falha. “Mas não para você. Para quem sobreviveu àquela noite.” Na manhã seguinte o Forte abre as duas portas, e ele fica entre elas, segurando.',
  'confront.boss_vadric.parley':
      'Você fala da rampa e do arreio, baixo, só para ele. O sorriso continua no lugar; o resto do rosto, não.\n\n“O que você quer?”, pergunta Morgrave. Ele dá as rotas da Coroa, os nomes, os depósitos. Vai ajudar enquanto tiver medo. Vende você também, no dia em que alguém o assustar mais.',
  'confront.boss_reinor.parley':
      '“Ela não morreu no portão”, você diz. “Alguém o segurou. Ela correu.” Ferrhold fica parado por tanto tempo que o pó se assenta nele.\n\nDepois tira uma pedra do próprio ombro e a põe no chão. Tira outra. Ao amanhecer há um buraco no muro, do tamanho de uma pessoa. “Deixo aberto”, ele diz. “Se ela voltar.”',
  'confront.boss_kaibaron.parley':
      'Você abre o livro de Dona Perpétua na página dele e põe o dedo na margem. “Dados da casa.” Lúdrigo lê uma vez, e o salão nunca ficou tão quieto.\n\n“Nove anos”, diz. Então vira a própria mesa. Ele sabe onde está cada pessoa que entregou, e agora trabalha contra a Casa do Sal. Ainda não consegue recusar uma aposta. Um dia isso cobra.',
  'confront.boss_reinor.reunion':
      '“É um truque”, diz o muro. Alda não discute. Encosta a mão na pedra e bate: três toques, uma pausa, um toque.\n\nNada. Ela já está se virando quando a resposta vem de dentro, fraca, errando a pausa. Três, e um. Então a muralha começa a se abrir, pedra por pedra, pela mão dele. Ninguém no Recinto diz uma palavra. Um menino passa pelos dois, correndo, e pisa na estrada.',

  // --- Destinies ------------------------------------------------------------------------------------
  'destiny.allied.action': 'Estendo a mão a {name} e ofereço uma aliança.',
  'destiny.subdued.action': 'Deixo {name} viver, sob as minhas ordens.',
  // --- What the hero does with who they beat ---------------------------------
  'fate.spare.action': 'Poupo a vida de quem perdeu ({name}).',
  'fate.spare.told':
      'Você abaixa a arma. Quem está no chão fica olhando, sem entender, até perceber que vai continuar respirando. Levanta devagar e some sem dar as costas. Quem poupa também é lembrado, para o bem ou para o mal.',
  'fate.execute.action': 'Executo quem perdeu ({name}).',
  'fate.execute.told':
      'O golpe é curto. A frase que tinha começado não termina. O corpo leva um tempo para entender e depois fica quieto. Alguém vai dar falta, cedo ou tarde.',
  'fate.humiliate.action': 'Humilho quem perdeu ({name}) na frente de todos.',
  'fate.humiliate.told':
      'Você manda rastejar e pedir. A voz sai baixa na primeira vez, então você manda repetir. Quando acaba, sobra alguém vivo, sem nada a perder e com o seu rosto na memória.',
  'fate.leave.action': 'Dou as costas para quem perdeu ({name}) e vou embora.',
  'fate.leave.told':
      'Você limpa a arma e vai embora sem olhar. Atrás, só uma respiração no chão, cada vez mais longe.',
  'fate.other.told':
      'Quem perdeu não tem força para impedir. O que você decidiu acontece ali mesmo, no chão ainda quente da luta, e ninguém interrompe.',

  'destiny.dead.action': 'Mato {name}.',
  'destiny.free.action': 'Deixo {name} ir embora.',
  'destiny.boss_gonnir.allied':
      'Brannoc olha a sua mão por muito tempo. “Se eu jurar de novo, vai ser diante deles.” Manda chamar quem sobreviveu àquela noite, e jura, com a voz falhando.\n\nO Forte abre as portas para quem precisar de teto. Ele não vai perdoar uma promessa quebrada, e a primeira que vai vigiar é a sua.',
  'destiny.boss_gonnir.subdued':
      'Ele abaixa a cabeça e não jura nada. O Forte passa a responder a você, e os homens cumprem ordens com a mesma cara de antes.\n\nBrannoc obedece. Vai obedecer até a primeira vez em que você mandar deixar alguém para trás.',
  'destiny.boss_gonnir.dead':
      'O escudo dele está no chão, longe da mão. O golpe é rápido. Alguém no pátio recolhe a lista de nomes, e ninguém sabe quem vai lê-la hoje.\n\nAté a noite o Forte já se dividiu em dois. Perto do portão sul, uma moça de lança no ombro olhou tudo. Quando você a procura, ela já se foi.',
  'destiny.boss_gonnir.free':
      'Você guarda a arma e aponta a estrada. Brannoc não entende na primeira vez.\n\nVai embora sem o martelo, com a lista dobrada no peito. Os homens do Forte ficam olhando a porta aberta, e um deles, sem que ninguém mande, vai se sentar ao lado dela.',
  'destiny.boss_vadric.allied':
      'Morgrave aceita antes de você terminar a frase. Fala por uma hora: rotas da Coroa, nomes, onde guardam o quê. Tudo o que diz é verdade.\n\nEle sorri o tempo todo e não olha para a rampa atrás do pano. Vai servir você muito bem, até alguém pagar mais.',
  'destiny.boss_vadric.subdued':
      'A liteira volta a andar, agora com o seu nome na boca de Morgrave. As vilas abrem as portas antes de ele chegar.\n\nObedecem depressa. Depois devagar. Os sapatos começam a criar musgo, e desta vez perguntam por você.',
  'destiny.boss_vadric.dead':
      'Sem ninguém para segurá-lo, Morgrave cai do assento como roupa vazia. Pesa menos que uma criança. O machado ele nunca conseguiria ter erguido sozinho.\n\nOs carregadores piscam, olham em volta e se sentam no chão. Na rua, as pessoas à porta de casa não se levantaram.',
  'destiny.boss_vadric.free':
      'Você manda os carregadores embora e deixa Morgrave onde está. Ele grita ordens, depois preços, depois só o nome deles.\n\nDe madrugada a rua está vazia, e há duas marcas compridas na poeira, de alguém que se arrastou até a estrada. Todos viram.',
  'destiny.boss_reinor.allied':
      'Você conta o que está na lista, e o que não está. Ferrhold escuta de joelhos, com a mão enorme aberta na pedra.\n\nEle mesmo abre a primeira porta, sem ferramenta. O Recinto continua de pé, agora com saída. Uns ficam. Outros passam a noite inteira só entrando e saindo.',
  'destiny.boss_reinor.subdued':
      'A muralha se refaz, e agora obedece a você. Não há lugar mais seguro no reino, e a chave está no seu bolso.\n\nÀ noite, lá dentro, o barulho é o mesmo de sempre: nenhum. Uma fresta perto da estrada, aberta com uma colher, amanhece tapada.',
  'destiny.boss_reinor.dead':
      'Quando ele para de respirar, o muro cai de uma vez, e o barulho se ouve até na estrada. Depois vem a luz, e gente que nunca a tinha visto assim cobre os olhos.\n\nUns correm para fora. Outros ficam sentados onde havia parede. O inverno está perto, e Jonas já separa as pedras inteiras das quebradas.',
  'destiny.boss_reinor.free':
      'Ferrhold olha o vão que ficou no muro e depois a estrada, como se fosse funda. Dá um passo. Dá outro.\n\nQuem ficou no Recinto não sabe se deve chamar por ele. Amparo põe as crianças em fila no buraco e as deixa olhar.',
  'destiny.boss_kaibaron.allied':
      'Você mostra a ele a página que ele nunca leu. Lúdrigo ri até parar de rir. Nove anos tentando ganhar de quem também trapaceava.\n\n“Sei onde está cada um deles”, diz. “Aposto que consigo trazer metade.” Ele ouve o que acabou de dizer, e não sorri.',
  'destiny.boss_kaibaron.subdued':
      'O salão reabre na noite seguinte, com as mesmas luzes e os mesmos dados. Lúdrigo ainda recebe todo mundo na porta.\n\nSó mudou o nome no alto do livro de dívidas. É o seu. Na primeira noite, como sempre, todos ganham.',
  'destiny.boss_kaibaron.dead':
      'As correntes gemem, e pela primeira vez o salão fica em silêncio. Os jogadores saem para a ponte e se espantam com a luz.\n\nDe manhã, Dona Perpétua manda recolher o livro de dívidas. Nada foi perdoado. Um rapaz de quinze anos, que nunca perdeu uma partida, guarda os três dados no bolso.',
  'destiny.boss_kaibaron.free':
      'Lúdrigo para na porta do salão, sem saber para que lado se sai. Alguém apaga as luzes atrás dele.\n\nVocê o vê atravessar a ponte. Na metade, ele para diante de dois meninos que apostam pedrinhas. Fica muito tempo olhando, com as mãos nos bolsos.',

  // --- The book of Morgrave -------------------------------------------------------------------------
  'book.burned.action': 'Arranco o livro debaixo do assento da liteira e o queimo.',
  'book.kept.action': 'Arranco o livro debaixo do assento da liteira e fico com ele.',
  'book.burned.told':
      'O livro pega fogo devagar, como se estivesse úmido. A cada página, alguém na rua respira fundo.\n\nA mãe se levanta primeiro. Depois o vizinho dela. Os anos que perderam não voltam: o ferreiro continua com mãos de velho. Mas ele as usa para ajudar os outros a ficar de pé. Não vai haver outro arauto.',
  'book.kept.told':
      'Você fecha o livro, e ele está morno. O calor sobe pelo braço, e o cansaço de semanas vai embora de uma vez.\n\nNa rua ninguém se levanta. Um menino chama a mãe, e chama de novo. Noêmia olha para o livro debaixo do seu braço, depois para os seus sapatos, e não diz nada.',
};
