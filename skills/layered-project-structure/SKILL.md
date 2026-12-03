---
name: layered-project-structure
description: Design or review applications with clear boundaries between entry points, business logic, and data access (Controller–Service–Repository). Use when adding modules, separating layers, organizing files, extracting reusable frontend components, or designing queries, pagination, indexes, migrations, transactions, and bulk writes.
---

# Organize code by layer and feature

## Fit the repository

1. Read the instructions for the repository and target directory. Trace a similar feature from its entry point to its data reads or writes. Identify how the repository names files, groups modules, defines contracts, and wires implementations.
2. Follow the repository's layer-based or feature-based layout. In a new project, group by feature when files tend to change together, or group by layer when layers have separate modules or packages. In an existing project, keep changes scoped to the relevant feature and preserve established patterns such as CQRS or hexagonal architecture.
3. Map the responsibilities below onto the project's components. A CLI command, job handler, or consumer can be the entry point. Create only the components the feature needs, including a persistence component only when the feature accesses stored data. See [framework examples](references/framework-mappings.md) when choosing names or paths.
4. **Implement locally where feasible.** Reuse existing project code, platform APIs, and framework primitives. Use a third-party plugin only when these options and a maintainable local implementation cannot meet the requirements. Apply the same rule to equivalent add-on packages, embedded widgets, and third-party scripts.

## Assign responsibilities

- **Entry point · Controller, route handler, resolver.** Parse inputs, read the authenticated identity, check the input shape, call a service or use case, and translate the result into a response, status code, or exit code. Group filters, sorting, and pagination into one request, schema, or options object. Route identifiers, authentication metadata, and cancellation signals can be separate parameters. Keep data access and business decisions outside the entry point.
- **Business logic · Service, use case, command or query handler.** Coordinate workflows and integrations, enforce business rules, determine the data scope the caller or tenant is authorized to use, and map application results. Put domain invariants in domain components where the architecture provides them. Access stored data through the feature's data contract. Keep HTTP types, ORM types, SQL, and session details within their respective layers.
- **Data access · Repository, DAO, query adapter.** Own ORM code, SQL, queries, projections, ordering, pagination, and writes. Apply the effective scope inside the query so results and totals reflect the same authorized data. Return materialized results or storage-neutral models. Keep query builders, sessions, and deferred queries within the implementation. The service defines the atomic operation, and the repository or the project's transaction mechanism executes it.

The entry point calls the public business contract. Business logic calls the public data contract. Wire implementations at application startup or through the framework's dependency registration. Put interfaces beside implementations when that matches the repository convention, or place contracts in the consuming layer when the architecture calls for it. A function signature, type, protocol, or trait can express the same boundary. Reuse components that already serve the required role.

## Organize contracts and files

- A **request** represents operation input such as a body, query, or command. A **response** represents its public outcome. A **DTO** represents data passed across a boundary, such as a list item. Make these roles clear through repository naming and placement conventions. Keep persistence models separate from public contracts. Map framework-specific binding types to neutral inputs before passing them into business logic.
- **One named type per source file.** When adding or reorganizing hand-written code, allow at most one named type declaration per file. This covers classes, interfaces, records, structs, enums, traits, protocols, and named type aliases, including private helpers. Give each request, response, DTO, interface, and implementation its own file. Name the file after its type, using the stack's casing and suffix conventions.
- Group related types in a feature directory or package. A file may include the imports, methods, and supporting functions for its type. Follow explicit target-project exceptions, such as a shared enum file, and keep existing files outside the requested scope.

### Keep frontend and backend field names in sync

