# vimwok-project-tree

A floating file browser that opens and renames files without losing their buffer contents.

```lua
require("nvim_project_tree").setup()
```

The native backend uses vimwok-editor-core and vimwok-picker. Use `ProjectTree` or `require("nvim_project_tree").open()`. The optional `backend = "nvim-tree"` uses nvim-tree.lua on the runtime path.

<!-- package-keys -->
## Developer profile shortcuts

`<leader>` is Space.

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>be` | n | File explorer |
| `<leader>bh` | n | Project history |
| `<F9>` | n | File explorer |

#### File explorer (Space be / F9)

| Key | Mode | Action |
| --- | --- | --- |
| `<CR>` | n | Open file in an IDE tab / toggle directory |
| `t / T` | n | Toggle directory / collapse all directories |
| `C / <C-]>` | n | Use selected directory as the project root |
| `B` | n | Use the working directory as the root |
| `P / -` | n | Use the parent directory as the root |
| `gR` | n | Enter a new root path |
| `R` | n | Refresh the file tree |
| `H / I` | n | Toggle hidden / Git-ignored files |
| `F / f` | n | Start filtering filenames |
| `X` | n | Clear the filename filter |
| `n / a` | n | Create a file or directory |
| `d / <Del>` | n/x | Delete selected file or directory |
| `r` | n | Rename file or directory |
| `c / x / p` | n | Copy / cut / paste file or directory |
| `y / Y / gy / ge` | n | Copy filename / relative path / absolute path / basename |
| `<BS>` | n | Close the current directory |
| `<Tab>` | n | Preview file |
| `<C-v> / <C-x>` | n | Open in a vertical / horizontal split |
| `<C-t>` | n | Open in a new tab using the tree's native action |
| `<C-e>` | n | Open in place of the tree window |
| `<C-k>` | n | Show file information |
| `<C-r> / e / u` | n | Rename directory part / basename / full path |
| `> / < / J / K` | n | Next / previous / last / first sibling |
| `[c / ]c` | n | Previous / next Git change in the tree |
| `[e / ]e` | n | Previous / next diagnostic in the tree |
| `m` | n/x | Toggle a file bookmark |
| `M` | n | Show only bookmarked files |
| `bd / bt / bmv` | n | Delete / trash / move bookmarked files |
| `D` | n/x | Move selected files to trash when a trash command is available |
| `E / W` | n | Expand / collapse all directories |
| `L` | n | Toggle grouping of empty directories |
| `U` | n | Toggle custom file filters |
| `o / O` | n | Open with the tree's native action / without window picker |
| `. / s` | n | Run a command on the node / open with a system application |
| `S` | n | Search for a node in the tree |
| `g?` | n | Show all active tree mappings |
| `q / <Esc>` | n | Close the explorer |
| `<2-LeftMouse>` | n | Open with the tree's native action |
| `<2-RightMouse>` | n | Use selected directory as the root (tree action) |

#### Project history (Space bh)

| Key | Mode | Action |
| --- | --- | --- |
| `/ / i / <Tab>` | n | Focus the path filter |
| `j / k` | n | Next / previous project |
| `<CR>` | n/i | Select the project and change working directory |
| `d` | n | Remove the selected project from history |
| `C` | n | Clear all project history after confirmation |
| `<Down> / <C-n> / <C-j>` | i | Next project while filtering |
| `<Up> / <C-p> / <C-k>` | i | Previous project while filtering |
| `<Esc> / <Tab>` | i | Return from filter to the list |
| `<C-c>` | i | Close project history |
| `q / <Esc>` | n | Close project history |
<!-- /package-keys -->
