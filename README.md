# SketchUp Extension MCP

Mô tả cho Claude, Codex hoặc Antigravity những công cụ SketchUp bạn muốn tạo. Trợ lý AI sẽ chỉnh sửa mã Ruby của tiện ích trong kho mã này và dùng MCP để kiểm tra mô hình đang mở trong khi bạn thử nghiệm.

| Thư mục | Mục đích |
| --- | --- |
| [mcp-extension](mcp-extension/) | Chứa bộ lắng nghe kết nối (Ruby listener) chạy trong SketchUp và máy chủ MCP viết bằng Python do trợ lý AI khởi chạy. |
| [user-extension](user-extension/) | Chứa bộ công cụ SketchUp của bạn. Mẫu có sẵn lệnh **Selection Summary** và có thể đóng gói thành tệp RBZ độc lập. |

```text
Trợ lý AI  <-- MCP qua stdio -->  Cầu nối Python  <-- 127.0.0.1:9877 -->  SketchUp
                                                                            |
                                                                   Tiện ích Ruby của bạn
```

## Cài đặt trên Windows

### Bắt đầu từ tệp ZIP

1. Tải tệp `SketchupExtension-addin-MCP-vX.Y.Z.zip` trong mục **Assets** của bản phát hành, rồi giải nén. Bản ZIP có mã nguồn để chỉnh sửa và hai tệp RBZ dựng sẵn trong `dist/`. Bạn có thể dùng tệp **Code → Download ZIP** của GitHub nếu chỉ cần mã nguồn.
2. Mở thư mục giải nén chứa `README.md` và `install.bat` trong ứng dụng desktop theo hướng dẫn bên dưới. Bạn có thể bắt đầu chỉnh sửa tiện ích từ thư mục này ngay. Để kiểm thử trong SketchUp đang chạy, cài và khởi động cầu nối theo các bước tiếp theo.

### Cài cầu nối MCP

