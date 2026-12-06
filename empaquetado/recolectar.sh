#!/bin/bash
# Reúne en ~/kitty-os/kitty-tema/ (árbol con rutas del SISTEMA) todo el diseño de Kitty, para
# empaquetarlo como RPM «kitty-tema». Se ejecuta EN KITTY con sudo disponible. Reproducible: borra
# y vuelve a crear el árbol. Nada personal: sin usuario, PIN, sudo, Tailscale ni SSH.
set -euo pipefail
U="${1:?uso: recolectar.sh /home/USUARIO   (el usuario cuyo escritorio ya tiene el diseño)}"
R=$HOME/kitty-os/kitty-tema
rm -rf "$R"; mkdir -p "$R"
cp_arbol() { mkdir -p "$R/$2"; cp -a "$1" "$R/$2/"; }

# --- Plasma: widgets, estilo, aspecto, fondo animado ---
for p in "$U"/.local/share/plasma/plasmoids/org.kitty.*; do cp_arbol "$p" usr/share/plasma/plasmoids; done
cp_arbol "$U/.local/share/plasma/desktoptheme/kitty" usr/share/plasma/desktoptheme
cp_arbol "$U/.local/share/plasma/look-and-feel/org.kitty.sakura" usr/share/plasma/look-and-feel
cp_arbol /usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn usr/share/plasma/wallpapers

# --- Ventanas: Kvantum, colores, iconos ---
cp_arbol "$U/.config/Kvantum/KittyCristal" usr/share/Kvantum
mkdir -p "$R/usr/share/color-schemes"; cp "$U"/.local/share/color-schemes/Kitty*.colors "$R/usr/share/color-schemes/"
cp_arbol "$U/.local/share/icons/Papirus-Kitty" usr/share/icons   # enlaces a /usr/share/icons/Papirus (Requires)
mkdir -p "$R/usr/share/kitty"; cp "$U/.local/share/icons/vacio.png" "$U/.local/share/icons/kitty-menu.png" "$R/usr/share/kitty/"

# --- Fondos (login, bloqueo, escritorio animados) ---
cp_arbol /usr/share/wallpapers/kitty usr/share/wallpapers
mkdir -p "$R/usr/share/wallpapers/kitty/escritorio"
cp "$U/Imágenes/Fondos de Kitty/"*.mp4 "$R/usr/share/wallpapers/kitty/escritorio/"
cp "$U/Imágenes/Fondos/fondo-atardecer-rosa.jpg" "$R/usr/share/wallpapers/kitty/escritorio/rio-sakura.jpg"

# --- Arranque: Plymouth y GRUB (GRUB se copia a /boot en el primer arranque) ---
cp_arbol /usr/share/plymouth/themes/kitty usr/share/plymouth/themes
cp_arbol /usr/share/plymouth/themes/kitty-fondo usr/share/plymouth/themes
mkdir -p "$R/usr/share/kitty/grub"; sudo cp -a /boot/grub2/themes/kitty "$R/usr/share/kitty/grub/"
sudo chown -R "$(id -u):$(id -g)" "$R/usr/share/kitty/grub"
cp "$R/usr/share/kitty/grub/kitty/icons/settings.png" "$R/usr/share/kitty/grub/kitty/icons/efi.png"

# --- Scripts del sistema ---
mkdir -p "$R/usr/bin"
for s in kitty-actualizar kitty-actualizaciones-revisar; do install -m755 "/usr/local/bin/$s" "$R/usr/bin/$s"; done
install -m755 /usr/local/sbin/kitty-grub-clases "$R/usr/bin/kitty-grub-clases"

# --- Configuración por defecto de usuarios nuevos (/etc/skel) ---
S="$R/etc/skel/.config"; mkdir -p "$S/Kvantum"
for f in kdeglobals kwinrc kwinrulesrc plasmarc plasmashellrc kscreenlockerrc ksplashrc powerdevilrc dolphinrc kcminputrc plasma-org.kde.plasma.desktop-appletsrc; do
  cp "$U/.config/$f" "$S/$f"
