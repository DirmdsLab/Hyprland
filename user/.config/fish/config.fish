if status is-interactive

    # Alias And Func Mix By Title

    # Better ls
    alias ls='eza --icons --group-directories-first -1'
    alias ls-M='eza --icons --group-directories-first -1 -s modified'

    # Mounting Storage
    alias MountingStorage='cd $HOME/File/Software/Storage/'

    # cp and mv

    function copy
        if test (count $argv) -eq 0
            command cp
            return $status
        end

        echo "Command: cp" (string escape -- $argv)
        read -l -P "continue? (y/n) " answer

        switch $answer
            case y Y yes YES
                command cp $argv
            case '*'
                echo "Cancelled."
                return 1
        end
    end

    function move
        if test (count $argv) -eq 0
            command mv
            return $status
        end

        echo "Command: mv" (string escape -- $argv)
        read -l -P "continue? (y/n) " answer

        switch $answer
            case y Y yes YES
                command mv -n $argv
            case '*'
                echo "Cancelled."
                return 1
        end
    end

    # remove
    function remove
        if test (count $argv) -eq 0
            command rm
            return $status
        end
    
        echo "Command: "(string join " " -- rm $argv)
        read -l -P "continue? (y/n) " answer
    
        switch $answer
            case y Y
                command rm $argv
            case '*'
                echo "Cancelled."
                return 1
        end
    end

    # Fish Config
    alias Reload='cd; clear; source ~/.config/fish/config.fish'
    alias Reload-Here='clear; source ~/.config/fish/config.fish'
    alias Reload-Here-Keep='source ~/.config/fish/config.fish'
    alias FishConfig='nano ~/.config/fish/config.fish'

    # Script
    alias Script-Files='cd ~/File/Script; eza -T'

    function run_script
        set -l script $argv[1]
    
        if string match -q '\$HOME/*' -- "$script"
            set script (string replace '\$HOME' "$HOME" -- "$script")
        else if string match -q '$HOME/*' -- "$script"
            set script (string replace '$HOME' "$HOME" -- "$script")
        else if not string match -q '/*' -- "$script"
            set script "$HOME/File/Script/$script"
        end
    
        if not test -f "$script"
            echo "Script not found: $script"
            return 1
        end
    
        "$script" $argv[2..-1]
    end
    
    function __run_script_complete
        set -l base "$HOME/File/Script"
        set -l tokens (commandline -opc)
    
        if test (count $tokens) -gt 1
            return
        end
    
        set -l current (commandline -ct)
    
        if test -z "$current"
            for item in $base/*
                if test -d "$item"
                    printf '%s/\tDirectory\n' (string replace "$base/" '' -- "$item")
                end
            end
            return
        end
    
        set -l path "$base/$current"
        set -l dir (dirname "$path")
    
        if string match -q '*/' -- "$current"
            set dir "$path"
        end
    
        if not test -d "$dir"
            return
        end
    
        for item in $dir/*
            if test -d "$item"
                printf '%s/\tDirectory\n' (string replace "$base/" '' -- "$item")
            else if test -f "$item"
                if string match -q '*.sh' "$item"
                    set -l name (string replace "$base/" '' -- "$item")
                    printf '%s\tScript\n' "$name"
                end
            end
        end
    end
    
    function __run_script_tab
        set -l line (commandline)
    
        if string match -rq '^run_script .+\.sh$' -- "$line"
            set -l script (string replace -r '^run_script ' '' -- "$line")
    
            if string match -q '\$HOME/*' -- "$script"
                set script (string replace '\$HOME' '$HOME' -- "$script")
            else if not string match -q '/*' -- "$script"
                set script "\$HOME/File/Script/$script"
            end
    
            commandline "$script"
            return
        end
    
        commandline -f complete
    end
    
    complete -c run_script -f -a '(__run_script_complete)'
    bind \t __run_script_tab
    

    # Bios
    alias SystemRebootToBios='systemctl reboot --firmware-setup'

    # Nix Config
    # alias NIXConfig='cd ~/Nix-lupaminum/'
    alias NIXReload='sudo nixos-rebuild switch --flake /etc/nixos#Tutturuu'
    alias NIXHistory='sudo nix-env --list-generations --profile /nix/var/nix/profiles/system'
 
    # Vol
    alias VolNow='wpctl get-volume @DEFAULT_AUDIO_SINK@'
    alias VolUp='$HOME/File/Script/audio/vol.sh up'
    alias VolDown='$HOME/File/Script/audio/vol.sh down'

    # cdp
    function cdp --description "cd ke physical path (realpath)"
        if test (count $argv) -eq 0
            echo "Usage: cdp <path>"
            return 1
        end
    
        builtin cd (realpath -- "$argv[1]")
    end

    # Tmux 
    function new-attach
        if test (count $argv) -eq 0
            echo "Usage: new-attach <session_name>"
            return 1
        end

        tmux new -A -s $argv[1]
    end

    # setup-ssh-agent <path_to_private_key>
    function setup-ssh-agent
        if test (count $argv) -eq 0
            echo "Usage: setup-ssh-agent <path_to_private_key>"
            return 1
        end

        set key $argv[1]

        # Start ssh-agent and capture its environment variables
        eval (ssh-agent -c)

        # Add the provided key
        ssh-add $key
    end

    function clone-ssh
        if test (count $argv) -lt 1
            echo "Usage: clone-ssh <git@url>"
            return 1
        end
    
        set URL $argv[1]
    
        # get host 
        set HOSTS (grep '^Host github-' ~/.ssh/config | awk '{print $2}')
    
        if test -z "$HOSTS"
            echo "No github-* hosts found in ~/.ssh/config"
            return 1
        end
    
        # fzf
        set SELECTED (printf "%s\n" $HOSTS | fzf)
    
        if test -z "$SELECTED"
            echo "No host selected"
            return 1
        end
    
        # github.com -> github-xxx
        set NEW_URL (string replace "github.com" $SELECTED $URL)
    
        set CMD "git clone $NEW_URL"
    
        echo ""
        echo "Command:"
        echo $CMD
        echo ""
    
        # Option
        read -l -P "Add Another Option? (y/n): " CONFIRM
    
        if test "$CONFIRM" = "y"
            echo "Copy And Add Option"
            return 0
        else if test "$CONFIRM" = "n"
            eval $CMD
        else
            echo "Batal."
        end
    end

    # Mount and unmount encrypted HDD (HDDex)

    function storage-mount
        if test (count $argv) -ne 3
            echo "Usage: storage-mount <UUID> <mapper_name> <mount_point>"
            return 1
        end

        set uuid $argv[1]
        set mapper $argv[2]
        set mount_point $argv[3]

        sudo cryptsetup open /dev/disk/by-uuid/$uuid $mapper
        sudo mount /dev/mapper/$mapper $mount_point

        echo "Mounted $mapper at $mount_point"
    end

    function storage-umount
        if test (count $argv) -ne 2
            echo "Usage: storage-umount <mapper_name> <mount_point>"
            return 1
        end

        set mapper $argv[1]
        set mount_point $argv[2]

        sudo umount $mount_point
        sudo cryptsetup close $mapper

        echo "Unmounted $mapper"
    end

    function storage-mount-key
        if test (count $argv) -ne 4
            echo "Usage: storage-mount <UUID> <key> <mapper_name> <mount_point>"
            return 1
        end

        set uuid $argv[1]
        set key $argv[2]
        set mapper $argv[3]
        set mount_point $argv[4]

        sudo cryptsetup open /dev/disk/by-uuid/$uuid $mapper --key-file $key
        sudo mount /dev/mapper/$mapper $mount_point

        echo "Mounted $mapper at $mount_point"
    end

    # Hyprland
    function switch-workspace
        if test (count $argv) -eq 0
            echo "Usage: switch-workspace <number>"
            return 1
        end

        hyprctl dispatch "hl.dsp.focus({ workspace = $argv[1] })"
    end

    # Hyprlock
    alias unlock='pkill -USR1 hyprlock'

    # Float
    function Float-Setup
        hyprctl dispatch "hl.dsp.workspace.toggle_special('Hmph')"

        # Term1: clock
        kitty --class Term1 sh -c "sleep 2 && peaclock; exec bash" >/dev/null 2>&1 &
        sleep 0.2

        # if bug 
        hyprctl dispatch 'hl.dsp.window.move({ workspace = "special:Hmph", window = "class:^Term1$" })'
        sleep 0.2

        # Term2: cava
        foot --app-id=Term2 sh -c "cava; exec bash" >/dev/null 2>&1 &

        sleep 0.2

        # Term3: fish
        kitty --class Term3 >/dev/null 2>&1 &
        sleep 0.5

        # Resize Term1
        hyprctl dispatch 'hl.dsp.focus({ window = "class:^Term1$" })'
        hyprctl dispatch 'hl.dsp.window.resize({ x = 1000, y = 300 })'

        sleep 0.5

        # Mouse
        hyprctl dispatch 'hl.dsp.focus({ window = "class:Term3" })'
    end


    # Fastfetch
    function fastfetch
        set ascii_dir ~/Documents/art-cli/fastfetch

        if test (count $argv) -eq 0
            command fastfetch --logo $ascii_dir/fastfetch0 --logo-type file
            return
        end

        if test $argv[1] = "default"
            command fastfetch
            return
        end

        if string match -rq '^[0-9]+$' -- $argv[1]
            if test $argv[1] -ge 1 -a $argv[1] -le 5
                command fastfetch --logo $ascii_dir/fastfetch$argv[1]
            else
                command fastfetch --logo $ascii_dir/fastfetch0
            end
            return
        end

        command fastfetch $argv
    end
    
    function y
    	set tmp (mktemp -t "yazi-cwd.XXXXXX")
    	command yazi $argv --cwd-file="$tmp"
    	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
    		builtin cd -- "$cwd"
    	end
    	rm -f -- "$tmp"
    end
    
    # write sha

    
    function writesha256
        if test (count $argv) -ne 1
            echo "Usage: writesha256 <file>"
            return 1
        end
    
        set -l file $argv[1]
    
        if not test -f "$file"
            echo "Error: File not found: $file"
            return 1
        end
    
        set -l output "$file.sha256"
    
        if test -e "$output"
            echo "Error: Checksum file already exists: $output"
            echo "Operation cancelled. Existing file was not modified."
            return 1
        end
    
        if not sha256sum "$file" > "$output"
            echo "Error: Failed to generate SHA256 checksum."
            return 1
        end
    
        echo ""
        echo "SHA256 checksum successfully created!"
        echo ""
    
        echo "=== SHA256 ==="
        sha256sum "$file"
    
        echo ""
        echo "=== Checksum File Contents ==="
        cat "$output"
    end


    # ydotool
    function key-type
        if test (count $argv) -eq 0
            echo "Usage: key-type <teks>"
            return 1
        end

        echo "[ydotool] typing teks: $argv"
        ydotool type "$argv"
    end

    alias key-input='~/File/Script/ydotool/key.sh'
    
    # Trans
    function instan-trans
        if test (count $argv) -lt 2
            echo "Usage:"
            echo "  instan-trans en <text>"
            echo "  instan-trans id <text>"
            return 1
        end

        set -l direction $argv[1]
        set -e argv[1]
        set -l text (string join " " $argv)

        switch $direction
            case en
                trans -b en:id "$text"
            case id
                trans -b id:en "$text"
            case '*'
                echo "Invalid direction: $direction"
                echo "Use 'en' or 'id'"
                return 1
        end
    end

    # Cli

    function launch_cli_art
        set tty (tty)
        set cols (tput cols)
        set lines (tput lines)

        
        if test "$tty" = "/dev/tty1" -o "$tty" = "/dev/tty2" -o "$tty" = "/dev/tty3"
            ~/Documents/art-cli/cli/user/user.sh

        
        else if test $cols -ge 160; and test $lines -ge 35
            ~/Documents/art-cli/cli/user/start-console.sh

        
        else if test $cols -ge 100; and test $lines -ge 20
            fastfetch
            ~/Documents/art-cli/cli/user/user.sh

        
        else
            ~/Documents/art-cli/cli/user/user.sh
        end
    end

    # Triger-Add
    # command 1
    # command 2
    # command 3
    # Triger-End

    # Main

    set -g fish_greeting

    launch_cli_art

    starship init fish | source

end
