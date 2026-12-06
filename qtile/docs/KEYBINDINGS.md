# ⌨️ Atalhos de Teclado - Qtile

> **Modificador principal**: `mod4` (tecla **Super/Windows**)

---

## 🚀 Lançadores e Aplicativos

| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| `Super + Return` | `alacritty -e tmux new-session` | Terminal com sessão Tmux |
| `Super + d` | `rofi -show drun` | Lançador de Aplicativos (Rofi) |
| `Super + p` | `rofi -show run` | Lançador de Comandos (Rofi) |
| `Super + Tab` | `rofi -show window` | Alternar entre janelas abertas |
| `Super + n` | `quick-notes.sh` | Notas rápidas no Neovim |
| `Super + Ctrl + w` | `zen-browser` | Navegador Zen Browser |
| `Super + Ctrl + f` | `alacritty -e nnn` | Gerenciador de Arquivos nnn |
| `Print` | `ksnip -r` | Screenshot (Seleção de área) |

---

## 🧩 Janelas e Layouts

### Navegação de Foco
| Atalho | Descrição |
| :--- | :--- |
| `Super + h` | Mover foco para esquerda |
| `Super + l` | Mover foco para direita |
| `Super + j` | Mover foco para baixo |
| `Super + k` | Mover foco para cima |

### Movimentação de Janelas
| Atalho | Descrição |
| :--- | :--- |
| `Super + Shift + h` | Mover janela para esquerda |
| `Super + Shift + l` | Mover janela para direita |
| `Super + Shift + j` | Mover janela para baixo |
| `Super + Shift + k` | Mover janela para cima |

### Redimensionamento
| Atalho | Descrição |
| :--- | :--- |
| `Super + Ctrl + h` | Aumentar largura à esquerda |
| `Super + Ctrl + l` | Aumentar largura à direita |
| `Super + Ctrl + j` | Aumentar altura para baixo |
| `Super + Ctrl + k` | Aumentar altura para cima |

### Controle de Layout
| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| `Super + Space` | `next_layout` | Alternar layouts (Columns, Max) |
| `Super + Shift + Space` | `toggle_floating` | Alternar flutuante/tiling |
| `Super + f` | `toggle_fullscreen` | Alternar tela cheia |
| `Super + Shift + n` | `normalize` | Resetar tamanhos das janelas |
| `Super + Ctrl + n` | `unfloat_and_normalize` | Restaurar flutuante ao tiling |
| `Super + Shift + Return` | `toggle_split` | Alternar split/unsplit |
| `Super + q` | `kill` | Fechar janela ativa |

---

## 🖥️ Sistema e Workspaces

| Atalho | Descrição |
| :--- | :--- |
| `Super + 1-0` | Alternar para workspace 1-10 |
| `Super + Shift + 1-0` | Mover janela para workspace 1-10 |
| `Super + r` | Prompt de comando nativo |
| `Super + Shift + r` | Recarregar configuração Qtile |
| `Super + Shift + q` | Encerrar Qtile (logout) |

---

## 🎮 Jogos e Multimídia

| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| `Super + Ctrl + w` | `zen-browser` | Abrir Zen Browser |
| `Super + Ctrl + f` | `alacritty -e nnn` | Abrir gerenciador nnn |
| `Print` | `ksnip -r` | Screenshot com ksnip |
| `Shift + F11` | `redshift -O 4400` | Ativar modo noite (warm) |
| `Shift + F12` | `redshift -x` | Desativar redshift |
| `XF86AudioMute` | `wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle` | Mudo/Desmudo |
| `XF86AudioLowerVolume` | `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-` | Baixar volume |
| `XF86AudioRaiseVolume` | `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+ --limit 1.0` | Aumentar volume (máx 100%) |

---

## 🎮 Games Workspace (Workspace 5)

Os seguintes aplicativos abrem automaticamente no **Workspace 5**:
- **RetroDECK** (`net.retrodeck.retrodeck`, `es-de`)
- **Emuladores**: RetroArch, PCSX2, Dolphin, DuckStation, RPCS3, Cemu, Ryujinx
- **Steam** (janela principal)

---

## 🔒 Energia e Bloqueio

| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| `Super + Ctrl + s` | `i3lock + systemctl suspend` | Bloquear tela e suspender |
| `Super + Shift + x` | `i3lock` | Bloquear tela |

---

## 📝 Notas

| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| `Super + n` | `quick-notes.sh` | Notas rápidas no Neovim |
| `Super + Shift + n` | `normalize` | Resetar todos os tamanhos |

---

## 🎯 Navegação Avançada

| Atalho | Descrição |
| :--- | :--- |
| `Super + Tab` | Alternar entre janelas (Rofi window switcher) |
| `Super + Shift + Space` | Alternar modo flutuante |
| `Super + Shift + Return` | Toggle split/unsplit |

---

## 🎨 Temas (recol)

| Atalho | Descrição |
| :--- | :--- |
| `rc` | `recol` - Aplicar tema |
| `rcl` | `recol -L` - Listar temas |
| `rcc` | `recol -j` - Tema atual (JSON) |

---

## 💡 Dicas

1. **Modificador**: `mod4` = tecla **Super/Windows** (entre Ctrl e Alt)
2. **Workspaces**: 1-10 acessíveis via `Super + número`
3. **Mover janela para workspace**: `Super + Shift + número`
4. **GameMode no Steam**: Adicione nas opções de inicialização:
   ```
   gamemoderun mangohud %command%
   ```
5. **MangoHud standalone**: `mangohud <comando>`
6. **Reconfigurar monitores**: `Super + Shift + r` (reload config) ou aguarde o hook automático ao conectar/desconectar

---

*Documentação gerada automaticamente a partir de `settings/keys.py`*  
*Última atualização: Dezembro 2024*