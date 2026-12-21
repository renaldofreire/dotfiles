# ⌨️ Atalhos de Teclado - Qtile (Atualizado)

> **Nota:** Esta configuração usa `mod4` (tecla **Super/Windows**) como modificador principal.

## 🚀 Lançadores e Aplicativos
| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| **`Super + Return`** | `alacritty -e tmux` | Terminal com sessão Tmux |
| **`Super + d`** | `rofi -show drun` | Lançador de Aplicativos |
| **`Super + p`** | `rofi -show run` | Lançador de Comandos |
| **`Super + Tab`** | `rofi -show window` | Alternar entre janelas abertas |
| **`Super + n`** | `quick-notes` | Notas rápidas no Neovim |
| **`Super + Ctrl + w`** | `zen-browser` | Navegador Zen Browser |
| **`Super + Ctrl + f`** | `alacritty -e nnn` | Gerenciador de Arquivos nnn |
| **`Print`** | `flameshot gui` | Screenshot (Seleção de área) |
| **`Super + q`** | `kill` | Fechar janela ativa |
| **`Super + r`** | `spawncmd` | Prompt de comando nativo |

## 🧩 Janelas e Layouts
| Atalho | Comando | Descrição |
| :--- | :--- | :--- |
| **`Super + Space`** | `next_layout` | Alternar Layouts (`Columns`, `Max`) |
| **`Super + Shift + Space`** | `toggle_floating` | Alternar modo flutuante/tiling |
| **`Super + f`** | `toggle_fullscreen` | Alternar tela cheia |
| **`Super + Shift + n`** | `normalize` | Resetar proporções do layout |
| **`Super + Ctrl + n`** | `unfloat_normalize` | **Reset Total**: Tira do flutuante e normaliza |
| **`Super + h/l/j/k`** | `focus` | Mover foco (Esq/Dir/Baixo/Cima) |
| **`Super + Shift + h/l/j/k`** | `shuffle` | Mover janela física |
| **`Super + Ctrl + h/l/j/k`** | `grow` | Redimensionar janelas |

## ⚙️ Sistema e Multimídia
| Atalho | Ação | Descrição |
| :--- | :--- | :--- |
| **`Super + Shift + r`** | `reload_config` | Recarregar Qtile |
| **`Super + Shift + q`** | `shutdown` | Sair do Qtile |
| **`Super + Shift + X` ou `Ctrl + Alt + L`** | `lock` | Bloquear Tela |
| **`Super + Ctrl + s`** | `suspend` | Bloquear e Suspender |
| **`Teclas de Áudio`** | `wpctl` | Controle de Volume (WirePlumber) |
| **`Shift + F11/F12`** | `redshift` | Filtro de Luz Azul (On/Off) |

---
*Manual atualizado em 23/11/2026. Verifique `docs/MANUAL.md` para detalhes avançados.*

## Mouse na barra do Qtile

| Widget | Esquerdo | Direito |
|---|---|---|
| ☰ | Aplicativos | Comandos |
| Título da janela | Alternar janelas pelo Rofi | — |
| CPU, gráfico ou memória | Gerenciador de tarefas do XFCE | btop |
| Data e hora | Calendário de três meses | Energia do XFCE |
| Volume | Silenciar ou reativar | Controle de áudio |
| Variety e rede | Menu do aplicativo | Menu do aplicativo |

Use a roda sobre o volume para ajustá-lo ou sobre os grupos para navegar entre eles.
