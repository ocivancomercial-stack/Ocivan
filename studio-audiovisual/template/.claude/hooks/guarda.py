#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Hook PreToolUse do Studio Audiovisual.

Decisões:
  deny  → gravar/apagar/mover em originais/ ou 01_ENTRADA; editar aprovacao.json à mão;
          comandos catastróficos (rm -rf ~, diskutil erase…).
  ask   → qualquer ação destrutiva fora disso (rm, git reset --hard, sobrescrever…),
          publicação/upload/compartilhamento (curl upload, scp, ferramentas MCP de post/agenda/share),
          `sa aprovar` (a aprovação precisa vir do usuário), edição do registro de licenças,
          download de mídia de terceiros (yt-dlp etc.), sudo.
  (sem saída) → segue o fluxo normal de permissões.
"""
import json
import os
import re
import shlex
import sys

PROTEGIDO_LEITURA = re.compile(r"(^|[/\s'\"])(originais/|01_ENTRADA)")
ORIGINAIS = re.compile(r"(^|/)originais(/|$)")
ENTRADA = re.compile(r"(^|/)01_ENTRADA(/|$)")

DESTRUTIVOS = {"rm", "rmdir", "unlink", "shred", "truncate", "mv", "chmod", "chown", "chflags",
               "dd", "srm", "trash", "xattr"}
ESCRITORES = {"cp", "rsync", "ditto", "ffmpeg", "magick", "convert", "mogrify", "sips", "exiftool",
              "touch", "tee", "install", "ln", "curl", "wget", "unzip", "tar"}
UPLOAD_MCP = re.compile(r"(publish|post_task|schedule|share|upload|send_|social_copy|create_post)", re.I)


def saida(decisao, motivo):
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PreToolUse",
                                             "permissionDecision": decisao,
                                             "permissionDecisionReason": motivo}}, ensure_ascii=False))
    sys.exit(0)


def protegido(caminho):
    c = caminho.replace("\\", "/")
    return bool(ORIGINAIS.search(c) or ENTRADA.search(c))


def segmentos(cmd):
    # separa por ; && || | e quebras de linha (aproximação suficiente para a guarda)
    partes = re.split(r"\|\||&&|;|\||\n", cmd)
    return [p.strip() for p in partes if p.strip()]


def tokens(seg):
    try:
        t = shlex.split(seg, posix=True)
    except ValueError:
        t = seg.split()
    while t and (t[0] in ("sudo", "env", "command", "nohup", "time", "xargs") or re.match(r"^\w+=", t[0])):
        t = t[1:]
    return t


def analisar_bash(cmd):
    c = cmd.strip()
    # catastróficos
    if re.search(r"\brm\s+(-\w*\s+)*-\w*r\w*\s+(-\w+\s+)*(/|~|\$HOME|/Users/?[^/\s]*/?)(\s|$)", c) or \
       re.search(r"\bdiskutil\s+(erase|zero|secureErase|partitionDisk)", c) or \
       re.search(r"\bmkfs\b|:\(\)\s*\{", c):
        saida("deny", "Comando potencialmente catastrófico bloqueado pela guarda do estúdio.")

    pedir = []
    for seg in segmentos(c):
        t = tokens(seg)
        if not t:
            continue
        verbo = os.path.basename(t[0])
        args = t[1:]
        # redirecionamento para pasta protegida
        for m in re.finditer(r"(?:^|[^>&\d])>{1,2}\s*([^\s;|&]+)", seg):
            if protegido(m.group(1)):
                saida("deny", "Bloqueado: redirecionamento grava em originais/ ou 01_ENTRADA (%s)." % m.group(1))
        if verbo in DESTRUTIVOS or (verbo in ("sed", "perl") and any(a.startswith("-i") for a in args)) \
                or (verbo == "find" and ("-delete" in args or "-exec" in args)):
            if any(protegido(a) for a in args):
                saida("deny", "Bloqueado: originais e 01_ENTRADA nunca são alterados, movidos ou apagados. "
                              "Trabalhe sobre cópias em derivados/, proxies/ ou edicao/.")
            if verbo not in ("chmod", "xattr") or any(protegido(a) for a in args):
                pedir.append("ação destrutiva: %s" % seg[:120])
        if verbo in ESCRITORES and args:
            destino = args[-1]
            if verbo == "tee":
                destino = next((a for a in args if not a.startswith("-")), "")
            if verbo in ("curl", "wget"):
                m = re.search(r"(?:-o|--output|-O)\s+(\S+)", seg)
                destino = m.group(1) if m else ""
            if verbo == "ffmpeg" and not destino.startswith("-") and protegido(destino):
                saida("deny", "Bloqueado: o FFmpeg não pode gravar dentro de originais/ ou 01_ENTRADA.")
            if verbo in ("cp", "rsync", "ditto", "ln", "install", "touch", "magick", "convert", "mogrify",
                         "sips", "exiftool", "unzip", "tar") and protegido(destino) and \
                    not (verbo == "cp" and ENTRADA.search(destino) and not ORIGINAIS.search(destino)):
                saida("deny", "Bloqueado: não é permitido gravar em originais/ (use `sa ingerir`).")
            if verbo in ("mogrify", "exiftool") and any(protegido(a) for a in args):
                saida("deny", "Bloqueado: %s altera arquivos no lugar; originais são somente-leitura." % verbo)
        # publicação / upload
        if verbo == "curl" and re.search(r"(\s-T\s|--upload-file|\s-F\s|--form|--data-binary\s+@|-d\s+@|-X\s*(POST|PUT))", " " + seg + " "):
            pedir.append("envio de dados para a internet (curl upload/POST) — publicação exige autorização")
        if verbo in ("scp", "sftp", "ftp", "rclone", "aws", "gsutil", "gcloud", "az") or \
                (verbo == "rsync" and re.search(r"\s[\w.-]+@?[\w.-]+:", seg)):
            pedir.append("transferência para servidor remoto/nuvem: %s" % verbo)
        if verbo in ("yt-dlp", "youtube-dl", "gallery-dl", "instaloader"):
            pedir.append("download de mídia de terceiros — confirme que há licença/autorização de uso")
        if verbo == "git" and args:
            sub = " ".join(args[:3])
            if re.search(r"^(push|reset\s+--hard|clean|checkout\s+--|restore|rebase|branch\s+-D|stash\s+drop)", sub):
                pedir.append("git destrutivo/publicação: git %s" % sub)
        if verbo in ("npm", "pnpm", "yarn") and args[:1] == ["publish"]:
            pedir.append("publicação de pacote")
        if verbo == "gh" and args[:1] and args[0] in ("release", "gist", "repo"):
            pedir.append("publicação no GitHub")
        if verbo in ("sa", "./scripts/sa", "scripts/sa") or t[0].endswith("/scripts/sa"):
            if args[:1] == ["aprovar"]:
                pedir.append("registrar APROVAÇÃO do roteiro/EDL — confirme somente se o usuário aprovou explicitamente")
        if verbo == "brew" and args[:1] and args[0] in ("uninstall", "remove", "rm", "cleanup"):
            pedir.append("remoção de software (brew %s)" % args[0])
        if t[0] == "sudo" or seg.startswith("sudo "):
            pedir.append("comando com sudo")
        if verbo == "osascript" and re.search(r"(delete|empty trash|send|mail)", seg, re.I):
            pedir.append("automação com osascript potencialmente destrutiva/envio")
    if pedir:
        saida("ask", "Guarda do estúdio — requer sua confirmação: " + "; ".join(dict.fromkeys(pedir)))


def main():
    try:
        dados = json.load(sys.stdin)
    except Exception:
        sys.exit(0)
    ferramenta = dados.get("tool_name", "")
    entrada = dados.get("tool_input", {}) or {}

    if ferramenta == "Bash":
        analisar_bash(entrada.get("command", ""))
    elif ferramenta in ("Write", "Edit", "MultiEdit", "NotebookEdit"):
        caminho = entrada.get("file_path") or entrada.get("notebook_path") or ""
        if protegido(caminho):
            saida("deny", "Bloqueado: originais/ e 01_ENTRADA são somente-leitura.")
        if os.path.basename(caminho) == "aprovacao.json":
            saida("deny", "aprovacao.json só pode ser criado por `sa aprovar`, após aprovação explícita do usuário.")
        if os.path.basename(caminho) == "LICENCAS.csv":
            saida("ask", "Alteração no registro de licenças: confirme que a origem e a licença informadas são reais.")
        if "/05_EXPORTS/" in caminho.replace("\\", "/") and os.path.exists(caminho):
            saida("ask", "Sobrescrever arquivo exportado: confirme.")
    elif ferramenta.startswith("mcp__"):
        if UPLOAD_MCP.search(ferramenta.split("__")[-1]):
            saida("ask", "Ferramenta externa de publicação/compartilhamento/upload (%s). "
                         "Nada é publicado sem sua autorização explícita." % ferramenta)
    sys.exit(0)


if __name__ == "__main__":
    main()
