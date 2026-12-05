import 'dart:convert';

import 'package:http/http.dart' as http;

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8083',
);

class Prompt {
  Prompt({required this.prompt, required this.answer});

  factory Prompt.fromJson(Map<String, dynamic> json) => Prompt(
    prompt: json['prompt'] as String,
    answer: json['answer'] as String,
  );

  final String prompt;
  final String answer;
}

class Profile {
  Profile({
    required this.id,
    required this.firstName,
    required this.age,
    required this.pronouns,
    required this.job,
    required this.school,
    required this.height,
    required this.neighborhood,
    required this.distanceMeters,
    required this.photos,
    required this.prompts,
    this.email,
    this.birthDate,
    this.plan = 'free',
    this.preferences = const {},
    this.notifications = const {},
    this.likeComment = '',
    this.likedItem = '',
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] as int,
    firstName: json['firstName'] as String,
    age: json['age'] as int,
    pronouns: json['pronouns'] as String? ?? '',
    job: json['job'] as String? ?? '',
    school: json['school'] as String? ?? '',
    height: json['height'] as String? ?? '',
    neighborhood: json['neighborhood'] as String? ?? '',
    distanceMeters: (json['distanceMeters'] as num?)?.toDouble(),
    photos: (json['photos'] as List).cast<String>(),
    prompts: (json['prompts'] as List)
        .map((item) => Prompt.fromJson(item as Map<String, dynamic>))
        .toList(),
    email: json['email'] as String?,
    birthDate: json['birthDate'] as String?,
    plan: json['plan'] as String? ?? 'free',
    preferences: (json['preferences'] as Map<String, dynamic>?) ?? const {},
    notifications: (json['notifications'] as Map<String, dynamic>?) ?? const {},
    likeComment: (json['likeNote'] as Map<String, dynamic>?)?['comment'] as String? ?? '',
    likedItem: (json['likeNote'] as Map<String, dynamic>?)?['item'] as String? ?? '',
  );

  final int id;
  final String firstName;
  final int age;
  final String pronouns;
  final String job;
  final String school;
  final String height;
  final String neighborhood;
  final double? distanceMeters;
  final List<String> photos;
  final List<Prompt> prompts;
  final String? email;
  final String? birthDate;
  final String plan;
  final Map<String, dynamic> preferences;
  final Map<String, dynamic> notifications;
  final String likeComment;
  final String likedItem;

  bool get isPaid => plan != 'free';

  String get mainPhoto => photos.isEmpty ? '' : photos.first;

  String get distanceLabel {
    final meters = distanceMeters;
    if (meters == null) return neighborhood;
    if (meters < 1000) return 'Less than 1 km away';
    return '${(meters / 1000).round()} km away';
  }
}

class Message {
  Message({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.text,
    required this.sentAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'] as int,
    fromId: json['fromId'] as int,
    toId: json['toId'] as int,
    text: json['text'] as String,
    sentAt: DateTime.parse(json['sentAt'] as String).toLocal(),
  );

  final int id;
  final int fromId;
  final int toId;
  final String text;
  final DateTime sentAt;
}

class Match {
  Match({required this.profile, this.lastMessage});

  factory Match.fromJson(Map<String, dynamic> json) => Match(
    profile: Profile.fromJson(json['profile'] as Map<String, dynamic>),
    lastMessage: json['lastMessage'] == null
        ? null
        : Message.fromJson(json['lastMessage'] as Map<String, dynamic>),
  );

  final Profile profile;
  final Message? lastMessage;
}

class DemoAccount {
  DemoAccount({
    required this.email,
    required this.password,
    required this.firstName,
    required this.photo,
  });

  factory DemoAccount.fromJson(Map<String, dynamic> json) => DemoAccount(
    email: json['email'] as String,
    password: json['password'] as String,
    firstName: json['firstName'] as String,
    photo: json['photo'] as String,
  );

  final String email;
  final String password;
  final String firstName;
  final String photo;
}

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  String? token;

  Map<String, String> get _headers => {
    'content-type': 'application/json',
    if (token != null) 'authorization': 'Bearer $token',
  };

  Future<dynamic> _get(String path) async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl$path'),
      headers: _headers,
    );
    return _decode(response);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Future<dynamic> _put(String path, Map<String, dynamic> body) async {
    final response = await http.put(
      Uri.parse('$apiBaseUrl$path'),
      headers: _headers,
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  dynamic _decode(http.Response response) {
    final body = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw ApiException(
        body is Map && body['error'] != null
            ? body['error'] as String
            : 'Something went wrong.',
      );
    }
    return body;
  }

  Future<List<DemoAccount>> demoAccounts() async {
    final body = await _get('/api/demo-accounts') as List;
    return body
        .map((item) => DemoAccount.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Profile> signIn(String email, String password) async {
    final body =
        await _post('/api/auth/login', {'email': email, 'password': password})
            as Map<String, dynamic>;
    token = body['token'] as String;
    return Profile.fromJson(body['user'] as Map<String, dynamic>);
  }

  Future<List<Profile>> discover() async {
    final body = await _get('/api/discover') as List;
    return body
        .map((item) => Profile.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<bool> swipe(int profileId, {required bool like, String? item, String? comment}) async {
    final body = await _post('/api/swipes', {
      'profileId': profileId,
      'direction': like ? 'like' : 'pass',
      'item': ?item,
      'comment': ?comment,
    });
    return (body as Map<String, dynamic>)['matched'] as bool;
  }


  Future<List<Match>> matches() async {
    final body = await _get('/api/matches') as List;
    return body
        .map((item) => Match.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Message>> messages(int matchId) async {
    final body = await _get('/api/matches/$matchId/messages') as List;
    return body
        .map((item) => Message.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Message> sendMessage({
    required int senderId,
    required int recipientId,
    required String text,
  }) async {
    final body = await _post('/api/messages', {
      'senderId': senderId,
      'recipientId': recipientId,
      'text': text,
    });
    return Message.fromJson(body as Map<String, dynamic>);
  }

  Future<void> block(int userId) async {
    await _post('/api/blocks', {'userId': userId});
  }

  Future<Profile> me() async =>
      Profile.fromJson(await _get('/api/me') as Map<String, dynamic>);

  Future<Profile> updateProfile(Map<String, dynamic> changes) async =>
      Profile.fromJson(await _put('/api/me', changes) as Map<String, dynamic>);

  Future<Profile> updatePreferences(Map<String, dynamic> changes) async =>
      Profile.fromJson(
        await _put('/api/me/preferences', changes) as Map<String, dynamic>,
      );

  Future<Profile> choosePlan(String plan) async => Profile.fromJson(
    await _post('/api/premium', {'plan': plan}) as Map<String, dynamic>,
  );

  Future<List<Profile>> likes() async {
    final body = await _get('/api/likes') as List;
    return body
        .map((item) => Profile.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> report(int userId, String reason, String details) async {
    await _post('/api/reports', {
      'userId': userId,
      'reason': reason,
      'details': details,
    });
  }
}
