# Configuration and secrets

Follow the target repository's existing environment and secret management mechanism. When a project does not yet define one, adopt a `.env`-based setup modeled after Laravel.

## Never hardcode secrets or credentials

- **Keep all sensitive values strictly out of source code.** Never write API keys, client secrets, signing or encryption keys, access tokens, webhook secrets, database usernames, passwords, authenticated connection strings, SMTP credentials, private keys, or internal service credentials directly in application code, frontend bundles, migrations, seeders, scripts, or committed test files.
- **Do not include fallback secrets in code.** Never write inline default credentials such as `env("DB_PASSWORD") ?? "secret"` or `process.env.JWT_SECRET || "dev-secret"`. Require sensitive settings to be provided externally and fail fast at startup if a required value is missing or empty.
- **Do not expose secrets in logs, errors, or client responses.** Keep raw credentials, authorization headers, authenticated connection strings, and environment dumps out of logs, exception messages, and public API payloads.
- **Separate public client configuration from server secrets.** In frontend apps (such as React or Vue with Vite), expose only intentionally public, non-sensitive values through the bundler's public prefix (for example `VITE_`). Keep private keys and third-party credentials on the backend and proxy privileged requests through backend endpoints.
- **Flag existing hardcoded credentials during refactors or reviews.** Move discovered credentials into environment configuration and note that the exposed credentials must be rotated.

## Use an untracked `.env` file like Laravel

- **Store environment-specific values in a local `.env` file.** In local development, load credentials and environment settings from a root `.env` file (or the project's equivalent local override file). In staging and production, inject the same keys through runtime environment variables or the platform's secret manager.
- **Keep secret files out of version control.** List `.env` and local secret override files (such as `.env.local`, `.env.*.local`, or `appsettings.Local.json`) in `.gitignore` and never commit them.
- **Maintain a tracked template file such as `.env.example`.** Commit `.env.example` with every required key using empty values or clearly fake, non-sensitive placeholders. Update the template whenever a configuration key is added, renamed, or removed.

```dotenv
# .env.example (tracked — keys and non-sensitive placeholders only)
APP_ENV=local
APP_URL=http://localhost:8000

DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=app_db
DB_USER=
DB_PASSWORD=

JWT_SECRET=
MAIL_USERNAME=
MAIL_PASSWORD=
EXTERNAL_API_KEY=
```

## Centralize configuration loading

- **Read environment variables at one startup boundary.** Follow Laravel's pattern of calling `env()` only inside `config/*.php` and consuming values through `config(...)`. In other stacks, load and validate environment variables into a typed configuration object at application startup and inject it into services and repositories.
- **Keep business logic decoupled from `.env` files.** Pass typed settings or pre-configured clients into services and repositories instead of reading raw environment variables throughout business logic.

| Stack | Untracked local config | Tracked template | Typed consumption |
| --- | --- | --- | --- |
| PHP / Laravel | `.env` | `.env.example` | Read with `env()` in `config/*.php`; consume via `config(...)` |
| C# / ASP.NET Core | `.env`, User Secrets, or `appsettings.Local.json` | `.env.example` or placeholder-only `appsettings.json` | Bind with `IOptions<T>` and validate on startup |
| Java / Spring Boot | `.env` or `application-local.yml` | `.env.example` and `${VAR}` placeholders in `application.yml` | Bind with validated `@ConfigurationProperties` |
| TypeScript / NestJS | `.env` | `.env.example` | Load and validate via `@nestjs/config` (`ConfigService`) |
| Python / FastAPI | `.env` | `.env.example` | Load and validate via `pydantic-settings` (`BaseSettings`) |
| Go / HTTP | `.env` (local entrypoint only) | `.env.example` | Load from `os.Getenv` in `internal/config` into a validated struct |
| Frontend (React / Vue) | `.env` / `.env.local` | `.env.example` | Expose non-sensitive public keys only (e.g. `VITE_*`); keep secrets on backend |

## Verify changes

- **Check changed files for hardcoded credentials.** Confirm no keys, secrets, usernames, passwords, tokens, or authenticated connection strings exist in source code, frontend assets, tracked config files, or tests.
- **Verify `.gitignore` and template parity.** Confirm `.env` and local override files are ignored and untracked, and every configuration key referenced by the application is documented in `.env.example` without real secret values.
- **Test startup validation.** Verify the application reads credentials from `.env` or the process environment and fails clearly on startup when a required secret is absent.
