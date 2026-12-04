---
name: legendas
description: Transcrição com Whisper (whisper.cpp com Metal no Mac), revisão e formatação de legendas SRT, estilos horizontal e vertical, legenda queimada ou arquivo separado. Use para legendar vídeos, gerar transcrições, traduzir legendas ou corrigir textos e tempos de legendas.
---

# Legendas

## Gerar
- `sa legendar <video|projeto> --idioma pt [--estilo horizontal|vertical]` → `.srt` em `<proj>/legendas/` e cópia em `04_LEGENDAS/`.
- Backend: whisper.cpp (`whisper-cli`, aceleração Metal/Core ML) com modelo em `03_ASSETS/modelos-whisper/` (padrão `large-v3-turbo`). Alternativa: faster-whisper. `SA_WHISPER=cpp|faster|openai` força um backend.
- Agrupamento: horizontal até 42 caracteres × 2 linhas, vertical até 26 × 2, blocos ≤ 6 s, quebra em pontuação.

## Revisar (obrigatório antes de queimar)
1. Leia o `.srt` inteiro. Corrija nomes próprios (confirme a grafia com o usuário), termos técnicos, pontuação, números e palavras alucinadas em trechos de música ou silêncio (o Whisper às vezes "inventa" frases no fim).
2. Ajuste quebras: não separe artigo e substantivo nem nome e sobrenome entre linhas.
3. Tempos: mínimo de 1 s por bloco, máximo de ~17 caracteres/s, sem sobreposição. Salve como novo arquivo (`*_revisado.srt`). Nunca sobrescreva a transcrição original.

## Entregar
- Queimada: `sa legendar <video> --srt <revisado.srt> --queimar <saida.mp4|.mov> --estilo vertical`, ou no render: `sa render <proj> --legenda-vertical <srt> [--legenda <srt>]`.
- Separada (YouTube): entregue o `.srt` junto do vídeo. É melhor para acessibilidade e SEO.
- Estilos: branco, contorno preto, base centralizada. No vertical, a margem inferior fica acima da interface (MarginV 70). Legendas e títulos não podem se sobrepor: mova o título ou o horário.
- Tradução: traduza o `.srt` revisado mantendo os tempos, salve como `*_en.srt`, e informe que é uma tradução automática revisada pelo Claude.
