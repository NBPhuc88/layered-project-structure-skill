# Layered Project Structure

Agent Skill để tổ chức tính năng theo ranh giới điểm vào, nghiệp vụ và truy cập dữ liệu. Skill dùng quy ước sẵn có của dự án và có ví dụ cho ASP.NET Core, Spring Boot, NestJS, FastAPI, Laravel, Go, React và Vue.

- [Hướng dẫn chính](skills/layered-project-structure/SKILL.md) mô tả trách nhiệm từng tầng, hợp đồng request/response/DTO và cấu trúc file.
- [Ví dụ theo framework](skills/layered-project-structure/references/framework-mappings.md) minh họa cùng một thao tác trên nhiều stack.
- [Hướng dẫn tầng dữ liệu](skills/layered-project-structure/references/data-access.md) bao gồm SQL/ORM, search, phân trang, index, migration, transaction, retry và kiểm chứng trên hệ quản trị đích.

## Cài skill vào một dự án

Từ bản clone của repo skill, chạy lệnh dưới đây trên Linux hoặc macOS. Thay đường dẫn bằng thư mục gốc của dự án đích.

```sh
./install.sh /duong-dan/repo-du-an
```

Kết quả trong dự án đích:

```text
.agents/skills/layered-project-structure/
├── SKILL.md
└── references/
    ├── data-access.md
    └── framework-mappings.md
```

Mở dự án đích trong Codex và gọi `$layered-project-structure`. Để cả nhóm nhận cùng phiên bản khi pull, commit thư mục skill trong repo đích. Khi cập nhật, tải bản mới của repo skill rồi chạy lại lệnh cài. Nếu bản trong dự án khác nội dung, lệnh sẽ báo vị trí để bạn kiểm tra trước khi thay thế. [Tài liệu Codex về vị trí lưu skill](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

## Để agent đọc trực tiếp

Cho agent quyền đọc bản clone của repo này và dự án đích. Agent có thể tìm điểm vào qua [AGENTS.md](AGENTS.md), hoặc bạn có thể đưa đường dẫn tới `SKILL.md` trực tiếp trong yêu cầu.

```text
Đọc /duong-dan/layered-project-structure-skill/skills/layered-project-structure/SKILL.md
và áp dụng cho module đơn hàng trong /duong-dan/repo-du-an.
```

Với agent có chức năng nạp skill, dùng toàn bộ thư mục `skills/layered-project-structure/` để các liên kết đến tài liệu tham chiếu vẫn hoạt động.

## Cài một lần để dùng trong nhiều repo

Clone repo này rồi chạy từ thư mục gốc của bản clone trên Linux hoặc macOS. Sao chép cả thư mục skill để giữ các tài liệu đi kèm.

```sh
skill_root="$HOME/.agents/skills"
mkdir -p "$skill_root"
cp -R skills/layered-project-structure "$skill_root/"
```

Nếu Codex đã nhận skill này từ một thư mục cá nhân khác, cập nhật bản đã cài ở thư mục đó. Khi lấy phiên bản mới, dùng `git pull` trong bản clone rồi sao chép lại thư mục skill vào cùng vị trí. [Tài liệu Codex về vị trí lưu skill](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)

## Gọi skill

Mở dự án cần làm việc trong Codex và nhắc tên skill trong yêu cầu.

```text
Dùng $layered-project-structure để tổ chức module đơn hàng theo quy ước của repo.
Dùng $layered-project-structure để rà query danh sách, index ghép và transaction ghi đơn hàng.
```
