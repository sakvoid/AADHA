import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../../components/aadha_primitives.dart';
import '../../theme/aadha_theme.dart';
import '../m3_formatting.dart';
import '../m3_listing_card.dart';
import '../m3_sheets.dart';
import 'm3_cost_fields.dart';
import 'm3_preferences_view.dart';

/// Complete create / edit / publish / close listing editor for AADHA M3.
///
/// Key guarantees:
/// - `state.draft == null` enters creation mode; non-null edits that draft.
/// - After creation (`id != null`), location, roomType, and residents are locked
///   read-only and edits preserve the original `id` and `revision`.
/// - When `stage == M3ListingStage.closed`, the entire form is read-only.
/// - Destination selection updates only local draft state via live server
///   search (`searchDestinations`), never altering the Discover feed.
/// - Household preferences reuse [M3PreferencesEditor] on a local draft copy
///   without mutating `state.preferences`.
/// - Unsaved edits are protected via [PopScope] and discard confirmation.
class M3ListingEditorView extends StatefulWidget {
  const M3ListingEditorView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3ListingEditorView> createState() => M3ListingEditorViewState();
}

class M3ListingEditorViewState extends State<M3ListingEditorView> {
  Future<void> requestBack() async {
    if (await _confirmDiscardIfDirty() && mounted) {
      setState(() => _dirty = false);
      widget.onAction(const M3ActionEvent(M3Action.back));
    }
  }
  late final ValueNotifier<M3DestinationSheetData> _sheetData;
  late final TextEditingController _localityController;
  late final TextEditingController _descriptionController;

  String? _draftId;
  int? _revision;
  M3ListingStage _stage = M3ListingStage.draft;

  String _city = '';
  String _stateCode = '';
  String _locality = '';
  String _roomType = 'private_room';
  int _residents = 1;
  late DateTime _availableFrom;

  List<M3CostInput> _monthlyItems = const [];
  List<M3CostInput> _upfrontItems = const [];
  List<M3Preference> _householdPreferences = const [];

  bool _monthlyValid = true;
  bool _upfrontValid = true;
  bool _dirty = false;
  String? _localError;

  bool get _isCreated => _draftId != null;
  bool get _isClosed => _stage == M3ListingStage.closed;
  bool get _lockedAfterCreate => _isCreated || _isClosed;

  @override
  void initState() {
    super.initState();
    _localityController = TextEditingController();
    _descriptionController = TextEditingController();
    _hydrateFromDraft(widget.state.draft);
    _sheetData = ValueNotifier(_buildSheetData());
  }

  @override
  void didUpdateWidget(covariant M3ListingEditorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Keep any open destination sheet live without rebuilding text controllers.
    _sheetData.value = _buildSheetData();

    final prevDraft = oldWidget.state.draft;
    final nextDraft = widget.state.draft;
    final identityChanged = prevDraft?.id != nextDraft?.id ||
        prevDraft?.revision != nextDraft?.revision ||
        prevDraft?.stage != nextDraft?.stage;

    if (identityChanged && (nextDraft != null || prevDraft != null)) {
      if (!_dirty || prevDraft?.id != nextDraft?.id || prevDraft?.revision != nextDraft?.revision) {
        _hydrateFromDraft(nextDraft);
      } else if (nextDraft != null) {
        _stage = nextDraft.stage;
      }
    }
  }

  void _hydrateFromDraft(M3ListingDraft? draft) {
    if (draft == null) {
      _draftId = null;
      _revision = null;
      _stage = M3ListingStage.draft;
      _city = '';
      _stateCode = '';
      _locality = '';
      _roomType = 'private_room';
      _residents = 1;
      _availableFrom = M3Formatting.dateOnly(DateTime.now());
      _monthlyItems = const [M3CostInput(key: 'rent', amountPaise: null)];
      _upfrontItems = const [
        M3CostInput(key: 'refundable_deposit', amountPaise: null),
      ];
      _householdPreferences = const [];
      _localityController.clear();
      _descriptionController.clear();
    } else {
      _draftId = draft.id;
      _revision = draft.revision;
      _stage = draft.stage;
      _city = draft.city;
      _stateCode = draft.stateCode;
      _locality = draft.locality;
      _roomType = draft.roomType;
      _residents = draft.residents.clamp(0, 20);
      _availableFrom = M3Formatting.dateOnly(draft.availableFrom);
      _monthlyItems = List<M3CostInput>.from(draft.monthlyItems);
      _upfrontItems = List<M3CostInput>.from(draft.upfrontItems);
      _householdPreferences = List<M3Preference>.from(draft.householdPreferences);
      _localityController.text = draft.locality;
      _descriptionController.text = draft.description ?? '';
    }
    _dirty = false;
    _localError = null;
  }

