# KittyDy0 Launcher Linux — Avalonia port audit

This branch records the verified starting point before the Linux GUI port. It does not replace the Windows UI with a new design.

## Source of truth

- Windows application: https://github.com/dtr970009-coder/Kittydy0-Laucher
- Linux packaging repository: https://github.com/dtr970009-coder/Kittydy0-Laucher-linux

The Windows repository contains the WPF application entry point, `MainWindow.xaml`, `MainWindow.xaml.cs`, `MainViewModel.cs`, the theme dictionaries, custom Liquid Glass controls, and service classes. The existing visual layout and behavior in that repository are the reference for the Linux GUI.

## Verified current Linux repository state

- The checked-in `KittyDy0Launcher.csproj` targets `net8.0-windows` and enables WPF. It is not a Linux GUI project.
- The checked-in Linux workflow currently checks out the macOS repository and publishes `KittyDy0Launcher.Cli`; it does not build a graphical Linux launcher.
- WPF XAML and WPF controls are present in the Linux repository snapshot, but WPF itself cannot be used as the Linux UI runtime.
- The Linux snapshot is not a complete, buildable WPF project: the Windows entry point and ViewModel files must be sourced from the Windows repository, and Windows-only APIs must be isolated or replaced.
- The Windows project references Windows-specific APIs and packages (including WPF, registry/file association, Windows credential protection, and Win32 Skia assets). These require platform-specific replacements or conditional compilation.

## Porting rules

1. Keep the Windows `MainWindow.xaml` as the visual/interaction specification. Do not invent a different layout.
2. Convert the UI to Avalonia controls and styles; do not copy WPF namespaces or assume WPF XAML is compatible.
3. Reuse platform-neutral launcher services where they compile on .NET 8. Refactor OS-specific behavior behind interfaces.
4. Preserve Modrinth, CurseForge/KittyDy0 proxy, authentication, instance, Java, modpack import/export, and game launch behavior. Do not move API secrets into the desktop client.
5. Keep the existing CLI and packaging scripts working while adding a separate GUI project.
6. Build and test `linux-x64` and `linux-arm64` before publishing release artifacts.

## Ordered implementation plan

- Stage 1: create a separate Avalonia GUI project and port the window shell, navigation, theme resources, and icon from the Windows reference.
- Stage 2: port the custom Liquid Glass controls and effects with graceful fallbacks for Linux graphics drivers.
- Stage 3: connect the existing ViewModel/service behavior, replacing WPF dispatcher, image, clipboard, dialog, registry, and credential APIs as needed.
- Stage 4: update GitHub Actions to publish the GUI for x64 and ARM64, package .deb/AppImage, and upload artifacts.
- Stage 5: run CI, inspect logs, fix failures, and only then open a release-ready PR.

## Status

Audit only. No GUI implementation or successful Linux build is claimed by this commit.
