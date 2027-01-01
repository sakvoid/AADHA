import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'm3_formatting.dart';

/// Live snapshot passed into an open destination picker sheet so server
/// search results update the sheet while preserving text input and focus.
@immutable
class M3DestinationSheetData {
  const M3DestinationSheetData({
    required this.locations,
    required this.searching,
    required this.selectedCity,
    required this.selectedStateCode,
  });

  final List<M3LocationChoice> locations;
  final bool searching;
  final String? selectedCity;
  final String? selectedStateCode;
}

/// GPS-free destination selector. Emits [onSearch] when the user types so the
/// controller can debounce and return matching `state.locations` (including
/// PIN or alias matches without second-pass local filtering).
Future<void> showM3DestinationSheet({
  required BuildContext context,
  required ValueListenable<M3DestinationSheetData> dataListenable,
  required ValueChanged<String> onSearch,
  required ValueChanged<M3LocationChoice> onChoose,
}) {
  return showAadhaBottomSheet<void>(
    context: context,
    title: 'Choose destination',
    child: _DestinationSheetBody(
      dataListenable: dataListenable,
      onSearch: onSearch,
      onChoose: onChoose,
    ),
  );
}

class _DestinationSheetBody extends StatefulWidget {
  const _DestinationSheetBody({
    required this.dataListenable,
    required this.onSearch,
    required this.onChoose,
  });

  final ValueListenable<M3DestinationSheetData> dataListenable;
  final ValueChanged<String> onSearch;
  final ValueChanged<M3LocationChoice> onChoose;

  @override
  State<_DestinationSheetBody> createState() => _DestinationSheetBodyState();
}

