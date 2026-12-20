# Kittydy0-Laucher-linux
KittyDy0 Launcher cho Linux (giai đoạn 1: bản dòng lệnh), đóng gói thành `.deb` và `.AppImage` (x86_64 và arm64).

Mã nguồn lấy từ https://github.com/dtr970009-coder/Kittydy0-Laucher-macos (phần lõi dùng chung `KittyDy0Launcher.Core` và `KittyDy0Launcher.Cli`).

Build: tab Actions > "Build Linux (.deb + .AppImage)" > Run workflow, rồi tải file ở Artifacts.

Cài:
    sudo apt install ./kittydy0-launcher_1.0.0_amd64.deb
    # hoặc
    chmod +x KittyDy0Launcher-1.0.0-x86_64.AppImage && ./KittyDy0Launcher-1.0.0-x86_64.AppImage

Chạy: `kittydy0-launcher` (hỏi phiên bản/tên/RAM) hoặc `kittydy0 play 1.21.1 Steve`.
