# Feature handoff

Use one copy per batch. Paste concrete paths or test evidence where available. Mark unrun checks as pending.

| Before UI work | Fill in |
| --- | --- |
| Batch and user goal | |
| Canonical state and action files, revision | |
| Widget name and destination path | |
| Sample states and expected outputs | |
| Owned files and dependencies | |

| AI Studio delivery | Fill in |
| --- | --- |
| Dart files or separate visual references | |
| Interactions and emitted actions | |
| Large text, slow network, empty, denied and error states | |
| Proposed additions to the contract | |
| Known issues and uncompiled code | |

| Codex integration | Fill in |
| --- | --- |
| Changed files and review commit | |
| Flutter analyser, tests and API checks | |
| Android device or emulator, result and evidence | |
| iPhone device or simulator, result and evidence | |
| Web guest result, if applicable | |
| Missing checks, owner and next action | |

Choose one status for each target. **Passed** requires observed evidence. **Failed** needs a reproducible issue. **Pending** needs the missing dependency. A feature is ready for sign-off only after both mobile targets meet that batch’s acceptance checks.
