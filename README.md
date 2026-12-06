<div align="center">

# 🌸 kitty-OS
### by Runikka

**Un Linux rosa, de cristal y kawaii, listo para usar.**
Basado en Fedora 45 KDE Plasma, con todo el diseño ya hecho: escritorio animado, dock, widgets, inicio de sesión, arranque y juegos.

![Escritorio de kitty-OS](capturas/01-escritorio.png)

</div>

---

## ✨ Qué trae

| | |
|---|---|
| 🖼 **Fondos animados** | Cuatro escenas en bucle: río con cerezos, invernadero-café, muelle con noria y Navidad al estilo Van Gogh. Se pausan solos con batería baja o ventanas a pantalla completa. |
| 🪟 **Cristal de verdad** | Barra superior flotante de cristal rosa con desenfoque real, ventanas translúcidas color ciruela con letras blancas (Kvantum) y carpetas rosas. |
| 🧁 **Widgets kawaii** | Reloj grande, medidores en tiempo real (CPU, RAM, disco y gráfica), archivos recientes, actualizaciones del sistema y una frase nueva cada día con botón para copiarla. |
| 🚀 **Dock** | Sin contenedor, solo iconos con ampliación al pasar el ratón, rebote al abrir y efecto lámpara mágica al minimizar. |
| 🌙 **Arranque completo** | Menú de GRUB con iconos propios, Plymouth con una flor animada, inicio de sesión y pantalla de bloqueo con vídeo. |
| 🔢 **PIN opcional** | Entra con un PIN de 4 números además de tu contraseña. Se crea, cambia o quita en *Ajustes → PIN de acceso*. |
| 🎮 **Juegos** | Steam, drivers de 32 bits, GameMode y MangoHUD. Intel y AMD funcionan solas; para NVIDIA hay un asistente que instala el driver oficial (también con Secure Boot). |
| 🧭 **Recorrido de bienvenida** | Al primer inicio te enseña dónde está cada cosa (se puede desactivar). |
| ⚙️ **Todo configurable** | *Ajustes → Escritorio de Kitty* para mostrar u ocultar cada widget; colores, iconos y estilo en *Ajustes → Colores y temas*. |

<div align="center">

| Ventanas de cristal | Menú de inicio |
|---|---|
| ![Ventanas](capturas/02-ventanas.png) | ![Menú](capturas/03-menu.png) |
| **Escritorio de Kitty (Ajustes)** | **Recorrido de bienvenida** |
| ![Ajustes](capturas/04-ajustes.png) | ![Recorrido](capturas/05-recorrido.png) |

</div>

---

## 💾 Descargar e instalar

> **Nunca has instalado un sistema desde una ISO?** No pasa nada: sigue estos pasos tal cual. Tardarás unos 30 minutos.

### Lo que necesitas
- Una **memoria USB de 8 GB o más** (se borrará todo lo que tenga).
- Un PC de 64 bits con **4 GB de RAM** o más (recomendado 8 GB) y **40 GB libres** de disco.
- Haber **copiado tus archivos importantes** a otro sitio, por si acaso.

### 1. Descarga la ISO
Descárgala desde la sección **[Releases](../../releases)** de este repositorio (`kitty-OS-*.iso`, unos 4 GB).

GitHub solo permite archivos de hasta 2 GB, así que la ISO viene **en partes** (`kitty-OS-*.iso.parte-aa`, `-ab`, `-ac`…). Descarga **todas** en la misma carpeta y únelas:

- **Windows** (abre *Símbolo del sistema* en esa carpeta):
  ```bat
  copy /b kitty-OS-45.iso.parte-aa + kitty-OS-45.iso.parte-ab + kitty-OS-45.iso.parte-ac kitty-OS-45.iso
  ```
- **Linux / macOS**:
  ```bash
  cat kitty-OS-45.iso.parte-* > kitty-OS-45.iso
  ```
- **Comprueba** que quedó perfecta comparando con el archivo `kitty-OS-45.iso.sha256`:
  `certutil -hashfile kitty-OS-45.iso SHA256` (Windows) o `sha256sum -c kitty-OS-45.iso.sha256` (Linux).

### 2. Graba la ISO en la USB
Elige el programa según tu sistema actual:

