import processing.serial.*;

Serial myPort;

String angle = "";
String distance = "";
String data = "";
String noObject = "";

float pixsDistance;
int iAngle = 15;
int iDistance = 0;

boolean logueado = false;

String usuarioIngresado = "";
String passwordIngresada = "";

String usuarioValido = "admin";
String passwordValida = "1234";

boolean escribiendoUsuario = true;
String mensajeLogin = "";

void setup() {
  size(1200, 700);
  smooth();

  myPort = new Serial(this, "COM3", 9600);
  myPort.bufferUntil('.');
}

void draw() {
  if (!logueado) {
    drawLogin();
  } else {
    drawRadarScreen();
  }
}

void drawLogin() {
  background(0);

  fill(98, 245, 31);
  textAlign(CENTER);
  textSize(42);
  text("LOGIN RADAR", width/2, 120);

  textSize(24);
  textAlign(LEFT);

  text("Usuario:", 420, 240);
  rect(560, 215, 250, 35);
  fill(0);
  text(usuarioIngresado, 570, 242);

  fill(98, 245, 31);
  text("Password:", 420, 310);
  rect(560, 285, 250, 35);
  fill(0);
  text(ocultarPassword(passwordIngresada), 570, 312);

  fill(98, 245, 31);
  rect(500, 390, 200, 50);
  fill(0);
  textAlign(CENTER);
  text("INGRESAR", 600, 424);

  fill(255, 0, 0);
  textSize(18);
  text(mensajeLogin, width/2, 480);

  fill(98, 245, 31);
  textSize(16);
  text("Presioná TAB para cambiar de campo", width/2, 540);
}

String ocultarPassword(String pass) {
  String oculto = "";
  for (int i = 0; i < pass.length(); i++) {
    oculto += "*";
  }
  return oculto;
}

void drawRadarScreen() {
  fill(98, 245, 31);

  noStroke();
  fill(0, 4);
  rect(0, 0, width, height - height*0.065);

  fill(98, 245, 31);

  drawRadar();
  drawLine();
  drawObject();
  drawText();
  drawBotones();
}

void drawBotones() {
  textAlign(CENTER, CENTER);
  textSize(16);

  // Logout arriba izquierda
  fill(120, 30, 30);
  rect(20, 20, 110, 40);
  fill(255);
  text("LOGOUT", 75, 40);

  // Botón INICIAL arriba derecha
  fill(30, 120, 30);
  rect(width - 280, 20, 120, 40);
  fill(255);
  text("INICIAL", width - 220, 40);

  // Botón CAMBIAR arriba derecha
  fill(30, 120, 30);
  rect(width - 145, 20, 120, 40);
  fill(255);
  text("CAMBIAR", width - 85, 40);
}

void mousePressed() {
  if (!logueado) {

    if (mouseX >= 500 && mouseX <= 700 && mouseY >= 390 && mouseY <= 440) {
      validarLogin();
    }

    if (mouseX >= 560 && mouseX <= 810 && mouseY >= 215 && mouseY <= 250) {
      escribiendoUsuario = true;
    }

    if (mouseX >= 560 && mouseX <= 810 && mouseY >= 285 && mouseY <= 320) {
      escribiendoUsuario = false;
    }

  } else {

    // LOGOUT
    if (mouseX >= 20 && mouseX <= 130 && mouseY >= 20 && mouseY <= 60) {
      logueado = false;
      usuarioIngresado = "";
      passwordIngresada = "";
      mensajeLogin = "";
      escribiendoUsuario = true;
      return;
    }

    // INICIAL
    if (mouseX >= width - 280 && mouseX <= width - 160 && mouseY >= 20 && mouseY <= 60) {
      myPort.write('I');
      println("Enviado a Arduino: I");
      return;
    }

    // CAMBIAR BARRIDO
    if (mouseX >= width - 145 && mouseX <= width - 25 && mouseY >= 20 && mouseY <= 60) {
      myPort.write('C');
      println("Enviado a Arduino: C");
      return;
    }
  }
}

