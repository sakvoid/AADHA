import 'package:flutter/material.dart';

import '../components/aadha_mark.dart';
import '../theme/aadha_theme.dart';

/// Presentation-only prototype. The caller owns state and handles every event.
enum JourneyPage { splash, welcome, goal, home, listing, gallery, people, person, interest, matches, chats, chat, visit, verification, notifications, settings, privacy, deletion, success }
enum JourneyTab { discover, people, saved, chats, me }
enum JourneyStatus { ready, loading, empty, offline, error }
enum JourneyAction { continueFlow, enterDemo, chooseGoal, selectTab, openListing, openGallery, saveListing, requestViewing, openPerson, expressInterest, openMatches, openChat, sendMessage, scheduleVisit, confirmVisit, openVerification, report, block, openNotifications, openSettings, openPrivacy, requestDeletion, confirmDeletion, retry, back }

class JourneyEvent {
  const JourneyEvent(this.action, {this.id, this.value, this.tab});
  final JourneyAction action;
  final String? id, value;
  final JourneyTab? tab;
}

class JourneyHome {
  const JourneyHome({required this.id, required this.title, required this.area, required this.kind, required this.monthly, required this.upfront, required this.available, this.image});
  final String id, title, area, kind, available;
  final int? monthly, upfront;
  final String? image;
}

class JourneyPerson {
  const JourneyPerson({required this.id, required this.name, required this.area, required this.summary, required this.boundary, required this.compatibility, this.image});
  final String id, name, area, summary, boundary;
  final int? compatibility;
  final String? image;
}

class JourneyState {
  const JourneyState({required this.page, this.tab = JourneyTab.discover, this.status = JourneyStatus.ready, this.demo = false, this.goal, this.homes = const [], this.people = const [], this.savedIds = const {}, this.selectedHomeId, this.selectedPersonId, this.messages = const [], this.notice, this.requestPending = false});
  final JourneyPage page;
  final JourneyTab tab;
  final JourneyStatus status;
  final bool demo, requestPending;
  final String? goal, selectedHomeId, selectedPersonId, notice;
  final List<JourneyHome> homes;
  final List<JourneyPerson> people;
  final Set<String> savedIds;
  final List<String> messages;
}

