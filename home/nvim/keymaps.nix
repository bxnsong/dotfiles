let
  bind = mode: key: action: { inherit mode key action; };
  normal = bind "n";
  picker = key: source: normal key "<cmd>lua Snacks.picker.${source}()<CR>";
  agent =
    mode: key: action:
    bind mode "<leader>a${key}" "<cmd>lua require('sidekick.cli').${action}<CR>";
  directions = [
    "h"
    "j"
    "k"
    "l"
  ];
  select = [
    "n"
    "x"
  ];
in
[
  (normal ";" ":")
  (bind select "H" "^")
  (bind select "L" "$")
  (normal "<leader>\\" "<cmd>vsplit<CR>")
  (normal "<leader>-" "<cmd>split<CR>")
  (normal "-" "<cmd>Oil<CR>")

  (picker "<leader><space>" "files")
  (picker "<leader>ff" "files")
  (picker "<leader>/" "grep")
  (picker "<leader>sg" "grep")
  (picker "<leader>," "buffers")
  (picker "<leader>ss" "lsp_symbols")
  (picker "<leader>sS" "lsp_workspace_symbols")
  (picker "<leader>sd" "diagnostics")
  (picker "gd" "lsp_definitions")
  (picker "gr" "lsp_references")
  (picker "gI" "lsp_implementations")
  (picker "gy" "lsp_type_definitions")
  (normal "<leader>cr" "<cmd>lua vim.lsp.buf.rename()<CR>")
  (bind select "<leader>ca" "<cmd>lua vim.lsp.buf.code_action()<CR>")
  (bind select "<leader>cf" "<cmd>lua require('conform').format({ lsp_format = 'fallback' })<CR>")

  (normal "<leader>gdv" "<cmd>DiffviewOpen<CR>")
  (normal "<leader>gdm" "<cmd>DiffviewOpen HEAD~1<CR>")
  (normal "<leader>gdf" "<cmd>DiffviewFileHistory<CR>")
  (normal "<leader>gdc" "<cmd>DiffviewClose<CR>")
  (normal "<leader>gg" "<cmd>lua Snacks.lazygit()<CR>")

  (agent "n" "a" "toggle({ name = 'codex', focus = true })")
  (agent "n" "s" "select({ filter = { installed = true } })")
  (agent "n" "f" "send({ msg = '{file}' })")
  (agent "x" "v" "send({ msg = '{selection}' })")
  (agent select "t" "send({ msg = '{this}' })")
  (agent select "p" "prompt()")
  (bind [ "n" "t" ] "<C-.>" "<cmd>Sidekick cli focus<CR>")
]
++ map (key: normal "<C-${key}>" "<C-w>${key}") directions
++ map (key: bind "t" "<C-${key}>" "<C-\\><C-n><C-w>${key}") directions
++ map (key: bind "i" key "<Esc>") [
  "jk"
  "JK"
  "Jk"
  "jK"
  "kj"
]
