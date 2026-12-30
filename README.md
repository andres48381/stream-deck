# \# 🎛️ StreamDeck Casero UDP (Android KitKat + Python Receiver)

# Ecosistema completo de control remoto compuesto por una aplicación móvil con cuadrícula de 18 botones configurables (3 filas x 6 columnas) para Android 4.4 (KitKat) o superior (con código fuente disponible tanto para Processing Android como para Eclipse ADT) y un servidor receptor en Python 3 para Windows.

# Permite lanzar aplicaciones con argumentos, ejecutar atajos de teclado en la ventana activa, hibernar el equipo y encender el PC de forma remota mediante Wake-on-LAN (WoL).

# 

# \# 🏗️ Arquitectura del Sistema

# ```mermaid

# graph TD

# &#x20;   classDef android fill:#a4c639,stroke:#7da22a,stroke-width:2px,color:#fff;

# &#x20;   classDef pc fill:#0078d7,stroke:#005a9e,stroke-width:2px,color:#fff;

# &#x20;   classDef net fill:#f1c40f,stroke:#d4ac0d,stroke-width:2px,color:#000;

# 

# &#x20;   subgraph Disp\_Android \[📱 Dispositivo Android KitKat]

# &#x20;       UI\[Cuadrícula 3x6] -->|Menú Ajustes| SP\[(SharedPreferences <br> IP y Puerto)]

# &#x20;       UI -->|Botón Normal| TASK1\[Hilo Secundario UDP]

# &#x20;       SP -.-> TASK1

# &#x20;       UI -->|Botón F2\_C5| WOL\[Generador Magic Packet <br> 6x 0xFF + 16x MAC]

# &#x20;       WOL -->|Modo Broadcast| TASK1

# &#x20;   end

# 

# &#x20;   subgraph Red\_Local \[🌐 Red Local Wi-Fi / Ethernet]

# &#x20;       TASK1 -->|DatagramPacket <br> Puerto 5005| NET\_UDP{Tráfico UDP}

# &#x20;       TASK1 -->|Magic Packet <br> Puerto 9 Broadcast| NET\_WOL{Broadcast LAN}

# &#x20;   end

# 

# &#x20;   subgraph Ordenador\_PC \[💻 Servidor de Comandos - Windows PC]

# &#x20;       NET\_UDP -->|Escucha Continua| PY\_CLIENT\[receptor\_udp.py]

# &#x20;       PY\_CLIENT --> DICT{COMANDOS\_CONFIG}

# &#x20;       DICT -->|App / Sistema| SUB\[subprocess.Popen]

# &#x20;       DICT -->|Atajo Teclado| PYGUI\[pyautogui]

# &#x20;       NET\_WOL -->|Despierta Hardware| BIOS\[Tarjeta de Red / BIOS]

# &#x20;       BIOS -->|Señal Encendido| PC\_PWR\[Arranque Placa Base]

# &#x20;   end

# 

# &#x20;   class UI,SP,TASK1,WOL android;

# &#x20;   class PY\_CLIENT,DICT,SUB,PYGUI,BIOS,PC\_PWR pc;

# &#x20;   class NET\_UDP,NET\_WOL net;

# ```

# 

# \# 🗺️ Mapa de Botones Configurados

# Los botones convencionales envían una cadena UTF-8 con sus coordenadas (`BOTON\_F{fila}\_C{columna}`). El último botón está reservado para el encendido físico por red:

# Coordenada	Trama Enviada	Acción Ejecutada en Windows

# Fila 0, Col 0	`BOTON\_F0\_C0`	Abre el Bloc de notas (`notepad.exe`)

# Fila 0, Col 1	`BOTON\_F0\_C1`	Abre Visual Studio Code (`Code.exe`)

# Fila 0, Col 2	`BOTON\_F0\_C2`	Abre Google Chrome (`chrome.exe`)

# Fila 0, Col 3	`BOTON\_F0\_C3`	Crea una nueva carpeta en la ventana activa (`Ctrl + Shift + N`)

# Fila 2, Col 4	`BOTON\_F2\_C4`	Hiberna el equipo inmediatamente (`shutdown /h /f`)

# Fila 2, Col 5	Magic Packet	Enciende el PC apagado mediante Wake-on-LAN (102 bytes al puerto `9`)

# 

# \# 🎨 Especificaciones de los Iconos (Imágenes)

# Para personalizar el aspecto visual de los 18 botones:

# Proporción: Cuadrada (1:1).

# Resolución recomendada: Entre 256x256 px y 512x512 px (evitar resoluciones mayores para prevenir errores `OutOfMemoryError` en dispositivos KitKat).

# Formato: PNG-24 con fondo transparente (canal alfa) y un margen interior (padding) del 10% alrededor del dibujo.

# Nomenclatura: `btn\_0\_0.png` hasta `btn\_2\_5.png`.

# 

# \# ⚡Configuración de Hardware para Wake-on-LAN (PC)

# 

# Para que el botón `F2\_C5` encienda el ordenador estando apagado:

# BIOS / UEFI: Habilita la opción Wake on LAN, Power On By PCI-E o WOL.

# Windows: Abre el Administrador de dispositivos > Adaptadores de red > Propiedades de tu tarjeta > Administración de energía y marca "Permitir que este dispositivo reactive el equipo" y "Permitir solo un Magic Packet para reactivar el equipo".

# 

# \# 🛑 Resolución de Problemas Frecuentes

# 

# Pantalla vacía en Eclipse: Verifica que el XML utilice `http://schemas.android.com/apk/res/android` y ejecuta Project > Clean....

# El script de Python se cierra al instante: Ejecútalo desde `cmd` (`python receptor\_udp.py`) para verificar si el puerto `5005` está ocupado o si falta una coma en `COMANDOS\_CONFIG`.

# No llegan las tramas al PC: Comprueba que ambos dispositivos estén en la misma red Wi-Fi y permite el acceso de Python o del puerto UDP `5005` en el Firewall de Windows.

# 

# 

# \# 📄 Licencia

# Este proyecto se distribuye bajo la licencia MIT.

