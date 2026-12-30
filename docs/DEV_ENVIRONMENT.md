# 开发环境与第三方插件清单（跨设备复现指南）

本文档记录《睦月》当前接入的全部第三方库、像素美术插件与运行环境，方便你在任意新设备（macOS / Linux / Windows）或新的 AI Agent 会话中一键恢复完整开发环境。

机器可读版本见 [`tools/dev_plugins.lock.json`](../tools/dev_plugins.lock.json)。

---

## 一、基础系统工具链

| 工具 | 推荐版本 | 用途 | macOS 快速安装 |
| --- | --- | --- | --- |
| **LÖVE** | `11.5` | 游戏运行引擎 | `brew install --cask love` |
| **LuaJIT** | `2.1` | 单元测试执行 | `brew install luajit` |
| **luacheck** | 任意最新版 | Lua 静态检查 | `brew install luarocks && luarocks install luacheck` |
| **Python** | `3.10+` | 像素素材管线与工具脚本 | `brew install python` |
| **Git** | `2.30+` | 仓库同步与拉取开发插件 | Xcode Command Line Tools |

Linux 环境也可直接运行 [`scripts/setup-env.sh`](../scripts/setup-env.sh) 安装基础 Lua/LÖVE 工具链。

---

## 二、游戏运行时第三方库（已随仓库托管在 `lib/`，无需手动安装）

以下 4 个纯 Lua 库已按原协议随仓库提交至 [`lib/`](../lib/)，并已自动打入 `mutsuki.love`；克隆仓库即可直接使用：

| 插件 | 仓库地址 | 锁定版本 | 协议 | 本地路径 | 用途 |
| --- | --- | --- | --- | --- | --- |
| **moonshine** | https://github.com/vrld/moonshine | `d39271e` | MIT | `lib/moonshine/` | 后处理着色器（柔光、暗角、色阶调色、胶片颗粒） |
| **flux** | https://github.com/rxi/flux | `bb33023` | MIT | `lib/flux.lua` | 轻量缓动库（对话框/立绘淡入、灯光呼吸、镜头停顿） |
| **anim8** | https://github.com/kikito/anim8 | `bd38def` | MIT | `lib/anim8.lua` | 精灵表帧动画驱动（行走/轻跑/待机呼吸/眨眼） |
| **bump.lua** | https://github.com/kikito/bump.lua | `95d9e40` | MIT | `lib/bump.lua` | 顺滑 AABB 滑动碰撞（过门框与家具绕行） |

---

## 三、开发期像素美术插件（通过脚本一键安装到 `.dev-tools/`，不打入游戏包）

以下 3 个开发期工具体积较大且仅用于生成/处理像素素材，因此由 `.gitignore` 忽略、不提交进仓库正文，跨设备时运行一键脚本即可拉取到完全一致的锁定版本：

| 插件 | 仓库地址 | 锁定版本 | 协议 | 本地路径 | 用途 |
| --- | --- | --- | --- | --- | --- |
| **nb3-pixel-craft** | https://github.com/cayden970207/nb3-pixel-craft | `4735224` | CC0 (素材) + MIT (工具) | `.dev-tools/nb3-pixel-craft` | 4 向俯视标准人偶骨架、无损像素网格提取、自动镜像拼表与脚底对齐 |
| **pixelwright** | https://github.com/m4bwav/pixelwright | `6cd2dde` | MIT | `.dev-tools/pixelwright` | `pxw.py` 命令行：真实像素网格对齐、色板锁定、描边清理、脚底投影 |
| **PixelOE** | https://github.com/KohakuBlueleaf/PixelOE | `7ce444b` | Apache-2.0 | `.dev-tools/PixelOE` | 对比度感知轮廓扩张像素化（高清立绘转复古像素头像） |

### 跨设备一键恢复命令

在仓库根目录执行：

```bash
bash scripts/setup-dev-plugins.sh
```

脚本会自动完成：
1. 将上述 3 个插件克隆到 `.dev-tools/` 并锁定到 `tools/dev_plugins.lock.json` 记录的精确 Commit；
2. 创建隔离的 Python 虚拟环境 `.venv-art/` 并安装 `pillow`、`numpy`、`opencv-python-headless`、`scipy`、`torch`、`torchvision`、`kornia` 及本地可编辑版 `PixelOE`；
3. 自动自检 `pxw.py`、`extract_nb3_strip.py`、`pixeloe` 以及 `lib/` 下的 4 个 LÖVE 运行时库。

*(注：若在支持 Agent Skills 的客户端上希望额外以全局 Skill 方式挂载 `nb3-pixel-craft`，也可补充运行 `npx skills add cayden970207/nb3-pixel-craft`。)*

---

## 四、常用验证命令

```bash
# 1. 静态检查
luacheck conf.lua main.lua src tests

# 2. 单元测试与全流程模拟
luajit tests/run_all.lua -v

# 3. 打包跨平台 .love 文件（自动包含 lib/）
bash scripts/package_love.sh

# 4. 使用开发期像素工具（示例）
.venv-art/bin/python .dev-tools/pixelwright/skills/pixelwright/scripts/pxw.py --help
.venv-art/bin/python .dev-tools/nb3-pixel-craft/tools/extract_nb3_strip.py --help
```
