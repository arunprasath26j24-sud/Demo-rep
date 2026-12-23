# Lexivo — Implementation Plan

## Goal (from Statement & Outcome)
- **Statement:** Learners may find it difficult to practise or apply vocabulary builder without clear examples and regular guidance. This app offers focused learning material and practice activities to build confidence and understanding.
- **Outcome:** Learners can search and study vocabulary builder with examples or practice activities, check their understanding, and revisit saved items.
- **App name:** Lexivo (`lexivo`)
- **Working folder:** `Source-Code/` (Flutter project lives and runs here)
- **Template:** `D:\wr project\Common-Template` (local)

## Screens & Bottom Navigation
Bottom navigation (4 tabs, Material 3 NavigationBar):
1. **Learn** — browse vocabulary cards (word, meaning, part of speech, example) with guided "next/previous" flow.
2. **Search** — search/filter words by term/meaning; open word detail.
3. **Practice** — short quiz activities (meaning match / example fill) with immediate feedback and score.
4. **Saved** — revisit bookmarked words and review progress.

Supporting screen: **Word Detail** (opened from Learn/Search/Saved) showing definition, example, save toggle, "mark as practiced".

## Data Model & Local Persistence (offline-first)
- `Word` model: `id`, `term`, `partOfSpeech`, `definition`, `example`, `isSaved` (bool), `isPracticed` (bool).
- Seed data: bundled `assets/data/words.json` (~20-30 curated vocabulary entries with examples).
- Persistence: `shared_preferences` to store saved IDs and practiced IDs locally (offline-first; no network). Repository merges seed data + persisted state on load.
- State: simple `ChangeNotifier`-based app state (no external backend).

## Theme & Folder Structure (`Source-Code/lib/`)
- Material 3, light + dark themes, seeded color scheme (`ColorScheme.fromSeed`), consistent typography.
```
lib/
  main.dart
  app.dart                     # MaterialApp, theme, routes
  theme/app_theme.dart         # light/dark ThemeData
  models/word.dart
  data/word_repository.dart    # loads seed JSON + shared_preferences
  state/app_state.dart         # ChangeNotifier (words, search, save, practice)
  screens/
    home_shell.dart            # NavigationBar + indexed stack
    learn_screen.dart
    search_screen.dart
    practice_screen.dart
    saved_screen.dart
    word_detail_screen.dart
  widgets/
    word_card.dart
    practice_card.dart
    empty_state.dart
assets/
  data/words.json
test/
  word_model_test.dart
  word_repository_test.dart
```

## Milestones (commit-ready increments)
| Milestone | Delivers | Screenshot |
|---|---|---|
| M1 | Scaffold Flutter app in `Source-Code/`, Material 3 light/dark theme, bottom-nav shell with 4 tab placeholders, app name/branding | `01-shell.png` (home/learn shell) |
| M2 | `Word` model, bundled `words.json`, repository + `AppState` loading data (offline-first) | `02-learn.png` (Learn list populated) |
| M3 | Learn + Search screens working (browse, search/filter, word detail with example) | `03-search.png` (search/detail view) |
| M4 | Practice screen with quiz activities + answer feedback + score/progress | `04-practice.png` (practice question/feedback) |
| M5 | Saved screen, save/practice toggles persisted via `shared_preferences`, revisit flow | `05-saved.png` (saved items) |
| M6 | Polish (empty states, dark mode check), widget/model tests, `flutter analyze` clean, README/apk notes | `06-dark.png` (dark mode or final view) |

## Verification (each milestone)
- `flutter analyze` (from `Source-Code/`) — must be clean.
- `flutter test` (from `Source-Code/`) — must pass (tests added by M2/M6; earlier milestones: run if tests exist).
- Manual smoke: `flutter run -d chrome --web-port=8080` and confirm the milestone screen works.

## Risks / Open Questions
- **Python broken (MS Store alias)** on this machine — changelog helper script needs a real Python; may need `py` launcher or manual changelog update if unavailable.
- **No adb/Android device** detected; APK build possible if Android SDK is configured, but install/launch on device may not be verifiable. Chrome is available for screenshots.
- **`shared_preferences` web support** works, but storage is browser-local; acceptable for this offline-first demo.
- **Package name/ID**: will use `com.example.lexivo` unless you specify a different org ID.
- **Word content**: seed list will be original/sample educational content (no copyrighted dictionary data).
- **Scope control**: keep to the stated outcome (search/study/practice/save/revisit) — no accounts, no backend, no AI generation. 

**Awaiting approval before writing any app code.**