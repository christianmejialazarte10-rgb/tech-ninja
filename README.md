# Tech Ninja

Juego arcade de corte de objetos con seguimiento de manos en tiempo real mediante webcam, desarrollado con **Godot Engine** para la interfaz y lógica del juego, y **Python** (**OpenCV** y **MediaPipe**) para la detección de gestos y comunicación UDP.

## Características principales

* **Control por cámara en tiempo real:** Seguimiento de manos sin depender de teclado o ratón (según el modo de prueba).
* **Modo 1 Player:** Detección de una sola mano en toda la pantalla con progresión por niveles y registro de puntuaciones en el ranking.
* **Modo 2 Players:** Pantalla dividida con seguimiento independiente para Jugador 1 (izquierda) y Jugador 2 (derecha), botón de pausa/retorno al menú y pantalla de resultados.
* **Ranking y persistencia:** Tabla de puntuaciones y flujo de carga/continuación de partida.
* **Comunicación local UDP:** El script de Python envía coordenadas en píxeles (`127.0.0.1:4242`) y recibe cambios de modo desde Godot (`127.0.0.1:4243`).

## Estructura del proyecto

* `project.godot`: Configuración principal del proyecto en Godot.
* `scenes/` y `scripts/`: Escenas, menús, arenas de juego y receptor UDP (`res://scripts/red_webcam.gd`).
* `assets/`: Recursos gráficos, sonidos y elementos visuales del juego.
* `tech_ninja_webcam.py`: Captura de video, seguimiento de manos con MediaPipe y envío/recepción UDP.
* `INSTALAR_WEBCAM.bat`: Instalación automatizada de dependencias de Python.
* `INICIAR_CAMARA.bat`: Ejecución rápida del módulo de cámara.
* `requirements_webcam.txt`: Lista de paquetes requeridos para el módulo de visión.

## Requisitos previos

* **Godot Engine** (versión compatible con el proyecto).
* **Python 3.11.9** (recomendado) y dependencias de `requirements_webcam.txt` (`opencv-python`, `mediapipe`, etc.).
* **Webcam** (integrada o USB externa, por ejemplo Logitech HD Pro C920) con permisos de cámara habilitados en Windows.

## Instalación y uso

1. **Clonar o descargar el repositorio** en una carpeta local (por ejemplo, `tech-ninja`).
2. **Instalar dependencias de la webcam:**
   * Ejecuta `INSTALAR_WEBCAM.bat` o instala manualmente con:
     ```bash
     py -m pip install -r requirements_webcam.txt
     ```
3. **Iniciar el módulo de cámara:**
   * Ejecuta `INICIAR_CAMARA.bat` o corre directamente:
     ```bash
     py tech_ninja_webcam.py
     ```
   * Atajos en la ventana de cámara: `Q` o `ESC` para salir, `R` para reiniciar el registro de jugadores.
4. **Abrir y ejecutar el juego:**
   * Abre `project.godot` en Godot y ejecuta la escena principal (`F5`).

## Configuración de cámara (USB externa)

El script prueba automáticamente índices y backends (`DSHOW`, `MSMF`, `ANY`) en `abrir_camara()`. Si usas una cámara USB externa y Windows prioriza la integrada:

* Revisa en **Administrador de dispositivos > Cámaras** y en la configuración de cámara de Windows que el dispositivo esté habilitado.
* Cierra apps que bloqueen el dispositivo (Meet, Zoom, OBS o navegadores).
* Si necesitas fijar el índice de captura en `tech_ninja_webcam.py`, ajusta la lista de candidatos en `abrir_camara()`.

## Solución de problemas frecuentes

* **No se abre ninguna webcam:** Verifica permisos de privacidad de escritorio, cable USB y que no haya otro proceso usando los puertos `4242` o `4243`.
* **Error de `mediapipe` sin `mp.solutions`:** Reinstala las versiones indicadas en `requirements_webcam.txt`.
* **Desfase entre jugadores en 2P:** Reajusta posiciones iniciales (J1 izquierda, J2 derecha) o presiona `R` para recalibrar.

## Contexto académico

Proyecto desarrollado para la asignatura de Videojuegos en **UTEPSA** (Santa Cruz de la Sierra, Bolivia).