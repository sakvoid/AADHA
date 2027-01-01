import 'package:flutter/material.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../../components/aadha_primitives.dart';
import '../../theme/aadha_theme.dart';
import '../m3_formatting.dart';

/// Reusable preference editor separating "What I do" (`doesKey`) from
/// "What I’m okay with" (`acceptsKey`), preserving unknown keys and topics
/// verbatim on round trips.
///
/// Reused by both [M3PreferencesView] (personal preferences) and
/// `M3ListingEditorView` (household preferences on a local draft copy).
class M3PreferencesEditor extends StatefulWidget {
  const M3PreferencesEditor({
    super.key,
    required this.topics,
    required this.initialPreferences,
    required this.onChanged,
    this.readOnly = false,
    this.doesLabel = 'What I do',
    this.acceptsLabel = 'What I’m okay with',
    this.emptyHint =
        'No preference topics are available right now. Saved preferences stay intact.',
  });

  final List<M3PreferenceTopic> topics;
  final List<M3Preference> initialPreferences;
  final ValueChanged<List<M3Preference>> onChanged;
  final bool readOnly;
  final String doesLabel;
  final String acceptsLabel;
  final String emptyHint;

  @override
  State<M3PreferencesEditor> createState() => _M3PreferencesEditorState();
}

class _M3PreferencesEditorState extends State<M3PreferencesEditor> {
  final Map<String, M3Preference> _byTopic = {};
  final Map<String, TextEditingController> _noteControllers = {};

  @override
  void initState() {
    super.initState();
    _seedFrom(widget.initialPreferences);
  }

