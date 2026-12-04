---
name: direcao-criativa
description: Direção criativa de vídeos a partir de fotos e vídeos do usuário — análise do material, briefing, conceito, roteiro (roteiro.md), storyboard (edl.json + sa storyboard) e pedido de aprovação. Use sempre que o usuário entregar materiais novos, pedir um vídeo, um roteiro, um storyboard ou uma ideia de edição.
---

# Direção criativa

## 1. Entender o material (antes de qualquer ideia)
- `sa ingerir <proj>` → `sa analisar <proj> --loudness` → `sa proxy <proj>` → `sa cenas <proj>`.
- Leia `analise/relatorio.md`. **Abra as folhas de contato e os quadros de cena** com a ferramenta Read: as decisões criativas precisam se basear no que você viu.
- Monte um inventário mental, e escreva-o no topo do `roteiro.md`: para cada arquivo, o que mostra, a qualidade (foco, exposição, estabilidade, áudio), os melhores trechos (entrada/saída em segundos), a orientação e se é aproveitável.
- Fala/entrevista: transcreva (`sa legendar <video>`) e escolha as frases fortes pelo texto.

## 2. Briefing mínimo
Objetivo · público · plataforma principal · duração alvo · tom (emocionante, institucional, energético, minimalista…) · trilha licenciada disponível · textos obrigatórios (nomes, datas, logo, CTA) · prazo. Pergunte só o que faltar, numa única mensagem.

## 3. Conceito e estrutura
- Uma frase de conceito ("do silêncio da manhã à festa: o dia em 60 segundos").
- Estrutura em 3 atos com tempos: **gancho (0–3 s)**, desenvolvimento, clímax e encerramento (cartela/CTA).
- Ritmo: planos de 1,5–3 s em trechos energéticos, de 3–6 s em momentos contemplativos. Corte no movimento, varie escalas (geral → médio → detalhe), evite dois planos quase iguais em sequência e use fotos como respiro (Ken Burns de 3–5 s).
- Redes sociais: o gancho precisa funcionar sem som. Ponha o melhor plano primeiro e pense o 9:16 desde o início (assunto no centro, texto fora das áreas da interface).

## 4. Entregáveis para aprovação
1. `roteiro.md`: conceito, inventário, estrutura com tempos, lista de planos (fonte, trecho, por quê), títulos, trilha (arquivo licenciado ou "sem trilha"), plano das versões sociais.
2. `edl.json` que reproduz exatamente o roteiro (veja o CLAUDE.md e `scripts/exemplos/edl_exemplo.json`).
3. `sa storyboard <proj>`, e opcionalmente `sa montar <proj> --previa`.
4. Mostre o storyboard (abra `storyboard/storyboard.jpg`), resuma o roteiro em até 10 linhas e pergunte:
   **"Aprova o roteiro e o storyboard para eu executar a edição final? Se quiser, indique ajustes."**
5. Só depois de um "sim" explícito: `sa aprovar <proj> --obs "<o que foi aprovado>"`. O hook vai pedir a confirmação do usuário. Qualquer mudança posterior no roteiro ou no EDL exige nova aprovação.

## Nunca
- Inventar conteúdo que não existe no material, ou usar música ou imagens de terceiros sem licença registrada.
- Pular a aprovação, mesmo que o usuário tenha aprovado um projeto anterior.
