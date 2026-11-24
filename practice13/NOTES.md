# Practice 13 — Where Things Go

## Level 1 — Feature-first structure

The feature-first folder structure was already implemented in my previous practices. Therefore, additional file relocation was not necessary.

I created a layer-checking script to ensure that the application follows the architecture rules.

I moved HTTP client creation into ApiClient to remove the direct HTTP package dependency from main.dart. The original constructor was preserved to support dependency injection and testing.
I temporarily added an HTTP import to users_screen.dart
to verify that the script detects architecture violations.
After removing the import, the script produced no output.

## Level 2 — Interfaces and Fakes

I separated UserRepository into an interface and two implementations: HttpUserRepository and FakeUserRepository.

UsersModel already received its repository through the constructor in the previous practice. AuthModel and SettingsModel also used constructor dependency injection, so no additional changes were needed in these models.

Without dependency injection, the first step I would not be able to write in the "NoConnection sets error" test is:

`final model = UsersModel(FakeUserRepository(fail: true));`

If the model created its own HTTP repository, I would not be able to replace it with a fake repository that simulates a connection error.

The main.dart file is the composition root. It chooses which repository implementation is passed to UsersModel.

FakeUserRepository is implemented in lib and exported through test/fakes so that the same implementation can be used for both demo mode and unit tests.

I verified that the application can display two fake users without using the real API.

## Level 3 — Unit Tests

I implemented seven unit tests for JSON parsing,
UsersModel and HTTP exception mapping.

All tests run without real network requests or disk access.

I temporarily removed error assignment from UsersModel.load().
The "NoConnection sets error" test failed as expected.
After restoring the code, all seven tests passed again.