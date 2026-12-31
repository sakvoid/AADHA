// Debug and tests only. Import room_ui.dart from this folder.
import 'room_ui.dart';

RoomUi sampleRoom({
  RoomPage page = RoomPage.summary,
  RoomStatus status = RoomStatus.ready,
  bool missingDeposit = false,
  bool host = true,
  bool sharing = false,
  String? feedback,
}) {
  if (status != RoomStatus.ready) {
    return RoomUi(page: page, status: status);
  }
  return RoomUi(
    page: page,
    status: status,
    place: 'Baner, Pune',
    roomType: 'Private room in a 3 BHK',
    residents: 'Two current residents',
    monthly: '₹17,900',
    moveIn: missingDeposit ? null : '₹67,900',
    monthlyItems: const [
      CostLine('Rent', '₹15,500'),
      CostLine('Maintenance', '₹800'),
      CostLine('Cook and cleaner', '₹900'),
      CostLine('Utilities', '₹700'),
    ],
    upfrontItems: [
      CostLine('First month', '₹17,900'),
      CostLine('Refundable deposit', missingDeposit ? null : '₹45,000'),
      const CostLine('Setup', '₹5,000'),
    ],
    canInvite: host,
    sharing: sharing,
    feedback: feedback,
  );
}
