#include <Servo.h>

const int trigPin = 10;
const int echoPin = 11;

long duration;
int distance;

Servo myServo;

// Estados de la MEF
enum Estado {
  INICIAL,
  BARRIDO_DERECHA,
  BARRIDO_IZQUIERDA,
  DETENIDO
};

Estado estadoActual = DETENIDO;

int anguloActual = 15;

void setup() {

  pinMode(trigPin, OUTPUT);
  pinMode(echoPin, INPUT);

  Serial.begin(9600);

  myServo.attach(9);
}

void loop() {

  leerComandos();

  switch (estadoActual) {

    case INICIAL:

      anguloActual = 0;
      myServo.write(anguloActual);
      delay(500);

      estadoActual = BARRIDO_DERECHA;

      break;

    case BARRIDO_DERECHA:

      myServo.write(anguloActual);
      delay(50);

      distance = calculateDistance();

      Serial.print(anguloActual);
      Serial.print(",");
      Serial.print(distance);
      Serial.print(".");

      anguloActual++;

      if (anguloActual >= 180) {
        estadoActual = BARRIDO_IZQUIERDA;
      }

      break;

    case BARRIDO_IZQUIERDA:

      myServo.write(anguloActual);
      delay(50);

      distance = calculateDistance();

      Serial.print(anguloActual);
      Serial.print(",");
      Serial.print(distance);
      Serial.print(".");

      anguloActual--;

      if (anguloActual <= 0) {
        estadoActual = BARRIDO_DERECHA;
      }

      break;
    
    case DETENIDO:
      myServo.write(anguloActual);

      delay(50);

      break;
  }
}

int calculateDistance() {

  digitalWrite(trigPin, LOW);
  delayMicroseconds(2);

  digitalWrite(trigPin, HIGH);
  delayMicroseconds(10);

  digitalWrite(trigPin, LOW);

  duration = pulseIn(echoPin, HIGH);

  distance = duration * 0.034 / 2;

  return distance;
}

void leerComandos() {

  if (Serial.available()) {

    char comando = Serial.read();

    switch(comando) {

      case 'I':
        estadoActual = INICIAL;
        break;

      case 'C':

        if (estadoActual == BARRIDO_DERECHA) {
          estadoActual = BARRIDO_IZQUIERDA;
        }
        else if (estadoActual == BARRIDO_IZQUIERDA) {
          estadoActual = BARRIDO_DERECHA;
        }

        break;

      case 'L':
        estadoActual = DETENIDO;
        break;
    }
  }
}