---
name: controle-qualidade
description: Controle de qualidade técnico e editorial dos exports — specs por plataforma, loudness, true peak, decodificação, quadros pretos, silêncios, faststart, cor, legendas e revisão visual por quadros. Use depois de qualquer render, antes de entregar, ou quando o usuário perguntar se um arquivo está pronto.
---

# Controle de qualidade

## Técnico (automático)
`sa render` valida cada arquivo. Para revalidar: `sa validar <arquivos> [--perfil reels] [--projeto p]`. Os relatórios ficam em `<proj>/qc/` ou `logs/qc/`.
Checagens: leitura · resolução · codec · pix_fmt · faststart · fps · duração máxima · cor Rec.709 · áudio presente/48 kHz · decodificação completa sem erros · quadros pretos > 1 s (fora das bordas) · silêncio > 2 s · loudness integrado (±1 LU) · true peak (≤ −1 dBTP).
- **FALHA** → corrija e refaça antes de entregar. **AVISO** → avalie, e corrija ou explique ao usuário.

## Editorial (você precisa olhar)
Para cada versão, extraia quadros e abra as imagens:
```
for t in 0.5 <título> <cada transição> <fim-1>; do ffmpeg -v error -ss $t -i ARQ -frames:v 1 -vf scale=720:-2 <proj>/qc/q_$t.jpg; done
```
Verifique: títulos legíveis e dentro da área segura · legendas sem erro e sem colidir com títulos · cortes sem quadro preto ou piscada · enquadramento 9:16 sem cortar rostos ou textos · cor coerente entre planos · primeiro quadro forte (thumbnail) · cartela final correta.

## Checklist de entrega
- [ ] Master ProRes em `05_EXPORTS/MASTERS` e versões em `4K/`, `YOUTUBE/`, `REELS/`, `TIKTOK/`
- [ ] QC sem FALHA e avisos explicados
- [ ] Legendas revisadas (.srt entregue e/ou queimada)
- [ ] Créditos e licenças listados (LICENCAS.csv)
- [ ] Originais intactos: `sa ingerir` gravou os sha256 em `analise/manifesto.json`. Para conferir: `shasum -a 256 originais/*`
- [ ] **Nada publicado.** Pergunte se o usuário deseja publicar e só publique com autorização explícita.
