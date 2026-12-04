---
name: layered-project-structure
description: Choose project conventions for layered architecture, frontend pages and components, progressive loading for large list pages, API contracts and validation, authentication and token storage, searchable select options, streaming CSV exports, database queries and schema, transactions and bulk writes, or environment configuration and secrets. Use when implementing, refactoring, or reviewing one of these areas.
---

# Layered project structure

Read the target repository's instructions and inspect a comparable implementation in the part of the project you are changing.

Open only the guides that match the requested change. For a task that spans several areas, read the relevant headings in each matching guide. Use the framework examples when you need a concrete mapping for the target stack.

| Task | Read |
| --- | --- |
| Add a feature, separate Controller, Service, and Repository, organize files, or enforce one type per file | [Architecture and file organization](references/architecture.md) |
| Shape request and response fields, align frontend and backend naming, or validate forms and return field errors | [API contracts and validation](references/api-contracts.md) |
| Store access and refresh tokens, configure auth cookies, or handle session refresh across separated API and frontend apps | [Authentication and token storage](references/auth-and-tokens.md) |
| Organize frontend features, build dedicated create/edit pages with Back return state, preserve list filters across pages, optimize UI for mobile, reuse components, share layouts, show notifications, or load code by route | [Frontend by feature](references/frontend.md) |
| Load large paginated lists or tables in small API batches as the user scrolls within the selected page | [Progressive loading for large list pages](references/frontend.md#load-large-list-pages-progressively) |
| Load searchable dropdown or select options with an inline search input, infinite scroll, label hydration, and create/edit/search scoping | [Searchable select options](references/select-options.md) |
| Change SQL or ORM projections, search, pagination (including ID-first pagination), indexes, migrations, relational schema, soft-delete rules, or stored domain codes | [Queries, schema, and indexes](references/data-access.md) |
| Set transaction boundaries, handle concurrent writes, or batch insert, update, or delete with parameter binding | [Transactions and bulk writes](references/transactions-and-bulk-writes.md) |
| Export CSV files using cursor/yield streaming, cache-backed progress tracking, and 1-second frontend polling | [Streaming CSV export and progress polling](references/csv-export.md) |
| Manage credentials, API keys, secrets, connection strings, or `.env` configuration files | [Configuration and secrets](references/configuration-and-secrets.md) |
| Adapt folder names and layer responsibilities to a specific language or framework | [Framework examples](references/framework-mappings.md) |

**Never hardcode secrets or credentials in code.** Keep API keys, tokens, signing secrets, usernames, passwords, authenticated connection strings, private keys, and other sensitive configuration strictly out of source code and tracked files. Store them in an untracked environment configuration file such as `.env` (as in Laravel) or the runtime environment, with placeholder keys documented in a tracked template such as `.env.example`. See [Configuration and secrets](references/configuration-and-secrets.md).

**Never add fallbacks unless required by business logic.** Do not introduce silent fallback values, default substitutions, or alternate field lookups (such as `name ? name : teacher_name`) to hide missing data, mismatched field names, or errors. Use a fallback only when the domain requirement explicitly defines it (for example, a localized field falling back to a base field such as `address_en ? address_en : (address ?? null)`). Otherwise, read the single canonical field, validate missing values, or fail explicitly.

**Never execute database queries inside loops (avoid N+1).** Do not run per-item SQL or ORM reads, existence checks, counts, or writes inside `for`, `foreach`, `while`, or `map` loops (including hidden lazy-loading triggers). Collect keys first, load related data or aggregates in batches (`IN (...)`, `JOIN`, eager loading, or `GROUP BY`), index results in memory by key, and batch writes outside the loop.

**Exclude soft-deleted records across all features.** Always filter out soft-deleted rows (`deleted_at IS NULL`) in every feature — lists, detail lookups, search, select options, counts, statistics, exports, joins, subqueries, and writes. Never retrieve or mutate soft-deleted records unless a feature is explicitly specified as a dedicated trash, restore, or audit-log workflow.

**Keep control-flow nesting within 3 levels.** Avoid nesting loops and conditionals (`for`, `while`, `if`, `switch`) more than 3 levels deep unless there is no clearer alternative. Flatten deep logic using guard clauses (early `return` or `continue`), lookup maps/sets instead of nested search loops, or small focused helper functions.

**Use clear, conventional, concise names for variables and functions.** Follow the target language and repository's casing convention. Name variables with meaningful nouns (use `is`/`has`/`can` prefixes for booleans) and functions with clear verb–noun phrases (such as `getStudents`, `createInvoice`, `revokeSession`). Avoid vague placeholders (`data`, `info`, `tmp`, `val`, cryptic abbreviations) and avoid overly long sentence-style names: let the enclosing class, module, or file supply context (for example, `StudentService.create` instead of `StudentService.createNewStudentRecordInDatabase`), aiming for short, scannable names (typically 2–4 words).

**Implement locally where feasible.** Reuse existing project code, platform APIs, and framework primitives. Use a third-party plugin only when these options and a maintainable local implementation cannot meet the requirements. Apply the same rule to equivalent add-on packages, embedded widgets, and third-party scripts.

**Remove unused code and dependencies after changes.** When your edit or refactor makes variables, parameters, functions, types, imports, files, or third-party libraries unused, delete them instead of leaving dead or commented-out code behind. Verify across the repository (including dependency registration, routes, dynamic references, and tests) that nothing still uses an item before removing it, and leave unrelated code outside your task scope untouched.

Run the target project's checks for the affected entry point. Verify data behavior on the target database engine and version when available, and record what was verified.
