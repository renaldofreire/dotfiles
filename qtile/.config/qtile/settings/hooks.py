"""
Hooks and Callbacks
"""

import os
import subprocess
from libqtile import hook, qtile
from libqtile.log_utils import logger


@hook.subscribe.startup_once
def autostart():
    """Executa script de autostart uma vez na inicialização"""
    setup_environment()
    # Define o caminho baseado no diretório atual deste arquivo (settings/hooks.py)
    config_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    script = os.path.join(config_dir, "scripts", "autostart.sh")

    if os.path.exists(script):
        subprocess.Popen(["sh", script])


@hook.subscribe.client_new
def floating_dialogs(window):
    """Faz diálogos flutuarem automaticamente"""
    dialog = window.window.get_wm_type() == "dialog"
    transient = window.window.get_wm_transient_for()
    if dialog or transient:
        window.floating = True


@hook.subscribe.client_managed
def position_quick_notes(window):
    """Posiciona a janela de anotações rápidas no topo centralizado em modo flutuante"""
    wm_class = window.get_wm_class()
    if wm_class and any(c in ("QuickNotes", "quick-notes") for c in wm_class):
        try:
            screen = window.qtile.current_screen
            width = int(screen.width * 0.55)
            height = int(screen.height * 0.45)
            x = int(screen.x + (screen.width - width) / 2)
            y = int(screen.y + 40)
            window.floating = True
            window.place(x, y, width, height, 2, None, above=True)
        except Exception:
            pass


# Hook para adicionar PATH do pipx
@hook.subscribe.startup
def setup_environment():
    """Configura variáveis de ambiente"""
    os.environ.update(EDITOR="nvim", VISUAL="nvim", XDG_CURRENT_DESKTOP="Qtile")
    os.environ["QT_QPA_PLATFORMTHEME"] = "qt5ct"  # Qt 6 also accepts this plugin key
    home = os.path.expanduser("~")
    local_bin = os.path.join(home, ".local", "bin")

    if local_bin not in os.environ["PATH"]:
        os.environ["PATH"] = local_bin + os.pathsep + os.environ["PATH"]


@hook.subscribe.screen_change
def refresh_outputs(event):
    """Preserva a tela e a barra quando o DisplayPort fica sem saída ativa."""
    outputs = qtile.get_output_info()
    if not outputs or any(o.rect.width <= 0 or o.rect.height <= 0 for o in outputs):
        return

    # Qtile 0.37 cria uma Screen sem grupo se processar zero saídas.
    # Ao voltar à mesma geometria, basta redesenhar a barra existente.
    if len(outputs) == len(qtile.screens) == 1:
        screen = qtile.screens[0]
        rect = outputs[0].rect
        if not hasattr(screen, "group"):
            logger.warning("Qtile sem grupo ativo ao reconectar o monitor")
            return
        if (screen.x, screen.y, screen.width, screen.height) == (
            rect.x, rect.y, rect.width, rect.height
        ) and getattr(screen.output, "port", None) == outputs[0].port:
            if screen.top and screen.top.window:
                screen.top.draw()
            return

    qtile.reconfigure_screens()
