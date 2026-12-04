---
name: audio
description: Pós-produção de áudio — limpeza de ruído, voz, trilha licenciada com ducking, crossfades, loudness (LUFS/true peak) por plataforma. Use para tratar áudio de vídeos, escolher volumes, mixar trilha e voz ou corrigir loudness reprovado no QC.
---

# Áudio

## Medir antes de mexer
- `sa analisar <proj> --loudness` (LUFS e true peak de cada vídeo). `sa validar arquivo` mostra loudness, picos e silêncios.
- Ouvir não é possível aqui: baseie-se nas medições, no tipo de material (fala, ambiente, vento) e na transcrição. Diga isso ao usuário quando fizer escolhas subjetivas.

## Ferramentas
- `sa audio in out --limpar` → passa-altas de 80 Hz + redução de ruído FFT (moderada, para não "metalizar" a voz).
- `--voz` → corta o barro em 250 Hz, dá presença em 3,5 kHz e aplica compressão 3:1.
- `--normalizar -14` (redes/YouTube), `-16` (podcast), `-23` (broadcast EBU R128), com `--true-peak -1`. Normalização em duas passadas (loudnorm linear).
- `--musica 03_ASSETS/musicas/x.mp3 --volume-musica 0.25` com ducking automático (sidechain) sob a fala.
- No EDL: `volume`/`mudo` por clipe, `audio.musica`, `volume_musica` (0,2–0,35 sob fala; 0,6–0,9 em montagens só musicais com `volume_original` 0–0,3), `ducking`.

## Regras
- Trilha **somente** de `03_ASSETS/musicas` com licença em `LICENCAS.csv` (o `sa` recusa sem isso). Créditos CC BY vão na entrega.
- O master guarda o mix sem normalização agressiva (PCM 24-bit). Cada perfil de redes recebe −14 LUFS / −1 dBTP no render.
- Transições de vídeo já fazem crossfade de áudio (acrossfade). Cortes secos em fala: prefira cortar em pausas (use os tempos das palavras na transcrição).
- Corte musical: alinhe as mudanças de plano aos tempos fortes quando a trilha for rítmica. Se precisar, meça o BPM e calcule os tempos dos cortes.
- QC de áudio: loudness dentro de ±1 LU do alvo, true peak ≤ −1 dBTP, nenhum silêncio indesejado > 2 s e taxa de 48 kHz.
