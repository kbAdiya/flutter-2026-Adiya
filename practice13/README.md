# Practice 13 — Where Things Go

## Overview

This practice focuses on Flutter application architecture, dependency injection, automated testing, widget extraction and debugging.

The application is based on the Users API project from previous practices.

## Level 1 — Feature-first Structure

- Feature-first folder structure.
- Separation of screens, models, repositories and API services.
- Layer validation using `tool/check_layers.sh`.

The folder structure was already implemented in previous practices.

## Level 2 — Interfaces and Fakes

- Abstract UserRepository interface.
- HttpUserRepository for real API requests.
- FakeUserRepository for testing and offline demonstration.
- Constructor dependency injection.
- main.dart as the composition root.

## Level 3 — Unit Tests

Seven unit tests were implemented:

- Valid user JSON parsing.
- Invalid ID type.
- Successful user loading.
- NoConnectionException handling.
- HTTP 404 exception mapping.
- HTTP 500 exception mapping.
- SocketException mapping.

## Level 4 — Extract Widgets

Large screens were divided into smaller reusable StatelessWidgets.

A widget test was added to verify the offline error message, Retry button and loading indicator.

## Level 5 — Read a Trace

An invalid latitude type was intentionally introduced to reproduce a TypeError.

The stack trace was analysed and documented in NOTES.md.

Two regression tests were added to verify the invalid latitude type and its conversion into BadResponseException.

## Test Summary

| Test category | Tests |
|---|---:|
| JSON parsing | 3 |
| UsersModel | 2 |
| HttpUserRepository | 4 |
| Widget testing | 1 |
| Total | 10 |

## Quality Checklist

### 1. Static analysis

```text
flutter analyze --no-pub

Analyzing practice13...
No issues found! (ran in 4.2s)
```

### 2. Code formatting

```text
dart format .

Formatted 40 files (2 changed) in 0.90 seconds.
```

### 3. Automated testing

```text
flutter test --no-pub

00:05 +10: All tests passed!
```

### 4. Architecture validation

```text
bash tool/check_layers.sh
```

Output: No output. No architecture violations detected.

On Windows, the script was executed using Git Bash:

```powershell
& "C:\Program Files\Git\bin\bash.exe" tool/check_layers.sh
```