  M3DestinationSheetData _buildSheetData() {
    return M3DestinationSheetData(
      locations: widget.state.locations,
      searching: widget.state.searchingLocations,
      selectedCity: _city.isEmpty ? null : _city,
      selectedStateCode: _stateCode.isEmpty ? null : _stateCode,
    );
  }

  @override
  void dispose() {
    _sheetData.dispose();
    _localityController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  M3LocationChoice? get _matchedLocation {
    if (_city.isEmpty) return null;
    for (final loc in widget.state.locations) {
      if (loc.city.toLowerCase() == _city.toLowerCase() &&
          (_stateCode.isEmpty || loc.stateCode == _stateCode)) {
        return loc;
      }
    }
    return null;
  }

  void _openLocationPicker() {
    if (_lockedAfterCreate || widget.state.busy) return;
    showM3DestinationSheet(
      context: context,
      dataListenable: _sheetData,
      onSearch: (query) => widget.onAction(
        M3ActionEvent(M3Action.searchDestinations, query: query),
      ),
      onChoose: (loc) {
        setState(() {
          _city = loc.city;
          _stateCode = loc.stateCode;
          if (!loc.localities.contains(_locality)) {
            _locality = loc.localities.isNotEmpty ? loc.localities.first : '';
            _localityController.text = _locality;
          }
          _dirty = true;
          _localError = null;
        });
        _sheetData.value = _buildSheetData();
      },
    );
  }

  Future<void> _pickAvailableDate() async {
    if (_isClosed || widget.state.busy) return;
    final now = M3Formatting.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _availableFrom,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      helpText: 'Room available from',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _availableFrom = M3Formatting.dateOnly(picked);
      _dirty = true;
      _localError = null;
    });
  }

  M3ListingDraft _buildDraftPayload() {
    final descriptionText = _descriptionController.text.trim();
    return M3ListingDraft(
      id: _draftId,
      revision: _revision,
      stage: _stage,
      city: _city.trim(),
      stateCode: _stateCode.trim(),
      locality: _localityController.text.trim(),
      roomType: _roomType,
      availableFrom: M3Formatting.dateOnly(_availableFrom),
      residents: _residents,
      monthlyItems: List<M3CostInput>.from(_monthlyItems),
      upfrontItems: List<M3CostInput>.from(_upfrontItems),
      description: descriptionText.isEmpty ? null : descriptionText,
      householdPreferences: List<M3Preference>.from(_householdPreferences),
    );
  }

  void _save() {
    final locality = _localityController.text.trim();
    if (_city.trim().isEmpty || _stateCode.trim().isEmpty) {
      setState(() {
        _localError = 'Choose a city from the destination list first.';
      });
      return;
    }
    if (locality.isEmpty) {
      setState(() {
        _localError = 'Enter or select a locality for this room.';
      });
      return;
    }
    if (!_monthlyValid || !_upfrontValid) {
      setState(() {
        _localError =
            'Fix the highlighted cost rows or toggle “Ask resident” before saving.';
      });
      return;
    }

    final payload = _buildDraftPayload();
    setState(() {
      _locality = locality;
      _localError = null;
      _dirty = false;
    });

    final existingId = _draftId;
    if (existingId == null) {
      widget.onAction(M3ActionEvent(M3Action.createListing, draft: payload));
    } else {
      widget.onAction(
        M3ActionEvent(
          M3Action.updateListing,
          listingId: existingId,
          draft: payload,
        ),
      );
    }
  }

  void _publish() {
    final existingId = _draftId;
    if (existingId == null || _dirty || widget.state.busy) return;
    widget.onAction(
      M3ActionEvent(M3Action.publishListing, listingId: existingId),
    );
  }

  Future<void> _confirmCloseListing() async {
    final existingId = _draftId;
    if (existingId == null || widget.state.busy) return;
    final confirmed = await showAadhaBottomSheet<bool>(
      context: context,
      title: 'Close this listing?',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Closed listings stop appearing in Discover and become read-only.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: AadhaButton(
                      label: 'Keep open',
                      variant: AadhaButtonVariant.outline,
                      onPressed: () => Navigator.of(sheetContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AadhaButton(
                      label: 'Close listing',
                      variant: AadhaButtonVariant.secondary,
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    if (confirmed == true && mounted) {
      widget.onAction(
        M3ActionEvent(M3Action.closeListing, listingId: existingId),
      );
    }
  }

  Future<void> _confirmReloadLatest() async {
    if (_dirty) {
      final confirmed = await showAadhaBottomSheet<bool>(
        context: context,
        title: 'Reload latest version?',
        child: Builder(
          builder: (sheetContext) {
            final palette = AadhaPalette.of(sheetContext);
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reloading will replace your unsaved edits with the newest saved copy.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: AadhaButton(
                        label: 'Stay here',
                        variant: AadhaButtonVariant.outline,
                        onPressed: () => Navigator.of(sheetContext).pop(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AadhaButton(
                        label: 'Reload latest',
                        variant: AadhaButtonVariant.primary,
                        onPressed: () => Navigator.of(sheetContext).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    setState(() => _dirty = false);
    widget.onAction(const M3ActionEvent(M3Action.retry));
  }

  Future<bool> _confirmDiscardIfDirty() async {
    if (!_dirty) return true;
    final discard = await showAadhaBottomSheet<bool>(
      context: context,
      title: 'Discard unsaved edits?',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You have unsaved changes to this listing. Leaving now will discard them.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: AadhaButton(
                      label: 'Keep editing',
                      variant: AadhaButtonVariant.outline,
                      onPressed: () => Navigator.of(sheetContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AadhaButton(
                      label: 'Discard',
                      variant: AadhaButtonVariant.secondary,
                      onPressed: () => Navigator.of(sheetContext).pop(true),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
    return discard == true;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final busy = widget.state.busy;
    final matchedLoc = _matchedLocation;
    final isStale = widget.state.errorCode == 'stale_revision';
    final errorText = _localError ??
        ((widget.state.errorCode != null &&
                widget.state.errorCode!.isNotEmpty &&
                !isStale)
            ? M3Formatting.formatErrorCode(
                widget.state.errorCode,
                widget.state.feedback,
              )
            : null);

    const standardRoomTypes = [
      (key: 'private_room', label: 'Private room'),
      (key: 'shared_room', label: 'Shared room'),
      (key: 'entire_flat', label: 'Entire flat'),
    ];
    final hasCustomRoomType =
        !standardRoomTypes.any((item) => item.key == _roomType);

    final monthlyTotal = M3Formatting.sumCostInputs(_monthlyItems);
    final upfrontTotal = M3Formatting.sumCostInputs(_upfrontItems);

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await _confirmDiscardIfDirty();
        if (leave && mounted) {
          setState(() => _dirty = false);
          widget.onAction(const M3ActionEvent(M3Action.back));
        }
      },
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AadhaTokens.pagePadding,
                8,
                AadhaTokens.pagePadding,
                28,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _isCreated ? 'EDIT LISTING' : 'NEW LISTING',
                          style: AadhaTypography.eyebrow(
                            palette,
                            color: palette.accent,
                          ),
                        ),
                      ),
                      if (_isCreated) _StageBadge(stage: _stage, palette: palette),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _isClosed
                        ? 'This listing is closed.'
                        : (_isCreated
                            ? 'Keep costs and details honest.'
                            : 'List a room clearly.'),
                    style: AadhaTypography.displaySerif(palette, size: 28),
                  ),
                  if (_isClosed) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: palette.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Closed listings are read-only and hidden from Discover.',
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.inkSecondary,
                        ),
                      ),
                    ),
                  ],
                  if (isStale) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.warningBackground,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            M3Formatting.formatErrorCode(
                              widget.state.errorCode,
                              widget.state.feedback,
                            ),
                            style: AadhaTypography.caption(
                              palette,
                              color: palette.warningInk,
                            ),
                          ),
                          const SizedBox(height: 10),
                          AadhaButton(
                            label: 'Reload latest',
                            variant: AadhaButtonVariant.outline,
                            onPressed: busy ? null : _confirmReloadLatest,
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),

                  // 1. Location
                  _EditorSectionCard(
                    title: 'Location',
                    note: _lockedAfterCreate
                        ? 'Location is locked after a listing is created.'
                        : 'Search our catalogue across India — no GPS required.',
                    palette: palette,
                    children: [
                      InkWell(
                        borderRadius:
                            BorderRadius.circular(AadhaTokens.radiusControl),
                        onTap: (_lockedAfterCreate || busy)
                            ? null
                            : _openLocationPicker,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: AadhaTokens.minTouchTarget + 4,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _lockedAfterCreate
                                ? palette.surfaceSubtle
                                : palette.background,
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusControl,
                            ),
                            border: Border.all(
                              color: _lockedAfterCreate
                                  ? palette.border
                                  : palette.borderStrong,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 18,
                                color: _lockedAfterCreate
                                    ? palette.inkMuted
                                    : palette.accent,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _city.isEmpty
                                      ? 'Choose city & state'
                                      : M3Formatting.formatCityWithState(
                                          _city,
                                          _stateCode,
                                        ),
                                  style: AadhaTypography.body(
                                    palette,
                                    color: _city.isEmpty
                                        ? palette.inkMuted
                                        : palette.ink,
                                  ),
                                ),
                              ),
                              if (!_lockedAfterCreate)
                                Icon(
                                  Icons.search_rounded,
                                  size: 18,
                                  color: palette.inkMuted,
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (matchedLoc != null &&
                          matchedLoc.localities.isNotEmpty &&
                          !_lockedAfterCreate) ...[
                        const SizedBox(height: 12),
                        Text(
                          'SUGGESTED LOCALITIES',
                          style: AadhaTypography.monoMeta(palette, size: 9.5),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final locName in matchedLoc.localities)
                              _ChoiceChip(
                                label: locName,
                                selected:
                                    _localityController.text.trim() == locName,
                                enabled: !busy,
                                palette: palette,
                                onTap: () => setState(() {
                                  _locality = locName;
                                  _localityController.text = locName;
                                  _dirty = true;
                                  _localError = null;
                                }),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      AadhaTextField(
                        label: 'Locality',
                        hintText: 'e.g. Indiranagar, Baner, Madhapur',
                        controller: _localityController,
                        enabled: !_lockedAfterCreate && !busy,
                        onChanged: (value) => setState(() {
                          _locality = value;
                          _dirty = true;
                          _localError = null;
                        }),
                      ),
                      if (!_lockedAfterCreate &&
                          _city.isNotEmpty &&
                          matchedLoc != null &&
                          _localityController.text.trim().isNotEmpty &&
                          !matchedLoc.localities
                              .contains(_localityController.text.trim())) ...[
                        const SizedBox(height: 6),
                        Text(
                          'This locality isn’t in the suggested list yet — your entry will be saved as written.',
                          style: AadhaTypography.caption(palette),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 2. Room details
                  _EditorSectionCard(
                    title: 'Room details',
                    note: _lockedAfterCreate
                        ? 'Room type and resident count are locked after creation.'
                        : 'Set the room setup, household size, and move-in date.',
                    palette: palette,
                    children: [
                      Text(
                        'ROOM TYPE',
                        style: AadhaTypography.monoMeta(palette, size: 10),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final rt in standardRoomTypes)
                            _ChoiceChip(
                              label: rt.label,
                              selected: _roomType == rt.key,
                              enabled: !_lockedAfterCreate && !busy,
                              palette: palette,
                              onTap: () => setState(() {
                                _roomType = rt.key;
                                _dirty = true;
                              }),
                            ),
                          if (hasCustomRoomType)
                            _ChoiceChip(
                              label: M3Formatting.formatRoomType(_roomType),
                              selected: true,
                              enabled: false,
                              palette: palette,
                              onTap: () {},
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textScale =
                              MediaQuery.textScalerOf(context).scale(1);
                          final stack =
                              constraints.maxWidth < 260 || textScale > 1.6;
                          final label = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CURRENT RESIDENTS',
                                style: AadhaTypography.monoMeta(
                                  palette,
                                  size: 10,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Count people living here now (0–20).',
                                style: AadhaTypography.caption(palette),
                              ),
                            ],
                          );
                          final stepper = _StepperControl(
                            value: _residents,
                            min: 0,
                            max: 20,
                            enabled: !_lockedAfterCreate && !busy,
                            palette: palette,
                            onChanged: (next) => setState(() {
                              _residents = next;
                              _dirty = true;
                            }),
                          );
                          if (stack) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                label,
                                const SizedBox(height: 10),
                                stepper,
                              ],
                            );
                          }
                          return Row(
                            children: [
                              Expanded(child: label),
                              const SizedBox(width: 8),
                              stepper,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'AVAILABLE FROM',
                        style: AadhaTypography.monoMeta(palette, size: 10),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        borderRadius:
                            BorderRadius.circular(AadhaTokens.radiusControl),
                        onTap: (_isClosed || busy) ? null : _pickAvailableDate,
                        child: Container(
                          constraints: const BoxConstraints(
                            minHeight: AadhaTokens.minTouchTarget,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _isClosed
                                ? palette.surfaceSubtle
                                : palette.background,
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusControl,
                            ),
                            border: Border.all(
                              color: _isClosed
                                  ? palette.border
                                  : palette.borderStrong,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  M3Formatting.formatDate(_availableFrom),
                                  style: AadhaTypography.body(
                                    palette,
                                    color: palette.ink,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: palette.inkMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'DESCRIPTION (OPTIONAL)',
                        style: AadhaTypography.monoMeta(palette, size: 10),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _descriptionController,
                        enabled: !_isClosed && !busy,
                        maxLength: 1000,
                        minLines: 3,
                        maxLines: 5,
                        style: AadhaTypography.body(
                          palette,
                          color: palette.ink,
                        ),
                        cursorColor: palette.accent,
                        decoration: InputDecoration(
                          hintText:
                              'Share sunlight, commute notes, cook/cleaner setup, or what makes the flat feel like home.',
                          hintStyle: AadhaTypography.caption(palette),
                          filled: true,
                          fillColor: _isClosed
                              ? palette.surfaceSubtle
                              : palette.background,
                          contentPadding: const EdgeInsets.all(14),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusControl,
                            ),
                            borderSide: BorderSide(color: palette.borderStrong),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusControl,
                            ),
                            borderSide: BorderSide(
                              color: palette.accent,
                              width: 1.4,
                            ),
                          ),
                          disabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              AadhaTokens.radiusControl,
                            ),
                            borderSide: BorderSide(color: palette.border),
                          ),
                        ),
                        onChanged: (_) => setState(() => _dirty = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // 3. Monthly costs
                  M3CostGroupEditor(
                    title: M3Strings.eachMonth,
                    subtitle:
                        'Add every recurring cost (1–20 rows). Mark unknown items as “Ask resident”.',
                    commonKeys: M3Formatting.commonMonthlyKeys,
                    initialItems: _monthlyItems,
                    readOnly: _isClosed || busy,
                    onValidationChanged: (ok) {
                      if (_monthlyValid != ok) {
                        setState(() => _monthlyValid = ok);
                      }
                    },
                    onChanged: (items) => setState(() {
                      _monthlyItems = items;
                      _dirty = true;
                      _localError = null;
                    }),
                  ),
                  const SizedBox(height: 16),

                  // 4. Upfront move-in costs
                  M3CostGroupEditor(
                    title: M3Strings.toMoveIn,
                    subtitle:
                        'First month, refundable deposit, setup, or brokerage.',
                    commonKeys: M3Formatting.commonUpfrontKeys,
                    initialItems: _upfrontItems,
                    readOnly: _isClosed || busy,
                    onValidationChanged: (ok) {
                      if (_upfrontValid != ok) {
                        setState(() => _upfrontValid = ok);
                      }
                    },
                    onChanged: (items) => setState(() {
                      _upfrontItems = items;
                      _dirty = true;
                      _localError = null;
                    }),
                  ),
                  const SizedBox(height: 20),

                  // 5. Household preferences (local copy only)
                  Text(
                    'HOUSEHOLD PREFERENCES',
                    style: AadhaTypography.eyebrow(
                      palette,
                      color: palette.accent,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Edited for this listing only — your personal preferences stay untouched.',
                    style: AadhaTypography.caption(palette),
                  ),
                  const SizedBox(height: 12),
                  M3PreferencesEditor(
                    topics: widget.state.preferenceTopics,
                    initialPreferences: _householdPreferences,
                    readOnly: _isClosed || busy,
                    doesLabel: 'In this household',
                    acceptsLabel: 'Okay with flatmates who',
                    onChanged: (next) => setState(() {
                      _householdPreferences = next;
                      _dirty = true;
                    }),
                  ),
                  const SizedBox(height: 16),

                  // 6. Compact preview
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius:
                          BorderRadius.circular(AadhaTokens.radiusCard),
                      border: Border.all(color: palette.borderStrong),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const M3HomeMotif(size: 40, accentTint: true),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PREVIEW',
                                    style: AadhaTypography.monoMeta(
                                      palette,
                                      size: 9.5,
                                      color: palette.accent,
                                    ),
                                  ),
                                  Text(
                                    _localityController.text.trim().isEmpty
                                        ? 'Locality not set'
                                        : '${_localityController.text.trim()}${_city.isEmpty ? '' : ' · ${M3Formatting.formatCityWithState(_city, _stateCode)}'}',
                                    style: AadhaTypography.sectionTitle(palette)
                                        .copyWith(fontSize: 15),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${M3Formatting.formatRoomType(_roomType)} · From ${M3Formatting.formatShortDate(_availableFrom)} · ${M3Formatting.residentsSummary(_residents)}',
                          style: AadhaTypography.caption(
                            palette,
                            color: palette.inkSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final textScale =
                                MediaQuery.textScalerOf(context).scale(1);
                            final stack =
                                constraints.maxWidth < 260 || textScale > 1.45;
                            final monthly = _PreviewPrice(
                              label: M3Strings.eachMonth,
                              paise: monthlyTotal,
                              palette: palette,
                            );
                            final upfront = _PreviewPrice(
                              label: M3Strings.toMoveIn,
                              paise: upfrontTotal,
                              palette: palette,
                            );
                            if (stack) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  monthly,
                                  const SizedBox(height: 10),
                                  upfront,
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: monthly),
                                const SizedBox(width: 12),
                                Expanded(child: upfront),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  if (errorText != null) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: palette.warningBackground,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          errorText,
                          style: AadhaTypography.caption(
                            palette,
                            color: palette.warningInk,
                          ),
                        ),
                      ),
                    ),
                  ] else if (widget.state.feedback != null && !isStale) ...[
                    const SizedBox(height: 16),
                    Semantics(
                      liveRegion: true,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: palette.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          widget.state.feedback!,
                          style: AadhaTypography.caption(
                            palette,
                            color: palette.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],

                  if (_isCreated && !_isClosed) ...[
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton.icon(
                        onPressed: busy ? null : _confirmCloseListing,
                        style: TextButton.styleFrom(
                          minimumSize:
                              const Size(140, AadhaTokens.minTouchTarget),
                          foregroundColor: palette.inkMuted,
                        ),
                        icon: const Icon(Icons.archive_outlined, size: 17),
                        label: const Text(
                          'Close listing',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (!_isClosed)
            AadhaActionDock(
              children: [
                if (_isCreated && _stage == M3ListingStage.draft) ...[
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale =
                          MediaQuery.textScalerOf(context).scale(1);
                      final stack =
                          constraints.maxWidth < 270 || textScale > 1.55;
                      final saveButton = AadhaButton(
                        label: 'Save changes',
                        variant: AadhaButtonVariant.outline,
                        loading: busy && _dirty,
                        onPressed: busy ? null : _save,
                      );
                      final publishButton = AadhaButton(
                        label: 'Publish',
                        variant: AadhaButtonVariant.primary,
                        loading: busy && !_dirty,
                        onPressed: (_dirty || busy) ? null : _publish,
                      );
                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            publishButton,
                            const SizedBox(height: 8),
                            saveButton,
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: saveButton),
                          const SizedBox(width: 10),
                          Expanded(child: publishButton),
                        ],
                      );
                    },
                  ),
                  if (_dirty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Save your changes before publishing.',
                      style: AadhaTypography.caption(palette),
                    ),
                  ],
                ] else
                  AadhaButton(
                    label: _isCreated ? 'Save changes' : 'Save draft',
                    loading: busy,
                    onPressed: busy ? null : _save,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EditorSectionCard extends StatelessWidget {
  const _EditorSectionCard({
    required this.title,
    required this.note,
    required this.palette,
    required this.children,
  });

  final String title;
  final String note;
  final AadhaPalette palette;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: AadhaTypography.eyebrow(palette, color: palette.accent),
          ),
          const SizedBox(height: 4),
          Text(note, style: AadhaTypography.caption(palette)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge({required this.stage, required this.palette});

  final M3ListingStage stage;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (stage) {
      M3ListingStage.draft => (palette.surfaceSubtle, palette.inkSecondary),
      M3ListingStage.live => (palette.sageTint, palette.sageInk),
      M3ListingStage.closed => (palette.warningBackground, palette.warningInk),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
      ),
      child: Text(
        M3Formatting.formatStageLabel(stage).toUpperCase(),
        style: AadhaTypography.monoMeta(palette, size: 9.5, color: fg),
      ),
    );
  }
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.enabled,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: InkWell(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        onTap: enabled ? onTap : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? palette.ink : palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: selected ? palette.background : palette.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperControl extends StatelessWidget {
  const _StepperControl({
    required this.value,
    required this.min,
    required this.max,
    required this.enabled,
    required this.palette,
    required this.onChanged,
  });

  final int value;
  final int min;
  final int max;
  final bool enabled;
  final AadhaPalette palette;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _StepButton(
          icon: Icons.remove_rounded,
          label: 'Decrease residents',
          enabled: enabled && value > min,
          palette: palette,
          onTap: () => onChanged(value - 1),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AadhaTypography.amount(
              palette,
              size: 17,
              color: palette.ink,
            ),
          ),
        ),
        _StepButton(
          icon: Icons.add_rounded,
          label: 'Increase residents',
          enabled: enabled && value < max,
          palette: palette,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.palette,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: enabled ? onTap : null,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: palette.surfaceSubtle,
            border: Border.all(
              color: enabled ? palette.borderStrong : palette.border,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled ? palette.ink : palette.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _PreviewPrice extends StatelessWidget {
  const _PreviewPrice({
    required this.label,
    required this.paise,
    required this.palette,
  });

  final String label;
  final int? paise;
  final AadhaPalette palette;

  @override
  Widget build(BuildContext context) {
    final isUnknown = paise == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AadhaTypography.monoMeta(palette, size: 9.5),
        ),
        const SizedBox(height: 2),
        Text(
          M3Formatting.formatPaise(paise),
          style: AadhaTypography.amount(
            palette,
            size: 16,
            isUnknown: isUnknown,
            color: isUnknown ? palette.warningInk : palette.ink,
          ),
        ),
      ],
    );
  }
}
