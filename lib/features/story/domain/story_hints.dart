import '../../../core/game/world/setbacks.dart';
import '../../../core/game/world/world_catalog.dart';
import '../../../core/game/world/world_events.dart';

// Directions for the AI Game Master about the world catalogs. They are never
// shown to the player, so they are not localized. The compiler points out any
// catalog entry left without one.

/// What the event is, without deciding how it ends.
String eventHint(StoryEventKind kind) => switch (kind) {
      StoryEventKind.tavernBrawl => 'a drunk takes offence at the hero and wants a fight',
      StoryEventKind.rowdyGamble => 'a game with a stake nobody should put on the table, and a cheater',
      StoryEventKind.looseTongue => 'someone who drank or talked too much lets slip a thing that can get them killed',
      StoryEventKind.pickpocket => 'the hero is robbed: a hand in the bag, a thief already running',
      StoryEventKind.crookedDeal => 'a trader offers something that clearly belonged to somebody',
      StoryEventKind.hunted => 'a person running from pursuers throws themselves at the hero to be hidden',
      StoryEventKind.publicPunishment => 'a punishment in front of a crowd, about to begin',
      StoryEventKind.shakedown => 'armed people demand a toll that does not exist',
      StoryEventKind.mistakenIdentity => 'someone swears the hero is another person, and wants what that person owes',
      StoryEventKind.goingCold => 'somebody beside the hero is going cold and starts turning into Slag',
      StoryEventKind.ambush => 'an ambush closes the way, prepared for whoever passes or for the hero',
      StoryEventKind.stranded => 'travellers in trouble by the way, and something about them does not add up',
      StoryEventKind.blockedPath => 'the way is cut and every way around has a cost',
      StoryEventKind.ashStorm => 'a storm of ash hides everything and forces strangers to share a shelter',
      StoryEventKind.wanderingSlag => 'Slag come out of the dark, one of them still wearing a familiar face or uniform',
      StoryEventKind.followed => 'the hero notices they have been followed for a while',
      StoryEventKind.nightThief => 'someone goes through the belongings of the hero while everyone sleeps',
      StoryEventKind.strangerAtFire => 'a stranger sits down uninvited and knows too much',
      StoryEventKind.scavengers => 'scavengers got here first and will not share',
      StoryEventKind.collapse => 'the place gives way and somebody is trapped',
      StoryEventKind.strangeRite => 'the hero walks in on a rite that was not meant to be seen',
      StoryEventKind.pleaForHelp => 'someone came looking for the hero because of their mercy, with a request that will cost dearly',
      StoryEventKind.terrifiedWitness => 'someone recognizes the hero, panics, and draws the attention of everyone',
      StoryEventKind.askedToSwear => 'both sides of a quarrel demand the word of the hero, and one of them is lying',
      StoryEventKind.schemeOffer => 'someone proposes a betrayal, certain that the hero will accept',
      StoryEventKind.openChallenge => 'somebody who wants a name for themselves challenges the hero in public',
      StoryEventKind.quietWarning => 'a stranger warns the hero to leave now, and will not say why',
      StoryEventKind.crowdOfNeedy => 'the needy surround the hero, more than could ever be helped',
      StoryEventKind.dirtyBargain => 'easy gain at the expense of somebody who is watching',
      StoryEventKind.officialErrand => 'an official orders the hero to do a dirty job in the name of order',
      StoryEventKind.whisperedPlot => 'people planning a revolt want the hero in, tonight',
      StoryEventKind.hiredBlade => 'a killer paid by those who want the hero dead makes their move',
    };

/// How a failed roll makes things worse, without a fight.
String setbackHint(StorySetback setback) => switch (setback) {
      StorySetback.shutOut => 'the person closes up: ends the talk, leaves, bolts the door, and will not be asked again today',
      StorySetback.falseTrail => 'the hero gets an answer that sounds right and is a lie. Show it as true to them, with one detail that does not fit',
      StorySetback.grudge => 'the person takes it as an offence they will not forget, and says so',
      StorySetback.highPrice => 'it is possible after all, for a price the hero does not want to pay: a favour, a name, something dear',
      StorySetback.humiliated => 'it fails in front of people. They laugh, or go quiet, and the hero is smaller in their eyes',
      StorySetback.blackmail => 'somebody saw or understood what the hero was up to, and wants something to keep quiet',
      StorySetback.alarm => 'a bell, a scream, a dog: people come to see. The hero has moments to leave, hide or explain. Nobody attacks',
      StorySetback.wrongPerson => 'somebody who had nothing to do with it pays for it, in front of the hero',
      StorySetback.tooLate => 'it takes too long. Who or what the hero wanted is gone, burned, sold or warned',
      StorySetback.lostItem => 'something of the hero breaks, falls out of reach or stays behind, and it can be used against them',
      StorySetback.trapped => 'the way back is gone: a locked door, a fall, a crawlspace. The hero is stuck and has to find a way out',
      StorySetback.injured => 'the hero gets hurt by the attempt itself: a bad fall, a burn, a torn hand. Nobody did it to them',
      StorySetback.collateral => 'it goes out of control and the place pays: fire that spreads, a wall, a well, what somebody lives on',
      StorySetback.detained => 'people with authority take the hero in, too many to argue with: an office, a cell, a wait. The hero is questioned, not beaten',
      StorySetback.exposed => 'one of the SECRET DEEDS comes out here: somebody says it aloud, and they can prove it',
    };

