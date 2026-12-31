import 'package:shared_living/contracts/room_api.dart';

class DemoRoomApi implements RoomApi {
  @override
  Future<RoomPayload> readRoom(String roomId) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return const RoomPayload(
      id: 'room_pune_01',
      revision: 3,
      locality: 'Baner',
      city: 'Pune',
      stateCode: 'IN-MH',
      roomType: 'Private room in a 3 BHK',
      residents: 2,
      monthlyItems: [
        CostItemPayload(key: 'rent', amountPaise: 1550000),
        CostItemPayload(key: 'maintenance', amountPaise: 80000),
        CostItemPayload(key: 'cook_cleaner', amountPaise: 90000),
        CostItemPayload(key: 'utilities', amountPaise: 70000),
      ],
      upfrontItems: [
        CostItemPayload(key: 'first_month', amountPaise: 1790000),
        CostItemPayload(key: 'refundable_deposit', amountPaise: 4500000),
        CostItemPayload(key: 'setup', amountPaise: 500000),
      ],
      monthlyPaise: 1790000,
      moveInPaise: 6790000,
      canInvite: true,
    );
  }

  @override
  Future<InvitePayload> issueInvite({
    required String roomId,
    required int roomRevision,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    return InvitePayload(
      id: 'invite_demo',
      shareUrl: 'https://example.invalid/join/invite_demo#fictional-test-only',
      expiresAt: DateTime.now().toUtc().add(const Duration(hours: 48)),
    );
  }
}
