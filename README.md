# SketchUp Extension MCP

## Cài đặt và dùng với ChatGPT trên Windows

### 1. Tải và giải nén tiện ích

1. Mở [trang tải bản mới nhất](https://github.com/Son-The-SUN/SketchupExtension-addin-MCP/releases/latest). Cuộn xuống mục **Assets** ở cuối trang, rồi bấm **Source code (zip)** để tải. Nếu có tệp `SketchupExtension-addin-MCP-vX.Y.Z.zip`, bạn cũng có thể tải gói đó để có sẵn hai tệp RBZ trong `dist/`.

   ![Mục Releases trên trang GitHub của tiện ích](images/Screenshot%202026-12-13%20192925.png)

   ![Mục Assets với lựa chọn Source code (zip)](images/Screenshot%202026-12-13%20193023.png)

2. Trong File Explorer, bấm chuột phải vào tệp ZIP rồi chọn **Extract All…**. Sau khi giải nén, mở đến thư mục chứa trực tiếp `README.md`, `install.bat` và thư mục `mcp-extension`. Dùng thư mục này khi cài đặt và khi chọn dự án trong ChatGPT.

   ![Lệnh Extract All trong File Explorer](images/Screenshot%202026-12-13%20193103.png)

### 2. Cài cầu nối MCP trong SketchUp

1. Mở PowerShell tại thư mục đã giải nén và chạy `.\install.bat`. Trình cài đặt tự cài `uv` qua WinGet nếu cần, chuẩn bị môi trường Python, cài cầu nối cho các phiên bản SketchUp được phát hiện và tạo cấu hình MCP cho dự án Codex. Nếu chỉ muốn cài cho SketchUp 2026, chạy `.\install.bat 2026`.
2. Mở SketchUp. Nếu SketchUp đang mở, lưu công việc rồi mở lại để nạp tiện ích. Cầu nối mặc định tự chạy trên máy; nếu SketchUp yêu cầu, bật **SketchUp Extension MCP** trong **Extension Manager**.

Nếu máy thiếu WinGet, hãy cài `uv` thủ công rồi chạy lại `.\install.bat`. [Hướng dẫn cài uv trên Windows](https://docs.astral.sh/uv/getting-started/installation/)

### 3. Mở thư mục dự án trong ChatGPT Desktop

Cài ứng dụng ChatGPT Desktop trên cùng máy Windows đang chạy SketchUp, rồi đăng nhập. [Tải ChatGPT Desktop](https://chatgpt.com/download/)

Các ảnh dưới đây minh họa cách mở thư mục trong **Work**. Nếu thấy tab **Work**, chọn **Choose project**, rồi chọn thư mục chứa `install.bat` và bấm **Select Folder**. Đặt tên dự án, kiểm tra mục **Source folders** hiển thị **This computer**, rồi chọn **Create project**. Bước này giúp ChatGPT đọc và chỉnh sửa các tệp của tiện ích. Bạn cũng có thể mở thư mục đó trực tiếp trong **Codex** để tiếp tục bước 4. [Hướng dẫn ChatGPT Work](https://learn.chatgpt.com/docs/get-started-with-work)

![Nút Choose project trong ChatGPT Work](images/Screenshot%202026-12-13%20193154.png)

![Hộp thoại chọn thư mục đã giải nén](images/Screenshot%202026-12-13%20193232.png)

![Hộp thoại Create project với thư mục nguồn trên máy tính](images/Screenshot%202026-12-13%20193331.png)

### 4. Kết nối Codex với SketchUp

Chọn **Codex** trong ChatGPT Desktop, mở thư mục chứa `install.bat` và chọn **Work in → This computer**. Nếu Codex hỏi có tin cậy dự án này hay không, hãy xác nhận để nạp cấu hình dự án. Nếu Codex đã mở thư mục trước khi cài, khởi động lại ứng dụng. Gõ `/mcp` để kiểm tra máy chủ `sketchup-extension`. [Chọn môi trường chạy Codex](https://learn.chatgpt.com/docs/environments/modes)

Nếu dự án đã có cấu hình Codex riêng và `/mcp` chưa thấy máy chủ, dùng phần JSON do trình cài đặt in ra để thêm máy chủ `sketchup-extension` trong **Settings → MCP servers → Add server**. Chọn **STDIO**, nhập giá trị `command` và từng đối số trong `args`, rồi lưu và chọn **Restart**. [Cấu hình MCP trong ChatGPT Desktop](https://learn.chatgpt.com/docs/extend/mcp)

### 5. Kiểm tra kết nối và tạo khối mẫu

Trong SketchUp, mở một mô hình trống để thử. Gửi yêu cầu sau trong phiên Codex cục bộ.

> Hãy dùng `sketchup-extension` để gọi `get_model_info` và báo tên mô hình SketchUp đang mở. Nếu kết nối thành công, hãy tạo một khối hộp 1.000 × 1.000 × 1.000 mm trong mô hình thử, rồi kiểm tra kích thước của khối. Giữ mô hình ở trạng thái chưa lưu.

![Ví dụ yêu cầu ChatGPT kết nối với SketchUp và tạo một khối hộp để thử](images/Screenshot%202026-12-13%20193549.png)

Nếu `/mcp` hiển thị máy chủ nhưng `get_model_info` báo lỗi, hãy kiểm tra SketchUp đang mở và đã chọn **Start Server**. Cầu nối dùng địa chỉ nội bộ `127.0.0.1:9877`. Hãy giữ kết nối trên cùng máy.

### Có cần ChatGPT Plus hoặc Pro không?

**Không cần Plus hoặc Pro để dùng cầu nối qua Codex cục bộ.** OpenAI cung cấp Codex cho cả tài khoản **Free** và **Go**, với hạn mức tùy gói. Nếu tài khoản hoặc không gian làm việc của bạn chưa có tab **Work** như trong ảnh, hãy vào **Codex** và mở thư mục dự án trực tiếp. [Các gói ChatGPT hỗ trợ Codex](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan) · [Phạm vi sử dụng Work và Codex](https://help.openai.com/en/articles/20001275-chatgpt-work-and-codex)

Nếu chỉ dùng các lệnh có sẵn trong tiện ích độc lập `my_sketchup_tools.rbz`, bạn có thể cài trực tiếp trong SketchUp qua **Extension Manager → Install Extension** mà không cần tài khoản ChatGPT.

## Cấu trúc bộ công cụ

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

### Cài cầu nối từ tệp RBZ

Chạy `uv sync --locked --project mcp-extension`, sau đó chạy `uv run --locked --project mcp-extension python scripts/build_rbz.py bridge` và cài tệp `dist/sketchup_extension_mcp.rbz` qua **Extension Manager → Install Extension**.

## Kết nối Claude và Antigravity

### Ứng dụng desktop

Chạy `.\install.bat` trong PowerShell và giữ lại phần JSON mà trình cài đặt in ra. Mục `mcpServers.sketchup-extension` chứa đường dẫn tuyệt đối đến `uv.exe` và danh sách đối số dành cho máy của bạn. Mở SketchUp trên cùng máy Windows và chọn **Extensions → SketchUp Extension MCP → Start Server**.

#### Claude Desktop

1. Mở `%APPDATA%\Claude\claude_desktop_config.json` trong trình soạn thảo văn bản. Nếu tệp chưa có, tạo tệp với nội dung JSON do trình cài đặt in ra.
2. Nếu tệp đã có cấu hình, thêm mục `sketchup-extension` vào đối tượng `mcpServers` hiện có và giữ các mục khác.
3. Thoát hẳn Claude Desktop rồi mở lại. Trong cuộc trò chuyện, mở **+ → Connectors** để kiểm tra các công cụ của máy chủ.

[Hướng dẫn kết nối MCP cục bộ cho Claude Desktop](https://modelcontextprotocol.io/docs/develop/connect-local-servers)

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

Tệp ZIP gồm mã nguồn, hướng dẫn, trình cài đặt và cả hai tệp RBZ. Trình cài đặt dùng `uv` để chuẩn bị môi trường Python cho cầu nối.
