---
name: layered-project-structure
description: Choose project conventions for layered architecture, frontend pages and components, API contracts and validation, database queries and schema, or transactions and bulk writes. Use when implementing, refactoring, or reviewing one of these areas.
---

# Layered project structure

Read the target repository's instructions and inspect a comparable implementation in the part of the project you are changing.

Open only the guides that match the requested change. For a task that spans several areas, read the relevant headings in each matching guide. Use the framework examples when you need a concrete mapping for the target stack.

| Task | Read |
| --- | --- |
| Add a feature, separate Controller, Service, and Repository, organize files, or enforce one type per file | [Architecture and file organization](references/architecture.md) |
| Shape request and response fields, align frontend and backend naming, or validate forms and return field errors | [API contracts and validation](references/api-contracts.md) |
| Organize frontend features, reuse components, share layouts, show notifications, or load code by route | [Frontend by feature](references/frontend.md) |
| Change SQL or ORM projections, search, pagination, indexes, migrations, relational schema, soft-delete rules, or stored domain codes | [Queries, schema, and indexes](references/data-access.md) |
| Set transaction boundaries, handle concurrent writes, or batch insert, update, or delete with parameter binding | [Transactions and bulk writes](references/transactions-and-bulk-writes.md) |
| Adapt folder names and layer responsibilities to a specific language or framework | [Framework examples](references/framework-mappings.md) |

**Implement locally where feasible.** Reuse existing project code, platform APIs, and framework primitives. Use a third-party plugin only when these options and a maintainable local implementation cannot meet the requirements. Apply the same rule to equivalent add-on packages, embedded widgets, and third-party scripts.

Run the target project's checks for the affected entry point. Verify data behavior on the target database engine and version when available, and record what was verified.
