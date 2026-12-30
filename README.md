# 睦月（2027-Project-Mutsuki）

一款致敬早期 RPG Maker 与《梦日记》气质的轻量原生桌面剧情游戏。使用 **LÖVE 11.5 (LuaJIT)** 构建，不含 Web 壳，聚焦于克制、平凡、不作裁决的日常与告别。

## 内容范围（完整七夜 · 12月25日 — 1月1日）
- **7 个现实夜晚（1K 出租屋）**：12 月 25 日至 12 月 31 日（大晦日），写梦日记存档、查看静音手机、把脸埋进枕头里、入睡。
- **三幕梦境与 29 张手工场景**：
  - 第一幕 · 童年（夜一、夜二）：夏夜田埂、雨檐廊下、蜡笔街巷、锁着的告别室门廊、第一扇门（三选带走）。
  - 第二幕 · 少年（夜三、夜四）：梦中书桌、布告长廊（`4/3` 成绩单当面挤压）、考场教室（破格演出：时钟骤停与全屋试卷翻白）、红笔雨巷、傍晚天台、第二扇门。
  - 第三幕 · 成年（夜五、夜六）：重合的出租屋、换乘通道（`工牌（藤原）+ 手机` 双负担挤压）、末班电车（破格演出：乘客照常下车与车厢逐节熄灯，可在座位放下工牌）、格子间之海、凌晨便利店（可在柜台关掉手机、拿热饮）、灰雪街道（楼下的猫）。
  - **8 处各自独立的遗址空间**：每一件留在门后或被迫放下的非强制心象，都有自己专属的可进入遗址。
  - 终夜 · 大晦日：雪中的旧院、终于推开的告别室、三个平等结局（**「长眠」「照常」「睦月」**），随手心留下的物件产生 2～4 处细节变化。
- **随时停下坐着（`C`）**：在任意位置停下休息，零惩罚、零计时、零评语，与「长眠」彻底割裂。

## 文档基线
- [精神内核（最高优先级）](docs/SPIRITUAL_CORE.md)
- [剧情架构 v0.4](docs/NARRATIVE_ARCHITECTURE.md)
- [技术与工程宪章](docs/TECHNICAL_CHARTER.md)
- [开发环境与第三方插件清单（跨设备复现）](docs/DEV_ENVIRONMENT.md)

## 操作方式
- **移动**：方向键 / `WASD` / 手柄十字键或左摇杆
- **调查 / 确认**：`Z` / `Enter` / `Space` / 手柄 `A`
- **取消 / 静默菜单（含掐自己醒来、整理手心与设置）**：`X` / `Esc` / 手柄 `B`
- **切换手心心象（感知滤镜）**：`Q` / `E` / `Tab` / 手柄 `LB`·`RB`
- **停下来安静坐着**：`C` / 手柄 `Y`
- **切换桌面全屏**：`F4` / `Alt+Enter`
- **快捷调节音量**：`-` / `=`

## 本地运行与测试
- 直接运行：安装 [LÖVE 11.5](https://love2d.org/) 后在仓库根目录执行 `love .`（或在 GitHub Actions 构建产物里直接下载免安装 Windows / macOS 包）。
- 静态检查与自动化测试：
  ```bash
  bash scripts/setup-env.sh
  export PATH="$HOME/.local/bin:$PATH"
  export LUA_PATH="$HOME/.local/share/lua/5.1/?.lua;$HOME/.local/share/lua/5.1/?/init.lua;;"
  export LUA_CPATH="$HOME/.local/lib/lua/5.1/?.so;;"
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