import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_living/contracts/room_api.dart';
import 'package:shared_living/contracts/room_ui.dart';
import 'package:shared_living/core/api/api_failure.dart';
import 'package:shared_living/core/formatting/inr.dart';
import 'package:shared_living/core/sharing/share_adapter.dart';

class RoomController extends StateNotifier<RoomUi> {
  RoomController({required RoomApi api, required ShareAdapter shareAdapter})
      : _api = api,
        _shareAdapter = shareAdapter,
        super(const RoomUi(page: RoomPage.summary, status: RoomStatus.loading));

  final RoomApi _api;
  final ShareAdapter _shareAdapter;
  final String _roomId = 'room_pune_01';
  RoomPayload? _room;

  Future<void> load() async {
    state = RoomUi(page: state.page, status: RoomStatus.loading);
    try {
      _room = await _api.readRoom(_roomId);
      state = _toUi(page: state.page);
    } on ApiFailure catch (error) {
      state = RoomUi(
        page: state.page,
        status: error.code == 'unavailable'
            ? RoomStatus.unavailable
            : RoomStatus.offline,
        feedback: _safeMessage(error.code),
      );
    } catch (_) {
      state = RoomUi(
        page: state.page,
        status: RoomStatus.offline,
        feedback: 'Could not load this room. Try again.',
      );
    }
  }

  void openCosts() => _setPage(RoomPage.costs);
  void reviewInvite() => _setPage(RoomPage.invite);

  void back() {
    switch (state.page) {
      case RoomPage.summary:
        return;
      case RoomPage.costs:
        _setPage(RoomPage.summary);
      case RoomPage.invite:
        _setPage(RoomPage.costs);
    }
  }

  Future<void> shareInvite() async {
    final room = _room;
    if (room == null || !state.canInvite || state.sharing) return;
    state = _toUi(page: state.page, sharing: true);
    try {
      final invite = await _api.issueInvite(
        roomId: room.id,
        roomRevision: room.revision,
      );
      await _shareAdapter.shareInvite(invite);
      state = _toUi(
        page: state.page,
        feedback: 'Private invite ready to share. It expires in 48 hours.',
      );
    } on ApiFailure catch (error) {
      state = _toUi(page: state.page, feedback: _safeMessage(error.code));
    } catch (_) {
      state = _toUi(page: state.page, feedback: 'Invite was not shared. Try again.');
    }
  }

  void _setPage(RoomPage page) {
    if (_room == null || state.status != RoomStatus.ready) return;
    state = _toUi(page: page);
  }

  RoomUi _toUi({required RoomPage page, bool sharing = false, String? feedback}) {
    final room = _room!;
    return RoomUi(
      page: page,
      status: RoomStatus.ready,
      place: '${room.locality}, ${room.city}',
      roomType: room.roomType,
      residents: '${room.residents} current residents',
      monthly: formatInrPaise(room.monthlyPaise),
      moveIn: formatInrPaise(room.moveInPaise),
      monthlyItems: room.monthlyItems.map(_toLine).toList(growable: false),
      upfrontItems: room.upfrontItems.map(_toLine).toList(growable: false),
      canInvite: room.canInvite,
      sharing: sharing,
      feedback: feedback,
    );
  }

  CostLine _toLine(CostItemPayload item) =>
      CostLine(_labelFor(item.key), formatInrPaise(item.amountPaise));

  String _labelFor(String key) {
    const labels = {
      'rent': 'Rent',
      'maintenance': 'Maintenance',
      'cook_cleaner': 'Cook and cleaner',
      'utilities': 'Utilities',
      'first_month': 'First month',
      'refundable_deposit': 'Refundable deposit',
      'setup': 'Setup',
    };
    return labels[key] ?? key.replaceAll('_', ' ');
  }

  String _safeMessage(String code) {
    switch (code) {
      case 'forbidden':
        return 'You do not have access to this action.';
      case 'stale_revision':
        return 'This room changed. Refresh before trying again.';
      case 'sign_in_required':
        return 'Sign in again to continue.';
      default:
        return 'This room is temporarily unavailable. Try again.';
    }
  }
}
