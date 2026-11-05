# Replace common commands with their modern alternatives
abbr -a nano "micro"
abbr -a cat "bat"
abbr -a find "fd"
abbr -a htop "btop"

# Custom convenience
abbr -a fdg "fd --glob"
abbr -a help "tldr" # Overwrites default fish help but eh

abbr -a pack 'ouch compress'
abbr -a unpack 'ouch decompress'
abbr -a oc "opencode"
abbr -a oca "opencode --auto"
abbr -a occ "opencode --continue"
abbr -a ocac "opencode --auto --continue"
abbr -a ocreset "opencode auth logout anthropic && opencode auth login anthropic --method datadog-ai-gateway"

# Only do this alias if zeditor exists and is defined (ex: not on macOS)
if type -q zeditor; and not type -q zed
    abbr -a zed "zeditor"
end

# Shortcuts
abbr -a c "clear"
abbr -a h "history"

# chezmoi (deploy / sync the home/ source state of the dotfiles repo)
abbr -a cza 'chezmoi apply'
abbr -a czd 'chezmoi diff'
abbr -a czs 'chezmoi status'
abbr -a czr 'chezmoi re-add'

# Git
## cd to root of git repo
abbr -a -- cdr 'cd $(git rev-parse --show-toplevel)'
## Add
abbr -a -- ga 'git add'
## Info on current HEAD
abbr -a -- gbn 'git rev-parse --abbrev-ref HEAD' # Get current branch name
abbr -a -- gb 'git rev-parse HEAD' # Get current commit hash
## Commit
abbr -a -- gc 'git commit'
abbr -a -- gca 'git commit -a'
abbr -a -- gc! 'git commit --amend'
abbr -a -- gc!! 'git commit --amend --no-edit'
abbr -a -- gc? 'git commit --no-verify'
abbr -a -- gc?! 'git commit --amend --no-verify'
abbr -a -- gc!? 'git commit --amend --no-verify'
## Checkout
abbr -a -- gco 'git checkout'
abbr -a -- gcb 'git checkout -b '
abbr -a -- gcm 'git checkout main'
## Log
abbr -a -- glo 'git log --oneline --decorate'
abbr -a -- glog 'git log --oneline --decorate --graph'
## Push-pull-clone
abbr -a -- gp 'git push'
abbr -a -- gpf 'git push --force-with-lease'
abbr -a -- gpsuo 'git push --set-upstream origin (git rev-parse --abbrev-ref HEAD)'
abbr -a -- gl 'git pull'
abbr -a -- gcl 'git clone'
## Cherry-pick
abbr -a -- gcp 'git cherry-pick'
abbr -a -- gcpx 'git cherry-pick -x'
## Rebase
abbr -a -- grb 'git rebase'
abbr -a -- grbi 'git rebase --interactive'
abbr -a -- grbim 'git rebase --interactive main'
## Reset
abbr -a -- grs 'git reset'
abbr -a -- grso 'git reset origin/$(git branch --show-current)'
abbr -a -- grs^ 'git reset HEAD^'
abbr -a -- grsh 'git reset --hard'
abbr -a -- grsho 'git reset --hard origin/$(git branch --show-current)'
abbr -a -- grsh^ 'git reset --hard HEAD^'
## Misc
abbr -a -- gpristine 'git reset --hard && git clean -fdx'

# Common use - CachyOS defaults
abbr -a grubup "sudo grub-mkconfig -o /boot/grub/grub.cfg"
abbr -a fixpacman "sudo rm /var/lib/pacman/db.lck"
abbr -a tarnow 'tar -acf '
abbr -a untar 'tar -zxvf '
abbr -a wget 'wget -c '
abbr -a psmem 'ps auxf | sort -nr -k 4'
abbr -a psmem10 'ps auxf | sort -nr -k 4 | head -10'
abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a ..... 'cd ../../../..'
abbr -a ...... 'cd ../../../../..'
abbr -a dir 'dir --color=auto'
abbr -a vdir 'vdir --color=auto'
abbr -a grep 'grep --color=auto'
abbr -a fgrep 'fgrep --color=auto'
abbr -a egrep 'egrep --color=auto'
abbr -a hw 'hwinfo --short'                                   # Hardware Info
abbr -a big "expac -H M '%m\t%n' | sort -h | nl"              # Sort installed packages according to size in MB
abbr -a gitpkg 'pacman -Q | grep -i "\-git" | wc -l'          # List amount of -git packages
abbr -a update 'sudo pacman -Syu'

# Cleanup orphaned packages
abbr -a cleanup 'sudo pacman -Rns (pacman -Qtdq)'

# Get the error messages from journalctl
abbr -a jctl "journalctl -p 3 -xb"

# Recent installed packages
abbr -a rip "expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"
