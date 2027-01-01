import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../../theme/aadha_theme.dart';
import '../m3_formatting.dart';

/// Reusable editor for a group of monthly or move-in cost items (1–20 rows).
///
/// Enforces:
/// - Distinct representation of unknown (`amountPaise: null`, toggled via
///   "Ask resident") vs. genuine zero (`amountPaise: 0`).
/// - Pure integer rupee/paise parsing via [M3Formatting.parseRupeesToPaise]
///   (rejects negatives, multiple dots, and >2 fractional digits inline).
/// - Common key suggestions plus verbatim custom key support.
/// - Subtotals computed via [M3Formatting.sumCostInputs] only when EVERY row
///   is known; otherwise explicitly displays "Incomplete — Ask resident".
class M3CostGroupEditor extends StatefulWidget {
  const M3CostGroupEditor({
    super.key,
    required this.title,
    required this.subtitle,
    required this.commonKeys,
    required this.initialItems,
    required this.onChanged,
    this.onValidationChanged,
    this.readOnly = false,
  });

  final String title;
  final String subtitle;
  final List<String> commonKeys;
  final List<M3CostInput> initialItems;
  final ValueChanged<List<M3CostInput>> onChanged;
  final ValueChanged<bool>? onValidationChanged;
  final bool readOnly;

  @override
  State<M3CostGroupEditor> createState() => _M3CostGroupEditorState();
}

class _EditableCostRow {
  _EditableCostRow({
    required this.uid,
    required this.keyName,
    required this.isCustomKey,
    required this.askResident,
    required this.amountPaise,
    required this.keyController,
    required this.amountController,
    this.errorText,
  });

  final int uid;
  String keyName;
  bool isCustomKey;
  bool askResident;
  int? amountPaise;
  final TextEditingController keyController;
  final TextEditingController amountController;
  String? errorText;

  void dispose() {
    keyController.dispose();
    amountController.dispose();
  }

  M3CostInput toCostInput() {
    final finalKey = isCustomKey ? keyController.text.trim() : keyName;
    return M3CostInput(
      key: finalKey.isEmpty ? 'item' : finalKey,
      amountPaise: askResident ? null : amountPaise,
    );
  }
}

class _M3CostGroupEditorState extends State<M3CostGroupEditor> {
  static const int _minRows = 1;
  static const int _maxRows = 20;

  final List<_EditableCostRow> _rows = [];
  int _nextUid = 1;
  bool _lastValid = true;

  @override
  void initState() {
    super.initState();
    _seedRows(widget.initialItems);
  }

