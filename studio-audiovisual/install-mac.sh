#!/bin/bash
# =============================================================================
#  Studio Audiovisual — instalador para Mac Apple Silicon
#
#  Uso:
#    ./install-mac.sh --verificar          só diagnostica o Mac (não instala nada)
#    ./install-mac.sh                      instala/atualiza (pede confirmação)
#    ./install-mac.sh --sim                instala sem perguntas
#  Opções:
#    --destino DIR            pasta do estúdio (padrão: ~/StudioAudiovisual)
#    --modelo-whisper NOME    large-v3-turbo (padrão) | medium | small | base | nenhum
#    --sem-plugin             não instala o plugin oficial do Remotion no Claude Code
#    --sem-teste              não roda o autoteste no final
#
#  O que faz: Homebrew → ffmpeg, node, python, imagemagick, git, jq, pipx, whisper-cpp,
#  espeak-ng (para o teste de legendas) → PySceneDetect (pipx) → cria ~/StudioAudiovisual
#  com scripts, Skills, Hooks, CLAUDE.md e projeto Remotion → npm install → modelo Whisper
#  → plugin e MCP oficiais do Remotion → autoteste.
#  Nunca apaga nada: arquivos de ferramentas que você alterou vão para _backup/<data>/.
#  Compatível com o bash 3.2 do macOS.
# =============================================================================
set -u

AQUI="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE="$AQUI/template"
DESTINO="$HOME/StudioAudiovisual"
MODELO="large-v3-turbo"
MODO="instalar"
SIM=0
PLUGIN=1
TESTE=1
LOG="/tmp/studio-audiovisual-install-$(date +%Y%m%d-%H%M%S).log"

while [ $# -gt 0 ]; do
  case "$1" in
    --verificar) MODO="verificar" ;;
    --sim|-y) SIM=1 ;;
    --destino) DESTINO="$2"; shift ;;
    --modelo-whisper) MODELO="$2"; shift ;;
    --sem-plugin) PLUGIN=0 ;;
    --sem-teste) TESTE=0 ;;
    -h|--help) sed -n '2,24p' "$0"; exit 0 ;;
    *) echo "Opção desconhecida: $1"; exit 2 ;;
  esac
  shift
done

c_ok()   { printf "\033[32m✔\033[0m %s\n" "$*"; }
c_info() { printf "\033[36m•\033[0m %s\n" "$*"; }
c_av()   { printf "\033[33m⚠\033[0m %s\n" "$*"; }
c_err()  { printf "\033[31m✖\033[0m %s\n" "$*"; }
titulo() { printf "\n\033[1m== %s ==\033[0m\n" "$*"; }
confirma() {
  [ "$SIM" = 1 ] && return 0
  printf "%s [s/N] " "$1"; read -r r
  case "$r" in s|S|sim|SIM|y|Y) return 0 ;; *) return 1 ;; esac
}
tem() { command -v "$1" >/dev/null 2>&1; }

