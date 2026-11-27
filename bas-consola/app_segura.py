# app_segura.py - Consola BAS (VERSION CORREGIDA, SOLO LABORATORIO)
import json, logging, os, uuid
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError, InvalidHashError
from flask import Flask, request, session, jsonify, send_file, abort

BASE = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.realpath(os.path.join(BASE, "publico"))
PRIVADO = os.path.join(BASE, "almacen_privado")        # fuera de /static: no se sirve
PERMITIDAS = {".txt", ".pdf", ".png", ".jpg"}
FIRMAS = {".pdf": b"%PDF", ".png": b"\x89PNG", ".jpg": b"\xff\xd8\xff"}

app = Flask(__name__, static_folder=None)               # sin carpeta estatica publica
app.secret_key = os.environ["BAS_SECRET_KEY"]           # CORRECCION 3: secreto externo
app.config.update(MAX_CONTENT_LENGTH=1 * 1024 * 1024,   # CORRECCION 4: limite 1 MB
                  SESSION_COOKIE_HTTPONLY=True, SESSION_COOKIE_SAMESITE="Strict")

logging.basicConfig(filename=os.path.join(BASE, "app.log"), level=logging.INFO,
                    format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("bas")
ph = PasswordHasher()                                   # Argon2id por defecto

with open(os.path.join(BASE, "usuarios.json"), encoding="utf-8") as fh:
    USUARIOS = json.load(fh)                            # generado con crear_usuarios.py

TERMINALES = {
    101: {"id": 101, "nombre": "ATM-LAB-01", "propietario": 1, "estado": "en linea"},
    102: {"id": 102, "nombre": "ATM-LAB-02", "propietario": 3, "estado": "mantenimiento",
          "config": "clave_mantenimiento=FICTICIA-0000"},
}

@app.post("/login")
def login():
    d = request.get_json(force=True)
    u = USUARIOS.get(d.get("usuario", ""))
    try:
        if u and ph.verify(u["hash"], d.get("clave", "")):
            session.clear()
            session["uid"], session["rol"] = u["id"], u["rol"]
            log.info("LOGIN ok usuario=%s ip=%s", d["usuario"], request.remote_addr)
            return jsonify(ok=True)
    except (VerifyMismatchError, InvalidHashError):
        pass
    log.warning("LOGIN fallido ip=%s", request.remote_addr)
    return jsonify(ok=False), 401

@app.get("/terminales/<int:tid>")
def terminal(tid):
    if "uid" not in session:
        abort(401)
    t = TERMINALES.get(tid)
    # CORRECCION 2: autorizacion por objeto (propietario o admin)
    if not t or (t["propietario"] != session["uid"] and session["rol"] != "admin"):
        log.warning("IDOR bloqueado uid=%s tid=%s ip=%s", session["uid"], tid, request.remote_addr)
        abort(404)                                      # no revela si el objeto existe
    return jsonify(t)

@app.get("/documentos")
def documentos():
    nombre = request.args.get("archivo", "")
    ruta = os.path.realpath(os.path.join(DOCS, nombre))
    # CORRECCION 1: la ruta canonica debe quedar dentro de DOCS
    if os.path.commonpath([ruta, DOCS]) != DOCS or not os.path.isfile(ruta):
        log.warning("RUTA bloqueada solicitado=%s ip=%s", nombre, request.remote_addr)
        abort(403)
    return send_file(ruta, mimetype="text/plain")

@app.post("/subir")
def subir():
    if "uid" not in session:
        abort(401)
    f = request.files.get("archivo")
    ext = os.path.splitext(f.filename if f else "")[1].lower()
    cabecera = f.stream.read(8) if f else b""
    f and f.stream.seek(0)
    if ext not in PERMITIDAS or (ext in FIRMAS and not cabecera.startswith(FIRMAS[ext])):
        log.warning("SUBIDA rechazada nombre=%s uid=%s", f.filename if f else "", session["uid"])
        abort(415)
    nuevo = uuid.uuid4().hex + ext                      # nombre aleatorio
    destino = os.path.join(PRIVADO, nuevo)
    f.save(destino)
    os.chmod(destino, 0o640)                            # sin permiso de ejecucion
    log.info("SUBIDA ok original=%s guardado=%s uid=%s", f.filename, nuevo, session["uid"])
    return jsonify(ok=True, id=nuevo)                   # no se devuelve URL publica

@app.errorhandler(413)
def muy_grande(_):
    log.warning("SUBIDA rechazada por tamano ip=%s", request.remote_addr)
    return jsonify(error="archivo demasiado grande"), 413

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080, debug=False)