void keyPressed() {
  if (!logueado) {
    if (key == TAB) {
      escribiendoUsuario = !escribiendoUsuario;
    } else if (key == ENTER || key == RETURN) {
      validarLogin();
    } else if (key == BACKSPACE) {
      if (escribiendoUsuario && usuarioIngresado.length() > 0) {
        usuarioIngresado = usuarioIngresado.substring(0, usuarioIngresado.length() - 1);
      } else if (!escribiendoUsuario && passwordIngresada.length() > 0) {
        passwordIngresada = passwordIngresada.substring(0, passwordIngresada.length() - 1);
      }
    } else if (key != CODED) {
      if (escribiendoUsuario) {
        usuarioIngresado += key;
      } else {
        passwordIngresada += key;
      }
    }
  }
}

void validarLogin() {
  if (usuarioIngresado.equals(usuarioValido) && passwordIngresada.equals(passwordValida)) {
    logueado = true;
  } else {
    mensajeLogin = "Usuario o contraseña incorrectos";
  }
}

void serialEvent(Serial myPort) {
  data = myPort.readStringUntil('.');

  if (data != null) {
    data = data.substring(0, data.length() - 1);

    int index1 = data.indexOf(",");

    if (index1 > 0) {
      angle = data.substring(0, index1);
      distance = data.substring(index1 + 1);

      iAngle = int(angle);
      iDistance = int(distance);
    }
  }
}

void drawRadar() {
  pushMatrix();

  translate(width/2, height - height*0.074);
  noFill();
  strokeWeight(2);
  stroke(98, 245, 31);

  arc(0, 0, width - width*0.0625, width - width*0.0625, PI, TWO_PI);
  arc(0, 0, width - width*0.27, width - width*0.27, PI, TWO_PI);
  arc(0, 0, width - width*0.479, width - width*0.479, PI, TWO_PI);
  arc(0, 0, width - width*0.687, width - width*0.687, PI, TWO_PI);

  line(-width/2, 0, width/2, 0);
  line(0, 0, (-width/2)*cos(radians(30)), (-width/2)*sin(radians(30)));
  line(0, 0, (-width/2)*cos(radians(60)), (-width/2)*sin(radians(60)));
  line(0, 0, (-width/2)*cos(radians(90)), (-width/2)*sin(radians(90)));
  line(0, 0, (-width/2)*cos(radians(120)), (-width/2)*sin(radians(120)));
  line(0, 0, (-width/2)*cos(radians(150)), (-width/2)*sin(radians(150)));

  popMatrix();
}

void drawObject() {
  pushMatrix();

  translate(width/2, height - height*0.074);
  strokeWeight(9);
  stroke(255, 10, 10);

  pixsDistance = iDistance * ((height - height*0.1666) * 0.025);

  if (iDistance < 40) {
    line(
      pixsDistance*cos(radians(iAngle)),
      -pixsDistance*sin(radians(iAngle)),
      (width - width*0.505)*cos(radians(iAngle)),
      -(width - width*0.505)*sin(radians(iAngle))
    );
  }

  popMatrix();
}

void drawLine() {
  pushMatrix();

  strokeWeight(9);
  stroke(30, 250, 60);
  translate(width/2, height - height*0.074);

  line(
    0,
    0,
    (height - height*0.12)*cos(radians(iAngle)),
    -(height - height*0.12)*sin(radians(iAngle))
  );

  popMatrix();
}

void drawText() {
  pushMatrix();

  if (iDistance > 40) {
    noObject = "Out of Range";
  } else {
    noObject = "In Range";
  }

  fill(0);
  noStroke();
  rect(0, height - height*0.0648, width, height);

  fill(98, 245, 31);
  textSize(25);
  textAlign(LEFT);

  text("10cm", width - width*0.3854, height - height*0.0833);
  text("20cm", width - width*0.281, height - height*0.0833);
  text("30cm", width - width*0.177, height - height*0.0833);
  text("40cm", width - width*0.0729, height - height*0.0833);

  textSize(40);
  text("FABRI creator", width - width*0.875, height - height*0.0277);
  text("Angulo: " + iAngle + "°", width - width*0.48, height - height*0.0277);
  text("Dist:", width - width*0.26, height - height*0.0277);

  if (iDistance < 40) {
    text(iDistance + " cm", width - width*0.18, height - height*0.0277);
  }

  popMatrix();
}
