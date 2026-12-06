# BookHeaven — TEAM.md

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api`, `lib/core/env.dart` | Adiya | Solo  |
| `lib/core/storage`, `test/core` | Adiya | Solo |
| `lib/features/catalogue` | Adiya | Solo |
| `lib/features/library` | Adiya | Solo |
| `lib/features/profile` / auth | Adiya | Solo |
| `test/`, `docs/`, releases | Adiya | Solo |

## Workflow
Adiya works on `main` using descriptive commit messages.

## Contributions
Adiya owns the catalogue, My Library, demo sign-in, and Android release preparation.

## APIs
- Open Library provides the catalogue through `https://openlibrary.org`.
- MockAPI stores saved books at `/api/v1/savedBooks`. Supply its project base URL through `MOCK_API_BASE_URL` in the local environment file. [Postman request](docs/Screenshot%202026-12-05%20201121.png)

## Decisions
See `docs/decisions.md` (draft). Keep owner/alternative pairs updated during development.
