# FFmpeg 打包资源

将 Windows 版 `ffmpeg.exe` 和 `ffprobe.exe` 放在此目录。可从已有资源目录导入：

```powershell
npm run prepare:ffmpeg -- "D:/MyData/MyWork/2026/Code/video-lens/resources"
```

导入后运行 `npm run electron:build`，两个程序会随安装包复制到应用的 `resources/` 目录（位于 `app.asar` 外，可直接执行）。开发模式也优先使用本目录中的程序。

打包前会验证两个程序均存在且可执行；缺少资源时会中止并显示导入方法。大型二进制文件已在 `.gitignore` 中排除，新检出项目或 CI 构建前需单独准备。

替换版本时同时更新这两个程序。如果本地使用依赖 DLL 的动态构建，请手动将其运行时 DLL 和许可证文件放入此目录和 `ffmpeg-licenses/` 子目录；导入命令只复制两个 EXE。

分发 FFmpeg 时，应同时遵守所使用构建的许可证及源码提供要求。

## GitHub Actions

CI 使用 `scripts/fetch-release-ffmpeg.ps1` 下载 SHA-256 校验通过的 [TAS-FFMPEG v9.0.2 Windows x64 构建](https://github.com/NevermindNilas/TAS-FFMPEG/releases/tag/v9.0.2)，把两个 EXE、运行时 DLL 和许可证文本一同打包。正式 Release 会同时附上校验过的同版本对应源码。更新构建时请一起更新脚本中的版本、二进制摘要和源码摘要，并重新运行打包测试。
