# Linux port audit — KittyDy0 Launcher

Audit source: user-provided Windows source archive (KittyDy0 Launcher, project version 6.0.0).
Target repository: `dtr970009-coder/Kittydy0-Laucher-linux`.

## Step 1 — source inventory

The Windows project is a .NET 8 WPF application:
- Target framework: `net8.0-windows`
- UI entry points: `App.xaml`, `MainWindow.xaml`, `MainWindow.xaml.cs`
- View model: `MainViewModel.cs`
- Theme resources: `Themes/LiquidGlass.xaml`, `Themes/Skin.Flat.xaml`, `Themes/Skin.Glass.xaml`, `Themes/Theme.xaml`
- Custom controls: `Controls/*`
- Services include authentication, instance storage, Java/game launch, mod browsing, modpack import/export, portal news and Sunrise/Horizon integrations.

The archive contains the main source and assets, but it does not contain a separate `Views/` or `ViewModels/` tree. The current view model is at the project root.

## Existing mod source contracts

`Services/ModSources.cs` defines `IModSource` and adapters for Modrinth and CurseForge. It delegates search, details, versions, installation and modpack download to `ModBrowser`.

Observed API roots in `Services/ModBrowser.cs`:
- Modrinth: `https://api.modrinth.com/v2`
- CurseForge: `https://api.curseforge.com/v1`
- KittyDy0 CurseForge proxy: `https://kittydy0.online/api/curseforge`
- Proxy status: `https://kittydy0.online/api/curseforge/status`

The existing code also contains CDN host allow-lists and download-permission handling. These behaviors must be preserved during the port; do not replace them with guessed endpoints or unrestricted URL downloads.

## Porting constraints found

The WPF project cannot be built as a Linux desktop app as-is. The project file targets `net8.0-windows` and enables WPF.

Windows-specific areas identified in the source include:
- WPF UI and dispatcher usage throughout the window and custom controls.
- `ProtectedData` / DPAPI in `Services/ApiKeys.cs`.
- Windows Registry and Shell notification in `Services/FileAssociation.cs`.
- Windows named-pipe/mutex and WPF dispatcher integration in `Services/SingleInstance.cs`.
- Windows graphics probing and theme/UI preference code.
- WPF bitmap/media types in the mod browser and custom controls.

These must be isolated behind platform abstractions or replaced with cross-platform Avalonia/.NET implementations. Do not blindly copy WPF controls into the Linux project.

## Missing or platform-bound assets

- The Windows project file references `tools/sunrise-cli.exe`, but that binary is not present in the uploaded archive. A Linux build must obtain or build a Linux-compatible Sunrise CLI explicitly; it must not attempt to execute the Windows .exe.
- The project declares `Fonts/*.ttf` resources, but no Fonts directory/files are present in the archive. Font embedding should remain optional.
- `MainWindow.g.cs` is generated output and should not be ported as source.

## Planned implementation sequence

1. Audit and document source boundaries (this commit).
2. Create an Avalonia desktop project while preserving the Windows screen hierarchy, labels, theme values, icons and navigation from the supplied WPF source.
3. Extract/reuse platform-neutral services and introduce Linux implementations for paths, secure settings, single-instance behavior, file association and process launching.
4. Connect the existing Modrinth, CurseForge and KittyDy0 service contracts to the Avalonia UI. Keep CurseForge credentials out of committed source and use the KittyDy0 proxy where configured.
5. Build and test Linux x64 and ARM64 packages in GitHub Actions; only publish artifacts after successful jobs.

## Validation status

This commit is an audit/documentation checkpoint only. No Linux GUI port or successful build is claimed yet. The current Actions workflow builds the CLI from the macOS repository, not the WPF desktop UI. The local environment used for this audit did not have the .NET SDK installed, so a local `dotnet build` was not possible.
