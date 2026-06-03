# nvim

Minimal Neovim config focused on fast editing, LSP, search, and iOS development from Neovim.

## iOS Prerequisites

```bash
brew install xcp xcode-build-server xcbeautify pipx rg jq coreutils swiftformat swiftlint
pipx install pymobiledevice3
```

Open an iOS project from its repository root, run `:XcodebuildSetup`, then run `:IosSetupBuildServer` once. xcodebuild.nvim stores the selected project/scheme/device/test plan in project-local `.nvim/`, restores it on the next Neovim start, and reloads it when `cwd` changes. `:IosSetupBuildServer` creates project-local `buildServer.json` so SourceKit-LSP can resolve Xcode workspace/project targets.

Incremental build speed defaults:
- build/test pass `-parallelizeTargets`
- selected device cache is kept across project/scheme changes
- Xcode < 26 can use xcodebuild.nvim offline mode if the protected helper exists at `~/Library/xcodebuild.nvim/xcodebuild_offline`

To enable offline mode for Xcode < 26, run once:

```bash
DEST="$HOME/Library/xcodebuild.nvim" && \
  SOURCE="$HOME/.local/share/nvim/lazy/xcodebuild.nvim/tools/xcodebuild_offline" && \
  ME="$(whoami)" && \
  sudo install -d -m 755 -o root "$DEST" && \
  sudo install -m 755 -o root "$SOURCE" "$DEST" && \
  sudo bash -c "echo \"$ME ALL = (ALL) NOPASSWD: $DEST/xcodebuild_offline\" >> /etc/sudoers"
```

This only blocks `developerservices2.apple.com` during xcodebuild.nvim builds and is not enabled on Xcode 26+.

## Keymaps

### Search / Explorer
| Key | Action |
| --- | --- |
| `<leader>e` | Toggle `neo-tree` at project root |
| `<leader>E` | Reveal current file directory in `neo-tree` |
| `<leader>ff` | Find files in project |
| `<leader>fg` | Live grep in project |
| `<leader>fG` | Live grep in current file directory |
| `<leader>fb` | List buffers |
| `<leader>fr` | Resume last Telescope picker |

### Windows
| Key | Action |
| --- | --- |
| `<C-h>` | Focus left window |
| `<C-j>` | Focus lower window |
| `<C-k>` | Focus upper window |
| `<C-l>` | Focus right window |
| `<leader>wh` | Focus left window |
| `<leader>wj` | Focus lower window |
| `<leader>wk` | Focus upper window |
| `<leader>wl` | Focus right window |

### Buffers
| Key | Action |
| --- | --- |
| `<S-h>` | Previous buffer |
| `<S-l>` | Next buffer |
| `[b` | Previous buffer |
| `]b` | Next buffer |
| `<leader>bb` | Alternate buffer |
| `<leader>\`` | Alternate buffer |
| `<leader>bd` | Delete current buffer |
| `<leader>bo` | Delete other buffers |

### iOS / Xcode
| Key | Action |
| --- | --- |
| `<leader>X` | Show xcodebuild.nvim actions |
| `<leader>xf` | Show Xcode project manager actions |
| `<leader>xb` | Build project |
| `<leader>xB` | Build for testing |
| `<leader>xr` | Build and run project |
| `<leader>xt` | Run tests / selected tests in visual mode |
| `<leader>xT` | Run current test class |
| `<leader>x.` | Repeat last test run |
| `<leader>xl` | Toggle build logs |
| `<leader>xc` | Toggle code coverage |
| `<leader>xC` | Show code coverage report |
| `<leader>xe` | Toggle test explorer |
| `<leader>xp` | Generate and show preview |
| `<leader>x<cr>` | Toggle preview |
| `<leader>xd` | Select device |
| `<leader>xq` | Show quickfix list |
| `<leader>xa` | Show Xcode code actions |
| `<leader>dd` | Build and debug |
| `<leader>dr` | Debug without building |
| `<leader>dt` | Debug tests |
| `<leader>dT` | Debug class tests |
| `<leader>b` | Toggle breakpoint |
| `<leader>B` | Toggle message breakpoint |
| `<leader>dx` | Terminate debugger |

### iOS Local Setup Commands
| Command | Action |
| --- | --- |
| `:XcodebuildSetup` | Pick project, scheme, build config, device, and test plan |
| `:IosSetupBuildServer` | Create project-local `buildServer.json` for SourceKit-LSP |
| `:IosLocalDevIgnore` | Add safe local Neovim/iOS artifacts to `.git/info/exclude` |
| `:IosLocalDevIgnore!` | Also mark tracked Xcode metadata `skip-worktree` for local-only SPM package additions |
| `:IosLocalDevUnignore` | Undo local `skip-worktree` marks before intentionally editing Xcode metadata |

For local-only hot reload, add HotSwiftUI/InjectionNext packages in Xcode, then run `:IosLocalDevIgnore!` once so `.nvim/`, `buildServer.json`, and the required `project.pbxproj`/`Package.resolved` changes stay local. Undo with `:IosLocalDevUnignore` before making real project-file changes that should be committed.

### LSP / Diagnostics
| Key | Action |
| --- | --- |
| `gD` | Go to declaration |
| `gd` | Go to definition |
| `gi` | Go to implementation |
| `gr` | References |
| `K` | Hover |
| `<C-k>` | Signature help |
| `<leader>ca` | Code action |
| `<leader>rn` | Rename symbol |
| `<leader>d` | Line diagnostics |
| `[d` | Previous diagnostic |
| `]d` | Next diagnostic |
| `<leader>rs` | Restart LSP |
| `<leader>q` | Diagnostics location list |

### Editing
| Key | Action |
| --- | --- |
| `<A-j>` | Move line/selection down |
| `<A-k>` | Move line/selection up |
| `<C-s>` | Save |
| `<Esc>` | Clear search highlight |
| `<Esc><Esc>` | Exit terminal mode |
| `<leader>gg` | LazyGit |
| `<leader>qq` | Quit all |

### Completion (`nvim-cmp`, insert mode)
| Key | Action |
| --- | --- |
| `<Tab>` | Next item / snippet expand-jump |
| `<S-Tab>` | Previous item / snippet jump back |
| `<CR>` | Confirm completion |
| `<C-Space>` | Open completion menu |
| `<C-e>` | Abort completion |
| `<C-n>` | Next completion item |
| `<C-p>` | Previous completion item |
| `<C-b>` | Docs up |
| `<C-f>` | Docs down |

### React Snippets (`javascriptreact` / `typescriptreact`)
| Prefix | Action |
| --- | --- |
| `rfc` | React function component (JSX) |
| `rafce` | Named React arrow component export (JSX) |
| `rfct` | Typed React component (TSX) |
| `usf` | `React.useState(...)` |
| `ust` | Typed `React.useState<T>(...)` |
| `uef` | `React.useEffect(...)` |
| `umf` | `React.useMemo(...)` |
| `ucf` | `React.useCallback(...)` |

### Neo-tree (inside tree window)
| Key | Action |
| --- | --- |
| `l` | Open node |
| `/` | Fast find from current tree path |
