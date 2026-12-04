#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Hook PostToolUse: registra auditoria em logs/historico.jsonl e lembra o QC após renders."""
import datetime
import json
import os
import sys

try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(0)
raiz = os.environ.get("CLAUDE_PROJECT_DIR") or d.get("cwd") or "."
ti = d.get("tool_input", {}) or {}
reg = {"quando": datetime.datetime.now().isoformat(timespec="seconds"), "ferramenta": d.get("tool_name"),
       "comando": ti.get("command"), "arquivo": ti.get("file_path"), "sessao": d.get("session_id")}
try:
    os.makedirs(os.path.join(raiz, "logs"), exist_ok=True)
    with open(os.path.join(raiz, "logs", "historico.jsonl"), "a") as f:
        f.write(json.dumps(reg, ensure_ascii=False) + "\n")
except OSError:
    pass
cmd = ti.get("command") or ""
if d.get("tool_name") == "Bash" and ("sa render" in cmd or "sa montar" in cmd) and "--previa" not in cmd:
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PostToolUse", "additionalContext":
        "Lembrete do estúdio: confira o QC (status OK/AVISO/FALHA), assista a quadros-chave "
        "(extraia frames com ffmpeg e abra as imagens) e relate ao usuário. Não publique nada."}}, ensure_ascii=False))
