# Practice 15 — CV feedback

CV: [docs/cv.pdf](docs/cv.pdf)

Ask both reviewers the same question: “What would you ask me first in an interview after reading this CV?” Record their answers in their own words.

- Person who hires developers: _Awaiting feedback._
- Person who does not hire developers: _Awaiting feedback._

## Interview preparation

Questions 10 and 14 are identified in Practice 15. The other 18 are rehearsal questions drawn from earlier course topics. After timing the answers, mark any that take more than 40 seconds or start with “it depends” in [INTERVIEW.md](INTERVIEW.md).

Checks against the earlier slides:

- Lecture 9, slides 16–19: distinguish listening with `watch` from getting a value with `read` and tracking one field with `select`.
- Lecture 10, slides 16 and 19–20: keep the future outside `build` and cancel a manual stream subscription in `dispose`.
- Lecture 11, slides 11 and 13: a JSON value can arrive as either `int` or `double`. Use `num` and convert explicitly for a `double` field.
- Lecture 14, slides 6–8: Android uses separate version name and version code values. A hard-coded Gradle value takes precedence when it replaces Flutter's configuration.

## CV skill references

- Flutter, Dart, forms and navigation: [workshop form](../lab1/lib/screens/form_screen.dart) and [navigation](../lab1/lib/screens/shell.dart).
- Provider and ChangeNotifier: [users model](../practice14/lib/features/users/users_model.dart) and [users screen](../practice14/lib/features/users/users_screen.dart).
- REST, JSON and storage: [API client](../practice14/lib/core/api/api_client.dart), [user model](../practice14/lib/features/users/user.dart), [preferences](../practice14/lib/features/settings/settings_model.dart), [secure storage](../practice14/lib/core/storage/secure_store.dart) and [file cache](../practice14/lib/features/users/users_cache.dart).
- Unit and widget tests: [user model test](../practice14/test/features/users/user_test.dart) and [users screen test](../practice14/test/features/users/users_screen_test.dart).