  @override
  void didUpdateWidget(covariant M3CostGroupEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialItems != widget.initialItems &&
        !_matchesCurrent(widget.initialItems)) {
      for (final row in _rows) {
        row.dispose();
      }
      _rows.clear();
      _seedRows(widget.initialItems);
    }
  }

  bool _matchesCurrent(List<M3CostInput> incoming) {
    if (incoming.length != _rows.length) return false;
    for (var i = 0; i < incoming.length; i++) {
      final a = incoming[i];
      final b = _rows[i].toCostInput();
      if (a.key != b.key || a.amountPaise != b.amountPaise) return false;
    }
    return true;
  }

  void _seedRows(List<M3CostInput> source) {
    final items = source.isEmpty
        ? [M3CostInput(key: widget.commonKeys.first, amountPaise: null)]
        : source;
    for (final item in items) {
      final isKnownCommon = widget.commonKeys.contains(item.key);
      _rows.add(
        _EditableCostRow(
          uid: _nextUid++,
          keyName: item.key,
          isCustomKey: !isKnownCommon,
          askResident: item.amountPaise == null,
          amountPaise: item.amountPaise,
          keyController: TextEditingController(
            text: isKnownCommon ? '' : item.key,
          ),
          amountController: TextEditingController(
            text: M3Formatting.paiseToInput(item.amountPaise),
          ),
        ),
      );
    }
    _revalidateAndEmit(notifyParent: false);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _revalidateAndEmit({bool notifyParent = true}) {
    var allValid = true;
    for (final row in _rows) {
      String? rowError;
      if (row.isCustomKey && row.keyController.text.trim().isEmpty) {
        rowError = 'Enter a label for this custom cost item.';
        allValid = false;
      } else if (!row.askResident) {
        final raw = row.amountController.text.trim();
        if (raw.isEmpty) {
          rowError = 'Enter an amount (0 is allowed) or turn on “Ask resident”.';
          row.amountPaise = null;
          allValid = false;
        } else {
          try {
            row.amountPaise = M3Formatting.parseRupeesToPaise(raw);
          } on FormatException catch (err) {
            row.amountPaise = null;
            rowError = err.message;
            allValid = false;
          }
        }
      } else {
        row.amountPaise = null;
      }
      row.errorText = rowError;
    }

    if (notifyParent) {
      widget.onChanged(_rows.map((r) => r.toCostInput()).toList());
    }
    if (_lastValid != allValid) {
      _lastValid = allValid;
      widget.onValidationChanged?.call(allValid);
    } else if (!notifyParent) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onValidationChanged?.call(allValid);
      });
    }
  }

  void _addRow() {
    if (widget.readOnly || _rows.length >= _maxRows) return;
    final usedKeys = _rows.map((r) => r.keyName).toSet();
    final nextCommon = widget.commonKeys.firstWhere(
      (k) => !usedKeys.contains(k),
      orElse: () => '',
    );
    final isCustom = nextCommon.isEmpty;
    setState(() {
      _rows.add(
        _EditableCostRow(
          uid: _nextUid++,
          keyName: isCustom ? '' : nextCommon,
          isCustomKey: isCustom,
          askResident: true,
          amountPaise: null,
          keyController: TextEditingController(),
          amountController: TextEditingController(),
        ),
      );
      _revalidateAndEmit();
    });
  }

  void _removeRow(int index) {
    if (widget.readOnly || _rows.length <= _minRows) return;
    setState(() {
      final removed = _rows.removeAt(index);
      removed.dispose();
      _revalidateAndEmit();
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final costInputs = _rows.map((r) => r.toCostInput()).toList();
    final subtotal = M3Formatting.sumCostInputs(costInputs);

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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title.toUpperCase(),
                      style: AadhaTypography.eyebrow(
                        palette,
                        color: palette.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: AadhaTypography.caption(palette),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_rows.length}/$_maxRows',
                style: AadhaTypography.monoMeta(palette),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < _rows.length; i++) ...[
            _CostRowTile(
              key: ValueKey(_rows[i].uid),
              row: _rows[i],
              index: i,
              commonKeys: widget.commonKeys,
              canRemove: !widget.readOnly && _rows.length > _minRows,
              readOnly: widget.readOnly,
              palette: palette,
              onSelectCommonKey: (key) => setState(() {
                _rows[i].isCustomKey = false;
                _rows[i].keyName = key;
                _rows[i].keyController.clear();
                _revalidateAndEmit();
              }),
              onSelectCustomKey: () => setState(() {
                _rows[i].isCustomKey = true;
                _rows[i].keyName = _rows[i].keyController.text.trim();
                _revalidateAndEmit();
              }),
              onCustomKeyChanged: (_) => setState(() {
                _rows[i].keyName = _rows[i].keyController.text.trim();
                _revalidateAndEmit();
              }),
              onToggleAskResident: (value) => setState(() {
                _rows[i].askResident = value;
                if (value) {
                  _rows[i].amountPaise = null;
                }
                _revalidateAndEmit();
              }),
              onAmountChanged: (_) => setState(() {
                _revalidateAndEmit();
              }),
              onRemove: () => _removeRow(i),
            ),
            if (i < _rows.length - 1) ...[
              const SizedBox(height: 12),
              Divider(height: 1, color: palette.border),
              const SizedBox(height: 12),
            ],
          ],
          if (!widget.readOnly && _rows.length < _maxRows) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _addRow,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                foregroundColor: palette.ink,
                side: BorderSide(color: palette.borderStrong),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                ),
              ),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                'Add cost row',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: palette.ink,
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: subtotal == null
                  ? palette.warningBackground
                  : palette.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    subtotal == null ? 'Subtotal status' : 'Known subtotal',
                    style: AadhaTypography.caption(
                      palette,
                      color: subtotal == null
                          ? palette.warningInk
                          : palette.inkSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    subtotal == null
                        ? 'Incomplete — Ask resident'
                        : M3Formatting.formatPaise(subtotal),
                    textAlign: TextAlign.end,
                    style: AadhaTypography.amount(
                      palette,
                      size: 15.5,
                      isUnknown: subtotal == null,
                      color: subtotal == null
                          ? palette.warningInk
                          : palette.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CostRowTile extends StatelessWidget {
  const _CostRowTile({
    super.key,
    required this.row,
    required this.index,
    required this.commonKeys,
    required this.canRemove,
    required this.readOnly,
    required this.palette,
    required this.onSelectCommonKey,
    required this.onSelectCustomKey,
    required this.onCustomKeyChanged,
    required this.onToggleAskResident,
    required this.onAmountChanged,
    required this.onRemove,
  });

  final _EditableCostRow row;
  final int index;
  final List<String> commonKeys;
  final bool canRemove;
  final bool readOnly;
  final AadhaPalette palette;
  final ValueChanged<String> onSelectCommonKey;
  final VoidCallback onSelectCustomKey;
  final ValueChanged<String> onCustomKeyChanged;
  final ValueChanged<bool> onToggleAskResident;
  final ValueChanged<String> onAmountChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'ITEM ${index + 1}',
                style: AadhaTypography.monoMeta(palette, size: 9.5),
              ),
            ),
            if (canRemove)
              IconButton(
                tooltip: 'Remove cost item ${index + 1}',
                onPressed: onRemove,
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: palette.inkMuted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final keyName in commonKeys)
              _KeyChip(
                label: M3Formatting.formatCostKey(keyName),
                selected: !row.isCustomKey && row.keyName == keyName,
                enabled: !readOnly,
                palette: palette,
                onTap: () => onSelectCommonKey(keyName),
              ),
            _KeyChip(
              label: 'Custom',
              selected: row.isCustomKey,
              enabled: !readOnly,
              palette: palette,
              onTap: onSelectCustomKey,
            ),
          ],
        ),
        if (row.isCustomKey) ...[
          const SizedBox(height: 10),
          TextField(
            controller: row.keyController,
            enabled: !readOnly,
            style: AadhaTypography.caption(palette, color: palette.ink),
            cursorColor: palette.accent,
            decoration: InputDecoration(
              hintText: 'Custom item key (e.g. parking, society_fee)',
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
            onChanged: onCustomKeyChanged,
          ),
        ],
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScale = MediaQuery.textScalerOf(context).scale(1);
            final stack = constraints.maxWidth < 290 || textScale > 1.35;
            final amountField = TextField(
              controller: row.amountController,
              enabled: !readOnly && !row.askResident,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              style: AadhaTypography.amount(
                palette,
                size: 16,
                color: row.askResident ? palette.inkMuted : palette.ink,
              ),
              cursorColor: palette.accent,
              decoration: InputDecoration(
                prefixText: row.askResident ? null : '₹ ',
                prefixStyle: AadhaTypography.amount(
                  palette,
                  size: 16,
                  color: palette.inkSecondary,
                ),
                hintText: row.askResident ? 'Ask resident' : '0',
                hintStyle: AadhaTypography.caption(
                  palette,
                  color: row.askResident
                      ? palette.warningInk
                      : palette.inkMuted,
                ),
                filled: true,
                fillColor: row.askResident
                    ? palette.surfaceSubtle
                    : palette.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.borderStrong),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.accent, width: 1.3),
                ),
                disabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: palette.border),
                ),
              ),
              onChanged: onAmountChanged,
            );
            final askToggle = Semantics(
              toggled: row.askResident,
              enabled: !readOnly,
              label: 'Mark item ${index + 1} as Ask resident',
              child: InkWell(
                borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                onTap:
                    readOnly ? null : () => onToggleAskResident(!row.askResident),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: row.askResident
                        ? palette.warningBackground
                        : palette.surfaceSubtle,
                    borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
                    border: Border.all(
                      color: row.askResident
                          ? palette.warningInk.withValues(alpha: 0.45)
                          : palette.border,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        row.askResident
                            ? Icons.help_rounded
                            : Icons.help_outline_rounded,
                        size: 15,
                        color: row.askResident
                            ? palette.warningInk
                            : palette.inkMuted,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Ask resident',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: row.askResident
                                ? palette.warningInk
                                : palette.inkSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
            if (stack) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  amountField,
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: askToggle,
                  ),
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: amountField),
                const SizedBox(width: 10),
                askToggle,
              ],
            );
          },
        ),
        if (row.errorText != null) ...[
          const SizedBox(height: 6),
          Semantics(
            liveRegion: true,
            child: Text(
              row.errorText!,
              style: AadhaTypography.caption(palette, color: palette.warningInk),
            ),
          ),
        ],
      ],
    );
  }
}

class _KeyChip extends StatelessWidget {
  const _KeyChip({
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
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? palette.ink : palette.surfaceSubtle,
            borderRadius: BorderRadius.circular(AadhaTokens.radiusPill),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: selected ? palette.background : palette.inkSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