done
cp "$U/.config/Kvantum/kvantum.kvconfig" "$S/Kvantum/"
# El escritorio (fondo y widgets) va atado al id de la actividad: el usuario nuevo debe tener la MISMA,
# si no Plasma le crea un escritorio por defecto (fondo de Fedora, sin widgets).
act=$(grep -m1 -oE "^[0-9a-f-]{36}" "$U/.config/kactivitymanagerdrc")
printf '[activities]\n%s=Kitty\n\n[main]\ncurrentActivity=%s\n' "$act" "$act" > "$S/kactivitymanagerdrc"
grep -q "activityId=$act" "$U/.config/plasma-org.kde.plasma.desktop-appletsrc" || { echo "ERROR: la actividad $act no es la del escritorio"; exit 1; }
# la bienvenida de Fedora no se abre encima del recorrido de Kitty
cp "$U/.config/plasma-welcomerc" "$S/plasma-welcomerc"
# rutas personales -> rutas del sistema
sed -i \
  -e "s#file://$U/Imágenes/Fondos/fondo-animado-v3-bucle-1080p-nitido.mp4#file:///usr/share/wallpapers/kitty/escritorio/rio-sakura.mp4#g" \
  -e "s#file://$U/Imágenes/Fondos\( de Kitty\)\?/\([^\"/]*\.mp4\)#file:///usr/share/wallpapers/kitty/escritorio/\2#g" \
  -e "s#file://$U/Imágenes/Fondos/fondo-atardecer-rosa.jpg#file:///usr/share/wallpapers/kitty/escritorio/rio-sakura.jpg#g" \
  -e "s#$U/.local/share/icons/vacio.png#/usr/share/kitty/vacio.png#g" \
  "$S/plasma-org.kde.plasma.desktop-appletsrc"
# dock por defecto de la ISO: solo apps que vienen en la ISO (las de Kitty incluyen Chrome, Claude, ArtCraft…)
sed -i 's#^launchers=.*#launchers=applications:org.kde.dolphin.desktop,applications:org.mozilla.firefox.desktop,applications:steam.desktop,applications:org.kde.krita.desktop,applications:org.kde.elisa.desktop,applications:org.kde.haruna.desktop,applications:org.kde.discover.desktop,applications:systemsettings.desktop#' \
  "$S/plasma-org.kde.plasma.desktop-appletsrc"
# sin rastro de estado personal en la copia
sed -i -e '/^LastVideoPosition=/d' "$S/plasma-org.kde.plasma.desktop-appletsrc"
for f in "$S"/*; do [ -f "$f" ] && sed -i "/^\[\$Version\]/,+1d" "$f" || true; done

# --- Archivos propios de la distro (PIN genérico, primer arranque, hook de kernel) ---
cp -a "$HOME/kitty-os/extra/." "$R/"
# en el paquete los scripts van en /usr/bin y /usr/libexec, no en /usr/local
grep -rIl "/usr/local/" "$R/usr/share/plasma" "$R/usr/bin" "$R/usr/libexec" 2>/dev/null \
  | xargs -r sed -i -e "s#/usr/local/bin/#/usr/bin/#g" -e "s#/usr/local/sbin/#/usr/bin/#g" -e "s#/usr/local/libexec/#/usr/libexec/#g"

# --- Comprobaciones: ninguna ruta personal del usuario de origen en el árbol ---
if grep -rIl "/usr/local/" "$R" 2>/dev/null; then echo "ERROR: quedan rutas /usr/local (arriba)"; exit 1; fi
if grep -rIl "$U" "$R" 2>/dev/null | grep -v "Papirus-Kitty"; then
  echo "ERROR: quedan rutas o nombres personales (arriba)"; exit 1
fi
for v in $(grep -rhoI "file:///usr/share/[^\",]*" "$S" | sed 's#file://##' | sort -u); do
  [ -e "$R$v" ] || { echo "ERROR: la configuración apunta a $v y no está en el paquete"; exit 1; }
done
du -sh "$R"; echo "ok: $R"
