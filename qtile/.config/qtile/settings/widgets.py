"""
Widgets Configuration
"""

from pathlib import Path
from libqtile import widget
from libqtile.lazy import lazy
from .colors import colors

# Verifica disponibilidade do qtile-extras
try:
    import qtile_extras.widget as qe_widget
    from qtile_extras.widget.decorations import RectDecoration, PowerLineDecoration

    QTILE_EXTRAS_AVAILABLE = True
except ImportError:
    QTILE_EXTRAS_AVAILABLE = False

widget_defaults = dict(
    font="Ubuntu Nerd Font",
    fontsize=13,
    padding=3,
    background=colors["background"],
    foreground=colors["foreground"],
)

extension_defaults = widget_defaults.copy()

# Decoration factory
def decoration(style: str) -> dict:
    """Return decoration dict for given style."""
    if not QTILE_EXTRAS_AVAILABLE:
        return {}
    
    decorations = {
        "powerline": [PowerLineDecoration(path="arrow_right")],
        "rounded": [
            RectDecoration(
                colour=colors["selection"],
                radius=9,
                filled=True,
                padding_y=2,
                group=True,
            )
        ],
    }
    return {"decorations": decorations.get(style, [])}


class Tray(widget.StatusNotifier):
    def __init__(self):
        super().__init__(name="statusnotifier", icon_theme="Papirus-Dark",
                         icon_size=16, padding=5, background=colors["background"])
        self.add_callbacks({"Button3": self.open_menu})

    def open_menu(self):
        item = self.selected_item
        if item:
            self.qtile.spawn([str(Path.home() / ".local/bin/qtile-tray-menu"),
                              item.service, item.path])

    def activate(self):
        if self.selected_item and self.selected_item.path.startswith("/org/ayatana/"):
            self.open_menu()
        else:
            super().activate()


def get_widgets(primary=True):
    """Retorna lista de widgets para a barra"""
    widgets = [
        widget.TextBox(
            text="☰",
            mouse_callbacks={"Button1": lazy.spawn("rofi -show drun"), "Button3": lazy.spawn("rofi -show run")},
            foreground=colors["secondary"],
            fontsize=16,
            padding=10,
        ),
        widget.GroupBox(
            hide_unused=True,
            highlight_method="block",
            active=colors["accent"],
            inactive=colors["inactive"],
            this_current_screen_border=colors["secondary"],
            urgent_border=colors["urgent"],
            block_highlight_text_color=colors["background"],
            **decoration("rounded"),
        ),
        widget.Sep(linewidth=1, padding=3, foreground=colors["primary"]),
        widget.CurrentLayout(foreground=colors["accent"], **decoration("powerline")),
        widget.Sep(linewidth=1, padding=3, foreground=colors["primary"]),
        widget.Prompt(foreground=colors["accent"], cursor_color=colors["secondary"]),
        widget.WindowName(foreground=colors["foreground"], max_chars=50, mouse_callbacks={"Button1": lazy.spawn("rofi -show window")}),
        widget.Chord(
            chords_colors={"launch": (colors["urgent"], colors["foreground"])},
            name_transform=lambda name: name.upper(),
        ),
        widget.Spacer(),
        widget.CPU(
            mouse_callbacks={"Button1": lazy.spawn("xfce4-taskmanager"), "Button3": lazy.spawn("alacritty -e btop")},
            format="󰻠 {load_percent}%",
            foreground=colors["secondary"],
            update_interval=2.0,
            **decoration("rounded"),
        ),
        widget.CPUGraph(
            mouse_callbacks={"Button1": lazy.spawn("xfce4-taskmanager"), "Button3": lazy.spawn("alacritty -e btop")},
            graph_color=colors["secondary"],
            fill_color=colors["secondary"],
            border_width=0,
            line_width=1.5,
            frequency=2,
            background=colors["background"],
            **decoration("rounded"),
        ),
        widget.Sep(linewidth=1, padding=5, foreground=colors["primary"]),
        widget.Memory(
            mouse_callbacks={"Button1": lazy.spawn("xfce4-taskmanager"), "Button3": lazy.spawn("alacritty -e btop")},
            format="󰍛 {MemUsed:.0f}{mm}/{MemTotal:.0f}{mm}",
            measure_mem="G",
            foreground=colors["secondary"],
            **decoration("powerline"),
        ),
        widget.Sep(linewidth=1, padding=5, foreground=colors["primary"]),
        widget.Clock(
            mouse_callbacks={"Button1": lazy.spawn("alacritty --hold -e cal -3"),
                             "Button3": lazy.spawn("xfce4-power-manager-settings")},
            format=" %a, %d/%m - %H:%M",
            foreground=colors["foreground"],
            **decoration("rounded"),
        ),
        widget.Sep(linewidth=1, padding=3, foreground=colors["primary"]),
        widget.Volume(
            volume_app="pavucontrol",
            fmt="󰕾 {}",
            get_volume_command="pactl get-sink-volume @DEFAULT_SINK@",
            check_mute_command="env LC_ALL=C pactl get-sink-mute @DEFAULT_SINK@",
            check_mute_string="Mute: yes",
            mute_command="pactl set-sink-mute @DEFAULT_SINK@ toggle",
            volume_up_command="pactl set-sink-volume @DEFAULT_SINK@ +5%",
            volume_down_command="pactl set-sink-volume @DEFAULT_SINK@ -5%",
            limit_max_volume=True,
            padding=5,
            foreground=colors["accent"],
            **decoration("powerline"),
        ),
        widget.Sep(linewidth=1, padding=7, foreground=colors["primary"]),
    ]

    if primary:
        widgets.append(Tray())

    return widgets