class JourneyScreen extends StatefulWidget {
  const JourneyScreen({super.key, required this.state, required this.onAction});
  final JourneyState state;
  final ValueChanged<JourneyEvent> onAction;
  @override
  State<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends State<JourneyScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
  final TextEditingController _message = TextEditingController();
  @override
  void dispose() { _motion.dispose(); _message.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    final p = AadhaPalette.of(context);
    final reduce = MediaQuery.disableAnimationsOf(context);
    final home = s.homes.where((item) => item.id == s.selectedHomeId).firstOrNull;
    final person = s.people.where((item) => item.id == s.selectedPersonId).firstOrNull;
    return Scaffold(
      backgroundColor: p.background,
      appBar: s.page == JourneyPage.splash ? null : AppBar(
        backgroundColor: p.background,
        foregroundColor: p.ink,
        leading: s.page == JourneyPage.home ? null : IconButton(tooltip: 'Back', onPressed: () => widget.onAction(const JourneyEvent(JourneyAction.back)), icon: const Icon(Icons.arrow_back)),
        title: Text(_title(s.page), style: TextStyle(color: p.ink, fontWeight: FontWeight.w700)),
        actions: [if (s.demo) Padding(padding: const EdgeInsets.all(12), child: Center(child: Text('FICTIONAL DEMO', style: TextStyle(color: p.warningInk, fontSize: 11, fontWeight: FontWeight.bold))))],
      ),
      body: SafeArea(child: AnimatedSwitcher(duration: reduce ? Duration.zero : const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey(s.page), child: _content(context, home, person)))),
      bottomNavigationBar: s.page == JourneyPage.home ? NavigationBar(
        selectedIndex: s.tab.index,
        onDestinationSelected: (i) => widget.onAction(JourneyEvent(JourneyAction.selectTab, tab: JourneyTab.values[i])),
        destinations: const [NavigationDestination(icon: Icon(Icons.search), label: 'Discover'), NavigationDestination(icon: Icon(Icons.people_outline), label: 'People'), NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'Saved'), NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chats'), NavigationDestination(icon: Icon(Icons.person_outline), label: 'Me')],
      ) : null,
    );
  }

  Widget _content(BuildContext context, JourneyHome? home, JourneyPerson? person) {
    final s = widget.state;
    final p = AadhaPalette.of(context);
    if (s.status != JourneyStatus.ready) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(s.status == JourneyStatus.offline ? Icons.wifi_off : Icons.inbox_outlined, color: p.accent, size: 48), const SizedBox(height: 12), Text(s.status.name.toUpperCase()), const SizedBox(height: 12), _button('Try again', JourneyAction.retry)]));
    switch (s.page) {
      case JourneyPage.splash:
        return Center(child: FadeTransition(opacity: _motion, child: Column(mainAxisSize: MainAxisSize.min, children: [const AadhaMark(size: 96), const SizedBox(height: 28), Text('AADHA', style: TextStyle(fontSize: 48, letterSpacing: 8, color: p.ink, fontWeight: FontWeight.w800)), const SizedBox(height: 12), Text('A home begins with two halves.', style: TextStyle(color: p.inkSecondary)), const SizedBox(height: 48), _button('Begin', JourneyAction.continueFlow)])));
      case JourneyPage.welcome:
        return _scroll([_eyebrow('A NEW WAY HOME'), _headline('Find your people.\nFind your place.'), _copy('Homes and habits belong in the same conversation.'), const SizedBox(height: 28), _button('Get started', JourneyAction.continueFlow), _button('Explore fictional demo', JourneyAction.enterDemo, outlined: true)]);
      case JourneyPage.goal:
        return _scroll([_headline('What brings you here?'), _copy('We will shape your first steps around your goal.'), for (final goal in ['I need a room', 'I have a room', 'Let’s rent together', 'I found someone']) _tile(goal, 'Choose goal', () => widget.onAction(JourneyEvent(JourneyAction.chooseGoal, value: goal))) ]);
      case JourneyPage.home:
        return _homeContent(context);
      case JourneyPage.listing:
        return home == null ? _missing() : _scroll([_hero(home.image, home.kind), _eyebrow('${home.kind.toUpperCase()} · ${home.area.toUpperCase()}'), _headline(home.title), _copy('Available ${home.available}'), _costs(home, p), _button('View photos', JourneyAction.openGallery, id: home.id), _button('Request a viewing', JourneyAction.requestViewing, id: home.id, outlined: true)]);
      case JourneyPage.gallery:
        return home == null ? _missing() : _scroll([_headline('A closer look'), _hero(home.image, home.title), _copy('Photos supplied for this home appear here. Ask for a viewing to see it in person.'), _button('Request a viewing', JourneyAction.requestViewing, id: home.id)]);
      case JourneyPage.people:
        return _peopleList();
      case JourneyPage.person:
        return person == null ? _missing() : _scroll([_hero(person.image, person.name), _eyebrow(person.area.toUpperCase()), _headline(person.name), _copy(person.summary), _tile('A clear boundary', person.boundary, () {}), _copy(person.compatibility == null ? 'Lifestyle compatibility: more answers needed' : 'Lifestyle compatibility: ${person.compatibility}%'), _button('Express interest', JourneyAction.expressInterest, id: person.id), _button('How verification works', JourneyAction.openVerification, outlined: true), _button('Report or block', JourneyAction.report, id: person.id, outlined: true)]);
      case JourneyPage.interest:
        return _scroll([_headline('Interest sent'), _copy('The other person can choose whether to connect. You can continue exploring.'), _button('View matches', JourneyAction.openMatches), _button('Back to people', JourneyAction.back, outlined: true)]);
      case JourneyPage.matches:
        return _scroll([_headline('A mutual hello'), _copy('Messages open when interest is mutual.'), for (final item in s.people) _tile(item.name, item.area, () => widget.onAction(JourneyEvent(JourneyAction.openChat, id: item.id)))]);
      case JourneyPage.chats:
        return _scroll([_headline('Conversations'), _tile(person?.name ?? 'Your match', 'Open conversation', () => widget.onAction(JourneyEvent(JourneyAction.openChat, id: person?.id)))]);
      case JourneyPage.chat:
        return _scroll([_headline(person?.name ?? 'Conversation'), for (final message in s.messages) _tile(message, '', () {}), TextField(controller: _message, decoration: const InputDecoration(labelText: 'Write a message'), maxLines: 3), Padding(padding: const EdgeInsets.only(bottom: 10), child: FilledButton(onPressed: () { final text = _message.text.trim(); if (text.isNotEmpty) { widget.onAction(JourneyEvent(JourneyAction.sendMessage, value: text)); _message.clear(); } }, child: const Text('Send'))), _button('Plan a visit', JourneyAction.scheduleVisit, outlined: true), _button('Report or block', JourneyAction.report, outlined: true)]);
      case JourneyPage.visit:
        return _scroll([_headline('Visit together'), _copy('Agree on a time and meeting place in chat. A visit is confirmed only after both people agree.'), _button('Confirm visit', JourneyAction.confirmVisit), _button('Back to chat', JourneyAction.back, outlined: true)]);
      case JourneyPage.verification:
        return _scroll([_headline('Trust takes steps'), _copy('Phone verification supports account safety. It does not guarantee identity, ownership or listing accuracy. Meet in a public place first.'), _button('Continue', JourneyAction.back)]);
      case JourneyPage.notifications:
        return _scroll([_headline('Updates'), _copy(s.notice ?? 'No new updates yet.'), _button('Done', JourneyAction.back)]);
      case JourneyPage.settings:
        return _scroll([_headline('Your settings'), _tile('Notifications', 'Requests, messages and visits', () => widget.onAction(const JourneyEvent(JourneyAction.openNotifications))), _tile('Privacy', 'Your answers and visibility', () => widget.onAction(const JourneyEvent(JourneyAction.openPrivacy))), _tile('Delete account', 'Review before deleting', () => widget.onAction(const JourneyEvent(JourneyAction.requestDeletion)))]);
      case JourneyPage.privacy:
        return _scroll([_headline('Your space, your choice'), _copy('Tuesday Test answers stay private until every participant consents to reveal. You can withdraw consent before reveal.'), _button('Done', JourneyAction.back)]);
      case JourneyPage.deletion:
        return _scroll([_headline('Delete your account?'), _copy('This removes your profile, saved homes and conversations according to the service’s retention policy. This action needs explicit confirmation.'), _button('Confirm deletion', JourneyAction.confirmDeletion), _button('Keep account', JourneyAction.back, outlined: true)]);
      case JourneyPage.success:
        return _scroll([_headline(s.notice ?? 'All set'), _copy('Your next step is ready.'), _button('Continue', JourneyAction.continueFlow)]);
    }
  }

  Widget _homeContent(BuildContext context) {
    final s = widget.state;
    switch (s.tab) {
      case JourneyTab.discover:
        return _scroll([_eyebrow('HOMES + PEOPLE'), _headline('Make room for\nwhat matters.'), _copy('Explore homes with clear costs and good conversations.'), for (final home in s.homes) _tile(home.title, '${home.kind} · ${home.area} · ${_money(home.monthly)}/mo', () => widget.onAction(JourneyEvent(JourneyAction.openListing, id: home.id))), _button('Meet flatmates', JourneyAction.selectTab, tab: JourneyTab.people, outlined: true)]);
      case JourneyTab.people: return _peopleList();
      case JourneyTab.saved: return _scroll([_headline('Saved places'), for (final home in s.homes.where((h) => s.savedIds.contains(h.id))) _tile(home.title, home.area, () => widget.onAction(JourneyEvent(JourneyAction.openListing, id: home.id)))]);
      case JourneyTab.chats: return _scroll([_headline('Conversations'), _button('View matches', JourneyAction.openMatches)]);
      case JourneyTab.me: return _scroll([_headline('Your space'), _copy(s.goal ?? 'Your goal is yours to choose.'), _button('Notifications', JourneyAction.openNotifications), _button('Settings', JourneyAction.openSettings, outlined: true)]);
    }
  }

  Widget _peopleList() => _scroll([_eyebrow('THE PEOPLE SIDE'), _headline('A good home\nstarts with a hello.'), for (final person in widget.state.people) _tile(person.name, '${person.area} · ${person.summary}', () => widget.onAction(JourneyEvent(JourneyAction.openPerson, id: person.id)))]);
  Widget _missing() => Center(child: Text('This item is unavailable.', style: TextStyle(color: AadhaPalette.of(context).ink)));
  Widget _scroll(List<Widget> children) => ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 44), children: [ConstrainedBox(constraints: const BoxConstraints(maxWidth: 650), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children))]);
  Widget _headline(String text) => Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(text, style: TextStyle(fontSize: 38, height: 1.1, fontWeight: FontWeight.w800, color: AadhaPalette.of(context).ink)));
  Widget _eyebrow(String text) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(text, style: TextStyle(fontSize: 12, letterSpacing: 2, fontWeight: FontWeight.bold, color: AadhaPalette.of(context).accent)));
  Widget _copy(String text) => Padding(padding: const EdgeInsets.only(bottom: 20), child: Text(text, style: TextStyle(fontSize: 17, height: 1.5, color: AadhaPalette.of(context).inkSecondary)));
  Widget _button(String label, JourneyAction action, {String? id, String? value, JourneyTab? tab, bool outlined = false}) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SizedBox(width: double.infinity, child: outlined ? OutlinedButton(onPressed: () => widget.onAction(JourneyEvent(action, id: id, value: value, tab: tab)), child: Text(label)) : FilledButton(onPressed: () => widget.onAction(JourneyEvent(action, id: id, value: value, tab: tab)), child: Text(label))));
  Widget _tile(String title, String subtitle, VoidCallback onTap) => Padding(padding: const EdgeInsets.only(bottom: 12), child: ListTile(contentPadding: const EdgeInsets.all(16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AadhaPalette.of(context).borderStrong)), tileColor: AadhaPalette.of(context).surfaceElevated, title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)), subtitle: subtitle.isEmpty ? null : Text(subtitle), trailing: const Icon(Icons.arrow_forward_ios, size: 16), onTap: onTap));
  Widget _hero(String? image, String label) => Container(height: 220, margin: const EdgeInsets.only(bottom: 24), decoration: BoxDecoration(color: AadhaPalette.of(context).sageTint, borderRadius: BorderRadius.circular(24)), child: Center(child: Icon(Icons.home_outlined, size: 78, color: AadhaPalette.of(context).sageInk)));
  Widget _costs(JourneyHome home, AadhaPalette p) => Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Row(children: [Expanded(child: _tile('Monthly', _money(home.monthly), () {})), const SizedBox(width: 10), Expanded(child: _tile('Move-in', _money(home.upfront), () {}))]));
  String _money(int? paise) => paise == null ? 'Ask for details' : '₹${(paise / 100).round()}';
  String _title(JourneyPage page) => switch (page) { JourneyPage.home => 'AADHA', JourneyPage.splash => '', JourneyPage.welcome => 'Welcome', JourneyPage.goal => 'Your goal', JourneyPage.listing => 'Home details', JourneyPage.gallery => 'Gallery', JourneyPage.people => 'People', JourneyPage.person => 'Flatmate', JourneyPage.interest => 'Interest', JourneyPage.matches => 'Matches', JourneyPage.chats => 'Chats', JourneyPage.chat => 'Chat', JourneyPage.visit => 'Visit', JourneyPage.verification => 'Verification', JourneyPage.notifications => 'Notifications', JourneyPage.settings => 'Settings', JourneyPage.privacy => 'Privacy', JourneyPage.deletion => 'Delete account', JourneyPage.success => 'Next step' };
}
