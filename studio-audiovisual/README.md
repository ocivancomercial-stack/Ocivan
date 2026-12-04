# Studio Audiovisual (Mac Apple Silicon + Claude Code)

Kit que transforma um Mac Apple Silicon num estúdio de edição operado pelo Claude Code: ingestão segura, análise, roteiro e storyboard com aprovação, montagem 4K, motion design (Remotion), áudio, cor, legendas (Whisper), exports para redes e controle de qualidade.

## Instalação no Mac

```bash
git clone <este repositório> && cd Ocivan/studio-audiovisual
./install-mac.sh --verificar     # 1) diagnóstico, não instala nada
./install-mac.sh                 # 2) instala e cria ~/StudioAudiovisual (pede confirmação)
```

Depois: abra um terminal novo, `cd ~/StudioAudiovisual && claude`, coloque mídia em `01_ENTRADA/` e peça o vídeo.

## Modo nuvem (editar pelo app do Claude, sem o Mac)

`./install-nuvem.sh` instala o estúdio em `<repositório>/StudioAudiovisual` dentro de uma sessão do Claude Code na nuvem (Linux). Envie fotos e vídeos pelo chat e receba os arquivos prontos ali mesmo. O `.claude/settings.json` da raiz do repositório ativa a guarda de segurança quando o estúdio está instalado. Limitações: codificação por CPU (mais lenta), container temporário (baixe os exports) e limite de tamanho dos anexos.

## O que é instalado

| item | como |
|---|---|
| FFmpeg (VideoToolbox, libass, zimg), Node.js, Python 3.13, ImageMagick, Git, jq, pipx | Homebrew |
| Whisper | `whisper-cpp` (Metal) + modelo `ggml-large-v3-turbo` em `03_ASSETS/modelos-whisper` |
| PySceneDetect | `pipx install scenedetect` |
| Remotion 4 | `~/StudioAudiovisual/remotion` (`npm install`) com 3 composições |
| Plugin oficial do Remotion | `claude plugin install remotion@remotion` (marketplace `remotion-dev/claude-code-plugin`) |
| MCP oficial do Remotion | `.mcp.json` → `https://remotion.dev/mcp` (escopo de projeto) |
| Skills | `direcao-criativa`, `edicao-4k`, `motion-design`, `audio`, `cor`, `legendas`, `controle-qualidade` |
| Hooks | `guarda.py` (PreToolUse), `registro.py` (PostToolUse), `inicio_sessao.py` (SessionStart) |
| CLI | `sa` (`scripts/sa`, Python sem dependências externas) |

## Estrutura criada

```
~/StudioAudiovisual/
├── CLAUDE.md                 papel, regras invioláveis, fluxo, specs
├── .claude/settings.json     permissões + hooks
├── .claude/skills/…          7 Skills
├── .mcp.json                 MCP do Remotion
├── 01_ENTRADA/               mídia do usuário (somente leitura)
├── 02_PROJETOS/<proj>/       originais/ derivados/ proxies/ analise/ cenas/ storyboard/ edicao/ legendas/ render/ qc/
├── 03_ASSETS/                musicas/ sfx/ fontes/ logos/ luts/ graficos/ modelos-whisper/ LICENCAS.csv
├── 04_LEGENDAS/
├── 05_EXPORTS/               MASTERS/ 4K/ YOUTUBE/ REELS/ TIKTOK/
├── remotion/                 projeto Remotion
├── scripts/sa                CLI
└── logs/
```

## Garantias implementadas no código (não só nas instruções)

- **Originais:** `sa ingerir` copia com verificação sha256, aplica `chmod 444` e mantém um manifesto. O `sa` recusa gravar em `originais/` e `01_ENTRADA`. O hook nega `rm`/`mv`/redirecionamentos/`ffmpeg`/`exiftool` sobre essas pastas, e o `settings.json` nega Write/Edit nelas.
- **Aprovação:** `sa montar` (final) exige `aprovacao.json` com o hash de `roteiro.md` e `edl.json`. Se algum deles mudar, a aprovação perde a validade. `sa aprovar` sempre dispara uma confirmação do usuário (hook + regra `ask`), e o Claude não consegue escrever `aprovacao.json` diretamente.
- **Licenças:** todo asset de `03_ASSETS` usado no EDL (música, fonte, LUT) precisa de uma linha em `LICENCAS.csv`. Música de fora de `03_ASSETS` exige o campo `audio.licenca`.
- **Publicação:** o `sa` não faz upload. O hook pede confirmação para `curl` upload/POST, `scp`/`rsync` remoto, CLIs de nuvem, `git push`, `gh release` e ferramentas MCP de publish/post/schedule/share/upload (ex.: OpusClip, Eddie).
- **Não destrutivo:** exports nunca são sobrescritos (`_v2`, `_v3`). O instalador guarda em `_backup/` qualquer arquivo de ferramenta que você tenha alterado.

## Testes

`sa autoteste [--remotion]` gera mídia sintética (vídeo 4K, vertical de celular, foto com EXIF rotacionado, fala sintetizada, trilha) num estúdio temporário e executa: verificar → ingerir → checagem de originais → analisar → proxy → cenas → storyboard → bloqueio sem aprovação → bloqueio sem licença → prévia → aprovar → master ProRes 4K (com overlay Remotion) → legendas Whisper (horizontal e vertical) → título → áudio → render de 6 perfis com QC.

Resultado no ambiente de desenvolvimento (Linux x86_64, FFmpeg 6.1, sem VideoToolbox): veja `TESTES.md`.