- **Use one field naming convention for the project's public API.** Follow the established convention consistently in request bodies, query parameters, responses, and nested objects. For a new JSON API with no existing convention, use `camelCase`.
- **Give each shared field one canonical name.** Use the exact name and casing in frontend API types, request serializers, and response readers, and in backend request binding, response serialization, and the API schema. For example, if the contract defines `centerId`, both sides send and read `centerId`. Reuse the project's shared schema or generated types when available.
- **Map internal names at the boundary.** Use the project's naming conventions for database columns and language-specific types. Configure the backend binding or serializer so names such as `center_id` or `CenterId` still produce the canonical API field `centerId`. Treat changes to published field names as API contract changes and handle compatibility explicitly.
- **Return only the fields the endpoint's consumers need.** Define an explicit response DTO for the view or operation and include response metadata only when the contract requires it. Use separate list and detail DTOs when they need different fields. Use the same field requirements to shape the repository projection. Keep fields used only for backend logic out of the serialized response.
- **Verify the contract through the API.** Check actual request binding and serialized keys, including query parameters and nested response fields. Keep the frontend types and API schema aligned with those keys. Before removing a published field, account for every supported consumer of that endpoint.

### Validate input on both frontend and backend

- **Validate on the frontend before submitting.** Check the required fields, types, formats, limits, allowed values, and cross-field rules that the client can evaluate. Show actionable errors next to the affected fields. Use the API's canonical field names and apply the same input rules as the backend. Reuse an existing shared schema or contract when the project supports it.
- **Validate every request on the backend.** Treat the backend as authoritative for all callers. Use request binding or validators for shape, types, and basic constraints. Keep business rules, authorization, and checks that depend on current data in the service or use case. Enforce durable invariants in the database where applicable, such as uniqueness under concurrent writes.

### Return all field validation errors together

- **Collect errors for every invalid field in one validation pass.** Evaluate independent checks for the request and skip checks whose prerequisites failed. If four of six fields are invalid, return all four in the same response. If a field fails multiple checks, choose one message using a consistent priority, such as required input before format or range errors. Complete these checks before applying writes.
- **Use one validation response contract across endpoints.** Map request-binding failures and field-level service errors to the same format. Use `errors` as a map from each canonical field path to exactly one message string, and omit valid fields. For a new API, return HTTP 400 with `message` as the summary and `formErrors` as an array for errors that concern the whole form. When adopting this contract in an existing API, handle compatibility with published responses explicitly.
- **Use flat field paths for nested data.** For a new API, separate object keys and zero-based array indexes with dots. For example, `employees.1.name` points to the second submitted employee's name, and `employees.1.address.city` points to that employee's city. Preserve the submitted array index even if the backend filters or reorders items. Normalize framework-specific paths such as `Employees[1].Name` to the public format at the API boundary. Keep a published API's existing path format consistent.
- **Show all reported errors in the frontend.** Map the response to the corresponding controls using the canonical field paths. If rows can be reordered during submission, map the submitted indexes to stable form row keys. Show form-level errors in a summary. Replace stale errors on each submitted response and clear a field's old error when its value is corrected. Verify that a request with multiple invalid fields returns each field error and that all of them appear on the same form.

```json
{
  "message": "Validation failed.",
  "errors": {
    "fullName": "Enter a full name.",
    "email": "Enter a valid email address.",
    "centerId": "Select a center.",
    "status": "Select a supported status."
  },
  "formErrors": []
}
```

```json
{
  "message": "Validation failed.",
  "errors": {
    "department.name": "Enter a department name.",
    "employees.1.name": "Enter an employee name.",
    "employees.1.address.city": "Enter a city."
  },
  "formErrors": []
}
```

## Organize frontend code by feature