class _DestinationSheetBodyState extends State<_DestinationSheetBody> {
  final TextEditingController _queryController = TextEditingController();

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search any city, locality, or PIN code across India — no GPS required.',
          style: AadhaTypography.caption(palette, color: palette.inkSecondary),
        ),
        const SizedBox(height: 14),
        AadhaTextField(
          label: 'City, locality, or PIN',
          hintText: 'e.g. Bengaluru, Bangalore, 560066',
          controller: _queryController,
          onChanged: (value) {
            setState(() {});
            widget.onSearch(value);
          },
        ),
        const SizedBox(height: 14),
        ValueListenableBuilder<M3DestinationSheetData>(
          valueListenable: widget.dataListenable,
          builder: (context, data, _) {
            final query = _queryController.text.trim();

            if (data.searching) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(palette.accent),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Searching destinations…',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ),
              );
            }

            // Do NOT filter server-returned matches a second time — a PIN or
            // alias match may not appear literally inside displayed labels.
            final results = data.locations;
            if (results.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  query.isEmpty
                      ? 'Type a city, locality, or PIN code to search.'
                      : '“$query” is outside our current catalogue. Try a nearby city name or PIN code.',
                  style: AadhaTypography.caption(
                    palette,
                    color: palette.inkSecondary,
                  ),
                ),
              );
            }

            return ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: results.length,
                separatorBuilder: (context, index) =>
                    Divider(height: 1, color: palette.border),
                itemBuilder: (context, index) {
                  final loc = results[index];
                  final selected = data.selectedCity == loc.city &&
                      (data.selectedStateCode == null ||
                          data.selectedStateCode == loc.stateCode);

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      Navigator.of(context).pop();
                      widget.onChoose(loc);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      M3Formatting.formatLocationChoice(loc),
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: palette.ink,
                                      ),
                                    ),
                                    if (loc.assistedReviewAvailable)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: palette.sageTint,
                                          borderRadius: BorderRadius.circular(
                                            AadhaTokens.radiusPill,
                                          ),
                                        ),
                                        child: Text(
                                          'Assisted review',
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: palette.sageInk,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (loc.localities.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    loc.localities.join(' · '),
                                    style: AadhaTypography.caption(palette),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (selected) ...[
                            const SizedBox(width: 8),
                            Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: palette.accent,
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

/// Keyboard-safe filter sheet keeping independent monthly and upfront ceilings,
/// room type, locality, and move-in date window. Cancelling preserves prior values.
Future<void> showM3FilterSheet({
  required BuildContext context,
  required M3Filters initialFilters,
  required List<M3LocationChoice> locations,
  required ValueChanged<M3Filters> onApply,
}) {
  return showAadhaBottomSheet<void>(
    context: context,
    title: 'Filters',
    child: _FilterSheetBody(
      initialFilters: initialFilters,
      locations: locations,
      onApply: onApply,
    ),
  );
}

class _FilterSheetBody extends StatefulWidget {
  const _FilterSheetBody({
    required this.initialFilters,
    required this.locations,
    required this.onApply,
  });

  final M3Filters initialFilters;
  final List<M3LocationChoice> locations;
  final ValueChanged<M3Filters> onApply;

  @override
  State<_FilterSheetBody> createState() => _FilterSheetBodyState();
}

class _FilterSheetBodyState extends State<_FilterSheetBody> {
  late final TextEditingController _monthlyController;
  late final TextEditingController _upfrontController;
  String? _roomType;
  String? _locality;
  DateTime? _moveInFrom;
  DateTime? _moveInTo;
  String? _errorMessage;

  M3LocationChoice? get _activeLocation {
    final city = widget.initialFilters.city;
    if (city == null) return null;
    for (final loc in widget.locations) {
      if (loc.city.toLowerCase() == city.toLowerCase() &&
          (widget.initialFilters.stateCode == null ||
              loc.stateCode == widget.initialFilters.stateCode)) {
        return loc;
      }
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _monthlyController = TextEditingController(
      text: M3Formatting.paiseToInput(widget.initialFilters.monthlyCeilingPaise),
    );
    _upfrontController = TextEditingController(
      text: M3Formatting.paiseToInput(widget.initialFilters.upfrontCeilingPaise),
    );
    _roomType = widget.initialFilters.roomType;
    _locality = widget.initialFilters.locality;
    _moveInFrom = widget.initialFilters.moveInFrom;
    _moveInTo = widget.initialFilters.moveInTo;
  }

  @override
  void dispose() {
    _monthlyController.dispose();
    _upfrontController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _monthlyController.clear();
      _upfrontController.clear();
      _roomType = null;
      _locality = null;
      _moveInFrom = null;
      _moveInTo = null;
      _errorMessage = null;
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = M3Formatting.dateOnly(DateTime.now());
    final initial = isStart
        ? (_moveInFrom ?? now)
        : (_moveInTo ?? _moveInFrom ?? now);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (picked == null || !mounted) return;
    final cleanDate = M3Formatting.dateOnly(picked);
    setState(() {
      if (isStart) {
        _moveInFrom = cleanDate;
        if (_moveInTo != null && _moveInTo!.isBefore(cleanDate)) {
          _moveInTo = cleanDate;
        }
      } else {
        _moveInTo = cleanDate;
        if (_moveInFrom != null && _moveInFrom!.isAfter(cleanDate)) {
          _moveInFrom = cleanDate;
        }
      }
    });
  }

  void _apply() {
    try {
      final monthlyPaise =
          M3Formatting.parseRupeesToPaise(_monthlyController.text);
      final upfrontPaise =
          M3Formatting.parseRupeesToPaise(_upfrontController.text);

      final next = M3Filters(
        city: widget.initialFilters.city,
        stateCode: widget.initialFilters.stateCode,
        locality: _locality,
        roomType: _roomType,
        monthlyCeilingPaise: monthlyPaise,
        upfrontCeilingPaise: upfrontPaise,
        moveInFrom: _moveInFrom,
        moveInTo: _moveInTo,
      );
      Navigator.of(context).pop();
      widget.onApply(next);
    } on FormatException catch (err) {
      setState(() => _errorMessage = err.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final activeLoc = _activeLocation;

    const roomTypes = [
      (key: null, label: 'Any'),
      (key: 'private_room', label: 'Private room'),
      (key: 'shared_room', label: 'Shared room'),
      (key: 'entire_flat', label: 'Entire flat'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AadhaTextField(
          label: 'Monthly limit (₹)',
          hintText: 'No monthly cap',
          controller: _monthlyController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            if (_errorMessage != null) setState(() => _errorMessage = null);
          },
        ),
        const SizedBox(height: 14),
        AadhaTextField(
          label: 'Upfront cash limit (₹)',
          hintText: 'No move-in cap',
          controller: _upfrontController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) {
            if (_errorMessage != null) setState(() => _errorMessage = null);
          },
        ),
        const SizedBox(height: 6),
        Text(
          'Monthly and move-in limits apply separately. Rooms with unknown totals are hidden only when you set that limit.',
          style: AadhaTypography.caption(palette),
        ),
        const SizedBox(height: 18),
        Text('ROOM TYPE', style: AadhaTypography.eyebrow(palette)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final rt in roomTypes)
              _FilterChip(
                label: rt.label,
                selected: _roomType == rt.key,
                palette: palette,
                onTap: () => setState(() => _roomType = rt.key),
              ),
          ],
        ),
        if (activeLoc != null && activeLoc.localities.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(
            'LOCALITY IN ${activeLoc.city.toUpperCase()}',
            style: AadhaTypography.eyebrow(palette),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                label: 'Anywhere',
                selected: _locality == null,
                palette: palette,
                onTap: () => setState(() => _locality = null),
              ),
              for (final loc in activeLoc.localities)
                _FilterChip(
                  label: loc,
                  selected: _locality == loc,
                  palette: palette,
                  onTap: () => setState(() => _locality = loc),
                ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Text('MOVE-IN WINDOW', style: AadhaTypography.eyebrow(palette)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _DateField(
                label: 'From',
                value: _moveInFrom,
                palette: palette,
                onTap: () => _pickDate(isStart: true),
                onClear: _moveInFrom == null
                    ? null
                    : () => setState(() => _moveInFrom = null),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _DateField(
                label: 'To',
                value: _moveInTo,
                palette: palette,
                onTap: () => _pickDate(isStart: false),
                onClear: _moveInTo == null
                    ? null
                    : () => setState(() => _moveInTo = null),
              ),
            ),
          ],
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 12),
          Text(
            _errorMessage!,
            style: AadhaTypography.caption(palette, color: palette.warningInk),
          ),
        ],
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: AadhaButton(
                label: 'Reset',
                variant: AadhaButtonVariant.outline,
                onPressed: _reset,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: AadhaButton(
                label: 'Apply filters',
                variant: AadhaButtonVariant.primary,
                onPressed: _apply,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final AadhaPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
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

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.palette,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final AadhaPalette palette;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final display = value == null
        ? 'Any date'
        : M3Formatting.formatShortDate(value!);
    return InkWell(
      borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: AadhaTokens.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: palette.surfaceElevated,
          borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
          border: Border.all(color: palette.borderStrong),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: AadhaTypography.monoMeta(palette, size: 9.5),
                  ),
                  Text(
                    display,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: value == null ? palette.inkMuted : palette.ink,
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: palette.inkMuted,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
