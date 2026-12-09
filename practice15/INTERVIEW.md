# Practice 15 — Interview preparation

These are rehearsal questions based on course material from Weeks 2–14. Practice 15 explicitly identifies questions 10 and 14. The other questions and their order are my practice selection.

## 20 questions

### 1. What is null safety in Dart?

Null safety separates values that can be null from values that must exist. In [`user.dart`](../practice14/lib/features/users/user.dart), a user can have a nullable `String? website`, while their name is a non-nullable `String`. A cast to `String?` accepts a string or null, but still throws if the decoded value is a number.

### 2. What is the difference between StatelessWidget and StatefulWidget?

A `StatelessWidget` has no separate mutable `State` object, while a `StatefulWidget` creates one for data that can change over its lifetime. In [`form_screen.dart`](../lab1/lib/screens/form_screen.dart), I use a stateful widget so the form can keep its controllers and draft values. Flutter can preserve the same `State` when a parent rebuilds with a widget of the same type and key at that position.

### 3. What does setState do?

`setState` marks a widget's state as needing a rebuild after a synchronous change. In [`students_future_screen.dart`](../practice10/lib/students_future_screen.dart), the compact-view switch changes `_compact` inside `setState`. I keep asynchronous work outside the callback because Flutter expects it to complete synchronously.

### 4. How do layout constraints work in Flutter?

Parents pass constraints down, children return sizes within those constraints, and parents position the children. In [`workshops_screen.dart`](../lab1/lib/screens/workshops_screen.dart), I use `LayoutBuilder` to choose between a list and a grid. The available width there comes from the parent, so the layout can adapt to a narrow panel within a wide window.

### 5. How does a screen return a result to its caller?

Navigator pushes a route and returns a future that completes when that route is popped. In [`shell.dart`](../lab1/lib/screens/shell.dart), I await `pushNamed<Workshop>` and add the returned workshop to the list. Popping without a result yields null, so the caller can treat dismissal as cancellation.

### 6. How does Flutter validate a form?

A `Form` runs its fields' validators when its `FormState.validate()` method is called. In [`form_screen.dart`](../lab1/lib/screens/form_screen.dart), I use a `GlobalKey<FormState>` to validate the workshop fields before returning a result. A validator returns an error message for invalid input or null when the field passes.

### 7. What is the difference between a Future and a Stream?

A `Future` completes once with a value or an error, while a `Stream` can deliver multiple events over time. In [`countdown_screen.dart`](../practice10/lib/countdown_screen.dart), a `Stream<int>` delivers successive countdown values. When I subscribe manually, I cancel the subscription in `dispose` so its listener stops receiving events after the screen is removed.

### 8. Why do you check mounted after await?

`mounted` tells me whether a `State` is still attached to the widget tree. In [`detail_screen.dart`](../lab1/lib/screens/detail_screen.dart), I check it after waiting for the edit screen to return a workshop. The original screen can be removed while the future is pending, which makes a later call to `setState` invalid.

### 9. What is ChangeNotifier?

`ChangeNotifier` lets a model publish state changes to registered listeners. In [`users_model.dart`](../practice14/lib/features/users/users_model.dart), I call `notifyListeners()` when loading starts and again when it finishes. Changing a field alone does not notify listeners, so the model groups related field changes before announcing the new state.

### 10. What is the difference between watch, read and select?

`watch` subscribes to the provided object, `read` retrieves it without subscribing, and `select` subscribes to a derived value. In Practice 9, I use `select` for the count badge in [`cart_badge.dart`](../practice9/lib/cart_badge.dart) and `read` for the Add action in [`books_screen.dart`](../practice9/lib/books_screen.dart). Increasing the quantity of an existing title does not rebuild the badge through that subscription because the selected count of distinct titles stays the same.

### 11. Why keep a Future in a State field when using FutureBuilder?

`FutureBuilder` builds from snapshots of an existing future as its state changes. In [`students_future_screen.dart`](../practice10/lib/students_future_screen.dart), I create the request in `initState` and replace it when Retry is pressed. Creating the future in `build` can restart the fetch on unrelated rebuilds, such as toggling compact view.

### 12. What is a repository, and why inject it?

A repository presents operations on application data through an interface that hides where the data comes from. In [`users_model.dart`](../practice14/lib/features/users/users_model.dart), I pass a `UserRepository` through the constructor and load users through it. This lets the [widget test](../practice14/test/features/users/users_screen_test.dart) control latency and failure independently of the network.

### 13. How do you handle HTTP failures in a REST client?

An HTTP client handles transport failures, response status codes and invalid response bodies as separate cases. In [`api_client.dart`](../practice14/lib/core/api/api_client.dart), I map a timeout to `NoConnectionException`, a 404 to `NotFoundException` and invalid JSON to `BadResponseException`. A response can have a successful status code and still violate the model's expected JSON structure.

