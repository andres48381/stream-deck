import java.net.DatagramPacket;
import java.net.DatagramSocket;
import java.net.InetAddress;
import android.content.SharedPreferences;
import android.content.Context;
import android.app.Activity;
import android.app.AlertDialog;
import android.content.DialogInterface;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.text.InputType;

// Configuración de la cuadrícula
final int FILAS = 3;
final int COLUMNAS = 6;
PImage[][] iconos = new PImage[FILAS][COLUMNAS];

// Variables de red (se cargan desde memoria)
String destIp = "192.168.1.101";
int destPort = 5005;
String macTarget = "84:A9:3E:0D:AE:EE"; // MAC para Wake-on-LAN (Botón F2_C5)

// Variables de interfaz y feedback
float anchoBoton, altoBoton;
float altoBarraSuperior = 80;
String ultimoMensaje = "READY";

void setup() {
  fullScreen();
  orientation(LANDSCAPE); // Forzar modo horizontal para aprovechar las 6 columnas
  
  cargarConfiguracion();
  
  // Calcular dimensiones dinámicas de cada botón
  anchoBoton = width / (float) COLUMNAS;
  altoBoton = (height - altoBarraSuperior) / (float) FILAS;
  
  // Cargar imágenes desde la carpeta 'data' del sketch
  // Si no existen, el programa dibujará botones con texto automáticamente
  for (int r = 0; r < FILAS; r++) {
    for (int c = 0; c < COLUMNAS; c++) {
      String nombreArchivo = "btn_" + r + "_" + c + ".png";
      iconos[r][c] = loadImage(nombreArchivo);
    }
  }
}

void draw() {
  background(30);
  
  // 1. Dibujar Barra Superior (Estado + Botón de Ajustes)
  fill(50);
  noStroke();
  rect(0, 0, width, altoBarraSuperior);
  
  fill(255);
  textAlign(LEFT, CENTER);
  textSize(24);
  text("Destino: " + destIp + ":" + destPort + "  |  " + ultimoMensaje, 20, altoBarraSuperior / 2);
  
  // Botón de Ajustes en la esquina superior derecha
  float btnAjustesAncho = 220;
  fill(0, 120, 215);
  rect(width - btnAjustesAncho - 15, 12, btnAjustesAncho, altoBarraSuperior - 24, 10);
  fill(255);
  textAlign(CENTER, CENTER);
  text("AJUSTES IP", width - (btnAjustesAncho / 2) - 15, altoBarraSuperior / 2);
  
  // 2. Dibujar la Cuadrícula de 3x6
  for (int r = 0; r < FILAS; r++) {
    for (int c = 0; c < COLUMNAS; c++) {
      float x = c * anchoBoton;
      float y = altoBarraSuperior + (r * altoBoton);
      
      // Efecto visual al presionar el botón
      if (mousePressed && mouseX > x && mouseX < x + anchoBoton && mouseY > y && mouseY < y + altoBoton) {
        fill(90);
      } else if (r == 2 && c == 5) {
        fill(160, 50, 50); // Color rojizo distintivo para el botón WoL
      } else {
        fill(65);
      }
      
      stroke(30);
      strokeWeight(4);
      rect(x + 4, y + 4, anchoBoton - 8, altoBoton - 8, 12);
      
      // Dibujar imagen si existe en la carpeta 'data', o etiqueta por defecto
      if (iconos[r][c] != null) {
        imageMode(CENTER);
        float imgSize = min(anchoBoton, altoBoton) * 0.65;
        image(iconos[r][c], x + anchoBoton / 2, y + altoBoton / 2, imgSize, imgSize);
      } else {
        fill(230);
        textAlign(CENTER, CENTER);
        textSize(26);
        String etiqueta = (r == 2 && c == 5) ? "ENCENDER PC\n(WoL)" : "F" + r + "_C" + c;
        text(etiqueta, x + anchoBoton / 2, y + altoBoton / 2);
      }
    }
  }
}

