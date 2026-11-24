# Practice 13 — Where Things Go

## Level 1 — Feature-first structure

The feature-first folder structure was already implemented in my previous practices. Therefore, additional file relocation was not necessary.

I created a layer-checking script to ensure that the application follows the architecture rules.

I moved HTTP client creation into ApiClient to remove the direct HTTP package dependency from main.dart. The original constructor was preserved to support dependency injection and testing.
I temporarily added an HTTP import to users_screen.dart
to verify that the script detects architecture violations.
After removing the import, the script produced no output.