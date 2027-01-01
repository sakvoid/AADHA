import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/core/routing/app_router.dart';
import 'package:shared_living/features/room/room_providers.dart';
import 'package:shared_living/presentation/journey/journey_screen.dart';

class JourneyRoute extends ConsumerStatefulWidget {
  const JourneyRoute({super.key});
  @override
  ConsumerState<JourneyRoute> createState() => _JourneyRouteState();
}

class _JourneyRouteState extends ConsumerState<JourneyRoute> {
  JourneyState _state = const JourneyState(page: JourneyPage.splash);
  final List<JourneyPage> _history = [];

  static const _homes = [
    JourneyHome(id: 'demo_home_1', title: 'A quiet room with morning light', area: 'Whitefield, Bengaluru', kind: 'Private room', monthly: 1850000, upfront: 5400000, available: '1 June'),
    JourneyHome(id: 'demo_home_2', title: 'A shared home by the park', area: 'Sarjapur Road, Bengaluru', kind: 'Entire flat', monthly: 3200000, upfront: null, available: '15 June'),
    JourneyHome(id: 'demo_home_3', title: 'A small place of your own', area: 'Baner, Pune', kind: 'Studio', monthly: 2100000, upfront: 4200000, available: '1 July'),
  ];
  static const _people = [
    JourneyPerson(id: 'demo_person_1', name: 'Asha', area: 'Bengaluru', summary: 'Early riser, tidy kitchen, loves quiet evenings.', boundary: 'No smoking at home', compatibility: 82),
    JourneyPerson(id: 'demo_person_2', name: 'Neel', area: 'Bengaluru', summary: 'Works rotating shifts and enjoys weekend cooking.', boundary: 'Please ask before overnight guests', compatibility: null),
  ];

  void _set(JourneyPage page, {JourneyTab? tab, String? homeId, String? personId, String? notice, Set<String>? saved, List<String>? messages}) {
    _history.add(_state.page);
    setState(() => _state = JourneyState(page: page, demo: _state.demo, goal: _state.goal, tab: tab ?? _state.tab, homes: _state.homes, people: _state.people, selectedHomeId: homeId ?? _state.selectedHomeId, selectedPersonId: personId ?? _state.selectedPersonId, savedIds: saved ?? _state.savedIds, messages: messages ?? _state.messages, notice: notice));
  }

  void _event(JourneyEvent event) {
    final s = _state;
    switch (event.action) {
      case JourneyAction.continueFlow:
        _set(s.page == JourneyPage.splash ? JourneyPage.welcome : s.page == JourneyPage.welcome ? JourneyPage.goal : JourneyPage.home);
      case JourneyAction.enterDemo:
        setState(() => _state = const JourneyState(page: JourneyPage.goal, demo: true, homes: _homes, people: _people));
      case JourneyAction.chooseGoal:
        setState(() => _state = JourneyState(page: JourneyPage.home, demo: s.demo, goal: event.value, homes: s.homes, people: s.people));
      case JourneyAction.selectTab:
        setState(() => _state = JourneyState(page: JourneyPage.home, demo: s.demo, goal: s.goal, tab: event.tab ?? JourneyTab.discover, homes: s.homes, people: s.people, savedIds: s.savedIds, messages: s.messages, selectedHomeId: s.selectedHomeId, selectedPersonId: s.selectedPersonId));
      case JourneyAction.openListing: _set(JourneyPage.listing, homeId: event.id);
      case JourneyAction.openGallery: _set(JourneyPage.gallery);
      case JourneyAction.saveListing:
        setState(() => _state = JourneyState(page: s.page, demo: s.demo, goal: s.goal, tab: s.tab, homes: s.homes, people: s.people, savedIds: {...s.savedIds, if (event.id != null) event.id!}, selectedHomeId: s.selectedHomeId, selectedPersonId: s.selectedPersonId, messages: s.messages));
      case JourneyAction.requestViewing: _set(JourneyPage.visit);
      case JourneyAction.openPerson: _set(JourneyPage.person, personId: event.id);
      case JourneyAction.expressInterest: _set(JourneyPage.interest);
      case JourneyAction.openMatches: _set(JourneyPage.matches);
      case JourneyAction.openChat: _set(JourneyPage.chat, personId: event.id);
      case JourneyAction.sendMessage:
        if ((event.value ?? '').trim().isNotEmpty) {
          _set(JourneyPage.chat, messages: [...s.messages, event.value!.trim()]);
        }
      case JourneyAction.scheduleVisit: _set(JourneyPage.visit);
      case JourneyAction.confirmVisit: _set(JourneyPage.success, notice: 'Visit requested');
      case JourneyAction.openVerification: _set(JourneyPage.verification);
      case JourneyAction.report: _set(JourneyPage.success, notice: 'Report prepared for review');
      case JourneyAction.block: _set(JourneyPage.success, notice: 'Person blocked in demo');
      case JourneyAction.openNotifications: _set(JourneyPage.notifications);
      case JourneyAction.openSettings: _set(JourneyPage.settings);
      case JourneyAction.openPrivacy: _set(JourneyPage.privacy);
      case JourneyAction.requestDeletion: _set(JourneyPage.deletion);
      case JourneyAction.confirmDeletion: _set(JourneyPage.success, notice: 'Demo account cleared');
      case JourneyAction.retry: _set(JourneyPage.home);
      case JourneyAction.back:
        if (_history.isNotEmpty) { final previous = _history.removeLast(); setState(() => _state = JourneyState(page: previous, demo: s.demo, goal: s.goal, tab: s.tab, homes: s.homes, people: s.people, savedIds: s.savedIds, selectedHomeId: s.selectedHomeId, selectedPersonId: s.selectedPersonId, messages: s.messages)); }
        else if (s.page != JourneyPage.home) { _set(JourneyPage.home); }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(appConfigProvider).demoEnabled;
    return JourneyScreen(state: _state, onAction: (event) {
      if (event.action == JourneyAction.enterDemo && !isDemo) return;
      if (!_state.demo && event.action == JourneyAction.continueFlow && _state.page == JourneyPage.goal) { Navigator.of(context).pushNamed(AppRoutes.discover); return; }
      _event(event);
    });
  }
}
