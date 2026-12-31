import 'room_ui.dart';

extension RoomUiCopy on RoomUi {
  RoomUi copyWith({
    RoomPage? page,
    RoomStatus? status,
    String? place,
    String? roomType,
    String? residents,
    String? monthly,
    String? moveIn,
    List<CostLine>? monthlyItems,
    List<CostLine>? upfrontItems,
    bool? canInvite,
    bool? sharing,
    String? feedback,
  }) {
    return RoomUi(
      page: page ?? this.page,
      status: status ?? this.status,
      place: place ?? this.place,
      roomType: roomType ?? this.roomType,
      residents: residents ?? this.residents,
      monthly: monthly ?? this.monthly,
      moveIn: moveIn ?? this.moveIn,
      monthlyItems: monthlyItems ?? this.monthlyItems,
      upfrontItems: upfrontItems ?? this.upfrontItems,
      canInvite: canInvite ?? this.canInvite,
      sharing: sharing ?? this.sharing,
      feedback: feedback,
    );
  }
}
