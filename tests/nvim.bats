#!/usr/bin/env bats

@test "nvim lua modules all exist" {
  [ -f "$HOME/.config/nvim/lua/keymaps.lua" ]
  [ -f "$HOME/.config/nvim/lua/options.lua" ]
  [ -f "$HOME/.config/nvim/lua/plugins.lua" ]
  [ -f "$HOME/.config/nvim/lua/lsp.lua" ]
}

@test "nvim starts without lua errors" {
  nvim --headless -c "lua print('ok')" -c "qa!" 2>/tmp/nvim_lua_test
  run grep -i "error" /tmp/nvim_lua_test
  [ "$status" -ne 0 ]
}

@test "treesitter folds code" {
  # C's parser ships with Neovim, so this needs no parser download. Lua would
  # pass regardless: Neovim's own ftplugin/lua.lua sets a treesitter foldexpr.
  file="$BATS_TEST_TMPDIR/fold.c"
  printf 'int f(void) {\n  return 1;\n}\n' > "$file"
  run nvim --headless "$file" -c 'lua io.stdout:write("foldlevel=" .. vim.fn.foldlevel(2))' -c 'qa!'
  [[ "$output" == *"foldlevel=1"* ]]
}

@test "folding falls back cleanly for files without a parser" {
  file="$BATS_TEST_TMPDIR/notes.unknownext"
  printf 'a\n  b\n' > "$file"
  run nvim --headless "$file" -c 'lua io.stdout:write("foldlevel=" .. vim.fn.foldlevel(2))' -c 'qa!'
  [[ "$output" == *"foldlevel=0"* ]]
  [[ "$output" != *"rror"* ]]
}
