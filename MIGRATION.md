# Restauração no Arch Linux

## Antes de começar

Leia [README.md](README.md) e confira `pacotes-arch.txt`. A lista é para uma sessão X11 com PipeWire e WirePlumber. Reveja possíveis conflitos caso já tenha outra pilha de áudio. O instalador não ativa serviços. Em uma instalação que use NetworkManager, confira `systemctl is-active NetworkManager` e evite dois gerenciadores na mesma interface.

Se o clone já existe e está limpo, use `git pull --ff-only` e `git submodule update --init --recursive`. Não force a atualização sobre alterações locais. Os temas de Alacritty e os plugins do tmux estão em submódulos.

## O que será aplicado

- Qtile, Picom, Rofi, portal GTK da sessão Qtile e scripts de usuário.
- Bash, Zsh, Starship, tmux, Alacritty e Neovim.
- Flameshot, Galculator e mpv.

O Stow usa explicitamente a pasta do repositório e o HOME do usuário. Arquivos históricos de i3, Nitrogen, Pydoro, Recol, light-locker, OpenCode e associações MIME não são aplicados automaticamente. Não restaure caminhos de outro usuário ou discos antigos sem revisar. O script não instala pacotes do AUR.

O modo `--apply` move arquivos regulares `.bashrc`, `.zshrc` e `.tmux.conf` para uma pasta privada `~/dotfiles-backup.*` antes da simulação. Se houver conflito, tenta devolver os arquivos aos caminhos livres. Links existentes e demais conflitos exigem revisão manual. Guarde a pasta indicada no terminal. O modo `--check` não move arquivos e pode acusar conflito com o Bash padrão antes do primeiro uso de `--apply`.

## Primeira sessão

Selecione Qtile na tela de login. Para testar sem gerenciador gráfico, em um terminal virtual local livre use `startx /usr/bin/qtile start`. Para usar Zsh também no login, execute `chsh -s /usr/bin/zsh` e inicie outra sessão. Neovim é o editor padrão. O primeiro uso do Neovim precisa de rede para Lazy e ferramentas de desenvolvimento. Consulte `:checkhealth` e `:Lazy`. O lockfile não inclui os binários dos plugins.

Teste Super+Enter para Alacritty com tmux, Ctrl+A como prefixo e Super+N para notas. Configure o papel de parede com `feh --bg-fill /caminho/da/imagem`. Zen, Joplin, Dropbox, Paru, Recol e qtile-extras são opcionais. O monitor de armazenamento fica oculto sem os arquivos externos em `/var/lib/arch-protecao`. A sessão de login gerencia o chaveiro. O script não encerra instâncias anteriores nem ativa bloqueio automático.

Para Samba abra Thunar, pressione Ctrl+L e digite `smb://servidor/compartilhamento/`. Autentique-se na janela do sistema. Não armazene credenciais no Git.

## Verificação e remoção

```bash
cd ~/dotfiles
./install.sh --check
git submodule status --recursive
qtile check -c ~/.config/qtile/config.py
```

Para remover os links gerenciados execute `./install.sh --remove`. Confira os caminhos e recoloque os arquivos desejados da pasta de backup sem sobrescrever alterações posteriores. Os pacotes permanecem instalados. Mantenha uma cópia independente dos dados pessoais antes de reinstalar o sistema.
