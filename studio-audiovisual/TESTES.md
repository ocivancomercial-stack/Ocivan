# Relatório de testes — 2026-12-04

Ambiente: container Linux x86_64 (sem acesso ao Mac do usuário). FFmpeg 6.1.1, Node 22.23, Python 3.13, ImageMagick 6.9, PySceneDetect 0.7.3, faster-whisper (modelo `small`), Remotion 4.0.548, Claude Code 2.1.336.

## Instalação simulada (`install-mac.sh`)
Rodada com um HOME descartável e substitutos falsos (shims) para `uname`/`sw_vers`/`sysctl`/`xcode-select`/`brew`/`pipx`, para simular o macOS:

| etapa | resultado |
|---|---|
| `--verificar` (diagnóstico somente leitura) | OK |
| cópia do template, `sa` no PATH, `.zshrc`, git local com commit | OK |
| `npm install` + navegador headless + `tsc` do Remotion | OK |
| plugin oficial `remotion@remotion` via `claude plugin install` | OK (instalado e ativo; real, não simulado) |
| MCP `https://remotion.dev/mcp` em `.mcp.json` | configurado |
| reinstalação: backup de arquivo alterado, `LICENCAS.csv` preservado | OK |
| download do modelo Whisper | não testado (`--modelo-whisper nenhum`; o host respondeu) |
| `brew install …` real | **não testado** (requer macOS) |

## Autoteste (`sa autoteste --remotion`) — 17/17 OK, ~7 min
verificar · ingerir · originais preservados e somente-leitura · analisar · proxy · cenas (PySceneDetect) · storyboard · **bloqueio sem aprovação** · **bloqueio de asset sem licença** · prévia · aprovar · master ProRes 4K (5 clipes: 4K, vertical com fundo desfocado, foto com Ken Burns, câmera lenta 0,5×, entrevista; transições slideleft/fade/corte/fadeblack; títulos drawtext; overlay Remotion com alfa; trilha com ducking) · legendas Whisper horizontal e vertical (transcrição exata da fala sintetizada) · título avulso · áudio (limpeza, voz, loudnorm) · render de 6 perfis.

QC dos 6 exports (master, 4k, youtube, reels, tiktok, shorts): **OK, sem nenhum AVISO**: resolução, codec, pix_fmt, faststart, fps, duração, Rec.709, 48 kHz, decodificação completa, sem pretos nem silêncios, −14,0 LUFS, true peak ≤ −1 dBTP.

Bugs encontrados pelos testes e corrigidos: incompatibilidade faster-whisper × PyAV 19; hífen quebrado nas legendas ("Bem -vindos"); câmera lenta truncada; regressão no `else` da linha do tempo; timebase incompatível entre concat e xfade; commit do git sem identidade configurada.

## Hooks
`guarda.py` testado com 23 casos (negar escrita em originais/entrada, `rm -rf ~`, `exiftool` em original, Write em `aprovacao.json`; pedir confirmação para `sa aprovar`, `rm`, upload via curl, `git push`, `yt-dlp`, MCP de publicação; permitir leitura e escrita em `edicao/`): todos corretos. `registro.py` e `inicio_sessao.py` executados diretamente. O disparo dentro de uma sessão real do Claude Code no Mac não foi testado.

## Não testável aqui (validar no Mac)
- Encoders VideoToolbox (`hevc/h264/prores_videotoolbox`). Se falharem, o `sa` refaz em software automaticamente.
- whisper.cpp (`whisper-cli` com Metal) e o formato JSON dele (o backend faster-whisper foi o testado).
- Conversão de HEIC (ImageMagick com libheif ou `sips`), voz `say` no autoteste, fontes do macOS.
- Fotos HDR/Dolby Vision reais do iPhone (o tone-mapping foi escrito, mas não exercitado com material HDR).
