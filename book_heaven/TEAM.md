# BookHeaven team

## Owners
| Area | Owner | Reviewer |
|---|---|---|
| Catalogue and catalogue tests | Adiya | Solo |
| My Library and library tests | Adiya | Solo |
| Sign-in, profile, settings and their tests | Adiya | Solo |
| Shared API client, storage, settings and widgets in `lib/core/` | Adiya | Solo |
| `test/core/`, documentation and Android releases | Adiya | Solo |

## Workflow
Adiya develops BookHeaven as a solo project and commits changes to `main`.

## Contributions
Adiya works on the screens, models, repositories, tests and Android release. The output below was recorded before the final release. Update it on the day of the defence with `git shortlog -sn HEAD -- .` from the `book_heaven` directory.

```text
19  kbAdiya
```

## APIs
- Open Library provides the catalogue through `https://openlibrary.org`.
- MockAPI stores saved books at `/api/v1/savedBooks`. The project base URL is set in `MOCK_API_BASE_URL` in `env/dev.local.json`. [Postman request](docs/Screenshot%202026-12-05%20201121.png)

## Decisions
See the [project decisions](docs/decisions.md) for what Adiya chose and which other options she considered.
