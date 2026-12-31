import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_living/contracts/room_api.dart';

import 'api_failure.dart';

class HttpRoomApi implements RoomApi {
  HttpRoomApi({
    required this.baseUri,
    this.bearerToken,
    this.tokenProvider,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final Uri baseUri;
  final String? bearerToken;
  final String? Function()? tokenProvider;
  final http.Client _client;

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if ((tokenProvider?.call() ?? bearerToken) case final token?
            when token.isNotEmpty)
          'Authorization': 'Bearer $token',
      };

  @override
  Future<RoomPayload> readRoom(String roomId) async {
    final response = await _client.get(
      baseUri.resolve('/v1/rooms/$roomId'),
      headers: _headers,
    );
    return RoomPayload.fromJson(_decodeOrThrow(response));
  }

  @override
  Future<InvitePayload> issueInvite({
    required String roomId,
    required int roomRevision,
  }) async {
    final response = await _client.post(
      baseUri.resolve('/v1/rooms/$roomId/invites'),
      headers: _headers,
      body: jsonEncode({'roomRevision': roomRevision}),
    );
    return InvitePayload.fromJson(_decodeOrThrow(response));
  }

  Map<String, dynamic> _decodeOrThrow(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiFailure(response.statusCode, body['code'] as String? ?? 'unavailable');
    }
    return body;
  }
}
