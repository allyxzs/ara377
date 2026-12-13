#!/usr/bin/env python3
"""Servidor mínimo do ARA 377: despachante HTTP em Python (só stdlib).

O núcleo matemático é Lean 4 (src/Politopos.lean + src/Main.lean);
este arquivo só recebe a requisição, chama `bin/ara377 pagina|api ...`
e devolve o que o núcleo gerou. Escuta só em 127.0.0.1, porta 3770
(ou a porta passada como argumento).

Rotas:
  GET /                              página-folha de origami (HTML)
  GET /api/resumo                    JSON
  GET /api/platonicos                JSON
  GET /api/familias?d=4              JSON (d em 2..6)
  GET /api/pick?poligono=trapezio    JSON (trapezio|triangulo|pentagono)
  GET /api/ciclico?n=8&d=4           JSON (d=3: n 4..12; d=4: n 5..12)
  GET /api/envoltoria                JSON
  GET /api/dehn                      JSON
Parâmetro inválido → 400; rota desconhecida → 404; método ≠ GET → 405.
"""
import os
import subprocess
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse, parse_qs

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BIN = os.path.join(RAIZ, "bin", "ara377")

ROTAS_SIMPLES = {"resumo", "platonicos", "envoltoria", "dehn"}


def nucleo(*args):
    """Roda o binário Lean e devolve (código de saída, stdout)."""
    r = subprocess.run([BIN, *args], capture_output=True, timeout=120)
    return r.returncode, r.stdout


class Manipulador(BaseHTTPRequestHandler):
    def responde(self, codigo, tipo, corpo):
        if isinstance(corpo, str):
            corpo = corpo.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(corpo)))
        self.end_headers()
        self.wfile.write(corpo)

    def erro(self, codigo, mensagem):
        corpo = ('{"erro":"%s"}\n' % mensagem).encode("utf-8")
        self.responde(codigo, "application/json; charset=utf-8", corpo)

    def do_GET(self):
        url = urlparse(self.path)
        caminho = url.path
        params = parse_qs(url.query)
        if caminho == "/":
            codigo, corpo = nucleo("pagina")
            if codigo == 0:
                self.responde(200, "text/html; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo Lean")
            return
        if caminho.startswith("/api/"):
            nome = caminho[len("/api/"):]
            if nome in ROTAS_SIMPLES:
                codigo, corpo = nucleo("api", nome)
            elif nome == "familias":
                codigo, corpo = nucleo("api", "familias",
                                       params.get("d", [""])[0])
            elif nome == "pick":
                codigo, corpo = nucleo("api", "pick",
                                       params.get("poligono", [""])[0])
            elif nome == "ciclico":
                codigo, corpo = nucleo("api", "ciclico",
                                       params.get("n", [""])[0],
                                       params.get("d", [""])[0])
            else:
                self.erro(404, "rota desconhecida")
                return
            if codigo == 0:
                self.responde(200, "application/json; charset=utf-8", corpo)
            elif codigo == 2:
                self.responde(400, "application/json; charset=utf-8", corpo)
            elif codigo == 3:
                self.responde(404, "application/json; charset=utf-8", corpo)
            else:
                self.erro(500, "falha no núcleo Lean")
            return
        self.erro(404, "rota desconhecida")

    def metodo_nao_permitido(self):
        self.erro(405, "método não permitido; use GET")

    do_POST = metodo_nao_permitido
    do_PUT = metodo_nao_permitido
    do_DELETE = metodo_nao_permitido
    do_PATCH = metodo_nao_permitido

    def log_message(self, formato, *args):
        sys.stderr.write("%s - %s\n" % (self.address_string(),
                                        formato % args))


def main():
    porta = int(sys.argv[1]) if len(sys.argv) > 1 else 3770
    servidor = HTTPServer(("127.0.0.1", porta), Manipulador)
    print("ARA 377 em http://127.0.0.1:%d/ (só localhost)" % porta,
          flush=True)
    try:
        servidor.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
