<div align="right">
 
![main](https://github.com/kylegortych/personal-nixos-configs/actions/workflows/main.yml/badge.svg) 

</div>

# My personal config files
Based on NixOS file system

<br>
    
<div align="center">
     
## :hammer_and_wrench: Tools :

<table>
  <thead>
    <tr>
      <th>Tool / System</th>
      <th>Badge</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Nix / Nix Flakes</td>
      <td>
        <img src="https://img.shields.io/badge/nix-white?style=plastic&logo=nixos" 
             title="nix" 
             alt="nix" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>GitHub Actions</td>
      <td>
        <img src="https://img.shields.io/badge/github--actions-white?style=plastic&logo=githubactions&logoColor=blue" 
             title="GitHub Actions" 
             alt="GitHub Actions" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>Python (used in CI)</td>
      <td>
        <img src="https://img.shields.io/badge/python-white?style=plastic&logo=python&logoColor=blue" 
             title="Python" 
             alt="Python" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>Taplo (TOML linter)</td>
      <td>
        <img src="https://img.shields.io/badge/toml-white?style=plastic&logo=toml" 
             title="Taplo" 
             alt="Taplo" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>Luacheck (Lua linter)</td>
      <td>
        <img src="https://img.shields.io/badge/lua-white?style=plastic&logo=lua&logoColor=blue" 
             title="Lua" 
             alt="Lua" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>Fish Shell (linting)</td>
      <td>
        <img src="https://img.shields.io/badge/fish--shell-white?style=plastic&logo=gnu-bash&logoColor=gray" 
             title="Fish Shell" 
             alt="Fish Shell" 
             height="30"/>
      </td>
    </tr>
    <tr>
      <td>Emacs Lisp (linting)</td>
      <td>
        <img src="https://img.shields.io/badge/emacs--lisp-white?style=plastic&logo=gnu-emacs&logoColor=purple" 
             title="Emacs Lisp" 
             alt="Emacs Lisp" 
             height="30"/>
      </td>
    </tr>
  </tbody>
</table>
    
</div>

<br>

## ✨ Features

- Declarative system configuration using **Nix Flakes**
- GitHub Actions CI for:
  - Running `nix flake check`
  - Extracting and linting embedded config content (Fish, Emacs Lisp, Lua, TOML)
- Modular configuration structure
- Editor support for Neovim and Emacs
- Shell setup with Fish

---

## Repo Structure

```text
nixos-config/
├── flake.nix
├── flake.lock
├── hosts/
│   ├── laptop/
│   │   └── configuration.nix
│   └── mini-pc/
│       └── configuration.nix
└─ modules/
   ├── chrome.nix
   ├── clam.nix
   ├── doom.nix
   ├── fish.nix
   ├── fonts.nix
   ├── journald.nix
   ├── librewolf.nix
   ├── logrotate.nix
   ├── neovim.nix
   ├── networking.nix
   ├── sddmTheme.nix
   ├── starship.nix
   ├── wezterm.nix
   └── yazi.nix
```

---

## Git Actions

<details>
<summary>main.yml</summary>

```yml
name: Nix Config Lint

on:
  push:
    branches:
      - main
    paths:
      - '*.nix'
      - 'dotfiles/**'

jobs:
  prepare:
    runs-on: ubuntu-latest
    outputs:
      extracted-artifact-name: extracted-files
    steps:
      - name: Checkout code
        uses: actions/checkout@v4

      - name: Install Nix with Flake support
        uses: cachix/install-nix-action@v26

      - name: Check Nix Flake
        run: nix flake check

      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.x'

      - name: Extract content from Nix files
        run: |
          python3 - <<EOF
          import os
          import re

          def extract_content(file_path):
              with open(file_path, 'r') as f:
                  content = f.read()

              pattern = r'"([^"]+)".text\s*=\s*\'\'\s*([\s\S]*?)\'\'\s*;\s*'
              matches = re.findall(pattern, content, re.DOTALL)

              for file_path, file_content in matches:
                  file_name = os.path.basename(file_path)
                  full_path = os.path.join('extracted_files', file_name)
                  with open(full_path, 'w') as f:
                      f.write(file_content.strip())

          os.makedirs('extracted_files', exist_ok=True)
          for root, dirs, files in os.walk('dotfiles'):
              for file in files:
                  if file.endswith('.nix') and file != 'neovim.nix':
                      extract_content(os.path.join(root, file))
          EOF

      - name: Upload extracted files
        uses: actions/upload-artifact@v3
        with:
          name: extracted-files
          path: extracted_files

  lint:
    needs: prepare
    runs-on: ubuntu-latest

    strategy:
      matrix:
        lint-type: [fish, emacs, toml, lua]

    steps:
      - name: Download extracted files
        uses: actions/download-artifact@v3
        with:
          name: extracted-files
          path: extracted_files

      - name: Install dependencies
        run: |
          sudo apt-get update
          case "${{ matrix.lint-type }}" in
            fish)
              sudo apt-get install -y fish
              ;;
            emacs)
              sudo apt-get install -y emacs
              ;;
            toml)
              sudo apt-get install -y npm
              npm install -g @taplo/cli
              echo "$(npm bin -g)" >> $GITHUB_PATH
              ;;
            lua)
              sudo apt-get install -y lua5.4 luarocks
              sudo luarocks install luacheck
              echo "/usr/local/bin" >> $GITHUB_PATH
              ;;
          esac

      - name: Run linter for ${{ matrix.lint-type }}
        run: |
          shopt -s nullglob
          case "${{ matrix.lint-type }}" in
            fish)
              echo "Linting Fish files..."
              for file in extracted_files/*.fish; do
                if [ -f "$file" ]; then
                  fish -n "$file"
                fi
              done
              ;;
            emacs)
              echo "Linting Emacs Lisp files..."
              for file in extracted_files/*.el; do
                if [ -f "$file" ]; then
                  emacs --batch -f batch-byte-compile "$file" || echo "Lint failed for $file"
                fi
              done
              ;;
            toml)
              echo "Linting TOML files..."
              for file in extracted_files/*.toml; do
                if [ -f "$file" ]; then
                  taplo check "$file"
                fi
              done
              ;;
            lua)
              echo "Linting Lua files..."
              for file in extracted_files/*.lua; do
                if [ -f "$file" ]; then
                  luacheck "$file"
                fi
              done
              ;;
          esac
```

</details>

--- 

:mailbox: How to reach me kyle.gortych.dev@gmail.com

</div>
