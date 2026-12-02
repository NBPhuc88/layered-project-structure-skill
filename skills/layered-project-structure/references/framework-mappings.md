# Project structure by ecosystem

The paths below illustrate the same `ListStudents` operation. Use the roles to interpret an existing project and adapt the names to its conventions.

| Stack | Entry point | Business logic | Data access | Input contract |
| --- | --- | --- | --- | --- |
| C# / ASP.NET Core | `Api/Controllers/StudentsController.cs` | `Infrastructure/Services/StudentSvc/IStudentService.cs` and `StudentService.cs` | `Infrastructure/Repositories/StudentRepo/IStudentRepository.cs` and `StudentRepository.cs` | `Application/Requests/GetStudentsRequest.cs` |
| Java / Spring Boot | `student/web/StudentController.java` | `student/application/StudentService.java` | `student/persistence/StudentRepository.java` | `student/web/ListStudentsRequest.java` |
| TypeScript / NestJS | `students/students.controller.ts` | `students/students.service.ts` | `students/students.repository.ts` | `students/contracts/list-students.request.ts` |
| Python / FastAPI | `students/routes.py` | `students/service.py` | `students/repository.py` | `students/schemas/list_students_request.py` |
| PHP / Laravel | `app/Http/Controllers/StudentController.php` | `app/Services/Students/StudentService.php` | `app/Repositories/Students/StudentRepository.php` | `app/Http/Requests/ListStudentsRequest.php` |
| Go / HTTP | `internal/students/handler.go` | `internal/students/service.go` | `internal/students/postgres/student_repository.go` | `internal/students/list_options.go` |

## Apply the boundaries to a list operation

1. The entry point binds `search`, `status`, `page`, and `pageSize` to one input contract, reads the caller identity from authenticated context, and calls the service. Preserve query parameter names and defaults during a refactor.
2. The service determines what the caller may see, calls the repository with validated criteria, and builds the application result. The repository input contract captures the effective scope and criteria.
3. The repository applies the scope and filters before counting or selecting the page. It uses a tie-breaker for equal sort values and returns the materialized result.

## Express contracts in the project's style

- **.NET in the SAM Digital layout.** Put `GetStudentsRequest.cs`, `StudentListResponse.cs`, and `StudentSummaryDto.cs` in `Requests/`, `Responses/`, and `DTOs/` respectively. Put each interface beside its implementation in the feature directory, with each type in a separate file whose name matches the type exactly. Follow the project's shared enum exception when it applies.
- **TypeScript with dependency injection.** When a TypeScript interface represents the NestJS contract, bind it through a runtime token using the repository's convention. When injecting a class, express the boundary through its public methods.
- **Python and Go.** Group related Python models in a package with one model per file, such as `ListStudentsRequest` in `list_students_request.py`. In Go, place the interface in the consuming package when needed and declare it separately from the implementing struct. For example, use `student_reader.go` for `StudentReader` and `student_repository.go` for `StudentRepository`.
- **Frontend.** In a React or Vue feature that calls an API, the entry point can be a route, page, or component. Coordinate the workflow in a hook, composable, or store according to the repository. Keep HTTP communication in the API module and local presentation logic in the component.
