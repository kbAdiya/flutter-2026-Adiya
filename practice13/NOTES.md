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

## Level 4 — Extract Widgets

I extracted UsersHeader, UserList, UserTile, ErrorView, EmptyState and OfflineBanner into separate StatelessWidgets.

A separate widget can have a const constructor, its own rebuild scope, and can appear independently in Flutter DevTools. It can also be tested separately, unlike a simple helper method.

I added a widget test that verifies the offline error message, the Retry button and the loading indicator.

I temporarily changed the Retry button label to "Try again". The widget test failed as expected. After restoring the original label, all eight tests passed.

I also extracted widgets from LoginScreen, SettingsScreen,
NewUserScreen and UserDetailScreen to keep build() methods
short and readable.

The city filter was extracted from SettingsScreen because
that is where the filter was implemented in my previous
practice.

The existing validation, navigation, authentication,
URL launching and token copying functionality was preserved.

## Level 5 — Read a Trace

### Reproducing the bug

I intentionally changed the latitude of user 1 from a String to a double in FakeUserRepository.

Expected value: `"lat": "-37.3159"`

Incorrect value: `"lat": -37.3159"`

### Stack trace

```text
Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast
#0 new Geo.fromJson (package:practice11/features/users/user.dart:9:37)
#1 new Address.fromJson (package:practice11/features/users/user.dart:40:16)
#2 new User.fromJson (package:practice11/features/users/user.dart:88:24)
#3 FakeUserRepository.getAll (package:practice11/features/users/fake_user_repository.dart:66:34)
<asynchronous suspension>
#4 UsersModel.load (package:practice11/features/users/users_model.dart:29:22)
<asynchronous suspension>
```

### Stack trace analysis

**Message:** The application received a double when a String was expected.

**First frame:** Geo.fromJson in user.dart, line 9, column 37.

**Path:** Geo.fromJson → Address.fromJson → User.fromJson → FakeUserRepository.getAll → UsersModel.load.

**Asynchronous suspension:** The execution passed through asynchronous operations in FakeUserRepository.getAll and UsersModel.load.

**Incorrect data:** The address.geo.lat field of user 1 contained a double instead of a String.

### Error handling

Geo.fromJson is the correct place to throw the error because it defines the expected JSON data types. However, it is the wrong place to handle a server response error.

The repository should convert TypeError into BadResponseException so that UsersModel can handle the error and the screen can display an error message instead of producing an unhandled exception.

My HttpUserRepository already implemented this exception mapping in the previous practice.

### Regression tests

I added two tests to reproduce and verify the latitude bug:

- Geo.fromJson throws TypeError when latitude is a double.
- HttpUserRepository converts invalid latitude data into
  BadResponseException.

After restoring FakeUserRepository and switching back to
HttpUserRepository, all 10 tests passed in 7 seconds.