#!/bin/bash
# =============================================================================
#  Studio Audiovisual — instalador para sessões do Claude Code na nuvem (Linux)
#
#  Uso:  ./install-nuvem.sh [--destino DIR] [--modelo-whisper small|medium|large-v3-turbo] [--sem-teste]
#  Padrão do destino: <repositório>/StudioAudiovisual (dentro da pasta do projeto,
#  para que o app do Claude consiga abrir os arquivos gerados).
#
#  Instala só o que falta: ffmpeg, imagemagick, espeak-ng (apt); scenedetect e
#  faster-whisper (pip); dependências do Remotion (npm). Idempotente e não destrutivo:
#  nunca apaga mídia nem sobrescreve LICENCAS.csv; arquivos de ferramenta alterados
#  vão para _backup/<data>/.
#  ATENÇÃO: o container da nuvem é temporário — baixe os exports antes de encerrar.
# =============================================================================
set -u
AQUI="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE="$AQUI/template"
DESTINO="$(cd "$AQUI/.." && pwd)/StudioAudiovisual"
MODELO="small"
TESTE=1
while [ $# -gt 0 ]; do
  case "$1" in
    --destino) DESTINO="$2"; shift ;;
    --modelo-whisper) MODELO="$2"; shift ;;
    --sem-teste) TESTE=0 ;;
    -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
    *) echo "Opção desconhecida: $1"; exit 2 ;;
  esac
  shift
done
ok()  { printf "\033[32m✔\033[0m %s\n" "$*"; }
inf() { printf "\033[36m•\033[0m %s\n" "$*"; }
av()  { printf "\033[33m⚠\033[0m %s\n" "$*"; }
tem() { command -v "$1" >/dev/null 2>&1; }
SUDO=""; [ "$(id -u)" != 0 ] && tem sudo && SUDO="sudo"

echo "== Pacotes do sistema =="
FALTA=""
tem ffmpeg || FALTA="$FALTA ffmpeg"
{ tem magick || tem convert; } || FALTA="$FALTA imagemagick"
tem espeak-ng || FALTA="$FALTA espeak-ng"
tem git || FALTA="$FALTA git"
tem jq || FALTA="$FALTA jq"
if [ -n "$FALTA" ]; then
  inf "Instalando:$FALTA"
  $SUDO apt-get update -qq >/dev/null 2>&1
  $SUDO apt-get install -y -qq $FALTA >/dev/null 2>&1 && ok "apt:$FALTA" || av "Falha ao instalar:$FALTA"
else ok "ffmpeg, imagemagick, espeak-ng, git, jq já presentes"; fi
tem node || av "Node.js ausente: o Remotion não funcionará"

echo "== Python =="
PIPF="--break-system-packages"; python3 -m pip install --help 2>/dev/null | grep -q break-system-packages || PIPF=""
for mod in scenedetect faster_whisper; do
  if python3 -c "import $mod" 2>/dev/null; then ok "$mod já presente"
  else
    pkg="$mod"; [ "$mod" = faster_whisper ] && pkg="faster-whisper"
    python3 -m pip install -q $PIPF "$pkg" >/dev/null 2>&1 && ok "$pkg" || av "Falha ao instalar $pkg"
  fi
done

echo "== Estrutura $DESTINO =="
for d in 01_ENTRADA 02_PROJETOS 03_ASSETS/musicas 03_ASSETS/sfx 03_ASSETS/fontes 03_ASSETS/logos 03_ASSETS/luts \
         03_ASSETS/graficos 03_ASSETS/modelos-whisper 04_LEGENDAS 05_EXPORTS/MASTERS 05_EXPORTS/4K 05_EXPORTS/REELS \
         05_EXPORTS/TIKTOK 05_EXPORTS/YOUTUBE logs scripts; do mkdir -p "$DESTINO/$d"; done
BACKUP="$DESTINO/_backup/$(date +%Y%m%d-%H%M%S)"
( cd "$TEMPLATE" && find . -type f ! -path './remotion/node_modules/*' ! -path '*/__pycache__/*' ! -path './logs/*' ! -name '.DS_Store' ) | while read -r rel; do
  rel="${rel#./}"; src="$TEMPLATE/$rel"; dst="$DESTINO/$rel"
  mkdir -p "$(dirname "$dst")"
  [ "$rel" = "03_ASSETS/LICENCAS.csv" ] && [ -e "$dst" ] && continue
  if [ -e "$dst" ]; then
    cmp -s "$src" "$dst" || { mkdir -p "$BACKUP/$(dirname "$rel")"; cp -p "$dst" "$BACKUP/$rel"; cp -p "$src" "$dst"; }
  else cp -p "$src" "$dst"; fi
done
chmod +x "$DESTINO/scripts/sa" "$DESTINO"/.claude/hooks/*.py
[ -d "$BACKUP" ] && av "Versões anteriores alteradas guardadas em $BACKUP"
# configuração da nuvem: modelo Whisper padrão
printf 'SA_WHISPER_MODELO=%s\nSA_WHISPER=faster\n' "$MODELO" > "$DESTINO/config.env"
ln -sf "$DESTINO/scripts/sa" /usr/local/bin/sa 2>/dev/null || { mkdir -p "$HOME/.local/bin"; ln -sf "$DESTINO/scripts/sa" "$HOME/.local/bin/sa"; }
ok "Estúdio instalado (comando: sa)"

echo "== Remotion =="
if tem npm; then
  (cd "$DESTINO/remotion" && npm install --no-audit --no-fund >/dev/null 2>&1) && ok "Dependências do Remotion" || av "npm install falhou"
  (cd "$DESTINO/remotion" && npx remotion browser ensure >/dev/null 2>&1) && ok "Navegador headless do Remotion" || av "Navegador do Remotion não baixado"
fi

echo "== Whisper ($MODELO) =="
SA_WHISPER_MODELO="$MODELO" python3 - <<'EOF' 2>/dev/null && ok "Modelo $MODELO pronto" || av "Modelo será baixado no primeiro uso"
import os
from faster_whisper import WhisperModel
WhisperModel(os.environ["SA_WHISPER_MODELO"], device="cpu", compute_type="int8")
EOF

"$DESTINO/scripts/sa" verificar --curto
if [ "$TESTE" = 1 ]; then
  echo "== Autoteste =="
  "$DESTINO/scripts/sa" autoteste --remotion && ok "Autoteste aprovado" || av "Autoteste com falhas"
fi
echo
ok "Pronto. Estúdio em $DESTINO — exports em $DESTINO/05_EXPORTS (o container é temporário: baixe os arquivos)."