  @override
  void didUpdateWidget(covariant M3PreferencesEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialPreferences != widget.initialPreferences) {
      _seedFrom(widget.initialPreferences);
    }
  }

  void _seedFrom(List<M3Preference> list) {
    _byTopic
      ..clear()
      ..addEntries(list.map((p) => MapEntry(p.topicKey, p)));

    for (final entry in _byTopic.entries) {
      final controller = _noteControllers.putIfAbsent(
        entry.key,
        () => TextEditingController(text: entry.value.note ?? ''),
      );
      final target = entry.value.note ?? '';
      if (controller.text != target) {
        controller.text = target;
      }
    }
  }

  @override
  void dispose() {
    for (final controller in _noteControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(String topicKey, String? initialNote) {
    return _noteControllers.putIfAbsent(
      topicKey,
      () => TextEditingController(text: initialNote ?? ''),
    );
  }

  void _emit() {
    final result = <M3Preference>[];
    final knownKeys = <String>{};
    for (final topic in widget.topics) {
      knownKeys.add(topic.topicKey);
      final pref = _byTopic[topic.topicKey];
      if (pref != null && !_isBlank(pref)) {
        result.add(pref);
      }
    }
    // Preserve any saved preferences whose topicKey is not in current topics.
    for (final entry in _byTopic.entries) {
      if (!knownKeys.contains(entry.key) && !_isBlank(entry.value)) {
        result.add(entry.value);
      }
    }
    widget.onChanged(result);
  }

  bool _isBlank(M3Preference pref) {
    final note = pref.note?.trim() ?? '';
    return pref.doesKey == null &&
        pref.acceptsKey == null &&
        !pref.hardLimit &&
        note.isEmpty;
  }

  void _updateTopic(
    String topicKey, {
    String? doesKey,
    bool updateDoes = false,
    String? acceptsKey,
    bool updateAccepts = false,
    bool? hardLimit,
    String? note,
    bool updateNote = false,
  }) {
    if (widget.readOnly) return;
    final current = _byTopic[topicKey];
    final next = M3Preference(
      topicKey: topicKey,
      doesKey: updateDoes ? doesKey : current?.doesKey,
      acceptsKey: updateAccepts ? acceptsKey : current?.acceptsKey,
      hardLimit: hardLimit ?? current?.hardLimit ?? false,
      note: updateNote ? (note?.isEmpty == true ? null : note) : current?.note,
    );
    setState(() {
      if (_isBlank(next)) {
        _byTopic.remove(topicKey);
      } else {
        _byTopic[topicKey] = next;
      }
    });
    _emit();
  }

  void _clearTopic(String topicKey) {
    if (widget.readOnly) return;
    setState(() {
      _byTopic.remove(topicKey);
      _noteControllers[topicKey]?.clear();
    });
    _emit();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final knownTopicKeys = widget.topics.map((t) => t.topicKey).toSet();
    final unknownPrefs = _byTopic.entries
        .where((e) => !knownTopicKeys.contains(e.key))
        .map((e) => e.value)
        .toList();

    if (widget.topics.isEmpty && unknownPrefs.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surfaceSubtle,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          widget.emptyHint,
          style: AadhaTypography.caption(palette, color: palette.inkSecondary),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final topic in widget.topics) ...[
          _TopicCard(
            topic: topic,
            pref: _byTopic[topic.topicKey],
            doesLabel: widget.doesLabel,
            acceptsLabel: widget.acceptsLabel,
            noteController:
                _controllerFor(topic.topicKey, _byTopic[topic.topicKey]?.note),
            readOnly: widget.readOnly,
            palette: palette,
            onSelectDoes: (key) => _updateTopic(
              topic.topicKey,
              doesKey: _byTopic[topic.topicKey]?.doesKey == key ? null : key,
              updateDoes: true,
            ),
            onSelectAccepts: (key) => _updateTopic(
              topic.topicKey,
              acceptsKey:
                  _byTopic[topic.topicKey]?.acceptsKey == key ? null : key,
              updateAccepts: true,
            ),
            onToggleHardLimit: (value) =>
                _updateTopic(topic.topicKey, hardLimit: value),
            onNoteChanged: (value) => _updateTopic(
              topic.topicKey,
              note: value,
              updateNote: true,
            ),
            onClear: () => _clearTopic(topic.topicKey),
          ),
          const SizedBox(height: 14),
        ],
        if (unknownPrefs.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'OTHER SAVED PREFERENCES',
            style: AadhaTypography.eyebrow(palette),
          ),
          const SizedBox(height: 6),
          Text(
            'These topics aren’t in the current catalogue, so they are kept as saved.',
            style: AadhaTypography.caption(palette),
          ),
          const SizedBox(height: 10),
          for (final pref in unknownPrefs) ...[
            _UnknownTopicCard(
              pref: pref,
              readOnly: widget.readOnly,
              palette: palette,
              onRemove: () => _clearTopic(pref.topicKey),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ],
    );
  }
}

/// Full-page preferences view emitting `M3Action.savePreferences`.
class M3PreferencesView extends StatefulWidget {
  const M3PreferencesView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3PreferencesView> createState() => _M3PreferencesViewState();
}

class _M3PreferencesViewState extends State<M3PreferencesView> {
  late List<M3Preference> _draft;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _draft = List<M3Preference>.from(widget.state.preferences);
  }

  @override
  void didUpdateWidget(covariant M3PreferencesView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dirty && oldWidget.state.preferences != widget.state.preferences) {
      _draft = List<M3Preference>.from(widget.state.preferences);
    }
  }

  void _save() {
    setState(() => _dirty = false);
    widget.onAction(
      M3ActionEvent(
        M3Action.savePreferences,
        preferences: List<M3Preference>.from(_draft),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final busy = widget.state.busy;
    final errorText =
        (widget.state.errorCode != null && widget.state.errorCode!.isNotEmpty)
            ? M3Formatting.formatErrorCode(
                widget.state.errorCode,
                widget.state.feedback,
              )
            : null;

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
                  'LIVING PREFERENCES',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'What you do vs. what works for you.',
                  style: AadhaTypography.displaySerif(palette, size: 28),
                ),
                const SizedBox(height: 8),
                Text(
                  'Every topic is optional — skip any you don’t care about, or mark a firm limit when a difference is a dealbreaker.',
                  style: AadhaTypography.caption(
                    palette,
                    color: palette.inkSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                M3PreferencesEditor(
                  topics: widget.state.preferenceTopics,
                  initialPreferences: _draft,
                  readOnly: busy,
                  onChanged: (next) {
                    setState(() {
                      _draft = next;
                      _dirty = true;
                    });
                  },
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 12),
                  Container(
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
                ] else if (widget.state.feedback != null) ...[
                  const SizedBox(height: 12),
                  Container(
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
                ],
              ],
            ),
          ),
        ),
        AadhaActionDock(
          children: [
            AadhaButton(
              label: 'Save preferences',
              loading: busy,
              onPressed: busy ? null : _save,
            ),
          ],
        ),
      ],
    );
  }
}

class _TopicCard extends StatelessWidget {
  const _TopicCard({
    required this.topic,
    required this.pref,
    required this.doesLabel,
    required this.acceptsLabel,
    required this.noteController,
    required this.readOnly,
    required this.palette,
    required this.onSelectDoes,
    required this.onSelectAccepts,
    required this.onToggleHardLimit,
    required this.onNoteChanged,
    required this.onClear,
  });

