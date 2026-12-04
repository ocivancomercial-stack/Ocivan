---
name: cor
description: Correção e gradação de cor — Rec.709, HDR→SDR do iPhone, equilíbrio entre câmeras, ajustes de contraste/saturação/gama, LUTs licenciadas e vinheta. Use ao avaliar ou ajustar a cor, combinar câmeras diferentes ou aplicar um look.
---

# Cor

## Pipeline
1. **Normalização técnica** (automática): HDR HLG/PQ → SDR Rec.709 com tone-mapping. Saídas marcadas como bt709 (primárias, transferência e matriz).
2. **Correção** (bloco `cor.eq` do EDL, aplicado à montagem): `contraste` 0,95–1,10, `saturacao` 0,9–1,2, `brilho` −0,05–0,05, `gama` 0,9–1,1. Mudanças sutis: valores fora disso costumam estourar ou empastar.
3. **Look** (`cor.lut`): LUT `.cube` em `03_ASSETS/luts`, registrada em `LICENCAS.csv`. LUTs de câmera (Log→709) não se aplicam a material de iPhone em SDR.
4. **Vinheta** (`cor.vinheta: true`): leve, para dar foco.

## Avaliar sem monitor de referência
- Extraia quadros representativos (rosto, céu, sombras) do master: `ffmpeg -ss T -i edicao/montagem_master.mov -frames:v 1 -vf scale=1280:-2 edicao/tmp/cor_T.jpg` e abra.
- Medições objetivas: `ffmpeg -ss T -i master.mov -frames:v 1 -vf signalstats,metadata=print -f null -` (YAVG, YMIN/YMAX, SATAVG). Pele saudável fica perto da linha de tons de pele no vectorscope: `-vf vectorscope=mode=color3,scale=512:512`.
- Compare câmeras lado a lado (`hstack`) antes de decidir. Se uma câmera destoa, trate-a antes da montagem: gere um derivado corrigido em `derivados/` com `ffmpeg -vf eq=…` e aponte o EDL para ele (nunca altere o original).
- Seja transparente: a cor foi avaliada por quadros extraídos, não num monitor calibrado. Recomende ao usuário uma revisão visual no Mac (tela XDR em modo de referência, se houver).
