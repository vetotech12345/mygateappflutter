# Localization (English / हिन्दी)

The app uses Flutter's `gen-l10n`. Strings live in two ARB files:

| File | Purpose |
| --- | --- |
| `lib/l10n/app_en.arb` | English (template). Placeholders are declared here (`@key`). |
| `lib/l10n/app_hi.arb` | Hindi. Must have exactly the same keys (`test/unit/l10n_test.dart` checks it). |

`flutter pub get` / `flutter run` regenerate `lib/l10n/app_localizations*.dart`; run
`flutter gen-l10n` after editing an ARB file by hand.

The language is chosen in **Profile → Settings → Language** (Phone language / English /
हिन्दी) and saved on the device. "Phone language" gives Hindi on a Hindi phone, else English.

Hindi is for the guard app only. A signed-in resident always gets English (`appLocaleProvider`
in `lib/app/locale_controller.dart`) and has no Language setting. The saved choice is kept, so
a guard signing in on the same phone gets Hindi back. The sign-in screens follow the saved
choice, because the role is not known yet.

## Using strings

* In widgets: `context.l10n.someKey` (import `lib/l10n/l10n.dart`).
* Without a `BuildContext` (enum labels in `*_ui.dart`, formatters, validators):
  `CurrentStrings.value.someKey`. The app root sets it on every build, so it follows the
  chosen language; in unit tests and the mock server it stays English.
* Dates and times: always go through `Formatters` (`time`, `smartDateTime`, `relative`,
  `duration`...). They use Hindi month/day names and words ("आज", "5 मिनट पहले") in Hindi.
* Counts: use an ICU plural message, e.g.
  `"packagesCount": "{count, plural, =1{1 package} other{{count} packages}}"`, not
  `Formatters.plural` (English only).
* Form validation: `Validators.*` messages are translated; pass a translated field name,
  e.g. `Validators.personName(v, field: context.l10n.visitorName)`.
* App error messages (`NetworkException`, timeouts...) are translated by
  `exception.localizedMessage(l10n)`; `ErrorView` and `context.showError` already do this.

## What is translated

* The whole guard app: sign-in, home, entry hub, history, profile and settings, visitor /
  delivery / staff / gate pass / kid pass / SOS flows and their detail screens, notifications,
  society screens, vehicles & parking, offline banner, errors, dates and validation.
* Status labels used by both roles (visitor, delivery, staff, passes, alerts, parking).

## Not translated (on purpose or not yet)

* Resident-only screens (complaints, notices, polls, events, family, pets, directory, help,
  parking requests, amenities, bills...): residents use the app in English only.
* Text that comes from the server: notification titles/bodies, server error messages,
  activity and timeline entries, society/rate/area names. The backend sends these in English.
* Share messages residents send to visitors or carriers (invite text, gate pass text):
  the receiver may not read Hindi.
* Mock-mode / developer banners and the demo tools card.

Hindi translations were written by the development team; have a native speaker review them
before the pilot, especially gendered verbs (most guard-facing text uses gender-neutral or
respectful plural forms).

## Checks

* `test/unit/l10n_test.dart`: both ARB files have the same keys; app errors are translated.
* `test/widget/guard_accessibility_test.dart`: every guard screen (and sign-in) opens in Hindi
  and English at text scale 1.0 and 1.3 without layout overflow.
* `test/widget/network_and_language_test.dart`: switching the language from Profile; a
  resident stays in English and has no Language setting.
