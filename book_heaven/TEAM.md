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
 Work is committed directly to `main` using descriptive commit messages. Pair-only review and minimum contribution share are inapplicable.

## Contributions
`git shortlog -sn` output to be pasted before defence. One contributor: Adiya (100%).

## APIs
Public catalogue: `https://openlibrary.org` (Open Library Search API).  
CRUD: MockAPI, resource `/api/v1/savedBooks`. **Complete actual hosted base URL before submission:** `https://YOUR-ID.mockapi.io/api/v1` (placeholder; do not leave it in the final submission).

## Decisions
See `docs/decisions.md` (draft). Keep owner/alternative pairs updated during development.
