# Assets licenciados

Todo arquivo desta pasta (música, efeito sonoro, fonte, logo, LUT, gráfico) **só pode ser usado** se tiver uma linha em `LICENCAS.csv`:

| coluna | exemplo |
|---|---|
| arquivo | `musicas/manha_clara.mp3` (caminho relativo a 03_ASSETS) |
| tipo | musica / sfx / fonte / logo / lut / grafico |
| origem | Artlist, Epidemic Sound, YouTube Audio Library, autoria própria, cliente… |
| licenca | nome da licença ou nº do contrato (ex.: "Artlist Social+ #12345", "CC BY 4.0", "OFL") |
| comprovante | caminho do PDF/print ou URL da licença |
| uso_comercial | sim / nao |
| observacoes | atribuição exigida, território, validade… |

O comando `sa montar` recusa assets sem registro. Licenças CC BY exigem crédito: inclua-o na descrição ou na cartela final.