- **Windows / macOS / Linux (lo más fácil): [Fedora Media Writer](https://fedoraproject.org/workstation/download)**
  1. Ábrelo y elige **«Seleccionar archivo .iso»**.
  2. Escoge `kitty-OS-*.iso` y tu USB.
  3. Pulsa **«Escribir»** y espera a que termine.
- **Windows: [Rufus](https://rufus.ie)** → elige la USB, pulsa **SELECCIONAR** y la ISO, deja lo demás como está y pulsa **EMPEZAR** (si pregunta, elige *Modo imagen DD*).
- **Linux, por terminal** (cambia `/dev/sdX` por tu USB; compruébalo antes con `lsblk`, porque se borra entera):
  ```bash
  sudo dd if=kitty-OS-*.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

### 3. Arranca desde la USB
1. Con la USB puesta, **reinicia** el PC.
2. Nada más encender, pulsa repetidamente la tecla del **menú de arranque**: suele ser `F12`, `F11`, `F10`, `F9`, `Esc` o `F8` (en Lenovo también la tecla **Novo** o `F12`).
3. Elige tu USB (a veces aparece como *UEFI: nombre de la USB*).
4. En el menú negro de arranque elige **«Start Fedora»** (la primera opción). *«Test this media & start Fedora»* también vale: primero comprueba la USB y tarda un poco más.

> 💡 **Secure Boot puede quedarse activado**: kitty-OS arranca con él, igual que Fedora.

### 4. Pruébalo e instálalo
1. Se abrirá kitty-OS en **modo prueba** (no toca tu disco). Míralo con calma.
2. Cuando te guste, abre **«Instalar en el disco duro»** (en el escritorio o en el menú).
3. Elige idioma y teclado.
4. En **Destino de la instalación**:
   - **Solo kitty-OS**: elige el disco y *«Usar todo el disco»* (borra lo que tenga).
   - **Junto a Windows**: libera espacio antes desde Windows (*Administración de discos → Reducir volumen*) y elige *«Usar el espacio libre»*. Al encender podrás elegir Windows o kitty-OS en el menú.
5. Crea **tu usuario y contraseña** y pulsa **Instalar**.
6. Al terminar, **reinicia** y quita la USB.

### 5. Primer inicio
- El **recorrido de bienvenida** te enseña el escritorio. Puedes marcar *«No volver a mostrar»*.
- **PIN**: *Ajustes → PIN de acceso*.
- **Gráfica NVIDIA**: abre *«Drivers de gráficas»* en el menú.
- **Actualizar**: botón *«✨ Actualizar ahora»* en el escritorio (sistema, apps y firmware de una vez).

---

## 💡 Bueno saber

- **Modo prueba (en vivo)**: entra solo; se abren la bienvenida de Fedora (para instalar) y el recorrido de kitty-OS. El sistema instalado solo muestra el recorrido.
- **Pantallas distintas de 1920×1080**: en el primer inicio los widgets se colocan solos según el tamaño de tu pantalla; si los mueves y quieres volver al orden original, *Escritorio de Kitty → Restablecer colocación*.
- **Gráficas**: Intel y AMD funcionan sin hacer nada. NVIDIA funciona con el driver libre; para el oficial abre *Drivers de gráficas* (con Secure Boot te pedirá registrar una llave al reiniciar, con pasos en pantalla). En AMD, los vídeos H.264 se decodifican por CPU hasta que RPM Fusion actualice su driver de vídeo.
- **No incluye** apps que no se pueden redistribuir (Chrome, Spotify, etc.): instálalas desde *Discover*.
- **Idioma**: el modo prueba arranca en inglés; el instalador te deja elegir español u otro idioma.

---

## 🛠 Construir la ISO tú mismo

Necesitas Fedora 45 (x86_64), unos 30 GB libres y `kiwi-cli`, `rpm-build` y `createrepo_c`.

```bash
# 1) paquete con todo el diseño
cd empaquetado
tar -C ../tema -cf ~/rpmbuild/SOURCES/kitty-tema.tar .
rpmbuild -bb kitty-tema.spec
mkdir -p /var/tmp/kitty-os-repo && cp ~/rpmbuild/RPMS/noarch/kitty-tema-*.rpm /var/tmp/kitty-os-repo/
createrepo_c /var/tmp/kitty-os-repo

# 2) descripciones oficiales de Fedora + el perfil de kitty-OS
git clone -b f45 https://forge.fedoraproject.org/releng/fedora-kiwi-descriptions.git
cp ../kiwi/kitty.xml fedora-kiwi-descriptions/teams/
#    añade <include from="this://./teams/kitty.xml"/> en Fedora.kiwi (tras teams/kde.xml)
#    y ajusta la ruta del repositorio local en kitty.xml

# 3) construir
cd fedora-kiwi-descriptions
sudo ./kiwi-build --kiwi-file=Fedora.kiwi --image-type=iso \
     --image-profile=Kitty-KDE-Live --output-dir=/var/tmp/kitty-iso
```

| Carpeta | Contenido |
|---|---|
| `tema/` | Todo lo que instala el paquete `kitty-tema`, con las rutas del sistema (`/usr/share/…`, `/etc/skel`, scripts). |
| `empaquetado/` | `kitty-tema.spec` (RPM) y `recolectar.sh`, que reúne el diseño desde un equipo ya personalizado. |
| `kiwi/` | Perfil `Kitty-KDE-Live` para las descripciones KIWI de Fedora. |

---

## 💖 Gracias

Si kitty-OS te gusta o te sirvió:

- ⭐ **Dale una estrella** a este repositorio: es la mejor forma de decir gracias y ayuda a que más gente lo encuentre.
- 🗣 **Compártelo** con quien quiera un Linux bonito.
- 🐞 **Cuéntanos fallos o ideas** en [Issues](../../issues).
- ☕ **Donaciones**: pronto habrá un enlace aquí para invitar un cafecito al autor.

---

## 📜 Licencia y derechos de autor

**kitty-OS © 2026 Runikka.** Diseño, widgets, temas, scripts y fondos originales de kitty-OS.

Se publica bajo la licencia **GNU GPL versión 3 o posterior** (ver [LICENSE](LICENSE)): puedes usarlo, estudiarlo, modificarlo y compartirlo, siempre que mantengas este aviso de autoría y compartas tus cambios con la misma licencia.

kitty-OS se apoya en software libre de terceros, cada uno con su licencia: Fedora Linux y KDE Plasma, el tema Kvantum *KvMojave* de Tsu Jan (base de *KittyCristal*, GPL-3.0), los iconos *Papirus* (GPL-3.0), el fondo animado *Smart Video Wallpaper Reborn* de Luis Bocanegra (GPL-2.0-or-later) y las tipografías *Nunito* y *Comfortaa* (OFL). Detalle en [TERCEROS.md](TERCEROS.md).

*kitty-OS no está afiliado a Fedora, Red Hat ni KDE. Fedora es una marca registrada de Red Hat, Inc.*
