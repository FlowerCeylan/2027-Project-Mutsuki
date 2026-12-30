#!/usr/bin/env bash
set -euo pipefail

LOCAL_PREFIX="$HOME/.local"
SRC_DIR="$LOCAL_PREFIX/src"
BIN_DIR="$LOCAL_PREFIX/bin"
LUA_SHARE="$LOCAL_PREFIX/share/lua/5.1"
LUA_LIB="$LOCAL_PREFIX/lib/lua/5.1"

mkdir -p "$SRC_DIR" "$BIN_DIR" "$LUA_SHARE" "$LUA_LIB"

# 1. LuaJIT 2.1 (exact Lua dialect used by LOVE 11.5)
if [ ! -x "$BIN_DIR/luajit" ]; then
  if [ ! -d "$SRC_DIR/LuaJIT/.git" ]; then
    rm -rf "$SRC_DIR/LuaJIT"
    git clone --depth 1 -b v2.1 https://github.com/LuaJIT/LuaJIT.git "$SRC_DIR/LuaJIT"
  fi
  make -C "$SRC_DIR/LuaJIT" -j"$(nproc)" PREFIX="$LOCAL_PREFIX" >/dev/null
  make -C "$SRC_DIR/LuaJIT" install PREFIX="$LOCAL_PREFIX" >/dev/null
  LJ_BIN="$(find "$BIN_DIR" -maxdepth 1 -type f -name 'luajit-2.1.*' | sort | tail -n 1)"
  ln -sfn "$LJ_BIN" "$BIN_DIR/luajit"
fi

# 2. LuaFileSystem (enables recursive directory scanning in luacheck)
if [ ! -f "$LUA_LIB/lfs.so" ]; then
  if [ ! -d "$SRC_DIR/luafilesystem/.git" ]; then
    rm -rf "$SRC_DIR/luafilesystem"
    git clone --depth 1 https://github.com/lunarmodules/luafilesystem.git "$SRC_DIR/luafilesystem"
  fi
  gcc -O2 -fPIC -shared -I"$LOCAL_PREFIX/include/luajit-2.1" \
    "$SRC_DIR/luafilesystem/src/lfs.c" -o "$LUA_LIB/lfs.so"
fi

# 3. argparse + luacheck (static analysis with --std luajit+love)
if [ ! -f "$LUA_SHARE/argparse.lua" ]; then
  if [ ! -d "$SRC_DIR/argparse/.git" ]; then
    rm -rf "$SRC_DIR/argparse"
    git clone --depth 1 https://github.com/mpeterv/argparse.git "$SRC_DIR/argparse"
  fi
  cp "$SRC_DIR/argparse/src/argparse.lua" "$LUA_SHARE/argparse.lua"
fi

if [ ! -d "$LUA_SHARE/luacheck" ] || [ ! -x "$BIN_DIR/luacheck" ]; then
  if [ ! -d "$SRC_DIR/luacheck/.git" ]; then
    rm -rf "$SRC_DIR/luacheck"
    git clone --depth 1 https://github.com/lunarmodules/luacheck.git "$SRC_DIR/luacheck"
  fi
  rm -rf "$LUA_SHARE/luacheck"
  cp -r "$SRC_DIR/luacheck/src/luacheck" "$LUA_SHARE/luacheck"
  cat > "$BIN_DIR/luacheck" <<'EOF'
#!/usr/bin/env bash
export LUA_PATH="$HOME/.local/share/lua/5.1/?.lua;$HOME/.local/share/lua/5.1/?/init.lua;;"
export LUA_CPATH="$HOME/.local/lib/lua/5.1/?.so;;"
exec "$HOME/.local/bin/luajit" "$HOME/.local/src/luacheck/bin/luacheck.lua" "$@"
EOF
  chmod +x "$BIN_DIR/luacheck"
fi

# 4. luaunit (zero-dependency unit testing library for pure Lua logic)
if [ ! -f "$LUA_SHARE/luaunit.lua" ]; then
  if [ ! -d "$SRC_DIR/luaunit/.git" ]; then
    rm -rf "$SRC_DIR/luaunit"
    git clone --depth 1 https://github.com/bluebird75/luaunit.git "$SRC_DIR/luaunit"
  fi
  cp "$SRC_DIR/luaunit/luaunit.lua" "$LUA_SHARE/luaunit.lua"
fi

# 5. Best-effort LOVE 11.5 runtime install when Ubuntu apt mirrors are reachable
if ! command -v love >/dev/null 2>&1; then
  if getent hosts us-central1.gce.archive.ubuntu.com >/dev/null 2>&1 || getent hosts archive.ubuntu.com >/dev/null 2>&1; then
    sudo apt-get -o Acquire::http::Timeout=5 -o Acquire::Retries=0 update -qq >/dev/null 2>&1 && \
      sudo DEBIAN_FRONTEND=noninteractive apt-get -o Acquire::http::Timeout=15 -o Acquire::Retries=1 install -y --no-install-recommends love >/dev/null 2>&1 || true
  fi
fi

# 6. Persist PATH and Lua module paths for non-interactive shells
sed -i '/case \$- in/,/esac/d' "$HOME/.bashrc" 2>/dev/null || true
grep -qxF 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc" || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
grep -qxF 'export LUA_PATH="$HOME/.local/share/lua/5.1/?.lua;$HOME/.local/share/lua/5.1/?/init.lua;;"' "$HOME/.bashrc" || echo 'export LUA_PATH="$HOME/.local/share/lua/5.1/?.lua;$HOME/.local/share/lua/5.1/?/init.lua;;"' >> "$HOME/.bashrc"
grep -qxF 'export LUA_CPATH="$HOME/.local/lib/lua/5.1/?.so;;"' "$HOME/.bashrc" || echo 'export LUA_CPATH="$HOME/.local/lib/lua/5.1/?.so;;"' >> "$HOME/.bashrc"

# 7. Sanity check
"$BIN_DIR/luajit" -v
"$BIN_DIR/luacheck" --version
"$BIN_DIR/luajit" -e 'require("luaunit"); print("luaunit: ok")'
if command -v love >/dev/null 2>&1; then
  love --version
else
  echo "love: not installed (Ubuntu apt mirrors unreachable in current network mode)"
fi
