{ config, pkgs, ... }: {
  home-manager.users.kg = { pkgs, ... }: {
    programs.fish = {
      enable = true;

      interactiveShellInit = ''
        set fish_greeting
        fish_vi_key_bindings

        # Use $HOME instead of hardcoded paths
        set -x NVIM_LOG_FILE $HOME/.config/nvim/log/.nvimlog
        fish_add_path $HOME/.config/emacs/bin

        set -x TERM xterm-256color
        set -g fish_cursor_default block blink
        set -g fish_cursor_insert block blink
        set -g fish_cursor_visual block
      '';
    };

    # Fish functions go into ~/.config/fish/functions/*.fish
    home.file = {
      ".config/fish/functions/preset-rsync.fish".text = ''
        function preset-rsync
          rsync -rgloptuvz --delete --files-from=$HOME/.config/rsync/conf.txt / $argv[2]
        end
      '';

      ".config/fish/functions/ls-permissions.fish".text = ''
        function ls-permissions
          find $argv -maxdepth 1 -printf "%m %u %f\n" | column
        end
      '';

      ".config/fish/functions/system-info.fish".text = ''
        function system-info
          cat $HOME/system-info.txt
        end
      '';

      ".config/fish/functions/system-info-cache.fish".text = ''
        function system-info-cache
          neofetch --ascii_colors 1 4 9 > $HOME/system-info.txt
        end
      '';

      ".config/fish/functions/file-manager.fish".text = ''
        function file-manager
          set tmp (mktemp -t "yazi-cwd.XXXXXX")
          yazi $argv --cwd-file="$tmp"
          if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
            builtin cd -- "$cwd"
          end
          rm -f -- "$tmp"
        end
      '';

      ".config/fish/functions/git-merge-req.fish".text = ''
        function git-merge-req
          git push -o merge_request.create -o merge_request.target=$argv[1] origin $argv[2]
        end
      '';

      ".config/fish/functions/gpg-toggle.fish".text = ''
        function gpg-toggle
          set decrypted_file (echo $argv | sed 's/\.gpg$//')
          set encrypted_file (echo $argv | sed '/\.gpg$/! s/$/.gpg/')
          gpg $argv 2>/dev/null && chmod 600 $decrypted_file || \
          gpg -c --no-symkey-cache $argv && rm -f $argv && \
          chmod 600 $encrypted_file 2>/dev/null
        end
      '';

      # Completions
      ".config/fish/completions/preset-rsync.fish".text = ''
        complete -c preset-rsync -f
        complete -c preset-rsync -n "__fish_is_first_token" -a "sudo" -d "Run with sudo"
        complete -c preset-rsync -n "__fish_is_nth_token 2" -a "(__fish_complete_directories)" -d "Path to external hard drive"
      '';
    };
  };
}
