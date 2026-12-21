"""Resumo do monitor do sistema. Nenhum acesso privilegiado na sessão gráfica."""
import json
import subprocess
import time
from pathlib import Path

BASE = Path('/var/lib/arch-protecao')
_last = None


def storage_status():
    global _last
    if not BASE.is_dir():
        return ""
    now = time.time()
    notices = []
    try:
        state = json.loads((BASE / 'monitor.json').read_text())
        if state.get('error') or now - state['time'] > 1500:
            raise ValueError
        data = state['smart']
        summary = f"NVMe {data['temperature']}° {data['media_errors']}E"
        if data['available_spare'] <= data['available_spare_threshold']:
            summary += ' ⚠'
        if now - state['event_time'] < 86400 and state['event']:
            notices.append(state['event'])
            summary += '!'
    except (OSError, ValueError, KeyError, TypeError):
        summary = 'NVMe ?'
        if BASE.exists():
            notices.append('Monitor NVMe sem leitura recente')
    try:
        stamp, status = (BASE / 'backup').read_text().split()
        age = now - int(stamp)
        if status == 'concluido' and age <= 36 * 3600:
            label = 'BKP ✓'
        elif status in ('resgatando', 'copiando') and int(stamp) < now - float(Path('/proc/uptime').read_text().split()[0]) - 3:
            label = 'BKP !'
            notices.append('Cópia interrompida antes do último boot')
        elif status == 'resgatando':
            label = 'RESG …'
        elif status == 'ressalvas':
            label = 'RESG !'
            notices.append('Recuperação com ressalvas. Veja /var/lib/arch-protecao/resgate.txt')
        elif status == 'parcial':
            label = 'BKP ~'
            notices.append('Arquivos sumiram durante a cópia. Confira o journal')
        elif status == 'copiando' and age < 12 * 3600:
            label = 'BKP …'
        else:
            label = 'BKP !'
            notices.append('Backup falhou ou está atrasado')
    except (OSError, ValueError):
        label = 'BKP ?'
        if BASE.exists():
            notices.append('Backup sem registro')
    if notices and notices != _last:
        try:
            subprocess.Popen(['notify-send', '-u', 'critical', 'Armazenamento', '\n'.join(notices)])
        except OSError:
            pass
    _last = notices
    return summary + ' · ' + label
