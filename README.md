# sml

A small MVVM state management library for Flutter, with a demo app.

It is a simplified take on the [Flutter app architecture guide](https://docs.flutter.dev/app-architecture/guide), combined with Clean Architecture and Android MVVM + `StateFlow`.

```
packages/sml           pure Dart core
packages/flutter_sml   Flutter widgets on top of the core
apps/demo              demo app: instruments, an infinite transaction list, a live chart
```

## Running the demo and the tests

Requires Flutter 3.50 / Dart 3.14 or newer.

```bash
flutter pub get                           # at the root

cd apps/demo && flutter run               # demo
cd apps/demo && flutter test              # 103 tests
cd packages/sml && dart test              # 96 tests, 100% coverage
cd packages/flutter_sml && flutter test   # 59 tests, 100% coverage
```

## Architecture and main design decisions

```
 View          widgets: read state, call view model methods
 ViewModel     one immutable state, plain methods
 Repository    domain interface, implemented in the data layer
 Service       API, database, price feed (simulated)
```

- **One immutable state per view model.** Loading and error states are part of it, as a sealed class per screen, like a Kotlin `UiState`.
- **Streams run only while someone listens**, like `stateIn(WhileSubscribed)`. The widgets stop listening when their screen is hidden or the app is in the background, so the chart feed stops too.
- **`Job` for cancellation**, like a coroutine `Job`. Writes from a cancelled job are dropped, so a stale response never overwrites newer state. The job name also tells the observer what caused each change.
- **`NotifyRate`** limits how often listeners are notified (every change, throttled, once per frame). The state itself is always up to date.
- **State restoration.** A view model can mix in `RestorableViewModel` and give `ViewModelScope` a `restorationId`, and its state survives process death. In the demo, the chart settings and the navigation stack are restored.
- **The core is pure Dart**, so view models can be tested with `dart test`.
- **The infinite list keeps memory bounded**, like Android Paging 3: a local database is the source of truth, and the view model holds only five pages at a time.

## Keeping the UI and domain apart

- Widgets only read state and call view model methods.
- View models depend only on repository interfaces in `domain/`, never on Flutter widgets or `BuildContext`.
- Implementations live in `data/` and are wired in only by `app/dependencies.dart`.
- Repositories turn service data and errors into domain models and `Result`s.

## Trade-offs

- Cancellation is cooperative: a cancelled job still finishes, only its writes are dropped.
- State classes need a hand-written `==`.
- Each update copies the state object; the chart keeps its ticks in a ring buffer to avoid that.

## What I would do with more time

- CI with analyze, format, test and coverage gates.
- Do more testing on low end devices.

## Known limitations

- Only small, primitive state can be restored after process death.
