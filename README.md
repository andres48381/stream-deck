# 🎛️ StreamDeck Casero UDP (Android KitKat + Python Receiver)
Ecosistema completo de control remoto compuesto por una aplicación móvil con cuadrícula de 18 botones configurables (3 filas x 6 columnas) para Android 4.4 (KitKat) o superior (con código fuente disponible tanto para Processing Android como para Eclipse ADT) y un servidor receptor en Python 3 para Windows.
Permite lanzar aplicaciones con argumentos, ejecutar atajos de teclado en la ventana activa, hibernar el equipo y encender el PC de forma remota mediante Wake-on-LAN (WoL).

# 🏗️ Arquitectura del Sistema
```mermaid
graph TD
    classDef android fill:#a4c639,stroke:#7da22a,stroke-width:2px,color:#fff;
    classDef pc fill:#0078d7,stroke:#005a9e,stroke-width:2px,color:#fff;
    classDef net fill:#f1c40f,stroke:#d4ac0d,stroke-width:2px,color:#000;

    subgraph Disp_Android [📱 Dispositivo Android KitKat]
        UI[Cuadrícula 3x6] -->|Menú Ajustes| SP[(SharedPreferences <br> IP y Puerto)]
        UI -->|Botón Normal| TASK1[Hilo Secundario UDP]
        SP -.-> TASK1
        UI -->|Botón F2_C5| WOL[Generador Magic Packet <br> 6x 0xFF + 16x MAC]
        WOL -->|Modo Broadcast| TASK1
    end

    subgraph Red_Local [🌐 Red Local Wi-Fi / Ethernet]
        TASK1 -->|DatagramPacket <br> Puerto 5005| NET_UDP{Tráfico UDP}
        TASK1 -->|Magic Packet <br> Puerto 9 Broadcast| NET_WOL{Broadcast LAN}
    end

    subgraph Ordenador_PC [💻 Servidor de Comandos - Windows PC]
        NET_UDP -->|Escucha Continua| PY_CLIENT[receptor_udp.py]
        PY_CLIENT --> DICT{COMANDOS_CONFIG}
        DICT -->|App / Sistema| SUB[subprocess.Popen]
        DICT -->|Atajo Teclado| PYGUI[pyautogui]
        NET_WOL -->|Despierta Hardware| BIOS[Tarjeta de Red / BIOS]
        BIOS -->|Señal Encendido| PC_PWR[Arranque Placa Base]
    end

    class UI,SP,TASK1,WOL android;
    class PY_CLIENT,DICT,SUB,PYGUI,BIOS,PC_PWR pc;
    class NET_UDP,NET_WOL net;
```

# 🗺️ Mapa de Botones Configurados
Los botones convencionales envían una cadena UTF-8 con sus coordenadas (`BOTON_F{fila}_C{columna}`). El último botón está reservado para el encendido físico por red:
Coordenada	Trama Enviada	Acción Ejecutada en Windows
Fila 0, Col 0	`BOTON_F0_C0`	Abre el Bloc de notas (`notepad.exe`)
Fila 0, Col 1	`BOTON_F0_C1`	Abre Visual Studio Code (`Code.exe`)
Fila 0, Col 2	`BOTON_F0_C2`	Abre Google Chrome (`chrome.exe`)
Fila 0, Col 3	`BOTON_F0_C3`	Crea una nueva carpeta en la ventana activa (`Ctrl + Shift + N`)
Fila 2, Col 4	`BOTON_F2_C4`	Hiberna el equipo inmediatamente (`shutdown /h /f`)
Fila 2, Col 5	Magic Packet	Enciende el PC apagado mediante Wake-on-LAN (102 bytes al puerto `9`)

# 🎨 Especificaciones de los Iconos (Imágenes)
Para personalizar el aspecto visual de los 18 botones:
Proporción: Cuadrada (1:1).
Resolución recomendada: Entre 256x256 px y 512x512 px (evitar resoluciones mayores para prevenir errores `OutOfMemoryError` en dispositivos KitKat).
Formato: PNG-24 con fondo transparente (canal alfa) y un margen interior (padding) del 10% alrededor del dibujo.
Nomenclatura: `btn_0_0.png` hasta `btn_2_5.png`.

# ⚡Configuración de Hardware para Wake-on-LAN (PC)

Para que el botón `F2_C5` encienda el ordenador estando apagado:
BIOS / UEFI: Habilita la opción Wake on LAN, Power On By PCI-E o WOL.
Windows: Abre el Administrador de dispositivos > Adaptadores de red > Propiedades de tu tarjeta > Administración de energía y marca "Permitir que este dispositivo reactive el equipo" y "Permitir solo un Magic Packet para reactivar el equipo".

# 🛑 Resolución de Problemas Frecuentes

Pantalla vacía en Eclipse: Verifica que el XML utilice `http://schemas.android.com/apk/res/android` y ejecuta Project > Clean....
El script de Python se cierra al instante: Ejecútalo desde `cmd` (`python receptor_udp.py`) para verificar si el puerto `5005` está ocupado o si falta una coma en `COMANDOS_CONFIG`.
No llegan las tramas al PC: Comprueba que ambos dispositivos estén en la misma red Wi-Fi y permite el acceso de Python o del puerto UDP `5005` en el Firewall de Windows.


# 📄 Licencia
Este proyecto se distribuye bajo la licencia MIT.