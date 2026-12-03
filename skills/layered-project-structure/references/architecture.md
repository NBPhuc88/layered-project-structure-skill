# Architecture and file organization

## Fit the repository

1. Trace a similar feature from its entry point to its data reads or writes. Identify how the repository names files, groups modules, defines contracts, and wires implementations.
2. Follow the repository's layer-based or feature-based layout. In a new project, group by feature when files tend to change together, or group by layer when layers have separate modules or packages. In an existing project, keep changes scoped to the relevant feature and preserve established patterns such as CQRS or hexagonal architecture.
3. Map the responsibilities below onto the project's components. A CLI command, job handler, or consumer can be the entry point. Create only the components the feature needs, including a persistence component only when the feature accesses stored data. See [framework examples](framework-mappings.md) when choosing names or paths.

## Assign responsibilities

- **Entry point · Controller, route handler, resolver.** Parse inputs, read the authenticated identity, check the input shape, call a service or use case, and translate the result into a response, status code, or exit code. Group filters, sorting, and pagination into one request, schema, or options object. Route identifiers, authentication metadata, and cancellation signals can be separate parameters. Keep data access and business decisions outside the entry point.
- **Business logic · Service, use case, command or query handler.** Coordinate workflows and integrations, enforce business rules, determine the data scope the caller or tenant is authorized to use, and map application results. Put domain invariants in domain components where the architecture provides them. Access stored data through the feature's data contract. Keep HTTP types, ORM types, SQL, and session details within their respective layers.
- **Data access · Repository, DAO, query adapter.** Own ORM code, SQL, queries, projections, ordering, pagination, and writes. Apply the effective scope inside the query so results and totals reflect the same authorized data. Return materialized results or storage-neutral models. Keep query builders, sessions, and deferred queries within the implementation. The service defines the atomic operation, and the repository or the project's transaction mechanism executes it.

The entry point calls the public business contract. Business logic calls the public data contract. Wire implementations at application startup or through the framework's dependency registration. Put interfaces beside implementations when that matches the repository convention, or place contracts in the consuming layer when the architecture calls for it. A function signature, type, protocol, or trait can express the same boundary. Reuse components that already serve the required role.

## Organize contracts and files

- A **request** represents operation input such as a body, query, or command. A **response** represents its public outcome. A **DTO** represents data passed across a boundary, such as a list item. Make these roles clear through repository naming and placement conventions. Keep persistence models separate from public contracts. Map framework-specific binding types to neutral inputs before passing them into business logic.
- **One named type per source file.** When adding or reorganizing hand-written code, allow at most one named type declaration per file. This covers classes, interfaces, records, structs, enums, traits, protocols, and named type aliases, including private helpers. Give each request, response, DTO, interface, and implementation its own file. Name the file after its type, using the stack's casing and suffix conventions.
- Group related types in a feature directory or package. A file may include the imports, methods, and supporting functions for its type. Follow explicit target-project exceptions, such as a shared enum file, and keep existing files outside the requested scope.
- **Do not add unrequested fallbacks across layers.** Never silently substitute another field, default value, or alternate code path when expected data is missing (for example, `name ? name : teacher_name`). Only implement a fallback when the business logic explicitly requires it (such as a localized display fallback like `address_en ? address_en : (address ?? null)`).
- **Avoid nesting `for`/`if` blocks deeper than 3 levels.** Unless there is no practical alternative, flatten deep loops and branches with guard clauses (`return`/`continue`), dictionary/map indexing instead of nested searches, or extracted helper methods.
- **Name variables and functions clearly and concisely.** Follow the stack's casing convention (`camelCase`, `PascalCase`, `snake_case`, or `UPPER_SNAKE_CASE` as idiomatic). Use meaningful nouns for variables, `is`/`has`/`can` prefixes for booleans, and verb–noun phrases for functions. Avoid cryptic abbreviations, generic names (`data`, `tmp`, `flag`), and overly long names that repeat the surrounding class or module context; if a function needs a sentence-length name, split its responsibilities.

## Verify changes

Trace a real entry point to verify input binding, business authorization, data contracts, and the returned result. During refactors, preserve external behavior within scope, including routes, field names, defaults, errors, and result order. Remove unused variables, functions, types, imports, and orphaned libraries left behind by the change after confirming no references remain. Verify dependency wiring and run the relevant repository checks.
