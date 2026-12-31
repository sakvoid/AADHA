// Shared Flutter presentation contract v1. Only the integration owner edits it.
enum RoomPage { summary, costs, invite }

enum RoomStatus { loading, ready, offline, unavailable }

enum RoomAction { back, openCosts, reviewInvite, shareInvite, openTuesday, retry }

class CostLine {
  const CostLine(this.label, this.amount);
  final String label;
  final String? amount; // null means unknown, never free.
}

class RoomUi {
  const RoomUi({
    required this.page,
    required this.status,
    this.place = '',
    this.roomType = '',
    this.residents = '',
    this.monthly,
    this.moveIn,
    this.monthlyItems = const [],
    this.upfrontItems = const [],
    this.canInvite = false,
    this.sharing = false,
    this.feedback,
  });

  final RoomPage page;
  final RoomStatus status;
  final String place;
  final String roomType;
  final String residents;
  final String? monthly;
  final String? moveIn;
  final List<CostLine> monthlyItems;
  final List<CostLine> upfrontItems;
  final bool canInvite;
  final bool sharing;
  final String? feedback;
}
