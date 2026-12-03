# Organize frontend code by feature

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

## Optimize every UI for mobile from the start

- **Build responsive, mobile-ready UI during initial implementation.** Whenever creating or updating a page, form, filter bar, modal, navigation shell, or component, optimize it for narrow mobile viewports (for example `360px`–`430px`) alongside tablet and desktop right away rather than deferring mobile support to a later pass.
- **Prevent page-level horizontal overflow.** Use fluid layouts, wrapping flex/grid containers, and responsive breakpoints so multi-column forms, headers, filter bars, and action groups stack cleanly on small screens. For wide data tables or dense visualizations, render a mobile card/stacked view or contain horizontal scrolling strictly within the table/chart wrapper.
- **Design for touch and small screens.** Keep interactive controls comfortably tappable with adequate hit area and spacing (around `44x44px` for primary actions), avoid hover-only triggers for essential functionality, keep modals and drawers scrollable within dynamic mobile viewport height (`dvh`) and safe areas, and use semantic input attributes (`type`, `inputMode`, `autoComplete`) for mobile keyboards.
- **Verify on mobile and desktop viewports.** Inspect every created or modified UI at a representative mobile width (such as `375px` or `390px`) and on desktop to confirm no horizontal overflow, clipped text, overlapping sticky bars/dialogs, or unreachable actions.

## Preserve list filters, use dedicated create/edit pages, and return cleanly

- **Keep active filter options intact when changing pages.** Persist active filters, search query, sort order, `page`, and `pageSize` in the URL query string (and keep filter controls hydrated from those query parameters). Moving between pages (such as page `1` → `2`) or changing `pageSize` must preserve every active filter and selected filter option label without resetting them. Changing a filter or search value resets `page` to `1` while preserving the remaining active filters.
- **Create and edit items on dedicated pages, not popups.** Put create and edit forms on their own routes and page modules (for example `/<resource>/create` and `/<resource>/:id/edit`) instead of opening CRUD forms inside modals or popups. Reserve dialogs for lightweight confirmations (such as delete confirmations) or minimal quick prompts.
- **Provide a Back button and return to the exact originating list state.** Include a clear Back button on every create, edit, and detail page. Both clicking **Back** and completing a **create or update** action must return the user to the originating list URL with its exact active filters, search terms, sort order, and page number preserved (for example, starting from `/students?status=1&centerId=3&page=2`, both clicking Back and submitting Create/Edit return to `/students?status=1&centerId=3&page=2`). Track per-tab list URLs in `sessionStorage` keyed by the list's base path (or pass a validated internal return path), clear saved state when the user explicitly resets filters, allow only same-origin internal paths to prevent open redirects, and navigate to the resource's default list path only when opened directly with no originating list state.
- **Verify filter persistence and return navigation.** Test paging from page `1` → `2` with active filters (confirming active filters and displayed option labels remain intact), navigating to Create or Edit from page `2` with filters, clicking Back, and submitting a Create or Update form (confirming all paths return to page `2` with the exact same filters).

## Show feedback with in-app notifications

- **Use a shared in-app popup or toast for action feedback.** Reuse the project's notification component or add a shared project-owned component when one is missing. Browser alerts such as `window.alert()` and bare `alert()` are prohibited for application notifications. SAM Digital renders feedback through its shared `Toast` component and app layout.
- **Show success after the operation succeeds.** For a create action, show a success toast such as “Created successfully” or “Đã tạo thành công” in the UI's language after the backend confirms the result. Use the project's existing notification or flash-message flow so one action produces one notification. Keep field validation messages with their associated inputs.

## Share layouts within route groups

- **Create a reusable layout for pages with a common shell.** Put shared navigation, header, footer, notifications, and providers in the narrowest layout that needs them. Use the app-wide layout for dependencies required by every route. Give distinct route groups, such as public pages and the admin area, their own layouts when they need different shells or dependencies.
- **Render the active page through the layout's outlet, slot, or children.** Let the router or framework load the matched page through its separate entry point. Keep sibling page modules and page-specific components, providers, CSS, assets, and libraries out of the shared layout's imports. For example, put shared admin navigation in `AdminLayout` and import a chart library from the report page that uses it.

## Load code by page

- **Give each page a separate entry point.** Keep each route in its own page module, even when a feature contains several pages. Use the framework's route-level code splitting, lazy route loading, or separate page entry points so a visit loads the current page and the shared layout and runtime it needs. For client-side routing, register page loaders with dynamic imports where the router supports them. [webpack guide to code splitting](https://webpack.js.org/guides/code-splitting/)
- **Keep page-specific dependencies with their consumer.** Import components, styles, assets, and libraries from the page or component that uses them. Remove unused imports, variables, helpers, and orphaned packages left behind by your change. Use specific library exports when the package supports them. Keep imports that pull in other routes out of the app entry point, router setup, global styles, and shared modules. Check aggregate exports and eager file discovery for routes that are pulled in indirectly.
- **Load optional UI when it is used.** Defer large editors, charts, dialogs, or secondary tabs until the user opens them if they are outside the initial view. Keep code required to render the initial view available at page load. Configure route prefetching and asset preloading to respect the page boundary when a route must load only its own dependencies.
- **Verify the production build.** Inspect the build's entry and chunk dependencies, then open representative routes from each affected layout group directly with a cold cache. Check that the browser fetches the current page's JavaScript, CSS, and assets plus its required layouts and shared runtime. Navigate between pages within a layout, switch to another layout group, and open deferred UI to verify that their dependencies load at those points.
