# API contracts and validation

## Keep frontend and backend field names in sync

- **Use one field naming convention for the project's public API.** Follow the established convention consistently in request bodies, query parameters, responses, and nested objects. For a new JSON API with no existing convention, use `camelCase`.
- **Give each shared field one canonical name.** Use the exact name and casing in frontend API types, request serializers, and response readers, and in backend request binding, response serialization, and the API schema. For example, if the contract defines `centerId`, both sides send and read `centerId`. Do not add fallback reads to alternate or mismatched fields (such as `name ? name : teacher_name` or `centerId ?? center_id`); only fall back between fields when the business logic explicitly requires it (for example, `address_en ? address_en : (address ?? null)`). Reuse the project's shared schema or generated types when available.
- **Map internal names at the boundary.** Use the project's naming conventions for database columns and language-specific types. Configure the backend binding or serializer so names such as `center_id` or `CenterId` still produce the canonical API field `centerId`. Treat changes to published field names as API contract changes and handle compatibility explicitly.
- **Return only the fields the endpoint's consumers need.** Define an explicit response DTO for the view or operation and include response metadata only when the contract requires it. Use separate list and detail DTOs when they need different fields. Use the same field requirements to shape the repository projection. Keep fields used only for backend logic out of the serialized response.
- **Verify the contract through the API.** Check actual request binding and serialized keys, including query parameters and nested response fields. Keep the frontend types and API schema aligned with those keys. Before removing a published field, account for every supported consumer of that endpoint.

## Validate input on both frontend and backend

- **Validate on the frontend before submitting.** Check the required fields, types, formats, limits, allowed values, and cross-field rules that the client can evaluate. Show actionable errors next to the affected fields. Use the API's canonical field names and apply the same input rules as the backend. Reuse an existing shared schema or contract when the project supports it.
- **Validate every request on the backend.** Treat the backend as authoritative for all callers. Use request binding or validators for shape, types, and basic constraints. Keep business rules, authorization, and checks that depend on current data in the service or use case. Enforce durable invariants in the database where applicable, such as uniqueness under concurrent writes.

## Return all field validation errors together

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
