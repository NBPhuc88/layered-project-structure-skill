# Ví dụ tổ chức theo hệ sinh thái

Các đường dẫn minh họa cùng một thao tác `ListStudents`. Dùng các vai trò để đọc cấu trúc dự án hiện có và điều chỉnh tên theo quy ước của dự án.

| Stack | Điểm vào | Nghiệp vụ | Truy cập dữ liệu | Hợp đồng đầu vào |
| --- | --- | --- | --- | --- |
| C# / ASP.NET Core | `Api/Controllers/StudentsController.cs` | `Infrastructure/Services/StudentSvc/IStudentService.cs` và `StudentService.cs` | `Infrastructure/Repositories/StudentRepo/IStudentRepository.cs` và `StudentRepository.cs` | `Application/Requests/GetStudentsRequest.cs` |
| Java / Spring Boot | `student/web/StudentController.java` | `student/application/StudentService.java` | `student/persistence/StudentRepository.java` | `student/web/ListStudentsRequest.java` |
| TypeScript / NestJS | `students/students.controller.ts` | `students/students.service.ts` | `students/students.repository.ts` | `students/contracts/list-students.request.ts` |
| Python / FastAPI | `students/routes.py` | `students/service.py` | `students/repository.py` | `students/schemas.py` |
| PHP / Laravel | `app/Http/Controllers/StudentController.php` | `app/Services/Students/StudentService.php` | `app/Repositories/Students/StudentRepository.php` | `app/Http/Requests/ListStudentsRequest.php` |
| Go / HTTP | `internal/students/handler.go` | `internal/students/service.go` | `internal/students/postgres/repository.go` | `internal/students/list_options.go` |

## Áp dụng vào thao tác liệt kê

1. Điểm vào bind `search`, `status`, `page` và `pageSize` vào một hợp đồng đầu vào, lấy danh tính từ ngữ cảnh đã xác thực rồi gọi nghiệp vụ. Giữ tên query và giá trị mặc định hiện có khi chỉ tái cấu trúc.
2. Service xác định phạm vi người gọi được xem, gọi thao tác truy vấn với tiêu chí đã kiểm tra và tạo kết quả ứng dụng. Kiểu chuyển cho repository cần biểu đạt tiêu chí và phạm vi hiệu lực.
3. Repository áp dụng phạm vi và bộ lọc trước khi tính tổng hoặc lấy trang, sắp xếp với tiêu chí phân định khi giá trị trùng nhau, rồi trả dữ liệu đã đọc.

## Chọn cách biểu đạt hợp đồng

- **.NET theo mẫu SAM Digital.** Tách `GetStudentsRequest.cs`, `StudentListResponse.cs` và `StudentSummaryDto.cs` trong `Requests/`, `Responses/` và `DTOs/`. Đặt interface cạnh triển khai ở từng thư mục tính năng và giữ mỗi kiểu chính trong file cùng tên.
- **TypeScript có dependency injection.** Khi dùng interface TypeScript làm hợp đồng ở NestJS, gắn nó qua token lúc chạy theo cách repo đang dùng. Nếu dùng lớp làm dependency thực tế, giữ ranh giới qua các phương thức công khai của lớp.
- **Python và Go.** Nhóm các schema Python liên quan trong một module nếu phù hợp với repo. Với Go, đặt interface nhỏ ở package sử dụng nếu cần tách triển khai lưu trữ và giữ file theo hành vi.
- **Frontend.** Với một tính năng React hoặc Vue có gọi API, có thể ánh xạ điểm vào thành route, page hoặc component, giữ điều phối trong hook, composable hay store theo quy ước của repo, và đặt giao tiếp HTTP tại module API. Logic hiển thị cục bộ thuộc component.
