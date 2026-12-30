# starting_app

A Mason brick for a Flutter app that opens with a timed start-up sequence.

| When the tasks finish              | What the user sees                                                     |
| ---------------------------------- | ---------------------------------------------------------------------- |
| During the splash                  | The full splash, then the app                                          |
| During the spinner                 | The full splash, then the spinner until the tasks finish, then the app |
| Not before the spinner's time ends | A timeout message, and the app stops                                   |
| A task fails at any point          | An error message at once, and the app stops                            |

## Create an app

From the monorepo root:

```sh
./mason_make my_app --using=starting_app --dir=programs
```

`mason_make` passes `my_app` to the brick as `name`. Mason then asks for
`org_name`, the organisation in reverse domain form.

## Use it

- Add your tasks to `startupTasks` in `lib/main_app/startup_tasks.dart`.
- Pass `durations: StartupDurations(...)` to `StartupCubit` in `lib/main_app/main_app.dart` to change the
  times. The defaults are 2.5 seconds of splash and up to 10 of spinner.
- Run `flutter run -t lib/main_demo.dart` to watch each path with fake tasks.
  Delete that file when you no longer need it.

A timeout or failure cannot stop a task that is already running, because Dart
cannot cancel a `Future`. Its result is ignored.

To use your own screens, pass `splash` or `spinner` to `StartupGate` in
`lib/main_app/main_app.dart`.
