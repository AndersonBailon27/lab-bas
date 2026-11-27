# crear_usuarios.py - genera usuarios.json con hashes Argon2id (datos ficticios)
import getpass, json, os
from argon2 import PasswordHasher

ph = PasswordHasher()
usuarios = {}
for uid, (nombre, rol) in enumerate([("operador", "operador"),
                                     ("auditor", "auditor"),
                                     ("admin", "admin")], start=1):
    clave = os.environ.get("CLAVE_" + nombre.upper()) or getpass.getpass(f"Clave para {nombre}: ")
    usuarios[nombre] = {"id": uid, "rol": rol, "hash": ph.hash(clave)}

with open("usuarios.json", "w", encoding="utf-8") as fh:
    json.dump(usuarios, fh, indent=2)
os.chmod("usuarios.json", 0o600)
print("usuarios.json creado con hashes Argon2id")
