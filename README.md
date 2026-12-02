# Layered Project Structure

Skill cho Codex để tổ chức tính năng theo ranh giới điểm vào, nghiệp vụ và truy cập dữ liệu. Skill dùng quy ước sẵn có của dự án và có ví dụ cho ASP.NET Core, Spring Boot, NestJS, FastAPI, Laravel, Go, React và Vue.

- [Hướng dẫn chính](skills/layered-project-structure/SKILL.md) mô tả trách nhiệm từng tầng, hợp đồng request/response/DTO và cấu trúc file.
- [Ví dụ theo framework](skills/layered-project-structure/references/framework-mappings.md) minh họa cùng một thao tác trên nhiều stack.
- [Hướng dẫn tầng dữ liệu](skills/layered-project-structure/references/data-access.md) bao gồm SQL/ORM, search, phân trang, index, migration, transaction, retry và kiểm chứng trên hệ quản trị đích.

## Cài một lần để dùng trong nhiều repo

Clone repo này rồi chạy từ thư mục gốc của bản clone trên Linux hoặc macOS. Sao chép cả thư mục skill để giữ các tài liệu đi kèm.

```sh
skill_root="$HOME/.agents/skills"
mkdir -p "$skill_root"
cp -R skills/layered-project-structure "$skill_root/"
```

Nếu Codex đã nhận skill này từ một thư mục cá nhân khác, cập nhật bản đã cài ở thư mục đó. Khi lấy phiên bản mới, dùng `git pull` trong bản clone rồi sao chép lại thư mục skill vào cùng vị trí. [Tài liệu Codex về vị trí lưu skill](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

## Chia sẻ trong một repo dự án

Nếu muốn cả nhóm dùng cùng một phiên bản, chạy các lệnh dưới đây từ bản clone của repo skill. Đổi `/duong-dan/repo-du-an` thành đường dẫn thật, sau đó commit thư mục skill trong repo dự án để đồng đội nhận được khi pull.

```sh
project_dir="/duong-dan/repo-du-an"
mkdir -p "$project_dir/.agents/skills"
cp -R skills/layered-project-structure "$project_dir/.agents/skills/"
```

## Gọi skill

Mở dự án cần làm việc trong Codex và nhắc tên skill trong yêu cầu.

```text
Dùng $layered-project-structure để tổ chức module đơn hàng theo quy ước của repo.
Dùng $layered-project-structure để rà query danh sách, index ghép và transaction ghi đơn hàng.
```
