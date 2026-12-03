# Streaming CSV export and progress polling

Use this guide when implementing or reviewing CSV exports so large datasets never exhaust server memory or hit HTTP request timeouts. Follow the target repository's queue, cache, storage, and route conventions.

## Stream rows with cursor and `yield` to keep memory bounded

- **Never materialize the entire export dataset in memory.** Do not load all matching rows into an array/list or build the whole CSV string in RAM before writing. Stream records lazily from the database (or source file) using a cursor and generator (`yield` or the stack's streaming equivalent) and write each row directly to an output file stream on disk.
- **Apply full query hygiene on the export stream.** Enforce caller authorization scope, exclude soft-deleted rows (`deleted_at IS NULL`), project only the exported columns (never `SELECT *`), and never execute per-row N+1 queries while iterating. When exported rows need related aggregates or child data, fetch them via joins or bounded keyset/ID chunks outside the per-row loop.
- **Format CSV safely.** Write UTF-8 (prepend UTF-8 BOM only when Excel compatibility is required), serialize rows with a real CSV writer (`fputcsv` / language CSV writer) rather than string concatenation, flush/close file handles cleanly, and neutralize formula-injection prefixes (`=`, `+`, `-`, `@`) for untrusted text fields where appropriate.

| Stack | Low-memory read stream (`cursor` + `yield`) | Streaming CSV file write |
| --- | --- | --- |
| PHP / Laravel | Query `->cursor()` or `->lazyById()` + `\Generator` (`yield`) | `fopen(..., 'w')` + `fputcsv()` + periodic `gc_collect_cycles()` |
| C# / ASP.NET Core | `AsNoTracking().AsAsyncEnumerable()` / `IAsyncEnumerable<T>` (`yield return`) | `StreamWriter` / streaming CSV writer |
| Java / Spring Boot | `Stream<T>` / JDBC cursor / `ScrollableResults` | `BufferedWriter` / streaming CSV writer |
| TypeScript / NestJS | DB cursor/stream + `async function*` (`yield`) | `fs.createWriteStream()` with backpressure handling |
| Python / FastAPI | SQLAlchemy `yield_per()` / server-side cursor + generator `yield` | `csv.writer` writing to file handle |
| Go / HTTP | `sql.Rows.Next()` loop / channel iterator | `os.Create()` + `encoding/csv.NewWriter()` with periodic `Flush()` |

## Use a 3-endpoint asynchronous export lifecycle backed by cache

Split large CSV exports into three endpoints — start, status polling, and file download — so the web request returns immediately and a background worker streams the file.

1. **`POST /<resource>/export` (Start export task):**
   - Validate filter inputs and capture the caller's identity and tenant scope.
   - Generate an unguessable `taskId` (such as a UUID/ULID), initialize the progress payload in cache (e.g. Redis) with a bounded TTL (for example 24 hours) and `status: "pending"`, dispatch the background job/worker, and return immediately with `taskId` and `statusUrl`.
2. **`GET /<resource>/export-status/{taskId}` (Read progress from cache):**
   - Validate `taskId` format and verify the caller is authorized to access this task.
   - Read progress directly from **cache** (never re-query the database on every status poll). Return `status` (`pending`, `processing`, `completed`, `failed`), `processedItems`, `totalItems`, `progressPercent`, `downloadUrl` (once completed), and `error` (if failed). Return `404` when the task does not exist or has expired.
3. **`GET /<resource>/download-export/{taskId}` (Stream download):**
   - Validate `taskId`, authorize the caller, and resolve the file safely inside the dedicated exports directory (never allow path traversal).
   - Stream the file from disk with `Content-Type: text/csv; charset=utf-8` and `Content-Disposition: attachment` without buffering the file in RAM. Clean up exported files after download (when single-download fits the contract) or via TTL-aligned expiry cleanup.

```json
{
  "taskId": "01JFA9X7P4Q2K8M3N5R6T7V8W9",
  "status": "processing",
  "totalItems": 12500,
  "processedItems": 4300,
  "progressPercent": 34,
  "fileName": "students_export.csv",
  "downloadUrl": null,
  "error": null
}
```

## Track progress in cache inside the background worker

- **Compute total count once, then stream and update cache throttled.** Determine `totalItems` once using the same scoped, non-deleted predicates, set cache state to `processing`, and stream rows to the CSV file. Update the cache snapshot periodically (for example whenever `progressPercent` changes, every N items such as 50–100 rows, or at least once per second) and unconditionally on completion so 1-second frontend polls see smooth progress without hammering cache on every row.
- **Handle failure and cleanup atomically.** Wrap execution in error handling (and the queue's `failed()` hook when supported) to record `status: "failed"` and a safe error message in cache, close file handles, and delete partial output files or temporary input files in `finally`.

## Trigger once and poll every 1 second on the frontend

- **Start with one `POST` request.** When the user clicks Export, send a single `POST /<resource>/export` request with the current active filters/search to obtain `taskId`, disable duplicate export clicks while starting, and display the progress bar (`processedItems / totalItems`, `progressPercent%`). Persist the active `taskId` (non-sensitive ID only) in storage if the UX should resume progress tracking after a page reload.
- **Poll status every 1 second (`1000ms`) without overlapping requests.** Immediately check `GET /<resource>/export-status/{taskId}` and then poll every `1000ms` by scheduling the next tick after the current response settles (or skipping while an earlier poll is still in flight). Cancel polling and abort in-flight requests cleanly on unmount.
- **Stop polling on terminal states.** When `status === "completed"`, stop polling, clear any saved `taskId`, and trigger or display the CSV download using `downloadUrl` (sending credentials/auth headers as required by the API). When `status === "failed"` or `404`, stop polling, clear any saved `taskId`, and surface an in-app error notification with a retry option.

## Verify changes

- **Memory and streaming.** Verify the export uses a streaming cursor/generator (`yield`) and writes incrementally to disk without loading all rows into memory or running N+1 queries; confirm soft-deleted and out-of-scope records are excluded.
- **Cache progress and security.** Confirm status polling reads from cache only, `processedItems / totalItems` advances smoothly to `100%`, unauthorized users cannot read status or download another user's/tenant's `taskId`, and failures clean up partial files and set `status: "failed"`.
- **Frontend polling lifecycle.** Verify Export sends one `POST`, polls `/export-status/{taskId}` every 1 second without overlapping requests, stops immediately on `completed`/`failed`/unmount, and downloads a valid UTF-8 CSV matching the active filters.
