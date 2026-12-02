---
name: layered-project-structure
description: Thiết kế hoặc rà soát ứng dụng theo ranh giới điểm vào, nghiệp vụ và truy cập dữ liệu (Controller–Service–Repository). Dùng khi thêm module, tách tầng, chuẩn hóa cấu trúc code hoặc thiết kế query, phân trang, index, migration và transaction cho tầng dữ liệu.
---

# Tổ chức code theo tầng và tính năng

## Chọn cấu trúc phù hợp với repo

1. Đọc hướng dẫn tại repo và thư mục đích. Lần theo một tính năng tương tự từ điểm vào đến nơi đọc hoặc ghi dữ liệu. Xác định cách repo đặt tên file, đóng gói module, khai báo hợp đồng và gắn các triển khai.
2. Giữ cấu trúc theo tầng hoặc theo tính năng mà repo đang dùng. Trong dự án mới, chọn cấu trúc theo tính năng khi các file thường thay đổi cùng nhau, hoặc theo tầng khi các tầng đã có module hay package riêng. Với dự án hiện hữu, ưu tiên thay đổi trong tính năng liên quan và giữ kiến trúc đã chọn như CQRS hay hexagonal nếu repo có sẵn.
3. Áp dụng các vai trò bên dưới vào thành phần tương đương. Với CLI, worker hay consumer, điểm vào là command, job handler hay consumer. Với logic thuần hoặc tính năng không lưu dữ liệu, chỉ tạo thành phần cần dùng. Để ánh xạ vai trò sang cây thư mục của từng stack, xem [ví dụ theo hệ sinh thái](references/framework-mappings.md).

## Ranh giới trách nhiệm

- **Điểm vào · Controller, route handler, resolver.** Nhận đầu vào, đọc danh tính đã xác thực, kiểm tra hình dạng dữ liệu, gọi service hoặc use case, rồi chuyển kết quả thành status, response hay exit code. Đóng gói bộ lọc, sắp xếp và phân trang vào một request, schema hoặc đối tượng options theo quy ước của stack. Route ID, metadata xác thực và tín hiệu hủy có thể là tham số riêng. Giữ truy cập dữ liệu và quyết định nghiệp vụ ngoài điểm vào.
- **Nghiệp vụ · Service, use case, command/query handler.** Điều phối quy trình và tích hợp, xử lý điều kiện nghiệp vụ, xác định phạm vi dữ liệu mà người dùng hoặc tenant được phép thao tác và ánh xạ kết quả ứng dụng. Đặt các bất biến của domain trong thành phần domain khi kiến trúc có tầng này. Gọi hợp đồng truy cập dữ liệu của tính năng. Kiểu HTTP, ORM, SQL và chi tiết phiên kết nối ở lại tầng sở hữu chúng.
- **Truy cập dữ liệu · Repository, DAO, query adapter.** Sở hữu ORM, SQL, query, projection, sắp xếp, phân trang và ghi dữ liệu. Áp dụng phạm vi đã được nghiệp vụ xác định ngay trong truy vấn khi cần để giữ tính đúng đắn của kết quả và tổng số bản ghi. Trả kết quả đã đọc hoặc mô hình trung lập với công nghệ lưu trữ. Giữ ORM query builder, session và truy vấn trì hoãn trong triển khai. Service xác định thao tác nào cần nguyên tử, còn repository hoặc cơ chế quản lý giao dịch của repo thực thi giao dịch.

Điểm vào gọi hợp đồng hoặc API công khai của nghiệp vụ. Nghiệp vụ gọi hợp đồng hoặc API công khai của tầng dữ liệu. Gắn triển khai ở nơi khởi tạo ứng dụng hoặc nơi framework đăng ký dependency. Dùng interface đặt cạnh triển khai khi đó là quy ước của repo, hoặc đặt hợp đồng ở tầng sử dụng nếu kiến trúc dự án yêu cầu. Với ngôn ngữ dùng hàm hoặc structural typing, function signature, type, protocol hoặc trait có thể biểu đạt cùng ranh giới. Dùng thành phần có sẵn nếu nó đã thực hiện đúng vai trò.

## Hợp đồng và file

- **Request** biểu diễn dữ liệu đầu vào của một thao tác, gồm body, query hoặc command. **Response** biểu diễn kết quả công khai của thao tác. **DTO** biểu diễn dữ liệu truyền qua ranh giới, chẳng hạn một phần tử trong danh sách. Làm rõ ba vai trò bằng tên hoặc vị trí theo repo. Tách mô hình lưu trữ khỏi hợp đồng công khai. Khi hình dạng của request gắn với cơ chế binding của framework, chuyển sang kiểu đầu vào trung lập trước khi đưa vào nghiệp vụ.
- Giữ một trách nhiệm chính cho mỗi file. Với stack hoặc repo dùng quy tắc một kiểu mỗi file, đặt tên file khớp kiểu và tách request, response, DTO, interface và implementation theo quy ước hiện hành. Với stack tổ chức theo module, có thể đặt các khai báo nhỏ phục vụ cùng một hợp đồng hoặc hành vi trong cùng file.

## Kiểm tra thay đổi

Lần theo một luồng qua điểm vào thực tế để kiểm tra binding, quyền nghiệp vụ, hợp đồng dữ liệu và kết quả trả về. Với refactor, giữ hành vi bên ngoài trong phạm vi yêu cầu, gồm route, tên trường, mặc định, lỗi và thứ tự kết quả. Kiểm tra đăng ký dependency và chạy các kiểm tra liên quan mà repo cung cấp. Khi thay đổi truy vấn hoặc giao dịch, kiểm tra trên hệ quản trị đích nếu khả dụng và ghi rõ phần nào đã được kiểm chứng.

Khi viết hoặc sửa truy vấn, thiết kế index, đổi phân trang hoặc xử lý giao dịch và ghi đồng thời, dùng [hướng dẫn tầng dữ liệu](references/data-access.md). Chọn phần phù hợp với thay đổi và xác minh trên phiên bản database mà dự án triển khai.
