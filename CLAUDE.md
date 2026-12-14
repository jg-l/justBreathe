# CLAUDE.md

## Intended project

- **Name:** justBreathe
- **Purpose:** A minimal meditation app: a timer, a gong, a breathing animation (Zen Mode), and guided box breathing (the Box card). No accounts, no tracking.
- **Stack:** Flutter 3.50 / Dart 3.8 (null safe), Riverpod for state, `intl_utils` for localization (English, French). iOS first; Android is parked.

## Branches

- **Integration branch:** `dev`. All work goes here.
- **Production:** `master`. Merged from `dev` only when the user asks.

## Commands

- **Full gate:** `flutter analyze && flutter test`
- **Test:** `flutter test` (unit and widget tests under `test/`, including `test/held_out/`)
- **On-device tests:** `flutter test integration_test` (needs a simulator or device; not part of the gate)
- **Codegen:** `dart run build_runner build` (the `copy_with_extension` parts) and `dart run intl_utils:generate` after editing `lib/l10n/*.arb`. The generator writes `import 'package:flutter/material.dart';` (deprecated, fails the analyzer) at the top of `lib/generated/l10n.dart`: change it back to `package:material_ui/material_ui.dart`

`test/flutter_test_config.dart` keeps the suite off the network and loads the
bundled fonts from `google_fonts/`; fonts are never fetched at runtime.

@.claude/skills/spec/workflow.md
@.claude/skills/spec/guidelines.md
