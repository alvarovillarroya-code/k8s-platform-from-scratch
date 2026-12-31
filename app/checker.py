import time
import urllib.request

import db


def comprobar(url):
    inicio = time.monotonic()
    try:
        respuesta = urllib.request.urlopen(url, timeout=10)
        funciona = True
        detalle = f"HTTP {respuesta.status}"
    except Exception as error:
        funciona = False
        detalle = str(error)
    ms = round((time.monotonic() - inicio) * 1000)
    return funciona, detalle, ms


with db.conectar() as conn:
    sitios = conn.execute("SELECT id, url FROM sites").fetchall()

for site_id, url in sitios:
    funciona, detalle, ms = comprobar(url)
    estado = "OK" if funciona else "CAIDA"
    print(estado, url, detalle, ms, "ms")

    with db.conectar() as conn:
        conn.execute(
            "INSERT INTO checks (site_id, is_up, detail, ms) VALUES (%s, %s, %s, %s)",
            (site_id, funciona, detalle, ms),
        )