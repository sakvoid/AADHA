import 'm3_discovery.dart';

const m3Pune = M3LocationChoice(
  code: 'pune',
  city: 'Pune',
  stateCode: 'IN-MH',
  localities: ['Baner', 'Hinjewadi', 'Viman Nagar'],
  assistedReviewAvailable: false,
);

const m3Bengaluru = M3LocationChoice(
  code: 'blr',
  city: 'Bengaluru',
  stateCode: 'IN-KA',
  localities: ['Whitefield', 'Sarjapur Road', 'Marathahalli'],
  assistedReviewAvailable: true,
);

const m3Empty = M3UiState(
  page: M3Page.discover,
  status: M3Status.empty,
  filters: M3Filters(city: 'Pune', monthlyCeilingPaise: 1800000),
  feedback: 'No rooms fit these limits yet. Save this search or change an area.',
);
