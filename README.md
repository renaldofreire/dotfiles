# CachyOS com Qtile e X11

Configurações pessoais com GNU Stow, Zsh, tmux, Alacritty, Picom, Rofi, Starship e Neovim. A instalação parte de um CachyOS já inicializável, com rede, usuário normal e sudo. O instalador não particiona discos, não altera o boot e não escolhe drivers ou gerenciador de login.

## Instalação

Execute como usuário normal em uma instalação nova do CachyOS. Revise a transação do pacman antes de confirmar.

```bash
sudo pacman -Syu --needed git
git clone --recurse-submodules https://github.com/renaldofreire/dotfiles.git ~/projects/dotfiles
cd ~/projects/dotfiles
./install.sh --packages
./install.sh --apply
./install.sh --check
```

Antes de usar os atalhos de energia, configure o bloqueio conforme [o guia de migração](MIGRATION.md#primeira-sessão).

No login gráfico escolha **Qtile**. Consulte [MIGRATION.md](MIGRATION.md) para opções de inicialização, conflitos, dependências opcionais e restauração.

O comando sem argumentos simula a operação. Somente `--packages` usa sudo. `--apply` guarda arquivos de shell preexistentes e interrompe em conflitos do Stow. Nenhum arquivo de senha, perfil de navegador, chave SSH ou montagem de rede é necessário para aplicar os módulos.

A configuração de Neovim deriva de [kickstart.nvim](https://github.com/kickstart-dotfiles/kickstart.nvim), com personalizações e [licença MIT](nvim/.config/nvim/LICENSE.md). A organização dos dotfiles foi inspirada [neste vídeo](https://www.youtube.com/watch?v=uAKmZ4Cs1c8&t=8s).
