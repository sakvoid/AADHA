import 'package:flutter/material.dart';
import 'package:shared_living/contracts/tuesday_test.dart';

import '../components/aadha_primitives.dart';
import '../theme/aadha_theme.dart';
import 'tuesday_labels.dart';

/// Dedicated interactive household rule editor (`TuesdayPage.ruleEditor`).
/// Supports drafting a new rule or editing an existing rule, clearly explaining
/// that any edit increments version and resets approvals to zero.
class TuesdayRuleEditorView extends StatefulWidget {
  const TuesdayRuleEditorView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final TuesdayUiState state;
  final ValueChanged<TuesdayActionEvent> onAction;

  @override
  State<TuesdayRuleEditorView> createState() => _TuesdayRuleEditorViewState();
}

class _TuesdayRuleEditorViewState extends State<TuesdayRuleEditorView> {
  final TextEditingController _textController = TextEditingController();
  String? _selectedRuleId;
  bool _dirty = false;

  HouseRule? get _selectedRule {
    if (_selectedRuleId == null) return null;
    for (final rule in widget.state.rules) {
      if (rule.id == _selectedRuleId) return rule;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    if (widget.state.rules.isNotEmpty) {
      final first = widget.state.rules.first;
      _selectedRuleId = first.id;
      _textController.text = first.text;
    }
  }

  @override
  void didUpdateWidget(covariant TuesdayRuleEditorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final current = _selectedRule;
    if (_selectedRuleId != null && current == null) {
      _selectedRuleId = null;
      if (!_dirty) _textController.clear();
      return;
    }
    if (current != null && !_dirty) {
      HouseRule? previous;
      for (final r in oldWidget.state.rules) {
        if (r.id == current.id) {
          previous = r;
          break;
        }
      }
      if (previous == null ||
          previous.version != current.version ||
          previous.text != current.text) {
        _textController.text = current.text;
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _selectRule(HouseRule? rule) {
    setState(() {
      _selectedRuleId = rule?.id;
      _textController.text = rule?.text ?? '';
      _dirty = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final selected = _selectedRule;
    final isEditing = selected != null;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              10,
              AadhaTokens.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selected != null
                      ? 'EDITING RULE · V${selected.version}'
                      : 'NEW HOUSE RULE',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  selected != null
                      ? 'Refine this agreement.'
                      : 'Write a rule everyone can live with.',
                  style: AadhaTypography.displaySerif(palette, size: 30),
                ),
                const SizedBox(height: 8),
                Text(
                  'A rule stays a draft until every participant approves the exact current wording.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 20),

                // Choose between existing rules or creating a fresh rule
                if (widget.state.rules.isNotEmpty) ...[
                  Text(
                    'SELECT RULE',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final rule in widget.state.rules)
                        _RuleChip(
                          label:
                              '${TuesdayLabels.topicShort(rule.topicKey)} (v${rule.version})',
                          selected: _selectedRuleId == rule.id,
                          palette: palette,
                          onTap: () => _selectRule(rule),
                        ),
                      _RuleChip(
                        label: '+ New rule',
                        selected: _selectedRuleId == null,
                        palette: palette,
                        onTap: () => _selectRule(null),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                if (selected != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: palette.warningBackground,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: palette.accent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: 17,
                          color: palette.warningInk,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Saving an edit creates version ${selected.version + 1} and clears all ${selected.approvals} existing approvals so everyone re-approves.',
                            style: AadhaTypography.caption(
                              palette,
                              color: palette.warningInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                ],

                AadhaTextField(
                  label: 'Agreed wording',
                  hintText:
                      'e.g. Overnight guests on weekends only, after checking in with the group.',
                  controller: _textController,
                  maxLines: 4,
                  onChanged: (_) => setState(() => _dirty = true),
                ),
                const SizedBox(height: 18),

                // Live calm preview
                Text('PREVIEW', style: AadhaTypography.eyebrow(palette)),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    borderRadius: BorderRadius.circular(AadhaTokens.radiusCard),
                    border: Border.all(color: palette.borderStrong),
                  ),
                  child: Text(
                    _textController.text.trim().isEmpty
                        ? 'Your proposed rule will appear here.'
                        : _textController.text.trim(),
                    style: AadhaTypography.body(
                      palette,
                      color: _textController.text.trim().isEmpty
                          ? palette.inkMuted
                          : palette.ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),

                if (selected != null) ...[
                  const SizedBox(height: 18),
                  Text(
                    'Current status: ${TuesdayLabels.ruleStatusLabel(selected.status)} · '
                    '${selected.approvals}/${selected.requiredApprovals} approvals',
                    style: AadhaTypography.caption(palette),
                  ),
                  if (selected.myPrivatePassReason != null &&
                      selected.myPrivatePassReason!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Your private pass reason: ${selected.myPrivatePassReason!}',
                      style: AadhaTypography.caption(
                        palette,
                        color: palette.inkSecondary,
                      ),
                    ),
                  ],
                ],

                if (widget.state.feedback != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    widget.state.feedback!,
                    style: AadhaTypography.caption(
                      palette,
                      color: palette.inkSecondary,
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
              label: isEditing
                  ? 'Save edit & reset approvals'
                  : 'Create draft rule',
              variant: AadhaButtonVariant.primary,
              onPressed: _textController.text.trim().isEmpty
                  ? null
                  : () {
                      final text = _textController.text.trim();
                      setState(() => _dirty = false);
                      widget.onAction(
                        TuesdayActionEvent(
                          isEditing
                              ? TuesdayAction.editRule
                              : TuesdayAction.createRule,
                          ruleId: selected?.id,
                          text: text,
                        ),
                      );
                    },
            ),
            if (selected != null) ...[
              const SizedBox(height: 8),
              LayoutBuilder(
                builder: (context, constraints) {
                  final stack = constraints.maxWidth < 260 ||
                      MediaQuery.textScalerOf(context).scale(1) > 1.6;
                  final approveBtn = AadhaButton(
                    label: 'Approve',
                    variant: AadhaButtonVariant.secondary,
                    onPressed: () => widget.onAction(
                      TuesdayActionEvent(
                        TuesdayAction.approveRule,
                        ruleId: selected.id,
                        decision: 'approve',
                      ),
                    ),
                  );
                  final passBtn = AadhaButton(
                    label: 'Pass',
                    variant: AadhaButtonVariant.outline,
                    onPressed: () => _showPrivatePassSheet(context, selected),
                  );
                  if (stack) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        approveBtn,
                        const SizedBox(height: 8),
                        passBtn,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: approveBtn),
                      const SizedBox(width: 10),
                      Expanded(child: passBtn),
                    ],
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }

  void _showPrivatePassSheet(BuildContext context, HouseRule rule) {
    final reasonController =
        TextEditingController(text: rule.myPrivatePassReason ?? '');
    showAadhaBottomSheet<void>(
      context: context,
      title: 'Pass on this rule',
      child: Builder(
        builder: (sheetContext) {
          final palette = AadhaPalette.of(sheetContext);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your reason for passing stays private and is never shown to other participants.',
                style: AadhaTypography.body(palette),
              ),
              const SizedBox(height: 14),
              AadhaTextField(
                label: 'Private reason (optional)',
                hintText: 'Only visible to you.',
                controller: reasonController,
                maxLines: 2,
              ),
              const SizedBox(height: 18),
              AadhaButton(
                label: 'Confirm pass',
                variant: AadhaButtonVariant.secondary,
                onPressed: () {
                  final reason = reasonController.text.trim();
                  Navigator.of(sheetContext).pop();
                  widget.onAction(
                    TuesdayActionEvent(
                      TuesdayAction.passRule,
                      ruleId: rule.id,
                      decision: 'pass',
                      reason: reason.isEmpty ? null : reason,
                    ),
                  );
                },
              ),
            ],
          );
        },
      ),
    ).whenComplete(reasonController.dispose);
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({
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
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
