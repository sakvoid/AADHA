class CostItemPayload {
  const CostItemPayload({required this.key, required this.amountPaise});

  factory CostItemPayload.fromJson(Map<String, dynamic> json) {
    return CostItemPayload(
      key: json['key'] as String,
      amountPaise: json['amountPaise'] as int?,
    );
  }

  final String key;
  final int? amountPaise;
}

class RoomPayload {
  const RoomPayload({
    required this.id,
    required this.revision,
    required this.locality,
    required this.city,
    required this.stateCode,
    required this.roomType,
    required this.residents,
    required this.monthlyItems,
    required this.upfrontItems,
    required this.monthlyPaise,
    required this.moveInPaise,
    required this.canInvite,
  });

  factory RoomPayload.fromJson(Map<String, dynamic> json) {
    List<CostItemPayload> items(String key) => (json[key] as List<dynamic>)
        .map((item) => CostItemPayload.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    return RoomPayload(
      id: json['id'] as String,
      revision: json['revision'] as int,
      locality: json['locality'] as String,
      city: json['city'] as String,
      stateCode: json['stateCode'] as String,
      roomType: json['roomType'] as String,
      residents: json['residents'] as int,
      monthlyItems: items('monthlyItems'),
      upfrontItems: items('upfrontItems'),
      monthlyPaise: json['monthlyPaise'] as int?,
      moveInPaise: json['moveInPaise'] as int?,
      canInvite: json['canInvite'] as bool,
    );
  }

  final String id;
  final int revision;
  final String locality;
  final String city;
  final String stateCode;
  final String roomType;
  final int residents;
  final List<CostItemPayload> monthlyItems;
  final List<CostItemPayload> upfrontItems;
  final int? monthlyPaise;
  final int? moveInPaise;
  final bool canInvite;
}

class InvitePayload {
  const InvitePayload({
    required this.id,
    required this.shareUrl,
    required this.expiresAt,
  });

  factory InvitePayload.fromJson(Map<String, dynamic> json) {
    return InvitePayload(
      id: json['id'] as String,
      shareUrl: json['shareUrl'] as String,
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  final String id;
  final String shareUrl;
  final DateTime expiresAt;
}

abstract interface class RoomApi {
  Future<RoomPayload> readRoom(String roomId);

  Future<InvitePayload> issueInvite({
    required String roomId,
    required int roomRevision,
  });
}
