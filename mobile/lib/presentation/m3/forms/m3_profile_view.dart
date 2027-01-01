import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../../components/aadha_primitives.dart';
import '../../theme/aadha_theme.dart';
import '../m3_formatting.dart';

/// Profile, intent selection, move-in timing, and account sign-out view.
class M3ProfileView extends StatefulWidget {
  const M3ProfileView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3ProfileView> createState() => _M3ProfileViewState();
}

class _M3ProfileViewState extends State<M3ProfileView> {
  late final TextEditingController _nameController;
  late final TextEditingController _homeCityController;
  M3Intent? _intent;
  DateTime? _moveInDate;
  bool _dirty = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.state.profileName ?? '');
    _homeCityController =
        TextEditingController(text: widget.state.homeCity ?? '');
    _intent = widget.state.intent;
    _moveInDate = widget.state.moveInDate == null
        ? null
        : M3Formatting.dateOnly(widget.state.moveInDate!);
  }

  @override
  void didUpdateWidget(covariant M3ProfileView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirty) {
      if (oldWidget.state.profileName != widget.state.profileName) {
        _nameController.text = widget.state.profileName ?? '';
      }
      if (oldWidget.state.homeCity != widget.state.homeCity) {
        _homeCityController.text = widget.state.homeCity ?? '';
      }
      if (oldWidget.state.intent != widget.state.intent) {
        _intent = widget.state.intent;
      }
      if (oldWidget.state.moveInDate != widget.state.moveInDate) {
        _moveInDate = widget.state.moveInDate == null
            ? null
            : M3Formatting.dateOnly(widget.state.moveInDate!);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _homeCityController.dispose();
    super.dispose();
  }

  Future<void> _pickMoveInDate() async {
    final now = M3Formatting.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _moveInDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
      helpText: 'Target move-in date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _moveInDate = M3Formatting.dateOnly(picked);
      _dirty = true;
      _localError = null;
    });
  }

  void _save() {
    final name = _nameController.text.trim();
    final city = _homeCityController.text.trim();
    final intent = _intent;

    if (name.isEmpty) {
      setState(() => _localError = 'Add the display name flatmates will see.');
      return;
    }
    if (intent == null) {
      setState(() => _localError = 'Choose what brings you to AADHA.');
      return;
    }

    setState(() {
      _localError = null;
      _dirty = false;
    });
    widget.onAction(
      M3ActionEvent(
        M3Action.saveProfile,
        profileName: name,
        intent: intent,
        homeCity: city.isEmpty ? null : city,
        moveInDate: _moveInDate,
      ),
    );
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showAadhaBottomSheet<bool>(
      context: context,
      title: 'Sign out of AADHA?',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You can sign back in anytime with your mobile number.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: AadhaButton(
                      label: 'Cancel',
                      variant: AadhaButtonVariant.outline,
                      onPressed: () => Navigator.of(sheetContext).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: AadhaButton(
                      label: 'Sign out',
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
      widget.onAction(const M3ActionEvent(M3Action.signOut));
    }
  }

  String _preferenceSummary() {
    final prefs = widget.state.preferences;
    if (prefs.isEmpty) {
      return 'No living preferences saved yet. Set what you do and what you are okay with.';
    }
    final firmCount = prefs.where((p) => p.hardLimit).length;
    final topicLabels = <String, String>{
      for (final t in widget.state.preferenceTopics) t.topicKey: t.label,
    };
    final names = prefs
        .take(3)
        .map((p) => topicLabels[p.topicKey] ?? M3Formatting.humanizeKey(p.topicKey))
        .join(', ');
    final extra = prefs.length > 3 ? ' +${prefs.length - 3} more' : '';
    final firmSuffix =
        firmCount > 0 ? ' · $firmCount firm ${firmCount == 1 ? 'limit' : 'limits'}' : '';
    return '$names$extra$firmSuffix';
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final busy = widget.state.busy;
    final moveInDate = _moveInDate;
    final errorText = _localError ??
        ((widget.state.errorCode != null && widget.state.errorCode!.isNotEmpty)
            ? M3Formatting.formatErrorCode(
                widget.state.errorCode,
                widget.state.feedback,
              )
            : null);

    return Column(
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
                Text(
                  'YOUR PROFILE',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'How you show up in a shared home.',
                  style: AadhaTypography.displaySerif(palette, size: 29),
                ),
                const SizedBox(height: 6),
                Text(
                  'Only your display name, city goal, and chosen routines are shared with households.',
                  style: AadhaTypography.caption(palette),
                ),
                const SizedBox(height: 22),
                AadhaTextField(
                  label: 'Display name',
                  hintText: 'Your first name or nickname',
                  controller: _nameController,
                  enabled: !busy,
                  onChanged: (_) => setState(() {
                    _dirty = true;
                    _localError = null;
                  }),
                ),
                const SizedBox(height: 22),
                Text(
                  'WHAT BRINGS YOU HERE?',
                  style: AadhaTypography.eyebrow(palette),
                ),
                const SizedBox(height: 10),
                for (final intent in M3Intent.values) ...[
                  _IntentOptionTile(
                    intent: intent,
                    selected: _intent == intent,
                    enabled: !busy,
                    palette: palette,
                    onTap: () => setState(() {
                      _intent = intent;
                      _dirty = true;
                      _localError = null;
                    }),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 14),
                AadhaTextField(
                  label: 'Home city or target city',
                  hintText: 'e.g. Pune, Bengaluru, Hyderabad',
                  controller: _homeCityController,
                  enabled: !busy,
                  onChanged: (_) => setState(() {
                    _dirty = true;
                    _localError = null;
                  }),
                ),
                const SizedBox(height: 20),
                Text(
                  'TARGET MOVE-IN DATE (OPTIONAL)',
                  style: AadhaTypography.eyebrow(palette),
                ),
                const SizedBox(height: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
                  onTap: busy ? null : _pickMoveInDate,
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: AadhaTokens.minTouchTarget + 4,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: palette.surfaceElevated,
                      borderRadius:
                          BorderRadius.circular(AadhaTokens.radiusControl),
                      border: Border.all(color: palette.borderStrong),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            moveInDate == null
                                ? 'Flexible / not sure yet'
                                : M3Formatting.formatDate(moveInDate),
                            style: AadhaTypography.body(
                              palette,
                              color: moveInDate == null
                                  ? palette.inkMuted
                                  : palette.ink,
                            ),
                          ),
                        ),
                        if (moveInDate != null && !busy)
                          IconButton(
                            tooltip: 'Clear move-in date',
                            onPressed: () => setState(() {
                              _moveInDate = null;
                              _dirty = true;
                            }),
                            icon: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: palette.inkMuted,
                            ),
                          )
                        else
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: palette.inkMuted,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Container(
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'LIVING PREFERENCES',
                              style: AadhaTypography.eyebrow(palette),
                            ),
                          ),
                          Text(
                            '${widget.state.preferences.length} saved',
                            style: AadhaTypography.monoMeta(palette),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _preferenceSummary(),
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      AadhaButton(
                        label: 'Edit preferences',
                        variant: AadhaButtonVariant.outline,
                        trailingIcon: Icons.chevron_right_rounded,
                        onPressed: busy
                            ? null
                            : () => widget.onAction(
                                  const M3ActionEvent(M3Action.editPreferences),
                                ),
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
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
                ] else if (widget.state.feedback != null) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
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
                const SizedBox(height: 18),
                Center(
                  child: TextButton.icon(
                    onPressed: busy ? null : _confirmSignOut,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(120, AadhaTokens.minTouchTarget),
                      foregroundColor: palette.inkMuted,
                    ),
                    icon: const Icon(Icons.logout_rounded, size: 17),
                    label: const Text(
                      'Sign out',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Save profile',
              loading: busy,
              onPressed: busy ? null : _save,
            ),
          ],
        ),
      ],
    );
  }
}

class _IntentOptionTile extends StatelessWidget {
  const _IntentOptionTile({
    required this.intent,
    required this.selected,
    required this.enabled,
    required this.palette,
    required this.onTap,
  });

  final M3Intent intent;
  final bool selected;
  final bool enabled;
  final AadhaPalette palette;
  final VoidCallback onTap;

  IconData get _icon => switch (intent) {
        M3Intent.needRoom => Icons.meeting_room_outlined,
        M3Intent.haveRoom => Icons.home_outlined,
        M3Intent.rentTogether => Icons.people_outline_rounded,
        M3Intent.foundSomeone => Icons.handshake_outlined,
      };

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected ? palette.accentTint : palette.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? palette.accent : palette.border,
            width: selected ? 1.5 : 1.0,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: selected ? palette.accent : palette.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _icon,
                    size: 19,
                    color: selected ? palette.accentInk : palette.inkSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        M3Formatting.formatIntentLabel(intent),
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        M3Formatting.formatIntentSubtitle(intent),
                        style: AadhaTypography.caption(
                          palette,
                          color: palette.inkSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 20,
                  color: selected ? palette.accent : palette.inkMuted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