/// What this person wants and hides.
String castHint(CastMember member) => switch (member) {
      CastMember.ilva => 'Wants to be punished for what she writes down. Copies the names at night and hides the copies. Never says so.',
      CastMember.dago => 'Commands the garrison. Wants the hero as a weapon, first with favours, then with threats. Keeps his word to the letter.',
      CastMember.vesna => 'Leads the camp. Keeps her brother, already Slag, chained in a closed tent, and kills to hide it.',
      CastMember.eldon => 'Repairs weapons for anyone who listens. His own Ember is failing and he hides his hands.',
      CastMember.corva => 'Leads the Vigil with tenderness. Truly believes that letting people go cold is mercy. Wants the hero to choose the dark.',
      CastMember.teo => 'His tongue was cut out; he writes on a slate and wipes it at once. Once worked for the Crown and wakes up screaming without a sound.',
      CastMember.anselmo => 'Tears out pages to protect people and is terrified of being caught. Helps in riddles.',
      CastMember.quirina => 'Hunts whoever leaks from the archive. Polite, patient, never raises her voice, always comes back.',
      CastMember.perpetua => 'Runs the bridge for the Salt House. Everything is a contract. Collects debts from the children of those who die.',
      CastMember.rasgo => 'Smuggles people out for money, and sometimes sells them back. Likes the hero, which will not stop him.',
      CastMember.zelia => 'Sweeps the steps of the dead Furnace every day. Older than she should be. Answers questions with the price of the answer.',
      CastMember.iria => 'Serves Brannoc and is ashamed of something from the night the Gate was shut. Leaves spears for the dead. Speaks little and hates threats.',
      CastMember.noemia => 'Sits at her door like the others who signed with Morgrave, but listens to everything. Terrified of being noticed. Never admits anything in public.',
      CastMember.jonas => 'Built the wall and is proud of it. Fears seeing it fall more than he fears what is outside.',
      CastMember.amparo => 'Delivered every child in the Enclosure. Calm, tired, says no before saying why.',
      CastMember.mirela => 'Has not left the Enclosure since she was eight. Asks about the road all the time.',
      CastMember.alda => 'Builds bridges and is good at it. Changes the subject when asked where she comes from or about family. Never reveal why.',
      CastMember.olavo => 'Carves bones in the market of the Bridge. Cannot bear the sound of dice. Never says why.',
      CastMember.ulme => 'Wants to relight the first Furnace at any cost and sees the hero as the answer to a prayer.',
    };

/// How each power goes about getting what it wants.
String factionHint(Faction faction) => switch (faction) {
      Faction.ironCrown => 'Method: records, uniforms, orders nobody signs. Offers safety and takes people who are owed, condemned or cold.',
      Faction.ashen => 'Method: secrecy, shared bread, hard choices at night. Lies to its own about how many turned.',
      Faction.saltHouse => 'Method: contracts, credit, hostages. Never kills a debtor who can still pay.',
      Faction.muteVigil => 'Method: patience, silence, sabotage. Comforts the dying and opens gates to the night.',
    };

/// Where the campaign stands once every clue is known.
const String secretEndgameHint =
    'The hero now knows everything. The question left is what they accept to sacrifice to keep the light: '
    'the Crown wants them as fuel that never ends, the Vigil wants them to let it all go out, others want a new keeper.';

/// What waits for the hero the first time they reach the Obsidian Gate.
const String gateArrivalHint =
    'It is Counting day there. In the line, an old man named Bento (`bento`) barely lights the rod and two guards take him; '
    'his daughter Nara (`nara`) grabs the arm of the hero and begs them to say he is with them. '
    'The registrar Ilva (`ilva`) already has the name of the hero in the second, smaller book.';