void mousePressed() {
  // Comprobar si se pulsó el botón superior de Ajustes
  if (mouseY < altoBarraSuperior && mouseX > width - 240) {
    abrirDialogoAjustes();
    return;
  }
  
  // Comprobar qué celda de la cuadrícula 3x6 se pulsó
  if (mouseY >= altoBarraSuperior) {
    int col = int(mouseX / anchoBoton);
    int row = int((mouseY - altoBarraSuperior) / altoBoton);
    
    if (row >= 0 && row < FILAS && col >= 0 && col < COLUMNAS) {
      if (row == 2 && col == 5) {
        enviarPaqueteAsync("WOL:" + macTarget);
      } else {
        enviarPaqueteAsync("BOTON_F" + row + "_C" + col);
      }
    }
  }
}

// --- LÓGICA DE RED UDP EN HILO SECUNDARIO ---
void enviarPaqueteAsync(final String comando) {
  new Thread(new Runnable() {
    public void run() {
      DatagramSocket socket = null;
      try {
        socket = new DatagramSocket();
        byte[] buf;
        InetAddress serverAddr;
        int port;
        
        if (comando.startsWith("WOL:")) {
          String cleanMac = comando.substring(4).replaceAll("[:\\-]", "");
          byte[] macBytes = new byte[6];
          for (int i = 0; i < 6; i++) {
            macBytes[i] = (byte) Integer.parseInt(cleanMac.substring(i * 2, (i * 2) + 2), 16);
          }
          buf = new byte[6 + 16 * 6];
          for (int i = 0; i < 6; i++) buf[i] = (byte) 0xff;
          for (int i = 6; i < buf.length; i += 6) System.arraycopy(macBytes, 0, buf, i, 6);
          
          serverAddr = InetAddress.getByName("255.255.255.255");
          port = 9;
          socket.setBroadcast(true);
        } else {
          buf = comando.getBytes("UTF-8");
          serverAddr = InetAddress.getByName(destIp);
          port = destPort;
        }
        
        DatagramPacket packet = new DatagramPacket(buf, buf.length, serverAddr, port);
        socket.send(packet);
        ultimoMensaje = "Enviado -> " + comando;
      } catch (Exception e) {
        ultimoMensaje = "Error red: " + e.getMessage();
      } finally {
        if (socket != null && !socket.isClosed()) socket.close();
      }
    }
  }).start();
}

// --- PERSISTENCIA Y MENÚ DE AJUSTES NATIVO ---
void cargarConfiguracion() {
  Activity act = getActivity();
  SharedPreferences prefs = act.getSharedPreferences("ProcessingUdpPrefs", Context.MODE_PRIVATE);
  destIp = prefs.getString("ip", "192.168.1.100");
  destPort = prefs.getInt("port", 5005);
}

void guardarConfiguracion(String nuevaIp, int nuevoPuerto) {
  destIp = nuevaIp;
  destPort = nuevoPuerto;
  Activity act = getActivity();
  SharedPreferences.Editor editor = act.getSharedPreferences("ProcessingUdpPrefs", Context.MODE_PRIVATE).edit();
  editor.putString("ip", destIp);
  editor.putInt("port", destPort);
  editor.commit();
}

void abrirDialogoAjustes() {
  final Activity act = getActivity();
  act.runOnUiThread(new Runnable() {
    public void run() {
      AlertDialog.Builder builder = new AlertDialog.Builder(act);
      builder.setTitle("Configuración de Red UDP");

      LinearLayout layout = new LinearLayout(act);
      layout.setOrientation(LinearLayout.VERTICAL);
      layout.setPadding(40, 20, 40, 10);

      final EditText inputIp = new EditText(act);
      inputIp.setHint("Dirección IP (ej. 192.168.1.100)");
      inputIp.setText(destIp);
      layout.addView(inputIp);

      final EditText inputPort = new EditText(act);
      inputPort.setHint("Puerto (ej. 5005)");
      inputPort.setInputType(InputType.TYPE_CLASS_NUMBER);
      inputPort.setText(String.valueOf(destPort));
      layout.addView(inputPort);

      builder.setView(layout);

      builder.setPositiveButton("Guardar", new DialogInterface.OnClickListener() {
        public void onClick(DialogInterface dialog, int which) {
          String ip = inputIp.getText().toString().trim();
          String pStr = inputPort.getText().toString().trim();
          if (!ip.isEmpty() && !pStr.isEmpty()) {
            guardarConfiguracion(ip, Integer.parseInt(pStr));
            ultimoMensaje = "Ajustes guardados";
          }
        }
      });
      builder.setNegativeButton("Cancelar", null);
      builder.show();
    }
  });
}
