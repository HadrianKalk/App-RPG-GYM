import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/audio/music_track.dart';
import '../core/game/hero_profile.dart';
import '../data/repositories/providers.dart';
import '../features/activities/presentation/activities_screen.dart';
import '../features/activities/presentation/activity_section.dart';
import '../features/arena/presentation/arena_screen.dart';
import '../features/character/presentation/character_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/quests/presentation/quests_screen.dart';
import '../features/settings/presentation/credits_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/story/presentation/story_screen.dart';
import '../features/story/presentation/story_section.dart';
import '../l10n/l10n.dart';
import 'ui/music_zone.dart';
import 'ui/pixel_icon.dart';
import 'ui/pixel_nav_bar.dart';
import 'ui/update_notice.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// App router. Until a hero exists every location redirects to
/// `/onboarding`; afterwards `/onboarding` leads to the hero screen.
final routerProvider = Provider<GoRouter>((ref) {
  // Bridge the hero stream into a Listenable so GoRouter re-runs redirects.
  final heroState = ValueNotifier<AsyncValue<HeroProfile?>>(const AsyncLoading());
  ref.listen<AsyncValue<HeroProfile?>>(
    heroStreamProvider,
    (_, next) => heroState.value = next,
    fireImmediately: true,
  );
  ref.onDispose(heroState.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/character',
    refreshListenable: heroState,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final hero = heroState.value;
      if (hero.isLoading && !hero.hasValue) {
        return loc == '/splash' ? null : '/splash';
      }
      final hasHero = hero.value != null;
      if (!hasHero) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/onboarding' || loc == '/splash') return '/character';
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(path: 'credits', builder: (context, state) => const CreditsScreen()),
        ],
      ),
      // Address used before training moved into Activities.
      GoRoute(path: '/workout', redirect: (_, _) => ActivitySection.training.location),
      // Main tabs keep their own navigation stacks.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => ScaffoldWithNavBar(navigationShell: shell),
        branches: [
          _tab('/character', const CharacterScreen()),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: ActivitySection.path,
                pageBuilder: (context, state) => NoTransitionPage(
                  child: ActivitiesScreen(
                    section: ActivitySection.fromName(state.uri.queryParameters['section']),
                    onSectionChanged: (section) => context.go(section.location),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: StorySection.path,
                pageBuilder: (context, state) => NoTransitionPage(
                  child: StoryScreen(
                    section: StorySection.fromName(state.uri.queryParameters['section']),
                    onSectionChanged: (section) => context.go(section.location),
                  ),
                ),
              ),
            ],
          ),
          _tab('/quests', const QuestsScreen()),
          _tab('/combat', const ArenaScreen()),
        ],
      ),
    ],
  );
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
      routes: [GoRoute(path: path, pageBuilder: (context, state) => NoTransitionPage(child: screen))],
    );

/// Shell scaffold with the pixel bottom navigation.
class ScaffoldWithNavBar extends StatelessWidget {
  const ScaffoldWithNavBar({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  /// The game plays music only where the game happens: people train to their
  /// own, and the other tabs are open in the middle of a workout.
  static const Map<String, MusicTrack> _music = {
    StorySection.path: MusicTrack.realm,
    '/combat': MusicTrack.realm,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: MusicZone(
        track: _music[GoRouterState.of(context).uri.path],
        child: Column(
          children: [Expanded(child: navigationShell), const UpdateNotice()],
        ),
      ),
      bottomNavigationBar: PixelNavBar(
        selectedIndex: navigationShell.currentIndex,
        onSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        items: [
          PixelNavItem(icon: PixelIcons.helm, label: l10n.navHero),
          PixelNavItem(icon: PixelIcons.dumbbell, label: l10n.navActivities),
          PixelNavItem(icon: PixelIcons.grimoire, label: l10n.navStory),
          PixelNavItem(icon: PixelIcons.scroll, label: l10n.navQuests),
          PixelNavItem(icon: PixelIcons.swords, label: l10n.navCombat),
        ],
      ),
    );
  }
}
