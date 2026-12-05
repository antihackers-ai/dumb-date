import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';

enum Section { discover, likes, matches, profile, preferences, premium, settings }

const tokenKey = 'dumbdate_token';

class AppState extends ChangeNotifier {
  final api = ApiClient();
  Profile? me;
  List<Match> matches = [];
  List<Profile> likes = [];
  Section section = Section.discover;
  int? openChatId;
  bool starting = true;

  Future<void> signIn(String email, String password) async {
    me = await api.signIn(email, password);
    await _remember();
    await refresh();
  }

  Future<void> _remember() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(tokenKey, api.token!);
  }

  Future<void> signOut() async {
    api.token = null;
    me = null;
    matches = [];
    likes = [];
    section = Section.discover;
    openChatId = null;
    notifyListeners();
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(tokenKey);
  }

  Future<void> refresh() async {
    final results = await Future.wait([api.matches(), api.likes()]);
    matches = results[0] as List<Match>;
    likes = results[1] as List<Profile>;
    notifyListeners();
  }

  Future<void> refreshMatches() => refresh();

  void updateMe(Profile updated) {
    me = updated;
    notifyListeners();
  }

  void go(Section destination) {
    section = destination;
    openChatId = null;
    notifyListeners();
  }

  void openChat(int profileId) {
    section = Section.matches;
    openChatId = profileId;
    notifyListeners();
  }

  Match? matchFor(int profileId) {
    for (final match in matches) {
      if (match.profile.id == profileId) return match;
    }
    return null;
  }

  void forget(int profileId) {
    matches.removeWhere((match) => match.profile.id == profileId);
    likes.removeWhere((profile) => profile.id == profileId);
    if (openChatId == profileId) openChatId = null;
    notifyListeners();
  }

  Future<void> block(int profileId) async {
    await api.block(profileId);
    forget(profileId);
  }

  Future<void> report(int profileId, String reason, String details) async {
    await api.report(profileId, reason, details);
    forget(profileId);
  }

  // Demo links open straight into a screen, e.g. ?as=ivy&view=chat&with=1004
  Future<void> start(Uri link) async {
    final parameters = link.queryParameters;
    final demoName = parameters['as'];
    try {
      if (demoName != null) {
        final accounts = await api.demoAccounts();
        final account = accounts.firstWhere((candidate) => candidate.firstName.toLowerCase() == demoName.toLowerCase());
        await signIn(account.email, account.password);
      } else {
        final saved = (await SharedPreferences.getInstance()).getString(tokenKey);
        if (saved != null) {
          api.token = saved;
          me = await api.me();
          await refresh();
        }
      }
    } catch (_) {
      api.token = null;
      me = null;
    }
    final view = parameters['view'];
    final withId = int.tryParse(parameters['with'] ?? '');
    for (final candidate in Section.values) {
      if (candidate.name == view) section = candidate;
    }
    if (view == 'chat' && withId != null) openChat(withId);
    starting = false;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
