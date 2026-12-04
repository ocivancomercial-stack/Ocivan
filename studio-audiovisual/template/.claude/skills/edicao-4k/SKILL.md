---
name: edicao-4k
description: Edição e montagem 4K com FFmpeg via `sa montar` — cortes, ritmo, fotos com Ken Burns, transições, velocidade, mistura de vertical/horizontal, HDR do iPhone, proxies e performance no Apple Silicon. Use ao montar, ajustar cortes, trocar transições ou corrigir problemas de timeline.
---

# Edição 4K

## Princípios
- O master é sempre **3840×2160 (ou 2160×3840) ProRes 422 HQ, Rec.709 SDR**, no fps do projeto (`fps_sugerido` da análise; para iPhone em 30 fps, use 30). Nunca misture fps na saída: o `sa` converte tudo para CFR.
- Material abaixo de 4K sofre upscale (lanczos). Avise o usuário e prefira usá-lo em planos curtos.
- HDR (HLG/Dolby Vision do iPhone) é convertido para SDR com tone-mapping (zscale+hable). Confira a pele e os céus no quadro extraído.
- Vertical num master horizontal: `"enquadramento": "conter"` (fundo desfocado) ou `"cobrir"` com `"foco"` (0 = esquerda, 1 = direita) para cortar.

## Fluxo
1. Ajuste `edl.json` → `sa montar <proj> --previa` (960 px, rápido, usa proxies) → extraia quadros e confira.
2. Aprovado → `sa montar <proj>` → `edicao/montagem_master.mov`.
3. Confira os pontos de corte extraindo quadros: `ffmpeg -ss <t> -i edicao/montagem_master.mov -frames:v 1 -vf scale=960:-2 edicao/tmp/q_<t>.jpg` e abra as imagens.

## Transições (use com parcimônia)
- `corte` é o padrão narrativo. `fade` (0,4–0,8 s) é a fusão clássica, para passagem de tempo. `fadeblack` marca mudança de ato. `slideleft/smoothleft` dá energia em redes. `zoomin` serve para impacto pontual.
- `dissolve` no FFmpeg é **granulado** (dissolução por pixels). Para fusão suave use `fade`.
- A transição consome tempo dos dois clipes: o `sa` limita a duração da transição à metade do clipe mais curto.

## Velocidade
`"velocidade": 0.5` = câmera lenta: a duração na timeline vira (saída − entrada) ÷ 0,5. Em material de 30 fps, a câmera lenta repete quadros: prefira clipes gravados em 60/120 fps (o iPhone grava "Câmera lenta" em 120/240 fps). Com velocidade ≠ 1, use `"mudo": true`, salvo quando o áudio esticado fizer sentido.

## Fotos
Derivadas automaticamente (HEIC → JPEG, orientação EXIF aplicada) em `derivados/`. Ken Burns de 3–5 s: `zoom_in` (padrão), `zoom_out`, `pan_esq`, `pan_dir`, `nenhum`. Fotos verticais num master 16:9: use `"enquadramento": "conter"` com `"kenburns": "nenhum"`, ou pan.

## Performance (Apple Silicon)
- Trabalhe com prévias. Master 4K ProRes ≈ 700 Mb/s: 1 min ≈ 5 GB. Verifique o espaço (`df -h ~`).
- VideoToolbox (`h264/hevc/prores_videotoolbox`) é usado automaticamente. Se falhar, o `sa` refaz em software. `SA_HW=0` força software.
- Timelines muito longas (>40 clipes): monte em blocos (EDLs parciais) e junte com um EDL de blocos, cortes secos.
