import 'package:flutter/services.dart';

import 'package:shared_living/contracts/room_api.dart';

abstract interface class ShareAdapter {
  Future<void> shareInvite(InvitePayload invite);
}

/// Safe local adapter. Native share is supplied by the reviewed M1 integration.
class NoopShareAdapter implements ShareAdapter {
  InvitePayload? lastInvite;

  @override
  Future<void> shareInvite(InvitePayload invite) async {
    lastInvite = invite;
  }
}

class PlatformShareAdapter implements ShareAdapter {
  static const _channel = MethodChannel('in.aadha/share');

  @override
  Future<void> shareInvite(InvitePayload invite) async {
    await _channel.invokeMethod<void>('shareInvite', <String, dynamic>{
      'url': invite.shareUrl,
      'message': 'Join this private AADHA flatmate comparison.',
    });
  }
}
