---
name: motion-design
description: Motion design com Remotion e FFmpeg — títulos animados, lower thirds, cartelas finais, gráficos e overlays com transparência integrados ao EDL. Use para criar ou ajustar títulos, animações, vinhetas, cartelas, CTAs ou novas composições Remotion.
---

# Motion design

## Duas camadas
1. **Títulos simples (drawtext)** em `titulos[]` do EDL: rápidos e nítidos em 4K, com fade de entrada e saída. Estilos: `centro`, `superior`, `inferior`, `terco_inferior` (com caixa).
2. **Remotion** (React, animação por quadro, com spring/easing): itens `{"remotion": "<Composição>", "inicio", "fim", "props"}` no EDL, renderizados em ProRes 4444 com alfa e sobrepostos na montagem. Sozinho: `sa remotion TituloAnimado out.mov --props '{"titulo":"…"}' --alfa --largura 3840 --altura 2160 --duracao 4`.

## Composições disponíveis (`remotion/src`)
- `TituloAnimado` {titulo, subtitulo, cor, destaque, fundo}
- `LowerThird` {nome, cargo, destaque}: adapta a posição em 9:16
- `CartelaFinal` {linha1, linha2, fundo, destaque}: tela cheia, sem alfa

## Criar composições novas
- Consulte primeiro o **MCP do Remotion** (`remotion` em `.mcp.json`) e as Skills oficiais (plugin `remotion@remotion`, `/remotion:remotion-create`) para seguir as práticas atuais da API.
- Regras: tudo em função de `useCurrentFrame()`/`useVideoConfig()`, sem CSS animations nem `setTimeout`. Escala por `height/2160`. Fundo `transparent` para overlays. Registre a composição em `Root.tsx` com `calculateMetadata` (fps/duração vêm das props `fps` e `duracaoEmFrames`).
- Teste com `cd remotion && npx tsc --noEmit`, depois `sa remotion <Comp> edicao/tmp/teste.mov --alfa --largura 1920 --altura 1080`. Extraia um quadro e abra a imagem.
- Fontes: as do sistema (SF Pro/Helvetica) são seguras. Fontes externas só com licença registrada (`03_ASSETS/fontes` + `LICENCAS.csv`).

## Direção de arte
- No máximo 2 famílias tipográficas e uma cor de destaque. Contraste mínimo de 4.5:1 sobre o fundo (use sombra ou caixa).
- Títulos ficam 2–4 s na tela (tempo de leitura ≈ 3 palavras/s + 1 s). Entram depois do corte (≥ 0,3 s), nunca em cima de uma transição.
- Áreas seguras: 16:9 com margem de 5% (ação) e 10% (texto). Em 9:16, nada nos 250 px do topo e nos 450 px da base (interface das redes).
- Licença do Remotion: gratuita para pessoas físicas e empresas de até 3 funcionários. Avise se o usuário for uma empresa maior.
