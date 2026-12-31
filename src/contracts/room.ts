// Shared presentation and API contracts mirroring:
// - mobile/lib/contracts/room_ui.dart
// - mobile/lib/contracts/room_api.dart

export type RoomPage = 'summary' | 'costs' | 'invite';

export type RoomStatus = 'loading' | 'ready' | 'offline' | 'unavailable';

export type RoomAction = 'back' | 'openCosts' | 'reviewInvite' | 'shareInvite' | 'retry';

export interface CostLine {
  label: string;
  /** Formatted INR string, or null for unknown ("Ask resident"). Never zero. */
  amount: string | null;
  /** Raw integer paise for visual share ratio bars (never used for totals). */
  amountPaise: number | null;
}

export interface RoomUi {
  page: RoomPage;
  status: RoomStatus;
  place: string;
  roomType: string;
  residents: string;
  residentCount: number;
  monthly: string | null;
  moveIn: string | null;
  monthlyPaise: number | null;
  moveInPaise: number | null;
  monthlyItems: CostLine[];
  upfrontItems: CostLine[];
  canInvite: boolean;
  sharing: boolean;
  feedback: string | null;
  inviteSharedAt: string | null;
  revision: number | null;
  stateCode: string;
}

export interface CostItemPayload {
  key: string;
  amountPaise: number | null;
}

export interface RoomPayload {
  id: string;
  revision: number;
  locality: string;
  city: string;
  stateCode: string;
  roomType: string;
  residents: number;
  monthlyItems: CostItemPayload[];
  upfrontItems: CostItemPayload[];
  monthlyPaise: number | null;
  moveInPaise: number | null;
  canInvite: boolean;
}

export interface InvitePayload {
  id: string;
  shareUrl: string;
  expiresAt: string;
}

export type FailureCode =
  | 'sign_in_required'
  | 'forbidden'
  | 'unavailable'
  | 'stale_revision'
  | 'rate_limited';

export class ApiFailure extends Error {
  constructor(public code: FailureCode) {
    super(code);
    this.name = 'ApiFailure';
  }
}

export const EMPTY_ROOM_UI: RoomUi = {
  page: 'summary',
  status: 'loading',
  place: '',
  roomType: '',
  residents: '',
  residentCount: 0,
  monthly: null,
  moveIn: null,
  monthlyPaise: null,
  moveInPaise: null,
  monthlyItems: [],
  upfrontItems: [],
  canInvite: false,
  sharing: false,
  feedback: null,
  inviteSharedAt: null,
  revision: null,
  stateCode: '',
};