### 14. How do you handle int versus double when reading JSON?

Dart's JSON decoder can return an `int` or a `double` for a JSON number, and a cast does not convert between them. In [`saved_book.dart`](../book_heaven/lib/features/library/saved_book.dart), I check that a rating is a finite `num` before converting it to an integer with `toInt()`. If the target field needs a decimal, `(value as num).toDouble()` accepts either numeric type, while a quoted number needs separate validation and parsing.

### 15. How does an offline cache work?

An offline cache keeps previously fetched data locally so the app can display it when the network is unavailable. In [`user_repository.dart`](../practice14/lib/features/users/user_repository.dart), a successful fetch updates the file cache and a connection failure can return that file with `fromCache: true`. If there is no cached file, the repository rethrows the connection failure so the screen can show Retry.

### 16. When should you use preferences or secure storage?

Preferences store ordinary app settings, while secure storage uses platform protections for sensitive values. In [`settings_model.dart`](../practice14/lib/features/settings/settings_model.dart) I use preferences for settings, and in [`secure_store.dart`](../practice14/lib/core/storage/secure_store.dart) I store the token through Flutter Secure Storage. Keeping the token behind a separate storage interface also lets an API test provide an in-memory token store.

### 17. How do you test your HTTP layer without a live server?

An HTTP test double returns a controlled response or throws a controlled error in place of the real client. In [`user_repository_test.dart`](../practice14/test/features/users/user_repository_test.dart), I inject `MockClient` and check that a 404 becomes `NotFoundException`. The test exercises the real repository and client error mapping because only the network transport and token storage are replaced.

### 18. How does a widget test differ from a unit test?

A unit test checks a small piece of logic, while a widget test builds a widget tree and verifies what the user can see or do. In [`users_screen_test.dart`](../practice14/test/features/users/users_screen_test.dart), I tap Retry and verify that the loading indicator appears before the error returns. Pumping a fixed amount of test time lets me observe the intermediate state before the fake request finishes.

### 19. What does --dart-define do?

`--dart-define` supplies values to Dart's compilation environment. In [`env.dart`](../practice14/lib/core/env.dart) and [`main.dart`](../practice14/lib/main.dart), I use `USE_FAKES` to choose the fake repository at startup. Changing an in-app setting cannot modify a `const` environment value already compiled into the app.

### 20. What are Android's version name and build number?

The version name is the user-facing version, and the build number is the integer Android uses to order builds. In [`about_screen.dart`](../practice14/lib/features/settings/about_screen.dart), I display both values from `PackageInfo`, with `1.0.1+2` in [`pubspec.yaml`](../practice14/pubspec.yaml) supplying the version name and build number. As I documented in [Practice 14](../practice14/NOTES.md), hard-coding Gradle's `versionCode` can override the number from the pubspec.

## Three stories

### Bug — The cart badge stopped updating

In Practice 9, I changed the cart badge to use `read` inside `build`. My first assumption was that reading the current cart would be enough to keep the number up to date. The Add button still changed the cart, but the badge stayed on the old count. Comparing the badge with `read` and `watch` showed me that the badge had stopped listening. Switching back to `watch` restored the updates. Then I used `select` so the badge would react only when the number of distinct titles changed. The habit I took from that exercise is to check what a widget subscribes to whenever the data changes but the screen stays the same.

[Experiment notes](../practice9/NOTES.md) · [Cart badge](../practice9/lib/cart_badge.dart)

### Design decision — Why I moved the cart into Provider

In Practice 9, the book list, cart screen and badge needed the same cart. One option was to keep it in a parent widget with `setState` and pass the cart values and callbacks into each screen. That would work, but every widget between the state and the place that needed it would have to pass those arguments along. I put one `Cart` in a `ChangeNotifierProvider` above the app. The Add button can read the model to perform an action, and the badge can subscribe to just the count. That keeps the state shared across routes while giving each widget control over the part it observes.

[App setup](../practice9/lib/main.dart) · [Cart model](../practice9/lib/models/cart.dart)

### What I would do differently in Lab 2 — Test the failure path first

For Lab 2, I would define the repository interface and build a controllable fake before connecting the first screen to the real API. I would use the fake to check loading, empty results, a failed request and the Retry button. In Practice 14, I already have a users-screen test that forces a connection failure and checks what the user sees when they retry. I would apply that approach earlier to Lab 2. Then when I connect the real API, I can investigate response parsing separately from the screen's state changes. I would finish by checking a real response and the offline behavior on a phone.

[Practice 14 widget test](../practice14/test/features/users/users_screen_test.dart) · [Fake repository used by the test](../practice14/test/fakes/fake_user_repository.dart)