# ----------------------------------------------------------------------------- 0. diagnóstico
diagnostico() {
  titulo "Diagnóstico do Mac"
  FALHA=0
  if [ "$(uname -s)" != "Darwin" ]; then
    c_err "Este instalador é para macOS (detectado: $(uname -s))."
    [ "${STUDIO_PERMITIR_NAO_MAC:-0}" = 1 ] || exit 1
  fi
  ARCH="$(uname -m)"
  TRAD="$(sysctl -n sysctl.proc_translated 2>/dev/null || echo 0)"
  if [ "$ARCH" = "arm64" ]; then c_ok "Apple Silicon (arm64)";
  elif [ "$TRAD" = "1" ]; then c_err "Terminal rodando sob Rosetta: abra o Terminal nativo (sem 'Abrir com Rosetta')."; FALHA=1;
  else c_err "Mac Intel detectado ($ARCH). O estúdio foi otimizado para Apple Silicon."; FALHA=1; fi
  if tem sw_vers; then
    MACOS="$(sw_vers -productVersion)"
    MAJ="${MACOS%%.*}"
    c_info "macOS $MACOS"
    [ "$MAJ" -ge 13 ] 2>/dev/null || c_av "macOS anterior ao 13 (Ventura): o Homebrew pode não suportar."
    c_info "Chip: $(sysctl -n machdep.cpu.brand_string 2>/dev/null)"
    MEM=$(( $(sysctl -n hw.memsize 2>/dev/null || echo 0) / 1073741824 ))
    c_info "Memória: ${MEM} GB"
    [ "$MEM" -lt 16 ] && c_av "Menos de 16 GB: renders 4K longos e Whisper large serão lentos (use --modelo-whisper small)."
  fi
  LIVRE=$(df -g "$HOME" 2>/dev/null | awk 'NR==2{print $4}')
  [ -z "$LIVRE" ] && LIVRE=$(df -k "$HOME" | awk 'NR==2{print int($4/1048576)}')
  c_info "Disco livre em $HOME: ${LIVRE} GB"
  [ "${LIVRE:-0}" -lt 50 ] && c_av "Menos de 50 GB livres: masters ProRes 4K ocupam ~5 GB por minuto."
  if xcode-select -p >/dev/null 2>&1; then c_ok "Xcode Command Line Tools"; else c_av "Xcode Command Line Tools ausentes"; fi
  BREW=""
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$b" ] && BREW="$b" && break; done
  [ -z "$BREW" ] && tem brew && BREW="$(command -v brew)"
  if [ -n "$BREW" ]; then c_ok "Homebrew: $($BREW --version | head -1) em $BREW";
    [ "$BREW" = "/usr/local/bin/brew" ] && [ "$ARCH" = "arm64" ] && c_av "Homebrew em /usr/local (Intel/Rosetta). O ideal no Apple Silicon é /opt/homebrew."
    eval "$($BREW shellenv)"
  else c_av "Homebrew ausente"; fi
  for t in ffmpeg ffprobe node npm python3 magick git jq pipx whisper-cli scenedetect espeak-ng claude; do
    if tem "$t"; then
      v="$("$t" --version 2>/dev/null | head -1)"; [ -z "$v" ] && v="$("$t" -version 2>/dev/null | head -1)"
      [ "$t" = "scenedetect" ] && v="$(scenedetect version 2>/dev/null | grep -m1 PySceneDetect)"
      c_ok "$(printf '%-12s' "$t") ${v:0:70}"
    else c_av "$(printf '%-12s' "$t") ausente"; fi
  done
  if tem ffmpeg; then
    ENC="$(ffmpeg -hide_banner -encoders 2>/dev/null)"
    for e in hevc_videotoolbox h264_videotoolbox prores_videotoolbox libx265 prores_ks; do
      echo "$ENC" | grep -q " $e " && c_ok "encoder $e" || c_av "encoder $e ausente"
    done
    FIL="$(ffmpeg -hide_banner -filters 2>/dev/null)"
    for f in drawtext subtitles zscale xfade loudnorm; do
      echo "$FIL" | grep -q " $f " && c_ok "filtro $f" || c_av "filtro $f ausente"
    done
  fi
  [ -d "$DESTINO" ] && c_info "Estúdio já existe em $DESTINO" || c_info "Estúdio será criado em $DESTINO"
  return $FALHA
}

diagnostico
DIAG=$?
if [ "$MODO" = "verificar" ]; then
  echo; [ $DIAG = 0 ] && c_ok "Diagnóstico concluído." || c_err "Há impedimentos acima."
  exit $DIAG
fi
[ $DIAG = 0 ] || { c_err "Corrija os impedimentos antes de instalar."; exit 1; }

echo
c_info "Log detalhado: $LOG"
confirma "Instalar/atualizar o Studio Audiovisual em $DESTINO?" || { c_info "Cancelado."; exit 0; }

# ----------------------------------------------------------------------------- 1. Xcode CLT + Homebrew
titulo "Ferramentas de base"
if ! xcode-select -p >/dev/null 2>&1; then
  c_info "Abrindo o instalador das Command Line Tools da Apple. Conclua a janela e rode este script de novo."
  xcode-select --install || true
  exit 1
fi
if [ -z "${BREW:-}" ]; then
  confirma "Instalar o Homebrew (gerenciador oficial de pacotes; pedirá sua senha)?" || { c_err "Homebrew é necessário."; exit 1; }
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || { c_err "Falha ao instalar Homebrew"; exit 1; }
  BREW=/opt/homebrew/bin/brew
  eval "$($BREW shellenv)"
  grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null || echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi
c_ok "Homebrew pronto"

