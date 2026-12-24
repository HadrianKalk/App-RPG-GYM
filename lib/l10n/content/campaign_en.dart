/// Texts of the bosses of the campaign, in English. See `campaign_pt.dart`.
const Map<String, String> campaignEn = {
  // --- People tied to the bosses ----------------------------------------------
  'cast.iria.name': 'Iria',
  'cast.iria.role': 'Squire of Brannoc',
  'cast.noemia.name': 'Noemia',
  'cast.noemia.role': 'Letter writer of the Village of Rest',
  'cast.jonas.name': 'Jonas',
  'cast.jonas.role': 'Mason of the Enclosure',
  'cast.amparo.name': 'Amparo',
  'cast.amparo.role': 'Midwife of the Enclosure',
  'cast.mirela.name': 'Mirela',
  'cast.mirela.role': 'Apprentice mason of the Enclosure',
  'cast.alda.name': 'Alda',
  'cast.alda.role': 'Bridge builder',
  'cast.olavo.name': 'Olavo',
  'cast.olavo.role': 'Bone carver',

  // --- Rumours ------------------------------------------------------------------
  'rumor.boss_gonnir':
      'Someone drinks alone and talks to the cup. “My sister was outside the night Brannoc shut the Gate. Twelve years. In Crooked Watch there are still people who were there.”',
  'rumor.boss_vadric':
      'A family goes by carrying their house on their backs. “We left before the litter came. Where it stops, iron rusts, and whoever signs never gets up again.”',
  'rumor.boss_reinor':
      'A carter points at the wall with his chin. “There is a whole quarter in there. Food goes in every week. I never saw anybody come out.”',
  'rumor.boss_kaibaron':
      'Two men share a loaf and a debt. “Everybody wins on the first night. Under the bridge there is no window and no clock. When I came out, my daughter had grown.”',
  'rumor.siegeBoar':
      'A woman fills two buckets at once. “I no longer send the boy for water. There is a boar on the Crooked Watch road that knocked over the cart with the smith inside.”',

  // --- Bosses: who they are and what they do -------------------------------------
  'campaign.boss_gonnir.about':
      'The captain who obeyed the order to shut the Gate with people still outside. He dropped the uniform and took his men to the Oathless Fort, where nobody swears anything and nobody trusts anybody.',
  'campaign.boss_vadric.about':
      'Offers food and rest forever in exchange for a signature. The contract drinks the life of whoever signs: first the will goes, then the strength, and the person never gets up again.',
  'campaign.boss_reinor.about':
      'The master builder of the Gate swore that nothing else would get in. He keeps a whole quarter behind a wall with no door, with food, light and silence. Nobody is attacked, and nobody leaves.',
  'campaign.boss_kaibaron.about':
      'Lets everybody win on the first night. Then he takes the tools, the house and, when nothing is left, somebody from the family, who will pay by working for the Salt House.',

  // --- What each discovery says (known) and where to look (where) ------------------
  'study.boss_gonnir.blow.known': 'Fights in the order he drilled his men: hammer, spear, shield. The heavy blow comes on the third beat.',
  'study.boss_gonnir.blow.where': 'Everyone who trained with him tells it differently. Listen at the Guard Canteen, in Crooked Watch, and ask Dago, at the Gate.',
  'study.boss_gonnir.weakness.known': 'When he is losing, he drops his shield. He wants somebody to stop him.',
  'study.boss_gonnir.weakness.where': 'Somebody serves in the Fort and goes in secret to the Graveyard of Spears.',
  'study.boss_gonnir.territory.known': 'The south door of the Fort is never locked. He can no longer shut a gate.',
  'study.boss_gonnir.territory.where': 'The smugglers of the Crooked Wall enter the Fort whenever they want.',
  'study.boss_gonnir.motive.known': 'He keeps the names of those who were left outside, and reads them every night.',
  'study.boss_gonnir.motive.where': 'The night the Gate was shut is in the records of the Counting Yard.',

  'study.boss_vadric.blow.known': 'Drinks the breath of whoever has their guard open. Defending cuts the effect.',
  'study.boss_vadric.blow.where': 'A fighter who lost to him is hiding in Crooked Watch.',
  'study.boss_vadric.weakness.known': 'His strength is that of the contracts. Each person set free leaves him weaker.',
  'study.boss_vadric.weakness.where': 'In the Village of Rest, at the Gate, not everybody is as still as they look.',
  'study.boss_vadric.territory.known': 'Those who carry the litter also signed. Without them he cannot flee, nor choose where to fight.',
  'study.boss_vadric.territory.where': 'Look closely at who carries him when the litter reaches the Gate.',
  'study.boss_vadric.motive.known': 'Without the lives of others he cannot even stand. He is terrified that people will see.',
  'study.boss_vadric.motive.where': 'Nobody has ever seen him climb his stage. Look behind it.',

  'study.boss_reinor.blow.known': 'He only strikes with his whole weight while the wall is whole.',
  'study.boss_reinor.blow.where': 'Jonas, in the Enclosure, helped to lay every stone.',
  'study.boss_reinor.weakness.known': 'The stone holds against blades, but cracks under blunt force.',
  'study.boss_reinor.weakness.where': 'The wall has been attacked many times. The marks are on its north face.',
  'study.boss_reinor.territory.known': 'The water comes in through a ditch nobody watches.',
  'study.boss_reinor.territory.where': 'Amparo has already taken people out of the Enclosure without being seen.',
  'study.boss_reinor.motive.known': 'He believes his daughter, Alda, died the night the Gate was shut. He never had the courage to ask.',
  'study.boss_reinor.motive.where': 'The list of those left outside is at the Gate, with what remains of the garrison of Brannoc.',

  'study.boss_kaibaron.blow.known': 'He memorizes what others repeat. Against him, vary your attacks.',
  'study.boss_kaibaron.blow.where': 'On the Bridge, somebody lost many nights and counted every play.',
  'study.boss_kaibaron.weakness.known': 'His strength comes from three loaded dice. Once swapped, they fail him too.',
  'study.boss_kaibaron.weakness.where': 'In the market of the Bridge, somebody looks away whenever dice are rolling.',
  'study.boss_kaibaron.territory.known': 'The hall hangs from chains of the Salt House. There is a way in from below.',
  'study.boss_kaibaron.territory.where': 'Rasgo moves people under the bridge.',
  'study.boss_kaibaron.motive.known': 'He wants to win back the Furnace he gambled away, and never will: the Salt House plays him with loaded dice too.',
  'study.boss_kaibaron.motive.where': 'Dame Perpetua writes everything down in a ledger.',

  // --- Locks ----------------------------------------------------------------------
  'lock.tomorrow': 'They say nothing hurts him: every blow is left for tomorrow.',
  'lock.risingWall': 'They say nothing hurts him: the wall rebuilds itself before the dust settles.',
  'lock.returnedBlow': 'They say nothing hurts him: each blow goes back to whoever struck.',
  'lock.stolenFace': 'They say whoever attacks sees their own face, and feels their own blade.',
  'lock.deadCold': 'They say that near him even courage goes cold.',
  'lock.knowsYou': 'They say he already knows what you are going to do.',
  'lock.crownedAgain': 'They say he falls and rises crowned again.',
  'lock.boss_reinor.closed':
      'Two people of the Enclosure can open the doors from inside, and the wall stops rebuilding itself. They also say there is a beast that has already brought walls down.',
  'lock.boss_reinor.open': 'The doors will open from inside. The wall does not rebuild itself.',

  // --- Beasts and relics --------------------------------------------------------------
  'arenaNpc.beast_siegeBoar.name': 'Siege Boar',
  'arenaNpc.beast_siegeBoar.lore':
      'The size of a cart, with dry mud on its back and ground stone on its tusks. Every night it rams the same spot of the wall.',
  'relic.siegeTusk.name': 'Siege Tusk',
  'relic.siegeTusk.text': 'Your blows become blunt. Against Ferrhold, each one breaks two plates, and they do not come back.',

  // --- Leads: Brannoc ---------------------------------------------------------------
  'lead.gonnirCanteen.label': 'Hear the versions of that night at the Canteen',
  'lead.gonnirCanteen.action': 'I buy a round at the Guard Canteen and ask about the night the Gate was shut.',
  'lead.gonnirCanteen.truth':
      'Coward, they say at one table. Traitor, at another. At the third, a man with missing fingers knocks on the wood: hammer, spear, shield. That was how Brannoc drilled them all, always in that order.\n\nThe stories agree on nothing, except a detail nobody notices they told: a girl held the gate open with her spear.',
  'lead.gonnirDago.label': 'Ask Dago how Brannoc fought',
  'lead.gonnirDago.action': 'I look for Captain Dago and ask him how Brannoc fought.',
  'lead.gonnirDago.truth':
      'Dago does not look up from what he is doing. “Three beats. Hammer, spear, shield. I learned it from him and still teach it the same.” He makes the gesture with an empty hand, and on the third beat it comes down as if it had weight.\n\n“He was the best of us,” he says. “Do not repeat that I said so.”',
  'lead.gonnirIria.sign':
      'In the Graveyard of Spears somebody left a new spear, the blade still oiled. A name is carved by hand on the shaft. The footprints around it are small, and lead toward the Fort.',
  'lead.gonnirIria.label': 'Wait for whoever leaves spears in the graveyard',
  'lead.gonnirIria.action': 'I wait in the Graveyard of Spears, hands in sight, for whoever leaves the names.',
  'lead.gonnirIria.truth':
      'She comes before dawn, with another spear on her shoulder. Iria. She was thirteen when she jammed the gate with a shaft and could not hold it.\n\n“When he is losing, he drops the shield,” she says. “I saw it twice. He is waiting for somebody to stop him.” She looks at your hands. “Stop. Not kill.”',
  'lead.gonnirIria.goal': 'Talk to Iria again, in Crooked Watch, about stopping Brannoc.',
  'lead.gonnirPact.label': 'Agree with Iria on how to stop Brannoc',
  'lead.gonnirPact.action': 'I tell Iria that I want to stop Brannoc, and ask if she will come with me.',
  'lead.gonnirPact.truth':
      'Iria plants the spear between two names and thinks for a long time. “I will go. I will hold his blow once, the way I held the gate.” She pulls the spear free.\n\n“When the shield falls, I am going to ask you to stop. I want you to know that now.”',
  'lead.gonnirSmugglers.label': 'Follow the smugglers of the Crooked Wall',
  'lead.gonnirSmugglers.action': 'I follow the smugglers of the Crooked Wall from afar when they leave loaded.',
  'lead.gonnirSmugglers.truth':
      'They climb nothing and pay nobody. They walk around the Fort and push the south door, which opens with a groan.\n\nThere is no lock. There is the mark of where it was, and the wood around it is worn smooth, as if somebody had run a hand over it many nights. He can no longer shut a gate.',
  'lead.gonnirNames.label': 'Ask Ilva for the record of that night',
  'lead.gonnirNames.action': 'I ask Ilva for the record of the night the Gate was shut.',
  'lead.gonnirNames.truth':
      'Ilva opens the book at a page that already opens by itself. Forty-one names, and above them an order with no signature.\n\n“Somebody asked for a copy, twelve years ago,” she says. “He came without a uniform. I hear he reads it aloud, every night, to the end.” She closes the book slowly. “So do I.”',

  // --- Leads: Morgrave --------------------------------------------------------------
  'lead.vadricFighter.label': 'Find the fighter who lost to Morgrave',
  'lead.vadricFighter.action': 'I search Crooked Watch for the fighter who faced Morgrave and lost.',
  'lead.vadricFighter.truth':
      'He is a little over thirty and stops on every step of the stairs. “Everybody watches the axe. It is not the axe.”\n\n“He waits for you to open your guard and pulls the breath out of you. I felt it leave.” He shows his arms, thin inside the sleeves. “Close your guard when he breathes in deep.”',
  'lead.vadricNoemia.sign':
      'In the Village of Rest everybody sits at their door, with moss on their shoes and a full plate beside them. Everybody but one. The woman at the last house has clean shoes, and there are only crumbs on her plate.',
  'lead.vadricNoemia.label': 'Speak softly to the woman with clean shoes',
  'lead.vadricNoemia.action': 'I wait for the street to empty and speak softly to the woman with clean shoes.',
  'lead.vadricNoemia.truth':
      'She does not move her head. Only her lips. “Did you sign?”\n\nWhen she understands that you did not, her hand lets go of the bench. Her name is Noemia, and she writes letters for people who cannot read. She has been sitting there for two months, pretending, so that he does not come back for her. “I cannot get up by day. Come back at night. I kept mine.”',
  'lead.vadricNoemia.goal': 'Return to the door of Noemia, at the Gate, and see the contract she kept.',
  'lead.vadricCandle.label': 'See the contract of Noemia by candlelight',
  'lead.vadricCandle.action': 'I return at night to the house of Noemia and ask to see the contract she kept.',
  'lead.vadricCandle.truth':
      'Near the flame, letters appear between the letters. They do not speak of food or rest. They say that everything the person stops doing becomes his.\n\n“Each one who gets up takes a piece of him,” Noemia says. “And they are not loose papers. It is a single book, strapped under the seat of the litter. When he falls, burn it. Kill him and leave the book, and another one comes.”',
  'lead.vadricCandle.goal': 'Burn the book under the seat of the litter when Morgrave falls.',
  'lead.vadricMother.label': 'Help the mother who does not get up',
  'lead.vadricMother.action': 'I sit beside the mother who does not get up and call her son closer.',
  'lead.vadricMother.truth':
      'The boy is four and has already given up pulling her sleeve. You ask him to say what he wants to eat.\n\n“Soup,” he says. “The one she makes.” A long time goes by. The foot of the woman moves inside the shoe, and the moss cracks. She gets up holding the wall, and goes to put water on the fire.',
  'lead.vadricSmith.label': 'Put a hammer in the hand of the smith',
  'lead.vadricSmith.action': 'I take a badly made horseshoe to the village smith and ask what is wrong with it.',
  'lead.vadricSmith.truth':
      'He is thirty and has the hands of an old man. He looks at the crooked horseshoe for so long that you almost leave.\n\n“Whoever made this hates horses,” he says at last. He asks for the hammer. The first blow nearly drops it. The second lands. Across the street, a head turns toward the sound.',
  'lead.vadricDancer.label': 'Play the song the old woman used to dance',
  'lead.vadricDancer.action': 'I find out which song the old woman of the square danced to, and beat it on the wood.',
  'lead.vadricDancer.truth':
      'The neighbours remember: she opened every feast. You beat the rhythm on the bench, wrong on purpose.\n\nOne of her fingers corrects it, on her knee. Then the whole hand. “Slower,” she complains, in the voice of somebody who has not spoken in weeks. She stands up to show you how it is done.',
  'lead.vadricBearers.label': 'Look closely at who carries the litter',
  'lead.vadricBearers.action': 'I blend into the crowd and look closely at the men who carry the litter.',
  'lead.vadricBearers.truth':
      'There are eight of them, all in step. One treads on a nail and does not look down.\n\nThey have moss on their shoes. They signed too, and only walk because he tells them to. If somebody wakes them, the litter stays where it is, and he stays inside it.',
  'lead.vadricRamp.label': 'Slip behind the stage of Morgrave',
  'lead.vadricRamp.action': 'I slip unseen behind the stage where Morgrave shows himself.',
  'lead.vadricRamp.truth':
      'Behind the cloth there is a ramp, polished by use, and a leather harness hanging from a pulley. It is as wide as his shoulders.\n\nMorgrave does not climb the stage. He is hoisted. Two men fasten the buckles with their heads down, and on the other side of the cloth his voice speaks of strength.',

  // --- Leads: Ferrhold --------------------------------------------------------------
  'lead.reinorJonas.label': 'Talk to Jonas, the mason of the Enclosure',
  'lead.reinorJonas.action': 'I ask to speak to Jonas, and what he fears would happen if the wall fell.',
  'lead.reinorJonas.truth':
      'Jonas laid every stone with him and does not want to see one on the ground. You listen first. Then you bring him word of his brother, alive, on the other side.\n\nHe keeps a hand on the wall for a while. “He only strikes with everything while the wall is whole. Without it, he fears his own weight.” And, lower: “If it is from inside, I will open a door.”',
  'lead.reinorWall.label': 'Study the marks on the north face of the wall',
  'lead.reinorWall.action': 'I walk around the wall and study the marks of attacks on its north face.',
  'lead.reinorWall.truth':
      'There are twelve years of marks on the stone. The ones from blades are scratches, shallow as a fingernail. The arrows did not even do that.\n\nLower down, at the height of your chest, the stone is cracked like a star. Something struck there with no edge at all, many times, always in the same spot.',
  'lead.reinorAmparo.label': 'Ask Amparo, the midwife, for help',
  'lead.reinorAmparo.action': 'I look for Amparo and ask what it would take to let a child see the road.',
  'lead.reinorAmparo.truth':
      'Amparo delivered everybody under twelve in there. “None of them knows what a road is.” She asks you to take a girl outside and bring her back. You take her. You bring her back.\n\n“The water comes in through a ditch,” she says then. “Nobody watches it. I have taken people out that way. When the time comes, I will open.”',
  'lead.reinorList.label': 'Look for the list of names of the Gate',
  'lead.reinorList.action': 'I look for the list of those left outside the night the Gate was shut.',
  'lead.reinorList.truth':
      'Forty-one names, copied in the hand of a soldier. The seventeenth is Alda, fourteen, daughter of the master builder.\n\nWhoever keeps the list says he never came to ask. He only laid the first stone the next morning, and then another.',
  'lead.reinorMirela.label': 'Talk to the girl who watches the road',
  'lead.reinorMirela.action': 'I talk to the young woman who spends the day watching the road through a crack.',
  'lead.reinorMirela.truth':
      'Mirela came into the Enclosure at eight, and is twenty. She widened the crack by herself, with a spoon.\n\n“What is past the bend?” You tell her. She asks you to tell it again, slower. “If Amparo and Jonas do not get hurt, I will help you open it,” she says. “But nobody pushes anybody out.”',
  'lead.reinorMirela.goal': 'Promise Mirela that each person will be able to choose between leaving and staying.',
  'lead.reinorPact.label': 'Make the promise Mirela asked for',
  'lead.reinorPact.action': 'I promise Mirela that each person will choose between leaving and staying, and ask her to come with me.',
  'lead.reinorPact.truth':
      'She takes the mason’s sledge from behind the door. It is too big for her, and she is long used to it.\n\n“He had another name before. When I call him by it, he will stop. Just for a moment.” She tries the weight on her shoulder. “You promised.”',
  'lead.reinorThreat.label': 'Threaten the people until they open the doors',
  'lead.reinorThreat.action': 'I threaten the people of the Enclosure until they tell me how to open the doors.',
  'lead.reinorThreat.truth':
      'It does not take long. Somebody cries, somebody hands over a key, and Amparo puts the children behind her.\n\nUp above, the wall grinds. Ferrhold will turn to protect them when you come in, and his guard will drop. It works. Everybody saw how.',
  'lead.reinorSpear.label': 'Count the spears in the graveyard',
  'lead.reinorSpear.action': 'I count the spears in the Graveyard of Spears and compare the names.',
  'lead.reinorSpear.truth':
      'There are forty. You count again. Forty.\n\nThe names of that night are forty-one. Whoever plants the spears knows it, and left an empty space in the row, swept clean, with no spear. Alda is missing.',
  'lead.reinorVoice.label': 'Ask Amparo what was heard through the wall',
  'lead.reinorVoice.action': 'I ask Amparo whether anybody ever called from outside.',
  'lead.reinorVoice.truth':
      '“Once,” she says. “Many years ago. The voice of a girl, outside, calling ‘father’.”\n\n“We asked him. He said it was the monsters, that they imitate.” She twists her apron. “He was on the other side of the works. He did not hear the voice. He only heard us tell it.”',
  'lead.reinorBridge.label': 'Study the mark on the new bridge of the Camp',
  'lead.reinorBridge.action': 'I study the mason’s mark on the new bridge of the Camp.',
  'lead.reinorBridge.truth':
      'The bridge is plain and perfect. On the middle stone there is a mark: three strokes and a dot.\n\nYou have seen it. It is all over the wall of the Gate, on every block Ferrhold laid. This one is recent. Whoever made it learned from him.',
  'lead.reinorAlda.label': 'Look for whoever built the bridge',
  'lead.reinorAlda.action': 'I look around the Camp for whoever built the bridge, and ask her name.',
  'lead.reinorAlda.truth':
      'Twenty-six years old, stone dust up to the elbows. She takes her time to answer. “Alda.”\n\nThat night a girl held the gate for a moment, and she ran for the trail. Eldon raised her. Years later she came back and called for her father, but the wall no longer had a door. “He heard,” she says. “And did not open.”',
  'lead.reinorAlda.goal': 'Convince Alda, at the Camp, to return with you to the wall.',
  'lead.reinorReturn.label': 'Tell Alda that her father never heard her',
  'lead.reinorReturn.action': 'I tell Alda that her father never heard her voice, and ask her to return with me to the wall.',
  'lead.reinorReturn.truth':
      'She goes on setting the stone for a while, as if you had not spoken. Then she gets the joint wrong, something she never does.\n\n“There was a signal,” she says. “At the works. We knocked on the stone to know where the other one was.” She wipes her hands. “If he answers, I stay. If he does not, you never look for me again.”',
  'lead.reinorReturn.goal': 'Reach the wall with Alda, at the Gate, fully prepared.',

  // --- Leads: the Siege Boar -----------------------------------------------------------
  'lead.boarTrail.label': 'Follow the trail of the boar on the road',
  'lead.boarTrail.action': 'I follow the trail of the boar that attacks the Crooked Watch road.',
  'lead.boarTrail.truth':
      'The trail is a ditch. It comes down the road, goes over the cart and does not stop to eat.\n\nIt leads straight to the wall of the Enclosure and ends there, in a puddle of ground stone. Water runs on the other side, you can hear it. The wall was raised in the middle of its path, and every night it tries to get through.',
  'lead.boarTrail.goal': 'Decide what to do about the boar, on the Crooked Watch road: hunt it, or reopen its way to the water.',
  'lead.boarHunt.label': 'Face the Siege Boar',
  'lead.boarHunt.action': 'I wait for the Siege Boar on the road and face it.',
  'lead.boarHunt.truth':
      'The ground warns you first. Then the branches, then the smell of mud.\n\nIt comes out of the dark with its head down and ground stone on its tusks. It sees you in the middle of its path, the way it saw the wall, and does not slow down.',
  'lead.boarWater.label': 'Reopen the way to the water',
  'lead.boarWater.action': 'I divert a branch of the stream so that the boar has water without going through the wall.',
  'lead.boarWater.truth':
      'It is two days of stone and mud. On the second night it comes, stops three steps away from you and drinks for a long time.\n\nThen it rests its head on the wall one last time, without force, and leaves through the woods. A broken tusk is left stuck in the stone.',
  'lead.boarWater.goal': 'Tell the Enclosure, at the Gate, where the pounding came from.',
  'lead.boarTell.label': 'Tell the Enclosure where the pounding came from',
  'lead.boarTell.action': 'I tell the people of the Enclosure that the pounding was a thirsty animal.',
  'lead.boarTell.truth':
      'You put the broken tusk on the table and tell them everything. Twelve years of nights without sleep, and it was thirst.\n\nAt first nobody speaks. Then a woman laughs, with a hand on her mouth, and another begins to cry. A boy asks if he can see the stream. When the time comes, they will open.',

  // --- Leads: Ludrigo -------------------------------------------------------------------
  'lead.kaibaronCounter.label': 'Find who counted the plays of Ludrigo',
  'lead.kaibaronCounter.action': 'I search the Bridge for somebody who lost many nights to Ludrigo and counted the plays.',
  'lead.kaibaronCounter.truth':
      'Three people tell wonderful stories. Two of them have new coins in their pockets. The third does not want to talk, and that is the one you stay with.\n\nShe scratched every round on the wall of her room. “He memorizes. Repeat a play and he is already waiting for it. Never do the same thing twice.”',
  'lead.kaibaronOlavo.sign':
      'In the market of the bridge dice are rolling everywhere, and every head turns toward the sound. Every head but one. An old man carving bones shuts his eyes each time they fall.',
  'lead.kaibaronOlavo.label': 'Talk to the old man who never looks at the dice',
  'lead.kaibaronOlavo.action': 'I sit near the old man who carves bones and shuts his eyes when he hears dice.',
  'lead.kaibaronOlavo.truth':
      'He offers you a die as a gift, and waits. You do not throw it. You turn the piece in your hand and ask why one side is heavier.\n\nThe old man lets out his breath. His name is Olavo. “I made his. I never asked what for.” His grandson was the last bet of a neighbour.',
  'lead.kaibaronOlavo.goal': 'Convince Olavo, on the Bridge, to tell what he knows about the dice.',
  'lead.kaibaronDice.label': 'Ask Olavo about the dice of Ludrigo',
  'lead.kaibaronDice.action': 'I ask Olavo whether the dice he made can be beaten.',
  'lead.kaibaronDice.truth':
      'From his apron Olavo takes three dice just like the others, down to the yellow of the bone. “These are honest. They took me a year.”\n\n“Swap them before the last round. He never checks, because he never thought anybody would.” He closes your hand around them. “Honest does not mean you win.”',
  'lead.kaibaronDice.goal': 'Swap the three dice of Ludrigo for those of Olavo when the time comes.',
  'lead.kaibaronRasgo.label': 'Bargain with Rasgo for a way in from below',
  'lead.kaibaronRasgo.action': 'I bargain with Rasgo for a way into the hall from under the bridge.',
  'lead.kaibaronRasgo.truth':
      'Rasgo counts the money twice and points up. The whole hall hangs from six chains, with the seal of the Salt House on every link.\n\n“There is a cleaning ladder on the third one. The guards watch the bridge, never below.” He puts the coins away. “Nobody looks down.”',
  'lead.kaibaronLedger.label': 'Read the ledger of Dame Perpetua',
  'lead.kaibaronLedger.action': 'I get into the office of Dame Perpetua and read the ledger.',
  'lead.kaibaronLedger.truth':
      'Everything is in order, in a lovely hand: the name of who bet, the name of who was handed over, how many years are left.\n\nOn a page of its own is the Furnace of the Bridge. Ludrigo has been trying to win it back for nine years. In the margin, a small note: “house dice”. They cheat him too.',
  'lead.kaibaronTable.label': 'Get somebody away from the table of Ludrigo',
  'lead.kaibaronTable.action': 'I bring a player of the Last Round a message from those who wait for him outside.',
  'lead.kaibaronTable.truth':
      'He swears he arrived an hour ago. His beard says otherwise.\n\nYou tell nobody to leave. You only hand him the child’s shoe his wife asked you to bring, already too small. He looks at the shoe, at the chips, and stands up. Two people at the table look at the door.',

  // --- Leads that fail ---------------------------------------------------------------------
  'leadFail.0': 'Nothing comes of it this time. The right person was not there, or was there and thought it better not to talk. What you are looking for has not gone anywhere; come back when the dust settles.',
  'leadFail.1': 'You get close and ask the wrong question. The talk stops, somebody collects the cups, and the subject changes. You will have to wait until they forget your face.',
  'leadFail.2': 'Half an hour of answers that answer nothing. When you leave, somebody on the corner is watching where you go. Better to let this rest for a few days.',
  'leadFail.disaster': 'It all goes wrong, and in front of everybody. Somebody shouts, somebody runs to tell. For a good while, nobody here will talk to you about this.',
  'leadCost': 'It costs more than it should: somebody who was not supposed to know now knows you asked.',

  // --- Facing the bosses -----------------------------------------------------------------------
  'confront.fight.action': 'I go to face {name}.',
  'confront.parley.action': 'I lower my weapon and talk to {name} about what I found out.',
  'confront.dice.action': 'I sit at the table of {name} and ask for the dice.',
  'confront.reunion.action': 'I take Alda to the wall of {name}.',
  'confront.open': 'Confront {name}',
  'confront.boss_gonnir':
      'The Oathless Fort has no sentry at the main door, because nobody trusts anybody with it. In the yard, the men open a path without being asked.\n\nBrannoc is at the end of it, hammer on his shoulder. “Swear nothing,” he says. “Just come.”',
  'confront.boss_vadric':
      'The litter stands in the middle of the street, and around it the iron of the doors already bleeds rust. Morgrave smiles as if a visitor were late.\n\n“You look worn to the bone. Sit down. It is only a name on a paper.” When you do not sit, he reaches for the axe, and the bearers take its weight with him.',
  'confront.boss_reinor':
      'Up close there is no telling where the wall ends. Then a part of it breathes.\n\nFerrhold comes loose from the wall stone by stone, dust running off his shoulders. He does not look angry. He looks like somebody shutting a door for the thousandth time. “Nothing gets in here.”',
  'confront.boss_kaibaron':
      'The hall sways lightly on its chains. There is no window and no clock, and nobody raises their head when you walk in. Ludrigo does, delighted.\n\n“At last, somebody who did not come to play!” The three dice dance between his fingers. Around the table, the chairs move away.',
  'confront.dice.told':
      'Ludrigo pulls out a chair for you as if it were the best in the house. “It goes to whoever takes three rounds. A tie is mine, because the house has to eat too.”\n\nHe sets the three dice on the felt, in plain sight, and the whole hall falls silent.',
  'confront.dice.flip':
      'You drop the dice and flip the table. The chips are still in the air when Ludrigo is already on his feet, and he does not look surprised.\n\n“Ah,” he says, putting the good dice in his pocket and drawing another three from his sleeve. “So that is the kind of game you like.”',
  'confront.parley.failed':
      'For a moment it seems he will listen. Then something closes in the face of {name}, and the talk ends before your last word.\n\nHe comes at you.',

  // --- How each confrontation ends -----------------------------------------------------------------
  'confront.won':
      '{name} falls to his knees and does not try to get up. Nobody around breathes. The silence waits for you: what happens to the one on the ground is now your choice.',
  'confront.lost':
      '{name} was too much this time. You wake up far from there, with somebody changing the cloths on your forehead, and word has already spread: the place is his now.\n\nHalf of what you prepared is lost. The rest is still with you.',
  'confront.retreat':
      'Nothing you did left a mark, and staying would be dying out of pride. You pull back before the next blow.\n\n{name} does not give chase. He has seen many people leave. What is missing is finding out what opens that.',
  'confront.dice.won':
      'The last die stops, and Ludrigo counts twice, with his finger. Then he laughs, a short laugh, like somebody who remembered what it feels like.\n\n“The house pays.” From under the table he takes the book with the name of every family handed over, and pushes it toward you. It is the one thing he never cheated on: his word. What comes next is your choice.',
  'confront.dice.lost':
      '“What a pity,” says Ludrigo, and he seems to mean it. He gathers the dice without hurry.\n\n“I do not want your money. You owe me a favour.” He writes something on a paper, folds it and puts it away. “A small one. Someday I will collect.”',
  'confront.boss_gonnir.parley':
      'You say the names. All forty-one, in the order he reads them. At the tenth, Brannoc rests the hammer on the ground. At the last, he is on his knees.\n\n“I will swear again,” he says, and his voice breaks. “But not to you. To those who survived that night.” The next morning the Fort opens both its doors, and he stands between them, holding.',
  'confront.boss_vadric.parley':
      'You speak of the ramp and the harness, quietly, for him alone. The smile stays in place; the rest of the face does not.\n\n“What do you want?” Morgrave asks. He gives you the routes of the Crown, the names, the stores. He will help for as long as he is afraid. He will sell you too, the day somebody frightens him more.',
  'confront.boss_reinor.parley':
      '“She did not die at the gate,” you say. “Somebody held it. She ran.” Ferrhold stands still for so long that the dust settles on him.\n\nThen he takes a stone from his own shoulder and sets it on the ground. He takes another. At dawn there is a hole in the wall, the size of a person. “I will leave it open,” he says. “In case she comes back.”',
  'confront.boss_kaibaron.parley':
      'You open the ledger of Dame Perpetua at his page and put your finger on the margin. “House dice.” Ludrigo reads it once, and the hall has never been this quiet.\n\n“Nine years,” he says. Then he flips his own table. He knows where every person he handed over is, and now he works against the Salt House. He still cannot turn down a bet. Someday that will cost.',
  'confront.boss_reinor.reunion':
      '“It is a trick,” says the wall. Alda does not argue. She lays her hand on the stone and knocks: three taps, a pause, one tap.\n\nNothing. She is already turning away when the answer comes from inside, faint, missing the pause. Three, and one. Then the wall begins to open, stone by stone, by his own hand. Nobody in the Enclosure says a word. A boy runs past the two of them and steps onto the road.',

  // --- Destinies ------------------------------------------------------------------------------------
  'destiny.allied.action': 'I hold out my hand to {name} and offer an alliance.',
  'destiny.subdued.action': 'I let {name} live, under my orders.',
  // --- What the hero does with who they beat ---------------------------------
  'fate.spare.action': 'I spare the loser ({name}).',
  'fate.spare.told':
      'You lower your weapon. The one on the ground stares, not understanding, until it sinks in that the breathing will go on. Then a slow rise, and a retreat that never turns its back. Mercy is remembered too, for good or ill.',
  'fate.execute.action': 'I execute the loser ({name}).',
  'fate.execute.told':
      'The blow is short. The sentence they had begun is never finished. The body takes a moment to understand, then goes quiet. Somebody will notice, sooner or later.',
  'fate.humiliate.action': 'I humiliate the loser ({name}) in front of everyone.',
  'fate.humiliate.told':
      'You order them to crawl and beg. The voice comes out low the first time, so you order it again. When it is over, what remains is somebody alive, with nothing to lose and your face in their memory.',
  'fate.leave.action': 'I turn my back on the loser ({name}) and walk away.',
  'fate.leave.told':
      'You clean your weapon and leave without looking. Behind you, only somebody breathing on the ground, further and further away.',
  'fate.other.told':
      'The loser has no strength left to stop it. What you decided happens right there, on ground still warm from the fight, and nobody interrupts.',

  'destiny.dead.action': 'I kill {name}.',
  'destiny.free.action': 'I let {name} go.',
  'destiny.boss_gonnir.allied':
      'Brannoc looks at your hand for a long time. “If I swear again, it will be before them.” He sends for those who survived that night, and swears, his voice breaking.\n\nThe Fort opens its doors to whoever needs a roof. He will not forgive a broken promise, and the first one he will watch is yours.',
  'destiny.boss_gonnir.subdued':
      'He lowers his head and swears nothing. The Fort now answers to you, and the men follow orders with the same faces as before.\n\nBrannoc obeys. He will obey until the first time you order somebody left behind.',
  'destiny.boss_gonnir.dead':
      'His shield is on the ground, far from his hand. The blow is quick. Somebody in the yard picks up the list of names, and nobody knows who will read it tonight.\n\nBy nightfall the Fort has already split in two. Near the south door, a young woman with a spear on her shoulder saw it all. When you look for her, she is gone.',
  'destiny.boss_gonnir.free':
      'You put your weapon away and point at the road. Brannoc does not understand the first time.\n\nHe leaves without the hammer, the list folded against his chest. The men of the Fort stare at the open door, and one of them, without being told, goes to sit beside it.',
  'destiny.boss_vadric.allied':
      'Morgrave accepts before you finish the sentence. He talks for an hour: routes of the Crown, names, what is kept where. Everything he says is true.\n\nHe smiles the whole time and does not look at the ramp behind the cloth. He will serve you very well, until somebody pays more.',
  'destiny.boss_vadric.subdued':
      'The litter moves again, now with your name in the mouth of Morgrave. The villages open their doors before he arrives.\n\nThey obey quickly. Then slowly. Shoes begin to grow moss, and this time they ask about you.',
  'destiny.boss_vadric.dead':
      'With nobody to hold him, Morgrave falls from the seat like empty clothes. He weighs less than a child. He could never have lifted the axe by himself.\n\nThe bearers blink, look around and sit down on the ground. Along the street, the people at their doors have not gotten up.',
  'destiny.boss_vadric.free':
      'You send the bearers away and leave Morgrave where he is. He shouts orders, then prices, then only their names.\n\nBefore dawn the street is empty, and there are two long marks in the dust, from somebody who dragged himself to the road. Everybody saw.',
  'destiny.boss_reinor.allied':
      'You tell him what is on the list, and what is not. Ferrhold listens on his knees, a huge hand open on the stone.\n\nHe opens the first door himself, without a tool. The Enclosure still stands, now with a way out. Some stay. Others spend the whole night just going in and out.',
  'destiny.boss_reinor.subdued':
      'The wall rebuilds itself, and now it obeys you. There is no safer place in the realm, and the key is in your pocket.\n\nAt night, inside, the noise is the same as always: none. A crack near the road, opened with a spoon, is filled in by morning.',
  'destiny.boss_reinor.dead':
      'When he stops breathing the wall falls all at once, and the noise is heard as far as the road. Then comes the light, and people who had never seen it like that cover their eyes.\n\nSome run out. Others stay seated where there used to be a wall. Winter is near, and Jonas is already sorting the whole stones from the broken ones.',
  'destiny.boss_reinor.free':
      'Ferrhold looks at the gap left in the wall, and then at the road, as if it were deep. He takes a step. He takes another.\n\nThose who stayed in the Enclosure do not know whether to call him back. Amparo lines up the children at the hole and lets them look.',
  'destiny.boss_kaibaron.allied':
      'You show him the page he never read. Ludrigo laughs until he stops laughing. Nine years trying to win against somebody who was cheating too.\n\n“I know where every one of them is,” he says. “I bet I can bring half of them back.” He hears what he has just said, and does not smile.',
  'destiny.boss_kaibaron.subdued':
      'The hall reopens the next night, with the same lights and the same dice. Ludrigo still greets everybody at the door.\n\nOnly the name at the top of the book of debts has changed. It is yours. On the first night, as always, everybody wins.',
  'destiny.boss_kaibaron.dead':
      'The chains groan, and for the first time the hall is silent. The players walk out onto the bridge and are startled by the light.\n\nIn the morning, Dame Perpetua sends for the book of debts. Nothing was forgiven. A boy of fifteen, who never lost a game, puts the three dice in his pocket.',
  'destiny.boss_kaibaron.free':
      'Ludrigo stops at the door of the hall, not knowing which way is out. Somebody puts out the lights behind him.\n\nYou watch him cross the bridge. Halfway, he stops before two boys betting pebbles. He watches for a long time, hands in his pockets.',

  // --- The book of Morgrave -------------------------------------------------------------------------
  'book.burned.action': 'I tear the book from under the seat of the litter and burn it.',
  'book.kept.action': 'I tear the book from under the seat of the litter and keep it.',
  'book.burned.told':
      'The book catches fire slowly, as if it were damp. With each page, somebody in the street takes a deep breath.\n\nThe mother gets up first. Then her neighbour. The years they lost do not come back: the smith still has the hands of an old man. But he uses them to help the others stand. There will be no other herald.',
  'book.kept.told':
      'You close the book, and it is warm. The heat climbs up your arm, and weeks of tiredness leave you all at once.\n\nIn the street nobody gets up. A boy calls his mother, and calls again. Noemia looks at the book under your arm, then at your shoes, and says nothing.',
};
