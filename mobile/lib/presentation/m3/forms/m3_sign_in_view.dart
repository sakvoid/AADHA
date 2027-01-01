import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_living/contracts/m3_discovery.dart';

import '../../components/aadha_mark.dart';
import '../../components/aadha_primitives.dart';
import '../../theme/aadha_theme.dart';
import '../m3_formatting.dart';

/// Phone + OTP + age-verification sign-in screen for AADHA M3.
///
/// Clears sensitive OTP input when leaving the screen or changing the phone
/// number. Never stores, logs, or echoes OTP codes, and never fakes success
/// or displays unconnected resend controls.
class M3SignInView extends StatefulWidget {
  const M3SignInView({
    super.key,
    required this.state,
    required this.onAction,
  });

  final M3UiState state;
  final ValueChanged<M3ActionEvent> onAction;

  @override
  State<M3SignInView> createState() => _M3SignInViewState();
}

class _M3SignInViewState extends State<M3SignInView> {
  final TextEditingController _prefixController =
      TextEditingController(text: '+91');
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  DateTime? _birthDate;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final existingName = widget.state.profileName;
    if (existingName != null && existingName.isNotEmpty) {
      _nameController.text = existingName;
    }
  }

  @override
  void didUpdateWidget(covariant M3SignInView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Wipe sensitive OTP field whenever we return to the phone entry step.
    if (oldWidget.state.signInStep == M3SignInStep.code &&
        widget.state.signInStep == M3SignInStep.phone) {
      _otpController.clear();
      _localError = null;
    }
    if (oldWidget.state.profileName != widget.state.profileName &&
        _nameController.text.isEmpty &&
        widget.state.profileName != null) {
      _nameController.text = widget.state.profileName!;
    }
  }

  @override
  void dispose() {
    _otpController.clear();
    _prefixController.dispose();
    _phoneController.dispose();
    _otpController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _submitPhone() {
    final prefixRaw = _prefixController.text.trim();
    final numberDigits =
        _phoneController.text.replaceAll(RegExp(r'[^0-9]'), '');
    final prefixDigits = prefixRaw.replaceAll(RegExp(r'[^0-9]'), '');

    if (prefixDigits.isEmpty || prefixDigits.length > 4) {
      setState(() {
        _localError = 'Enter a valid country code (for example, +91).';
      });
      return;
    }
    if (numberDigits.length < 6 || numberDigits.length > 14) {
      setState(() {
        _localError = 'Enter a valid mobile number.';
      });
      return;
    }

    final normalizedPrefix = '+$prefixDigits';
    setState(() => _localError = null);
    widget.onAction(
      M3ActionEvent(
        M3Action.requestOtp,
        phone: '$normalizedPrefix$numberDigits',
      ),
    );
  }

  void _handleChangePhone() {
    _otpController.clear();
    setState(() => _localError = null);
    widget.onAction(const M3ActionEvent(M3Action.changePhone));
  }

  Future<void> _pickBirthDate() async {
    final now = M3Formatting.dateOnly(DateTime.now());
    final defaultInitial = DateTime(now.year - 24, now.month, now.day);
    final initial = _birthDate ?? defaultInitial;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(now) ? now : initial,
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      helpText: 'Date of birth (18+ required)',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _birthDate = M3Formatting.dateOnly(picked);
      _localError = null;
    });
  }

  void _submitCode() {
    // Preserve leading zeroes by keeping OTP strictly as a String.
    final code = _otpController.text.trim();
    final name = _nameController.text.trim();
    final birthDate = _birthDate;

    if (code.length < 4 || code.length > 8) {
      setState(() {
        _localError = 'Enter the numeric verification code we sent you.';
      });
      return;
    }
    if (name.isEmpty) {
      setState(() {
        _localError = 'Enter the display name flatmates will see.';
      });
      return;
    }
    if (birthDate == null) {
      setState(() {
        _localError = 'Select your date of birth to confirm you are 18+.';
      });
      return;
    }

    setState(() => _localError = null);
    widget.onAction(
      M3ActionEvent(
        M3Action.verifyOtp,
        otp: code,
        profileName: name,
        birthDate: birthDate,
      ),
    );
  }

  String? get _resolvedError {
    if (_localError != null) return _localError;
    final code = widget.state.errorCode;
    final feedback = widget.state.feedback;
    if (code != null && code.isNotEmpty) {
      return M3Formatting.formatErrorCode(code, feedback);
    }
    return feedback;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AadhaPalette.of(context);
    final isCodeStep = widget.state.signInStep == M3SignInStep.code;
    final busy = widget.state.busy;
    final errorText = _resolvedError;
    final isErrorTone = widget.state.errorCode != null || _localError != null;
    final birthDate = _birthDate;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AadhaTokens.pagePadding,
              12,
              AadhaTokens.pagePadding,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                const AadhaMark(size: 40, gap: 4),
                const SizedBox(height: 22),
                Text(
                  isCodeStep ? 'VERIFICATION CODE' : 'WELCOME TO AADHA',
                  style: AadhaTypography.eyebrow(
                    palette,
                    color: palette.accent,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isCodeStep
                      ? 'Confirm it’s really you.'
                      : 'Who would you share a home with?',
                  style: AadhaTypography.displaySerif(palette, size: 32),
                ),
                const SizedBox(height: 10),
                Text(
                  isCodeStep
                      ? 'Enter the code sent to ${widget.state.maskedPhone ?? 'your mobile number'}. Your phone number and date of birth stay private.'
                      : 'Start with your mobile number. We use it only to keep households accountable and never show it publicly.',
                  style: AadhaTypography.body(palette),
                ),
                const SizedBox(height: 28),
                if (!isCodeStep) ...[
                  Text(
                    'MOBILE NUMBER',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 8),
                  AutofillGroup(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 88,
                          child: Semantics(
                            label: 'Country calling code',
                            child: TextField(
                              controller: _prefixController,
                              enabled: !busy,
                              keyboardType: TextInputType.phone,
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9+]'),
                                ),
                                LengthLimitingTextInputFormatter(5),
                              ],
                              textAlign: TextAlign.center,
                              style: AadhaTypography.body(
                                palette,
                                color: palette.ink,
                                weight: FontWeight.w600,
                              ),
                              cursorColor: palette.accent,
                              decoration: _fieldDecoration(
                                palette,
                                hintText: '+91',
                              ),
                              onChanged: (_) {
                                if (_localError != null) {
                                  setState(() => _localError = null);
                                }
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _phoneController,
                            enabled: !busy,
                            keyboardType: TextInputType.phone,
                            autofillHints: const [
                              AutofillHints.telephoneNumberNational,
                            ],
                            textInputAction: TextInputAction.done,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9 ]'),
                              ),
                              LengthLimitingTextInputFormatter(16),
                            ],
                            style: AadhaTypography.body(
                              palette,
                              color: palette.ink,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                            cursorColor: palette.accent,
                            decoration: _fieldDecoration(
                              palette,
                              hintText: '98765 43210',
                            ),
                            onSubmitted: (_) => busy ? null : _submitPhone(),
                            onChanged: (_) {
                              if (_localError != null) {
                                setState(() => _localError = null);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.state.maskedPhone ?? 'Sent to your phone',
                          style: AadhaTypography.caption(
                            palette,
                            color: palette.inkSecondary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: busy ? null : _handleChangePhone,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 44),
                          foregroundColor: palette.accent,
                        ),
                        child: const Text(
                          'Change phone',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ONE-TIME CODE',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 8),
                  AutofillGroup(
                    child: Semantics(
                      label: 'One-time verification code',
                      textField: true,
                      child: TextField(
                        controller: _otpController,
                        enabled: !busy,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                        style: AadhaTypography.amount(
                          palette,
                          size: 22,
                          color: palette.ink,
                        ).copyWith(letterSpacing: 6),
                        cursorColor: palette.accent,
                        decoration: _fieldDecoration(
                          palette,
                          hintText: '000000',
                        ),
                        onChanged: (_) {
                          if (_localError != null) {
                            setState(() => _localError = null);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  AadhaTextField(
                    label: 'Display name',
                    hintText: 'How future flatmates should address you',
                    controller: _nameController,
                    enabled: !busy,
                    onChanged: (_) {
                      if (_localError != null) {
                        setState(() => _localError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'DATE OF BIRTH',
                    style: AadhaTypography.eyebrow(palette),
                  ),
                  const SizedBox(height: 8),
                  Semantics(
                    button: true,
                    enabled: !busy,
                    label: birthDate == null
                        ? 'Select date of birth'
                        : 'Date of birth ${M3Formatting.formatDate(birthDate)}',
                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(AadhaTokens.radiusControl),
                      onTap: busy ? null : _pickBirthDate,
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AadhaTokens.minTouchTarget + 4,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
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
                                birthDate == null
                                    ? 'Select date of birth'
                                    : M3Formatting.formatDate(birthDate),
                                style: AadhaTypography.body(
                                  palette,
                                  color: birthDate == null
                                      ? palette.inkMuted
                                      : palette.ink,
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
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'AADHA is for adults 18 and older. Your date of birth is checked once and never shown on listings or profiles.',
                    style: AadhaTypography.caption(palette),
                  ),
                ],
                if (errorText != null && errorText.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isErrorTone
                            ? palette.warningBackground
                            : palette.surfaceSubtle,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isErrorTone
                                ? Icons.error_outline_rounded
                                : Icons.info_outline_rounded,
                            size: 17,
                            color: isErrorTone
                                ? palette.warningInk
                                : palette.inkSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              errorText,
                              style: AadhaTypography.caption(
                                palette,
                                color: isErrorTone
                                    ? palette.warningInk
                                    : palette.inkSecondary,
                              ),
                            ),
                          ),
                        ],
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
              label: isCodeStep ? 'Verify & continue' : 'Send code',
              loading: busy,
              onPressed: busy
                  ? null
                  : (isCodeStep ? _submitCode : _submitPhone),
            ),
          ],
        ),
      ],
    );
  }

  InputDecoration _fieldDecoration(
    AadhaPalette palette, {
    required String hintText,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: AadhaTypography.body(palette, color: palette.inkMuted),
      filled: true,
      fillColor: palette.surfaceElevated,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
        borderSide: BorderSide(color: palette.borderStrong),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
        borderSide: BorderSide(color: palette.accent, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AadhaTokens.radiusControl),
        borderSide: BorderSide(color: palette.border),
      ),
    );
  }
}
