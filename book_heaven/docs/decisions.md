# Decisions — initial draft

1. Adiya: Flutter chosen for Android app; rejected native Kotlin due to course scope.
2. Adiya: Open Library chosen for catalogue; rejected film APIs requiring an API key.
3. Adiya: MockAPI chosen for savedBooks CRUD; rejected building a custom backend.
4. Adiya: Separate catalogue and library repositories; rejected HTTP calls inside screens.
5. Adiya: Provider/ChangeNotifier for state; rejected `setState` as a global data layer.
6. Adiya: Fake repositories for offline defence; rejected hardcoded responses inside widgets.
7. Adiya: Immutable models with JSON helpers; rejected mutable maps throughout UI.
8. Adiya: Secure storage for token; rejected shared_preferences for secrets.
9. Adiya plans to store the catalogue cache in the app documents directory so it survives a restart. The temporary directory was ruled out because its files can be cleared.
10. Adiya: Server search with debounce; rejected fetching every book and filtering locally.
11. Adiya: Explicit `ApiException` types; rejected one generic error for every failure.
12. Adiya chose direct commits on `main` for the solo workflow. The alternative was adding a pull request step for each change.