# ----------------------------------------------------------------------------- 2. pacotes
titulo "Pacotes (Homebrew)"
PKGS="ffmpeg node python@3.13 imagemagick git jq pipx whisper-cpp espeak-ng"
for p in $PKGS; do
  if brew list --formula "$p" >/dev/null 2>&1; then c_ok "$p já instalado"
  else
    c_info "Instalando $p…"
    if brew install "$p" >>"$LOG" 2>&1; then c_ok "$p"; else
      [ "$p" = "espeak-ng" ] && c_av "espeak-ng falhou (opcional; o autoteste usa a voz 'say' do macOS)" || { c_err "Falha ao instalar $p (veja $LOG)"; exit 1; }
    fi
  fi
done
pipx ensurepath >>"$LOG" 2>&1
export PATH="$HOME/.local/bin:$PATH"

titulo "PySceneDetect (pipx)"
if tem scenedetect; then c_ok "scenedetect já instalado"
else
  pipx install --python "$(brew --prefix python@3.13)/bin/python3.13" scenedetect >>"$LOG" 2>&1 && c_ok "scenedetect" || { c_err "Falha no PySceneDetect (veja $LOG)"; exit 1; }
fi

# ----------------------------------------------------------------------------- 3. estrutura do estúdio
titulo "Estrutura $DESTINO"
mkdir -p "$DESTINO"
for d in 01_ENTRADA 02_PROJETOS 03_ASSETS/musicas 03_ASSETS/sfx 03_ASSETS/fontes 03_ASSETS/logos 03_ASSETS/luts \
         03_ASSETS/graficos 03_ASSETS/modelos-whisper 04_LEGENDAS 05_EXPORTS/MASTERS 05_EXPORTS/4K 05_EXPORTS/REELS \
         05_EXPORTS/TIKTOK 05_EXPORTS/YOUTUBE logs scripts; do
  mkdir -p "$DESTINO/$d"
done
BACKUP="$DESTINO/_backup/$(date +%Y%m%d-%H%M%S)"
# arquivos de ferramenta: atualizados (com backup se você os alterou); dados: nunca sobrescritos
( cd "$TEMPLATE" && find . -type f ! -path './remotion/node_modules/*' ! -path '*/__pycache__/*' ! -path './logs/*' ! -name '.DS_Store' ) | while read -r rel; do
  rel="${rel#./}"
  src="$TEMPLATE/$rel"; dst="$DESTINO/$rel"
  mkdir -p "$(dirname "$dst")"
  case "$rel" in
    03_ASSETS/LICENCAS.csv) [ -e "$dst" ] && continue ;;  # registro do usuário: nunca sobrescrever
  esac
  if [ -e "$dst" ]; then
    if ! cmp -s "$src" "$dst"; then
      mkdir -p "$BACKUP/$(dirname "$rel")"; cp -p "$dst" "$BACKUP/$rel"
      cp -p "$src" "$dst"
    fi
  else
    cp -p "$src" "$dst"
  fi
done
chmod +x "$DESTINO/scripts/sa" "$DESTINO"/.claude/hooks/*.py
[ -d "$BACKUP" ] && c_av "Versões anteriores alteradas por você foram guardadas em $BACKUP"
c_ok "Arquivos do estúdio instalados"

# comando `sa` no PATH
mkdir -p "$HOME/.local/bin"
ln -sf "$DESTINO/scripts/sa" "$HOME/.local/bin/sa"
if ! grep -q 'StudioAudiovisual' "$HOME/.zshrc" 2>/dev/null; then
  {
    echo ''
    echo '# >>> Studio Audiovisual >>>'
    echo 'export PATH="$HOME/.local/bin:$PATH"'
    echo "export STUDIO_HOME=\"$DESTINO\""
    echo '# <<< Studio Audiovisual <<<'
  } >> "$HOME/.zshrc"
  c_ok "PATH e STUDIO_HOME adicionados ao ~/.zshrc"
fi
export STUDIO_HOME="$DESTINO"

# git local para versionar roteiros/EDLs (mídia fica fora do git)
if [ ! -d "$DESTINO/.git" ]; then
  cat > "$DESTINO/.gitignore" <<'EOF'
# mídia e renders nunca vão para o git
01_ENTRADA/
05_EXPORTS/
_backup/
logs/
03_ASSETS/**/*.bin
02_PROJETOS/*/originais/
02_PROJETOS/*/derivados/
02_PROJETOS/*/proxies/
02_PROJETOS/*/edicao/
02_PROJETOS/*/cenas/
02_PROJETOS/*/render/
*.mov
*.mp4
*.wav
*.mp3
*.m4a
remotion/node_modules/
.DS_Store
EOF
  (
    cd "$DESTINO" && git init -q &&
    { git config user.email >/dev/null 2>&1 || git config user.email "studio@localhost"; } &&
    { git config user.name >/dev/null 2>&1 || git config user.name "Studio Audiovisual"; } &&
    git add -A && git commit -qm "Studio Audiovisual: estrutura inicial" >>"$LOG" 2>&1
  ) && c_ok "Repositório git local criado (só texto: roteiros, EDLs, scripts)" || c_av "Não foi possível criar o commit inicial do git local (veja $LOG)"
