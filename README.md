# 睦月（2027-Project-Mutsuki）

一款致敬早期 RPG Maker 与《梦日记》气质的轻量原生桌面剧情游戏。使用 **LÖVE 11.5 (LuaJIT)** 构建，不含 Web 壳，聚焦于克制、平凡、不作裁决的日常与告别。

当前仓库包含**全部 P0 底层基建**与**夜二垂直切片（Night-2 Vertical Slice）**：
- 12 月 26 日现实出租屋（写梦日记、看静音手机、把脸埋进枕头里、入睡）；
- 童年梦境四区域与锁着的告别室门廊、5 件可作“感知滤镜”的童年心象；
- 第一扇门（三选带走，其余全部化为独立遗址）；
- 少年幕开头（心象变形、5 处独立遗址空间、`4/3` 成绩单当面挤压、傍晚天台）；
- 随时按 `C` 停下来安静坐着（零惩罚、零计时、零评语）。

## 文档基线
- [精神内核（最高优先级）](docs/SPIRITUAL_CORE.md)
- [剧情架构 v0.4](docs/NARRATIVE_ARCHITECTURE.md)
- [技术与工程宪章](docs/TECHNICAL_CHARTER.md)

## 操作方式
- **移动**：方向键 / `WASD` / 手柄十字键或左摇杆
- **调查 / 确认**：`Z` / `Enter` / `Space` / 手柄 `A`
- **取消 / 静默菜单（含掐自己醒来与设置）**：`X` / `Esc` / 手柄 `B`
- **切换手心心象（感知滤镜）**：`Q` / `E` / `Tab` / 手柄 `LB`·`RB`
- **停下来安静坐着**：`C` / 手柄 `Y`
- **切换桌面全屏**：`F4` / `Alt+Enter`
- **快捷调节音量**：`-` / `=`

## 本地运行与测试
- 直接运行：安装 [LÖVE 11.5](https://love2d.org/) 后在仓库根目录执行 `love .`（或在 GitHub Actions 构建产物里直接下载免安装 Windows / macOS 包）。
- 静态检查与自动化单测：
  ```bash
  bash scripts/setup-env.sh
  luacheck conf.lua main.lua src tests
  luajit tests/run_all.lua -v
  ```
- 重新生成像素美术、低保真音频与 `.love` 打包文件：
  ```bash
  python3 tools/build_assets.py
  python3 tools/build_audio.py
  bash scripts/package_love.sh
  ```

## 字体与许可
- 内置像素中文字体采用 [Fusion Pixel Font 12px](https://github.com/TakWolf/fusion-pixel-font)（SIL Open Font License 1.1），完整许可文件位于 `assets/fonts/fusion-pixel/`。