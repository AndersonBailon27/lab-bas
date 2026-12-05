#!/usr/bin/env python3
# dispensador.py - Dispensador de billetes SIMULADO del cajero (ATM) del laboratorio BAS.
#
# IMPORTANTE: NO dispensa dinero real. Es un servicio didactico que REPRESENTA el
# dispensador del cajero para poder demostrarlo en red (un puerto a la escucha).
# En un cajero real el dispensador NO se controla por un puerto TCP: se maneja con el
# estandar CEN/XFS, que es una API local de hardware. Aqui lo simulamos con un puerto
# para fines academicos (ver y probar "el puerto del dispensador").
#
# Escucha en TCP 9999 (10.10.30.10:9999) y a cada peticion responde con un billete
# "entregado" ficticio. Registra cada peticion con fecha e IP de origen.

import socketserver
import datetime

PUERTO = 9999  # puerto del dispensador simulado del laboratorio

class Dispensador(socketserver.StreamRequestHandler):
    def handle(self):
        pedido = self.rfile.readline().strip().decode(errors="ignore")
        ahora = datetime.datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        print(f"{ahora} | peticion de {self.client_address[0]}: {pedido!r}")
        self.wfile.write(b"ATM-BAS | dispensador simulado | billete entregado (FICTICIO)\n")

class Servidor(socketserver.ThreadingTCPServer):
    allow_reuse_address = True

if __name__ == "__main__":
    print(f"Dispensador ATM (SIMULADO) escuchando en el puerto {PUERTO}")
    with Servidor(("0.0.0.0", PUERTO), Dispensador) as s:
        s.serve_forever()