fi

# ----------------------------------------------------------------------------- 4. Remotion
titulo "Remotion"
(cd "$DESTINO/remotion" && npm install --no-audit --no-fund >>"$LOG" 2>&1) && c_ok "Dependências do Remotion" || c_err "npm install falhou (veja $LOG)"
(cd "$DESTINO/remotion" && npx remotion browser ensure >>"$LOG" 2>&1) && c_ok "Navegador headless do Remotion" || c_av "Não foi possível baixar o navegador do Remotion agora (será baixado no primeiro render)."
(cd "$DESTINO/remotion" && npx tsc --noEmit >>"$LOG" 2>&1) && c_ok "Composições compilam (TypeScript)" || c_av "Erros de TypeScript nas composições (veja $LOG)"

# ----------------------------------------------------------------------------- 5. Whisper
titulo "Whisper"
if [ "$MODELO" != "nenhum" ]; then
  ARQ="$DESTINO/03_ASSETS/modelos-whisper/ggml-$MODELO.bin"
  if [ -s "$ARQ" ]; then c_ok "Modelo $MODELO já presente"
  else
    c_info "Baixando modelo ggml-$MODELO (pode ter 1–3 GB)…"
    if curl -fL --progress-bar -o "$ARQ.part" "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-$MODELO.bin"; then
      mv "$ARQ.part" "$ARQ"; c_ok "Modelo $MODELO"
    else rm -f "$ARQ.part"; c_err "Falha ao baixar o modelo Whisper"; fi
  fi
fi

# ----------------------------------------------------------------------------- 6. Claude Code: plugin + MCP
titulo "Claude Code"
if tem claude; then
  c_ok "Claude Code: $(claude --version 2>/dev/null | head -1)"
  if [ "$PLUGIN" = 1 ]; then
    claude plugin marketplace add remotion-dev/claude-code-plugin >>"$LOG" 2>&1 || true
    if claude plugin install remotion@remotion >>"$LOG" 2>&1; then c_ok "Plugin oficial do Remotion instalado (reinicie o Claude Code)"
    else c_av "Não foi possível instalar o plugin do Remotion automaticamente (veja $LOG). Manual: claude plugin install remotion@remotion"; fi
  fi
  c_ok "MCP oficial do Remotion configurado no projeto (.mcp.json → https://remotion.dev/mcp). Aprove-o quando o Claude Code perguntar."
else
  c_av "CLI 'claude' não encontrado. Instale o Claude Code e rode depois:"
  echo "    claude plugin marketplace add remotion-dev/claude-code-plugin && claude plugin install remotion@remotion"
fi

# ----------------------------------------------------------------------------- 7. verificação + autoteste
titulo "Verificação"
"$DESTINO/scripts/sa" verificar
if [ "$TESTE" = 1 ]; then
  titulo "Autoteste (pipeline completo com mídia sintética; ~2–5 min)"
  if "$DESTINO/scripts/sa" autoteste --remotion; then c_ok "Autoteste aprovado"; else c_err "Autoteste com falhas: veja acima"; fi
fi

titulo "Pronto"
cat <<EOF
Estúdio: $DESTINO
1. Abra um terminal novo (para carregar o PATH) e rode:  cd "$DESTINO" && claude
2. Coloque fotos e vídeos em 01_ENTRADA/ e peça, por exemplo:
   "Analise os materiais da entrada e proponha um vídeo de 60 s para Reels e YouTube."
3. Músicas, fontes, LUTs: em 03_ASSETS/ e registradas em 03_ASSETS/LICENCAS.csv.
Log: $LOG
EOF
