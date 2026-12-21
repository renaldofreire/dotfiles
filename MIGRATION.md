# Restauração no CachyOS

## Antes de começar

Leia [README.md](README.md) e confira `pacotes-cachyos.txt`. A lista é para uma sessão X11 com PipeWire e WirePlumber. Reveja possíveis conflitos caso já tenha outra pilha de áudio. O instalador não ativa serviços. Em uma instalação que use NetworkManager, confira `systemctl is-active NetworkManager` e evite dois gerenciadores na mesma interface.

Se o clone já existe e está limpo, use `git pull --ff-only` e `git submodule update --init --recursive`. Não force a atualização sobre alterações locais. Os temas de Alacritty e os plugins do tmux estão em submódulos.

## O que será aplicado

- Qtile, Picom, Rofi, portal GTK da sessão Qtile e scripts de usuário.
- Bash, Zsh, Starship, tmux, Alacritty e Neovim.
- Flameshot, Galculator e mpv.

O Stow usa explicitamente a pasta do repositório e o HOME do usuário. Não restaure caminhos de outro usuário ou discos antigos sem revisar. O script não instala pacotes do AUR.

O modo `--apply` move arquivos regulares `.bashrc`, `.zshrc` e `.tmux.conf` para uma pasta privada `~/dotfiles-backup.*` antes da simulação. Se houver conflito, tenta devolver os arquivos aos caminhos livres. Links existentes e demais conflitos exigem revisão manual. Guarde a pasta indicada no terminal. O modo `--check` não move arquivos e pode acusar conflito com o Bash padrão antes do primeiro uso de `--apply`.

## Primeira sessão

Selecione Qtile na tela de login. Para testar sem gerenciador gráfico, em um terminal virtual local livre use `startx /usr/bin/qtile start`. Para usar Zsh também no login, execute `chsh -s /usr/bin/zsh` e inicie outra sessão. Neovim é o editor padrão. O primeiro uso do Neovim precisa de rede para Lazy e ferramentas de desenvolvimento. Consulte `:checkhealth` e `:Lazy`. O lockfile não inclui os binários dos plugins.

Teste Super+Enter para Alacritty com tmux, Ctrl+A como prefixo e Super+N para notas. Configure o papel de parede pelo Variety. Joplin, Dropbox, Paru, Recol e qtile-extras são opcionais. A sessão de login gerencia o chaveiro. O Qtile inicia xfce4-screensaver e xfce4-power-manager. As preferências do XFConf são compartilhadas com o XFCE e ficam fora do Stow.

Em uma instalação nova, abra `xfce4-screensaver-preferences` e habilite o bloqueio por inatividade após 5 minutos, sem atraso adicional, e antes da suspensão. Em `xfce4-power-manager-settings`, configure o monitor para desligar após 10 minutos e o computador para suspender após 30 minutos na tomada. Confira se `xfconf-query -c xfce4-screensaver -p /lock/enabled` retorna `true`. Se a chave estiver ausente, crie-a com `xfconf-query -c xfce4-screensaver -p /lock/enabled -n -t bool -s true`. O atalho de suspensão exige essa preferência explícita.

O Picom usa o perfil do CachyOS em `~/.config/qtile/scripts/picom.conf` versionado no módulo Qtile. O Variety usa o Feh fornecido como dependência de cachyos-qtile-settings. O tema Qt usa Fusion e a paleta Darker. Revise conflitos com arquivos existentes do Qtile, Rofi e qt5ct/qt6ct antes de aplicar o Stow.

Para Samba abra Thunar, pressione Ctrl+L e digite `smb://servidor/compartilhamento/`. Autentique-se na janela do sistema. Não armazene credenciais no Git.

## Verificação e remoção

```bash
cd ~/dotfiles
./install.sh --check
git submodule status --recursive
qtile check -c ~/.config/qtile/config.py
```

Para remover os links gerenciados execute `./install.sh --remove`. Confira os caminhos e recoloque os arquivos desejados da pasta de backup sem sobrescrever alterações posteriores. Os pacotes permanecem instalados. Mantenha uma cópia independente dos dados pessoais antes de reinstalar o sistema.

## Papel de parede no Qtile

Após abrir o Variety pela primeira vez, encerre-o com `variety --quit` e defina `get_wallpaper_script = ~/.local/bin/variety-current` em `~/.config/variety/variety.conf`. Abra o Variety novamente e escolha uma imagem. No login do Qtile, o Feh reaplica a última imagem registrada antes de o Variety retomar a rotação. No XFCE, o leitor usa o script original do Variety.
