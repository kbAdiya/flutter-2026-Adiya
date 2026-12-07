# Reading a Flutter stack trace

I ran `flutter run --dart-define=USE_FAKES=true` and selected Microsoft Edge from the device list. To produce a stack trace, I temporarily added `throw StateError('BookHeaven trace demo');` immediately after `WidgetsFlutterBinding.ensureInitialized()` in `main()`.

## Stack trace excerpt

```text
DartError: Bad state: BookHeaven trace demo
dart-sdk/lib/_internal/js_dev_runtime/private/ddc_runtime/errors.dart 274:3       throw_
package:book_heaven/main.dart 26:3                                                <fn>
dart-sdk/lib/_internal/js_dev_runtime/patch/async_patch.dart 618:19               <fn>
dart-sdk/lib/_internal/js_dev_runtime/patch/async_patch.dart 643:23               <fn>
dart-sdk/lib/_internal/js_dev_runtime/patch/async_patch.dart 537:3                _asyncStartSync
package:book_heaven/main.dart 24:14                                               main$
```

## What the trace shows

- `Bad state: BookHeaven trace demo` is the message from the `StateError` I threw on purpose. It interrupts startup before the first screen opens.
- The first frame from BookHeaven is `package:book_heaven/main.dart 26:3`. It points to [lib/main.dart](../lib/main.dart) at line **26**, column **3** in the recorded run, where the temporary `throw` started.
- The line above it is inside the Dart runtime. The later `main$` frame at `24:14` points to the declaration of `main()` in the recorded run.

The temporary `throw` was removed after capturing the trace.
