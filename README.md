# GigTasks - Task Manager for Gig Workers

A Flutter task-management app built for the Whatbytes Flutter Developer Intern
assignment. Gig workers can sign up, log in and manage their tasks with due
dates and priorities. Data is stored in Cloud Firestore (with offline support).

> First time here? Read **SETUP_INSTRUCTIONS.md** (Firebase + platform setup, ~15 min).

## Features

- Firebase Authentication (email/password): register, login, logout, friendly error messages
- Create, edit, delete and view tasks (title, description, due date & time, priority low/medium/high)
- Mark tasks complete / incomplete (checkbox on the card)
- Filter by priority and by status (all / pending / completed)
- List always sorted by due date, earliest first; overdue tasks highlighted
- Progress summary card, empty states, error states with retry
- Delete with confirmation + **Undo**
- Offline-first: Firestore local cache keeps working without internet and syncs later
- Material 3 UI, light + dark theme, responsive (max-width layout on tablets), works on Android and iOS
- Per-user data isolation via Firestore security rules

## Architecture

Clean Architecture, feature-first, with **Riverpod** for state management.

```
lib/
  core/                 shared code: theme, validators, widgets, Failure, firebase providers
  features/
    auth/
      domain/           AppUser entity, AuthRepository (abstract), use cases
      data/             FirebaseAuth data source, repository implementation, error mapping
      presentation/     Riverpod providers, login & register pages
    tasks/
      domain/           TaskEntity, Priority, TaskFilter, repository (abstract), use cases
                        (add / update / delete / toggle / watch / filter-and-sort)
      data/             TaskModel (Firestore mapping), data source, repository implementation
      presentation/     Riverpod providers (stream, filter, controller), pages, widgets
```

Dependency rule: `presentation -> domain <- data`. The domain layer has no
Flutter or Firebase imports, so business logic (filtering/sorting) is unit-tested in isolation.

State management: `StreamProvider` for the live task list, `Notifier` for the
filter and for write operations, and a derived `Provider` that applies filter + sort.

## Data model (Firestore)

`users/{uid}/tasks/{taskId}`

| field | type |
|---|---|
| title | string |
| description | string |
| dueDate | timestamp |
| priority | `low` \| `medium` \| `high` |
| isCompleted | bool |
| createdAt | timestamp |

Security rules: see `firestore.rules`.

## Run

```bash
./setup.sh          # or setup.bat on Windows (one time)
flutterfire configure
flutter run
```

## Tests

```bash
flutter test
```

Covers validators, filter/sort logic and the task card widget.
