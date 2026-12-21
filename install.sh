#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(realpath "$0")")"
[[ $EUID != 0 && -d "$HOME" && "$HOME" != / ]] || { echo "Use a conta pessoal."; exit 1; }
mode=${1:---check}
case "$mode" in
  --packages)
    source /etc/os-release
    [[ $ID == cachyos ]] || { echo "Instalação de pacotes para CachyOS."; exit 1; }
    mapfile -t packages < pacotes-cachyos.txt
    exec sudo pacman -Syu --needed "${packages[@]}" ;;
  --check|--apply|--remove) ;;
  *) echo "Use --packages, --check, --apply ou --remove"; exit 2 ;;
esac
modules=(alacritty bashrc bin flameshot galculator mpv nvim picom portal qt-theme qtile rofi starship tmux zshrc)
args=(-d "$PWD" -t "$HOME" --ignore='^(docs|TMUX_CHEATSHEET\.md)$')
if [[ $mode == --remove ]]; then
    exec stow -Dv "${args[@]}" "${modules[@]}"
fi
command -v stow >/dev/null
state=$(git submodule status --recursive)
if grep -q '^[+U-]' <<<"$state"; then
    echo "Confira git submodule status --recursive e inicialize os submódulos antes de continuar."
    exit 1
fi
bash -n bashrc/.bashrc
zsh -n zshrc/.zshrc
sh -n qtile/.config/qtile/scripts/autostart.sh
qtile check -c "$PWD/qtile/.config/qtile/config.py"
# Arquivos de shell padrão do /etc/skel costumam existir no primeiro login.
backup=
saved=()
restore(){
    local file
    for file in "${saved[@]}"; do
        if [[ ! -e "$HOME/$file" && ! -L "$HOME/$file" ]]; then
            mv -n -- "$backup/$file" "$HOME/$file"
        fi
    done
}
if [[ $mode == --apply ]]; then
    # Evita que o Stow faça de ~/.local/bin um link para o repositório inteiro.
    mkdir -p "$HOME/.config" "$HOME/.local/bin"
    trap restore EXIT
    for file in .bashrc .zshrc .tmux.conf; do
        if [[ -f "$HOME/$file" && ! -L "$HOME/$file" ]]; then
            if [[ -z $backup ]]; then
                backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXXXX")
                echo "Backup de arquivos anteriores em $backup"
            fi
            saved+=("$file")
            mv -- "$HOME/$file" "$backup/$file"
        fi
    done
fi
stow -nv "${args[@]}" "${modules[@]}"
if [[ $mode == --apply ]]; then
    stow -v "${args[@]}" "${modules[@]}"
    trap - EXIT
    echo "Dotfiles instalados em $HOME"
fi