  final M3PreferenceTopic topic;
  final M3Preference? pref;
  final String doesLabel;
  final String acceptsLabel;
  final TextEditingController noteController;
  final bool readOnly;
  final AadhaPalette palette;
  final ValueChanged<String> onSelectDoes;
  final ValueChanged<String> onSelectAccepts;
  final ValueChanged<bool> onToggleHardLimit;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final activePref = pref;
    final hasValue = activePref != null;
    final doesKey = activePref?.doesKey;
    final acceptsKey = activePref?.acceptsKey;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surfaceElevated,
        borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
        border: Border.all(
          color: (activePref?.hardLimit == true)
              ? palette.accent
              : palette.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  topic.label,
                  style: AadhaTypography.sectionTitle(palette),
                ),
              ),
              if (hasValue && !readOnly)
                TextButton(
                  onPressed: onClear,
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 36),
                    foregroundColor: palette.inkMuted,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Skip',
                    style: TextStyle(fontSize: 12.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            doesLabel.toUpperCase(),
            style: AadhaTypography.monoMeta(palette, size: 10),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in topic.doesOptions.entries)
                _OptionChip(
                  label: entry.value,
                  selected: doesKey == entry.key,
                  enabled: !readOnly,
                  palette: palette,
                  onTap: () => onSelectDoes(entry.key),
                ),
              if (doesKey != null && !topic.doesOptions.containsKey(doesKey))
                _OptionChip(
                  label: '${M3Formatting.humanizeKey(doesKey)} (saved)',
                  selected: true,
                  enabled: !readOnly,
                  palette: palette,
                  onTap: () => onSelectDoes(doesKey),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            acceptsLabel.toUpperCase(),
            style: AadhaTypography.monoMeta(palette, size: 10),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in topic.acceptsOptions.entries)
                _OptionChip(
                  label: entry.value,
                  selected: acceptsKey == entry.key,
                  enabled: !readOnly,
                  palette: palette,
                  onTap: () => onSelectAccepts(entry.key),
                ),
              if (acceptsKey != null &&
                  !topic.acceptsOptions.containsKey(acceptsKey))
                _OptionChip(
                  label: '${M3Formatting.humanizeKey(acceptsKey)} (saved)',
                  selected: true,
                  enabled: !readOnly,
                  palette: palette,
                  onTap: () => onSelectAccepts(acceptsKey),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: palette.border)),
            ),
            padding: const EdgeInsets.only(top: 10),
            child: SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              value: activePref?.hardLimit ?? false,
              onChanged: readOnly ? null : onToggleHardLimit,
              activeTrackColor: palette.accent,
              title: Text(
                'Firm limit',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
              subtitle: Text(
                'Signals that a conflict here shouldn’t be compromised on.',
                style: AadhaTypography.caption(palette),
              ),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: noteController,
            enabled: !readOnly,
            maxLength: 240,
            maxLines: 2,
            minLines: 1,
            style: AadhaTypography.caption(palette, color: palette.ink),
            cursorColor: palette.accent,
            decoration: InputDecoration(
              hintText: 'Optional context (e.g. only on weekends)',
              hintStyle: AadhaTypography.caption(palette),
              filled: true,
              fillColor: palette.surfaceSubtle,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: palette.accent, width: 1.2),
              ),
            ),
            onChanged: onNoteChanged,
          ),
        ],
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const _OptionChip({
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

class _UnknownTopicCard extends StatelessWidget {
  const _UnknownTopicCard({
    required this.pref,
    required this.readOnly,
    required this.palette,
    required this.onRemove,
  });

  final M3Preference pref;
  final bool readOnly;
  final AadhaPalette palette;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (pref.doesKey != null) 'Does: ${pref.doesKey}',
      if (pref.acceptsKey != null) 'Accepts: ${pref.acceptsKey}',
      if (pref.hardLimit) 'Firm limit',
      if (pref.note != null && pref.note!.trim().isNotEmpty) pref.note!.trim(),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: palette.surfaceSubtle,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  M3Formatting.humanizeKey(pref.topicKey),
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                ),
                if (details.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    details.join(' · '),
                    style: AadhaTypography.caption(palette),
                  ),
                ],
              ],
            ),
          ),
          if (!readOnly)
            IconButton(
              tooltip: 'Remove saved preference',
              onPressed: onRemove,
              icon: Icon(
                Icons.close_rounded,
                size: 18,
                color: palette.inkMuted,
              ),
            ),
        ],
      ),
    );
  }
}