1. Cài [uv](https://docs.astral.sh/uv/getting-started/installation/), rồi mở một cửa sổ dòng lệnh mới tại thư mục gốc của kho mã. uv sẽ thiết lập môi trường Python.
2. Chạy `.\install.bat` để cài cho các phiên bản SketchUp được phát hiện, hoặc chạy `.\install.bat 2026` để chỉ cài cho phiên bản 2026. Trình cài đặt sao chép cầu nối vào thư mục Plugins của SketchUp trong hồ sơ người dùng Windows và in cấu hình MCP cục bộ.
3. Khởi động lại SketchUp. Nếu được nhắc, hãy bật **SketchUp Extension MCP** trong **Extension Manager**. Sau đó chọn **Extensions → SketchUp Extension MCP → Start Server**.
4. Kết nối công cụ AI theo hướng dẫn bên dưới. Yêu cầu trợ lý gọi `get_model_info` và cho biết tên mô hình đang mở.

Bạn cũng có thể cài cầu nối từ **Extension Manager**. Chạy `uv sync --locked --project mcp-extension`, sau đó chạy `uv run --locked --project mcp-extension python scripts/build_rbz.py bridge` và cài tệp `dist/sketchup_extension_mcp.rbz`.

## Kết nối công cụ AI

### Ứng dụng desktop

Chạy `.\install.bat` trong PowerShell và giữ lại phần JSON mà trình cài đặt in ra. Mục `mcpServers.sketchup-extension` chứa đường dẫn tuyệt đối đến `uv.exe` và danh sách đối số dành cho máy của bạn. Mở SketchUp trên cùng máy Windows và chọn **Extensions → SketchUp Extension MCP → Start Server**.

#### Claude Desktop

1. Mở `%APPDATA%\Claude\claude_desktop_config.json` trong trình soạn thảo văn bản. Nếu tệp chưa có, tạo tệp với nội dung JSON do trình cài đặt in ra.
2. Nếu tệp đã có cấu hình, thêm mục `sketchup-extension` vào đối tượng `mcpServers` hiện có và giữ các mục khác.
3. Thoát hẳn Claude Desktop rồi mở lại. Trong cuộc trò chuyện, mở **+ → Connectors** để kiểm tra các công cụ của máy chủ.

[Hướng dẫn kết nối MCP cục bộ cho Claude Desktop](https://modelcontextprotocol.io/docs/develop/connect-local-servers)

#### ChatGPT Desktop

Trong **ChatGPT → Work**, mở thư mục giải nén làm thư mục làm việc cục bộ. Bạn có thể bắt đầu bằng yêu cầu «Đọc `README.md` và `AGENTS.md`, rồi thêm công cụ tôi mô tả vào `user-extension/`». Việc chọn thư mục cấp quyền làm việc với tệp. Khả năng dùng MCP cục bộ trong phiên Work phụ thuộc vào chế độ chạy và cấu hình không gian làm việc. Để kết nối trực tiếp với mô hình SketchUp theo cấu hình của bộ công cụ này, dùng phiên **Codex** cục bộ như sau. [Hướng dẫn ChatGPT Work](https://learn.chatgpt.com/docs/get-started-with-work)

1. Chọn **Codex** trong menu chuyển chế độ. Mở **Settings → MCP servers → Add server**.
2. Đặt tên máy chủ là `sketchup-extension` và chọn **STDIO**. Dùng giá trị `command` từ JSON của trình cài đặt làm đường dẫn đến `uv.exe`. Nhập các đối số theo đúng thứ tự `run`, `--locked`, `--project`, đường dẫn tuyệt đối đến thư mục `mcp-extension`, rồi `sketchup-mcp2`. Giữ đường dẫn thư mục thành một đối số nếu có khoảng trắng.
3. Lưu rồi chọn **Restart**. Mở thư mục kho mã này trong một phiên Codex với **Work in → This computer**. Gõ `/mcp` trong ô nhập để kiểm tra kết nối.

[Hướng dẫn cấu hình MCP trong ChatGPT Desktop](https://learn.chatgpt.com/docs/extend/mcp) · [Chọn môi trường chạy Codex](https://learn.chatgpt.com/docs/environments/modes)

#### Antigravity Desktop

1. Từ thư mục giải nén, chạy `.\install.bat -Antigravity` hoặc `.\install.bat 2026 -Antigravity` để cài cho SketchUp 2026. Trình cài đặt tự thêm cấu hình MCP vào `.agents/mcp_config.json` trong thư mục này.
2. Trong Antigravity Desktop, chọn **New Project → Add Folder** rồi chọn thư mục giải nén chứa `README.md`. Chọn **Create**. Nếu được hỏi chế độ chạy, chọn **Local**. [Hướng dẫn tạo dự án trong Antigravity](https://antigravity.google/docs/ide-getting-started/)
3. Mở **Customizations → Installed → MCP Servers** để kiểm tra mục `sketchup-extension`. Mở lại dự án để nạp cấu hình vừa tạo. Nếu máy chủ đã xuất hiện và cần kết nối lại, chọn **⋮ → Restart**.

Để cấu hình thủ công, dùng **Copy Config File Path** trong **MCP Servers** và thêm mục `sketchup-extension` từ JSON của trình cài đặt vào `mcpServers`. Trong **Antigravity IDE**, mở tệp cấu hình qua **MCP Store → Manage MCP Servers → View raw config**. [Hướng dẫn MCP cho Antigravity](https://antigravity.google/docs/mcp/)

Sau khi cấu hình ứng dụng, gửi yêu cầu sau để kiểm tra kết nối với mô hình đang mở:

> Hãy gọi công cụ `get_model_info` của máy chủ `sketchup-extension` và cho tôi biết tên mô hình SketchUp đang mở.

### Codex CLI và Claude Code

Mở PowerShell tại thư mục gốc của kho mã và chạy lệnh tương ứng với công cụ bạn dùng.

```powershell
$project = (Resolve-Path .\mcp-extension).Path
$uv = (Get-Command uv.exe).Source

# Codex
codex mcp add sketchup-extension -- $uv run --locked --project $project sketchup-mcp2

# Claude Code
claude mcp add --transport stdio sketchup-extension -- $uv run --locked --project $project sketchup-mcp2
```

Cũng có thể thêm cấu hình JSON vào `.agents/mcp_config.json` của không gian làm việc khi dùng **Antigravity CLI**. Gõ `/mcp` để kiểm tra kết nối. [Hướng dẫn MCP cho Antigravity CLI](https://antigravity.google/docs/mcp/?tab=cli)

### Cổng kết nối và quyền chạy mã Ruby

Cổng `127.0.0.1:9877` dùng cho kết nối nội bộ giữa cầu nối và SketchUp. Ứng dụng AI khởi chạy cầu nối qua STDIO. Nếu đổi cổng SketchUp trong **Settings**, hãy đặt biến môi trường `SKETCHUP_EXTENSION_MCP_PORT` của máy chủ MCP thành cùng số cổng, rồi khởi động lại cả hai máy chủ. Giữ địa chỉ loopback mặc định khi phát triển trên cùng một máy.

Tính năng chạy mã Ruby mặc định ở trạng thái tắt. Khi cần kiểm thử tích hợp, hãy xem lại mã trước khi tạm bật tính năng này trong phần cài đặt của cầu nối. Khi bật, các ứng dụng kết nối cục bộ có thể chạy mã Ruby, kể cả các lệnh thao tác với tệp và gọi shell.

## Tạo tiện ích SketchUp của riêng bạn

1. Mở kho mã này trong công cụ AI và mô tả các lệnh cần có trong menu, dữ liệu đầu vào và những thay đổi cần thực hiện với hình học hoặc mô hình. Bạn có thể tham khảo yêu cầu mẫu dưới đây.

   > Trong `user-extension/`, thêm lệnh xuất tên và kích thước hộp bao (bounding box) của các nhóm đang được chọn ra tệp CSV. Dùng milimét làm đơn vị. Giữ lệnh Selection Summary và kiểm tra trên một mô hình thử nghiệm.

2. Kiểm tra các thay đổi mã Ruby trong [user-extension](user-extension/). Nếu đổi tên tiện ích, hãy giữ tên tệp nạp (bỏ phần mở rộng), tên thư mục mã nguồn và đường dẫn mà tệp nạp sử dụng nhất quán với nhau. Khi đổi tên tiện ích mẫu, hãy cập nhật cả không gian tên Ruby và mục `user` trong [scripts/build_rbz.py](scripts/build_rbz.py).
3. Đóng gói tiện ích của bạn.

   ```powershell
   uv run --locked --project mcp-extension python scripts/build_rbz.py user
   ```

4. Cài `dist/my_sketchup_tools.rbz` qua **Extension Manager → Install Extension** và khởi động lại SketchUp sau mỗi lần cập nhật. Chọn vài đối tượng trong một mô hình thử nghiệm, rồi chạy **Extensions → My SketchUp Tools → Selection Summary** để kiểm tra tiện ích mẫu. Dùng `get_model_info` và `get_selection` qua MCP để kiểm tra mô hình và các đối tượng đang được chọn.

Bạn có thể phân phối riêng tệp RBZ của tiện ích. Tiện ích mẫu dùng SketchUp Ruby API và chạy độc lập với cầu nối MCP.

## Đóng gói bản phát hành

Khi workflow đã có trên nhánh mặc định, mở **Actions → Build release → Run workflow** và nhập phiên bản, ví dụ `v0.1.0`. Workflow cũng tự chạy khi đẩy thẻ phiên bản dạng `vX.Y.Z`. Khi hoàn tất, tải gói chứa tệp ZIP và hai tệp RBZ trong phần **Artifacts** của lượt chạy. Để phát hành cho người dùng, đính kèm tệp ZIP trong **Assets** của GitHub Release.

Để đóng gói trên máy, chạy lệnh sau từ bản sao có Git.

```powershell
uv run --locked --project mcp-extension python scripts/build_release.py v0.1.0
```

Tệp ZIP gồm mã nguồn, hướng dẫn, trình cài đặt và cả hai tệp RBZ. Máy người dùng vẫn dùng uv để cài môi trường Python cho cầu nối.
