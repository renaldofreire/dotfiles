"""
Widgets Configuration
"""

from libqtile import widget
from .colors import colors
from .storage import storage_status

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


def get_widgets(primary=True):
    """Retorna lista de widgets para a barra"""
    widgets = [
        widget.TextBox(
            text="",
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
        widget.WindowName(foreground=colors["foreground"], max_chars=50),
        widget.Chord(
            chords_colors={"launch": (colors["urgent"], colors["foreground"])},
            name_transform=lambda name: name.upper(),
        ),
        widget.Spacer(),
        widget.CPU(
            format="󰻠 {load_percent}%",
            foreground=colors["secondary"],
            update_interval=2.0,
            **decoration("rounded"),
        ),
        widget.CPUGraph(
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
            format="󰍛 {MemUsed:.0f}{mm}/{MemTotal:.0f}{mm}",
            measure_mem="G",
            foreground=colors["secondary"],
            **decoration("powerline"),
        ),
        widget.Sep(linewidth=1, padding=5, foreground=colors["primary"]),
        widget.GenPollText(func=storage_status, update_interval=60,
                           foreground=colors["secondary"], padding=4),
        widget.Clock(
            format=" %a, %d/%m - %H:%M",
            foreground=colors["foreground"],
            **decoration("rounded"),
        ),
        widget.Sep(linewidth=1, padding=3, foreground=colors["primary"]),
        widget.Volume(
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

    # Adiciona StatusNotifier apenas na tela principal
    if primary:
        try:
            if QTILE_EXTRAS_AVAILABLE:
                widgets.append(
                    qe_widget.StatusNotifier(
                        icon_theme="Papirus-Dark",
                        icon_size=16,
                        padding=5,
                        background=colors["background"],
                    )
                )
            else:
                widgets.append(
                    widget.StatusNotifier(
                        icon_theme="Papirus-Dark",
                        icon_size=16,
                        padding=5,
                        background=colors["background"],
                    )
                )
        except Exception:
            # Silently ignore StatusNotifier errors
            pass

    return widgets
