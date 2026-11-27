# app_vulnerable.py - Consola BAS (VERSION VULNERABLE, SOLO LABORATORIO)
# Banco Andino del Sur S.A. es ficticio. No conectar a redes reales.
import hashlib, logging, os
from flask import Flask, request, session, jsonify, send_file, abort

BASE = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.join(BASE, "publico")
SUBIDAS = os.path.join(BASE, "static", "subidas")      # FALLA 4: carpeta publica

app = Flask(__name__, static_folder=os.path.join(BASE, "static"))
app.secret_key = "BAS-clave-fija-2026"                   # FALLA 3 (CWE-321): clave fija

logging.basicConfig(filename=os.path.join(BASE, "app.log"), level=logging.INFO,
                    format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("bas")

# FALLA 3: contrasenas en MD5 sin sal (dato ficticio)
USUARIOS = {
    "operador": {"id": 1, "rol": "operador", "pw": hashlib.md5(b"Operador123").hexdigest()},
    "auditor":  {"id": 2, "rol": "auditor",  "pw": hashlib.md5(b"Auditor123").hexdigest()},
    "admin":    {"id": 3, "rol": "admin",    "pw": hashlib.md5(b"Admin123").hexdigest()},
}
TERMINALES = {
    101: {"id": 101, "nombre": "ATM-LAB-01", "propietario": 1, "estado": "en linea"},
    102: {"id": 102, "nombre": "ATM-LAB-02", "propietario": 3, "estado": "mantenimiento",
          "config": "clave_mantenimiento=FICTICIA-0000"},
}

@app.post("/login")
def login():
    d = request.get_json(force=True)
    u = USUARIOS.get(d.get("usuario", ""))
    if u and u["pw"] == hashlib.md5(d.get("clave", "").encode()).hexdigest():
        session["uid"], session["rol"] = u["id"], u["rol"]
        log.info("LOGIN ok usuario=%s ip=%s", d["usuario"], request.remote_addr)
        return jsonify(ok=True)
    log.warning("LOGIN fallido ip=%s", request.remote_addr)
    return jsonify(ok=False), 401

@app.get("/terminales/<int:tid>")
def terminal(tid):
    if "uid" not in session:
        abort(401)
    t = TERMINALES.get(tid)
    if not t:
        abort(404)
    # FALLA 2 (CWE-639 / IDOR): no se verifica propietario ni rol
    log.info("TERMINAL uid=%s tid=%s", session["uid"], tid)
    return jsonify(t)

@app.get("/documentos")
def documentos():
    nombre = request.args.get("archivo", "")
    ruta = os.path.join(DOCS, nombre)  # FALLA 1 (CWE-22): no se normaliza ni se limita
    log.info("DOC solicitado=%s ip=%s", nombre, request.remote_addr)
    if not os.path.isfile(ruta):
        abort(404)
    return send_file(ruta, mimetype="text/plain")

@app.post("/subir")
def subir():
    if "uid" not in session:
        abort(401)
    f = request.files["archivo"]
    # FALLA 4 (CWE-434): cualquier extension, nombre original, carpeta publica
    f.save(os.path.join(SUBIDAS, os.path.basename(f.filename)))
    log.info("SUBIDA nombre=%s uid=%s", f.filename, session["uid"])
    return jsonify(ok=True, url="/static/subidas/" + os.path.basename(f.filename))

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080, debug=False)
