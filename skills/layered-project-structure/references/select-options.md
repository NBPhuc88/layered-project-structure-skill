# Searchable select options

Use this guide when building or refactoring dropdowns, comboboxes, and multi-select controls backed by database records. Follow the target repository's route prefixes, naming conventions, and shared select component.

## Never preload full catalogs for dropdowns

- **Expose dedicated lightweight `/options` endpoints.** Do not load entire reference tables (such as all users, products, classes, or customers) inside a page's initial payload or form-bootstrap response. Serve dropdown choices from a dedicated scoped endpoint (for example, `GET /api/<resource>/options`) protected by the caller's permissions and tenant/role scope.
- **Project narrow option DTOs.** Return only the fields the selector needs — such as `id`, `name`, `code`, `status`, and any parent/display metadata required by the control — instead of full detail entities.

## Paginate with a small cap and `hasMore`

- **Cap `pageSize` on both frontend and backend.** Normalize `page` and `pageSize` strictly on the server (default and maximum `20` items per page unless a specific screen justifies a different bound).
- **Use `pageSize + 1` instead of `COUNT(*)`.** Order deterministically with a unique tie-breaker (for example, `ORDER BY name, id`), fetch `pageSize + 1` rows, set `hasMore = rows.length > pageSize`, and return at most `pageSize` items in `data`.
- **Apply search, cascading filters, and scope on the server.** Filter by caller scope, parent selectors (for example, tenant/category/class IDs), and server-side `search` before paging.

## Scope options by context (`create`, `edit`, `search`) and hydrate safely

- **Always exclude soft-deleted items (`deleted_at IS NULL`).** Never return soft-deleted records in any option context (`create`, `edit`, or `search`), including `data`, `selectedItem`/`selectedItems`, and `retainedItems`.
- **Differentiate non-deleted records by lifecycle status and form context:**
  - **`create`:** Return only non-deleted, active records.
  - **`search` (list filters):** Return non-deleted records within the caller's authorized scope (including non-deleted inactive records when users need to filter by lifecycle status).
  - **`edit`:** Keep the paginated `data` list restricted to non-deleted, active choices for new assignments; if the owning entity or row already references a non-deleted inactive record, return only that saved record in `retainedItems`.
- **Authorize retained values on the server.** In `edit` context, look up `retainedItems` by verifying the caller's authorization on the owning record/row (`recordId`, `savedRowId`, `form`) in the database while still requiring `deleted_at IS NULL`. Never treat client-supplied `selectedId` or `selectedIds` as proof of an existing relation or a way to bypass active, soft-delete, or scope rules.
- **Keep hydrated and retained items separate from `data`.** Return `selectedItem`/`selectedItems` (for resolving labels of currently selected non-deleted IDs not present on page 1, capped to a bounded count such as 50) and `retainedItems` in separate response fields so hydration never shrinks or shifts the 20-item page.

```json
{
  "data": [
    { "id": 12, "name": "Alice Nguyen", "code": "TCH-012", "status": 1 }
  ],
  "currentPage": 1,
  "pageSize": 20,
  "hasMore": true,
  "selectedItem": { "id": 5, "name": "Inactive Teacher", "code": "TCH-005", "status": 2 },
  "selectedItems": [
    { "id": 5, "name": "Inactive Teacher", "code": "TCH-005", "status": 2 }
  ],
  "retainedItems": [
    { "id": 5, "name": "Inactive Teacher", "code": "TCH-005", "status": 2 }
  ]
}
```

## Build reusable searchable select components on the frontend

- **Include a search input inside option dropdowns for quick lookup.** Every option selector should provide an inline search input inside the dropdown panel so users can quickly filter choices by typing (matching name, code, or secondary label, with clear button and focus on open). Use server-side debounced search for database-backed `/options` selectors and case- and accent-insensitive client-side filtering for local/static option lists (skip search only when a tiny static control has trivial fixed choices where search adds no value).
- **Load pages lazily on open, and hydrate closed values lightly.** Do not fetch the first page until the dropdown opens. When a closed control already has a selected value (such as on an edit form, after changing pagination pages, or when returning to a filtered list URL), display `initialOption`/`initialOptions` if provided or send a bounded hydration request (`selectedId`/`selectedIds`) to resolve its label without preloading the catalog or dropping the active filter.
- **Debounce search and infinite-scroll cleanly.** Debounce search input (for example `300ms`) before requesting page 1, trigger `page + 1` when scrolling near the bottom while `hasMore` is true and no request is in flight, deduplicate appended items by `id`, and show loading, empty, and retryable error states.
- **Cancel and discard stale responses.** Abort superseded requests with `AbortController` and guard state updates with a monotonically increasing request ID so slow earlier responses never overwrite newer searches, filter changes, or unmounted components.
- **Reset on cascading filter changes.** When parent `queryParams` change, clear cached pages/options and reset dependent selections cleanly (unless explicitly configured to retain).
- **Render retained inactive states and support keyboard/mobile use.** Prepend deduplicated `retainedItems` only in `edit` context, mark non-deleted inactive items clearly in the label (for example `— Inactive`), support `ArrowUp`/`ArrowDown`/`Enter`/`Escape` navigation, auto-flip placement when space below is tight, and keep trigger and option rows touch-friendly on mobile.

## Verify changes

- **No catalog preloading.** Confirm initial page/form loads do not fetch unbounded option lists and that `/options` returns at most `pageSize` (20) items with `hasMore` and no unnecessary `COUNT(*)`.
- **Soft-delete, context, and authorization rules.** Verify soft-deleted records (`deleted_at IS NOT NULL`) never appear in `create`, `edit`, `search`, `selectedItems`, or `retainedItems`; verify `create` returns only active records, `edit` retains only the owning record/row's saved non-deleted inactive item (and rejects spoofed `selectedId` values for deleted, unrelated, or out-of-scope records), and `search` respects caller scope.
- **Frontend interaction.** Test the inline option search input (both server-side debounced search and accent-insensitive local filtering), scrolling to load page 2+, rapid typing/filter switching (confirming stale responses are ignored), closed-state label hydration across pagination and return navigation, and cascading parent filter resets.