- **Give each feature its own folder.** Keep feature pages, components, and related frontend code inside that folder, following the repository's names and conventions. When a framework requires a route entry elsewhere, let it delegate to the page in the feature folder.
- **Separate feature components from shared components.** Put components specific to a feature in its own `components/` folder. Put components used by multiple features in a dedicated shared component folder outside the feature tree. Shared components receive caller-specific data and behavior through their public API and stay independent of individual feature internals.
- **Use one component for repeated UI with the same role and behavior.** Look for an existing component or design-system primitive first. When the same confirmation dialog, status badge, filter control, or other UI pattern appears in multiple places, extract the common markup and interaction into one component and use it at those call sites.
- **Build routine UI with the project's own components and platform APIs.** For example, build a disclosure from the project's existing component or native `details` and `summary` elements when they meet the interaction and accessibility requirements.
- **Make differences explicit.** Use props, events, slots, or composition for meaningful variations. Keep page-specific workflows, data fetching, navigation, and authorization decisions with the caller. When replacing duplicated UI, verify each affected use preserves its states, interactions, and accessibility.

```text
src/
├── features/
│   ├── students/
│   │   ├── StudentsPage.tsx
│   │   └── components/
│   │       └── StudentFilters.tsx
│   └── classes/
│       ├── ClassesPage.tsx
│       └── components/
│           └── ClassSchedule.tsx
└── shared/
    └── components/
        └── ConfirmDialog.tsx
```

### Show feedback with in-app notifications

- **Use a shared in-app popup or toast for action feedback.** Reuse the project's notification component or add a shared project-owned component when one is missing. Browser alerts such as `window.alert()` and bare `alert()` are prohibited for application notifications. SAM Digital renders feedback through its shared `Toast` component and app layout.
- **Show success after the operation succeeds.** For a create action, show a success toast such as “Created successfully” or “Đã tạo thành công” in the UI's language after the backend confirms the result. Use the project's existing notification or flash-message flow so one action produces one notification. Keep field validation messages with their associated inputs.

### Share layouts within route groups

- **Create a reusable layout for pages with a common shell.** Put shared navigation, header, footer, notifications, and providers in the narrowest layout that needs them. Use the app-wide layout for dependencies required by every route. Give distinct route groups, such as public pages and the admin area, their own layouts when they need different shells or dependencies.
- **Render the active page through the layout's outlet, slot, or children.** Let the router or framework load the matched page through its separate entry point. Keep sibling page modules and page-specific components, providers, CSS, assets, and libraries out of the shared layout's imports. For example, put shared admin navigation in `AdminLayout` and import a chart library from the report page that uses it.

### Load code by page

- **Give each page a separate entry point.** Keep each route in its own page module, even when a feature contains several pages. Use the framework's route-level code splitting, lazy route loading, or separate page entry points so a visit loads the current page and the shared layout and runtime it needs. For client-side routing, register page loaders with dynamic imports where the router supports them. [webpack guide to code splitting](https://webpack.js.org/guides/code-splitting/)
- **Keep page-specific dependencies with their consumer.** Import components, styles, assets, and libraries from the page or component that uses them. Remove unused imports. Use specific library exports when the package supports them. Keep imports that pull in other routes out of the app entry point, router setup, global styles, and shared modules. Check aggregate exports and eager file discovery for routes that are pulled in indirectly.
- **Load optional UI when it is used.** Defer large editors, charts, dialogs, or secondary tabs until the user opens them if they are outside the initial view. Keep code required to render the initial view available at page load. Configure route prefetching and asset preloading to respect the page boundary when a route must load only its own dependencies.
- **Verify the production build.** Inspect the build's entry and chunk dependencies, then open representative routes from each affected layout group directly with a cold cache. Check that the browser fetches the current page's JavaScript, CSS, and assets plus its required layouts and shared runtime. Navigate between pages within a layout, switch to another layout group, and open deferred UI to verify that their dependencies load at those points.

## Verify changes

Trace a real entry point to verify input binding, business authorization, data contracts, and the returned result. During refactors, preserve external behavior within scope, including routes, field names, defaults, errors, and result order. Verify dependency wiring and run the relevant repository checks.

When designing schemas or changing queries, pagination, indexes, migrations, transactions, bulk writes, or soft deletion, use the relevant section of the [data access guide](references/data-access.md). Verify behavior on the database engine and version the project deploys when available. Record what was verified.
