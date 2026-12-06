Name:           kitty-tema
Version:        1.0
Release:        9%{?dist}
Summary:        Diseño completo de Kitty OS: rosa, cristal y kawaii para Fedora KDE
License:        LGPL-2.0-or-later
BuildArch:      noarch
Source0:        kitty-tema.tar

# Lo que el diseño usa en tiempo de ejecución
Requires:       plasma-workspace
Requires:       plasma-login-manager
Requires:       kvantum
Requires:       papirus-icon-theme
Requires:       vernnobile-nunito-fonts
Requires:       aajohan-comfortaa-fonts
Requires:       kdialog
Requires:       openssl
Requires:       polkit
Requires:       plymouth-plugin-script
Requires:       os-prober
Requires:       qt6-qtmultimedia
Requires:       libksysguard
Requires:       konsole
Requires:       fwupd
Requires:       pciutils
Requires:       libnotify
Requires:       mokutil
Requires:       python3
Requires:       libkscreen

%description
Tema completo de Kitty OS: barra superior de cristal, dock, widgets (reloj, medidores,
frase del día, recientes, actualizaciones), fondos animados, Kvantum, colores, iconos,
GRUB, Plymouth, inicio de sesión y bloqueo animados, y PIN de acceso opcional por usuario.
No incluye usuarios, contraseñas ni accesos remotos.

%prep
%setup -q -c

%install
cp -a . %{buildroot}/

%post
# PIN opcional: PAM acepta el PIN del usuario si lo tiene (si no, sigue pidiendo la contraseña)
[ -f /etc/pam.d/plasmalogin ] || cp /usr/lib/pam.d/plasmalogin /etc/pam.d/plasmalogin 2>/dev/null || :
for f in /etc/pam.d/kde /etc/pam.d/plasmalogin; do
  [ -f "$f" ] && ! grep -q kitty-pin-check "$f" && \
    sed -i '0,/^auth/s//auth        sufficient    pam_exec.so quiet expose_authtok \/usr\/libexec\/kitty-pin-check\nauth/' "$f"
done
install -d -m 755 /etc/kitty-pin
# Inicio de sesión animado: se AÑADE nuestra sección [Greeter] al archivo original (no se reemplaza:
# el modo en vivo activa la entrada automática descomentando sus líneas #User= y #Session=)
if [ -f /etc/plasmalogin.conf ] && ! grep -q kitty/login.mp4 /etc/plasmalogin.conf; then
  cp -a /etc/plasmalogin.conf /etc/plasmalogin.conf.antes-de-kitty
  printf '\n' >> /etc/plasmalogin.conf
  cat /usr/share/kitty/plasmalogin.conf >> /etc/plasmalogin.conf
elif [ ! -f /etc/plasmalogin.conf ]; then
  cp /usr/share/kitty/plasmalogin.conf /etc/plasmalogin.conf
fi
plymouth-set-default-theme kitty >/dev/null 2>&1 || :
systemctl enable kitty-primer-arranque.service >/dev/null 2>&1 || :
# Optimización: servicios que no hacen falta en un escritorio (≈125 MB de RAM). Se reactivan con systemctl enable.
systemctl disable abrtd.service abrt-journal-core.service abrt-oops.service abrt-xorg.service abrt-vmcore.service stratisd.service rsyslog.service atd.service >/dev/null 2>&1 || :

%preun
if [ "$1" = 0 ]; then
  sed -i '/kitty-pin-check/d' /etc/pam.d/kde /etc/pam.d/plasmalogin 2>/dev/null || :
  systemctl disable kitty-primer-arranque.service >/dev/null 2>&1 || :
fi

%files
/usr/bin/*
/usr/libexec/*
/usr/lib/kernel/install.d/95-kitty-grub-clases.install
/usr/lib/systemd/system/kitty-primer-arranque.service
/usr/share/plasma/plasmoids/org.kitty.*
/usr/share/plasma/desktoptheme/kitty
/usr/share/plasma/look-and-feel/org.kitty.sakura
/usr/share/plasma/wallpapers/luisbocanegra.smart.video.wallpaper.reborn
/usr/share/plasma/systemsettings/externalmodules/kitty-*.desktop
/usr/share/applications/kitty-*.desktop
/etc/xdg/autostart/kitty-*.desktop
%config(noreplace) /etc/dnf/repos.override.d/80-kitty-steam.repo
/usr/share/polkit-1/actions/org.kitty.pin.policy
/usr/share/Kvantum/KittyCristal
/usr/share/plasma/avatars/kitty-gatita.png
/usr/share/color-schemes/Kitty*.colors
/usr/share/icons/Papirus-Kitty
/usr/share/kitty
/usr/share/wallpapers/kitty
/usr/share/plymouth/themes/kitty
/usr/share/plymouth/themes/kitty-fondo
%config(noreplace) /etc/skel/.config/*

%changelog
* Sun Dec 06 2026 Kitty OS - 1.0-9
- Widgets colocados según el tamaño real de la pantalla (primer inicio y «Restablecer colocación»).

* Sun Dec 06 2026 Kitty OS - 1.0-8
- Usuario nuevo: misma actividad que el diseño (fondo animado y widgets) y sin la bienvenida de Fedora encima del recorrido.

* Sun Dec 06 2026 Kitty OS - 1.0-7
- Login: se añade la sección animada sin reemplazar el archivo (el modo en vivo vuelve a entrar solo).

* Sun Dec 06 2026 Kitty OS - 1.0-6
- Bloqueo: el reloj solo aparece al interactuar (en reposo se ve el vídeo con la luna).

* Sun Dec 06 2026 Kitty OS - 1.0-5
- Página «Escritorio de Kitty» en Ajustes; recorrido enlazado; servicios innecesarios desactivados.

* Sun Dec 06 2026 Kitty OS - 1.0-4
- Juegos: asistente «Drivers de gráficas» (NVIDIA oficial con firma para Secure Boot), aviso si hay NVIDIA, Steam con actualizaciones.

* Sun Dec 06 2026 Kitty OS - 1.0-3
- GRUB: menú dentro del panel de cristal, iconos de 600 px y texto nativo fuera de la pantalla.

* Sun Dec 06 2026 Kitty OS - 1.0-2
- Cristal de widgets: recalcula la zona al moverse (la frase perdía el difuminado al cambiar).
- Fondo navideño estilo Van Gogh y recorrido de bienvenida actualizado.

* Sun Dec 06 2026 Kitty OS - 1.0-1
- Primera versión: diseño de Kitty empaquetado para la ISO.
