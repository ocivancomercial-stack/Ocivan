#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Hook SessionStart: injeta no contexto o estado do estúdio e das dependências."""
import os
import subprocess
import sys

raiz = os.environ.get("CLAUDE_PROJECT_DIR") or os.getcwd()
sa = os.path.join(raiz, "scripts", "sa")
print("## Estado do Studio Audiovisual (%s)" % raiz)
for args in (["verificar", "--curto"], ["status"]):
    try:
        r = subprocess.run([sys.executable, sa] + args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                           universal_newlines=True, timeout=60)
        print(r.stdout.strip())
    except Exception as e:  # noqa
        print("(não foi possível rodar sa %s: %s)" % (args[0], e))
print("Fluxo obrigatório: analisar → roteiro + storyboard → APROVAÇÃO do usuário → montagem → master → redes → QC. "
      "Nunca altere originais, nunca publique, só use assets licenciados.")
