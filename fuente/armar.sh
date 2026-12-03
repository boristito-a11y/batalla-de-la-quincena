#!/bin/sh
# Une juego.src.html con la mascota y genera ../index.html (un solo archivo).
cd "$(dirname "$0")"
awk '/<!--MASCOT-->/{exit} {print}' juego.src.html > ../index.html
printf '<script>window.MASCOT="data:image/png;base64,' >> ../index.html
base64 -w0 mascota.png >> ../index.html
printf '";</script>\n' >> ../index.html
awk 'f{print} /<!--MASCOT-->/{f=1}' juego.src.html >> ../index.html
