std = "luajit+love"
unused_args = false
max_line_length = 120
exclude_files = {
  "assets/**",
  "build/**",
  "dist/**",
  "lib/**",
  ".dev-tools/**"
}
files["tests/*.lua"] = {
  std = "luajit",
  globals = {
    "TestCJKWrap",
    "TestSaveStore",
    "TestDisplayMath",
    "TestHandState",
    "TestSliceContent",
    "TestGameFlow"
  }
}
