# OpenSkydive · Escritorio local

Vista previa en Rust y egui para Linux, Windows y macOS. El código Swift original permanece separado. La interfaz está en español.

## Control autónomo local

1. Abre una aplicación compatible, por ejemplo Galculator. En OpenSkydive activa **Permitir control**. Si estás compartiendo el monitor mediante el portal, deja de compartirlo para usar la accesibilidad.
2. En **Tu pregunta** escribe una secuencia exacta de hasta doce botones. Prueba **2+3=** con la calculadora a cero. También puedes separar etiquetas con el signo mayor que, por ejemplo **Negrita > Cursiva** si el editor ofrece esos botones visibles. Esta modalidad no necesita modelo.
3. Para usar lenguaje natural, selecciona un modelo local que devuelva JSON y escribe un objetivo. La aplicación le facilita el objetivo, los nombres permitidos, los botones seleccionados, las pulsaciones anteriores y, en calculadoras compatibles, los valores numéricos. El modo autónomo no envía pantallas ni documentos al modelo.
4. Abre **Control autónomo local**, pulsa **Iniciar tarea autónoma** y vuelve a la ventana de destino durante la cuenta atrás. El programa utiliza la ventana activa al acabar la espera. Revisa antes qué aplicación va a recibir las pulsaciones.
5. Cada paso comprueba el identificador de ventana y el control. Una tarea puede pulsar varios botones sin pedir otra confirmación. Se detiene ante un cambio de destino, una respuesta no verificable, un control ambiguo o no permitido, repeticiones del plan o al llegar al límite. El modelo puede equivocarse. Comprueba el resultado en la aplicación.
6. **Pausa** interrumpe la secuencia entre pasos. Al reanudar, vuelve a la misma ventana durante la espera. **Detener tarea** descarta los pasos pendientes. Una operación ya enviada no se deshace.

El modo autónomo admite operaciones de calculadora, formato, gráficos, apariencia y navegación de documentos según la aplicación. La lista se define en los adaptadores de accesibilidad de src. No pulsa controles arbitrarios, envía mensajes ni ejecuta código generado. La entrada de texto requiere confirmación manual.

### Linux y Wayland

La automatización semántica usa AT-SPI tanto en X11 como en Wayland. Necesitas el servicio de accesibilidad de la sesión, Python 3, PyGObject y la biblioteca de introspección AT-SPI. En Debian o Ubuntu puedes instalarlos con `sudo apt install python3-gi gir1.2-atspi-2.0 at-spi2-core`. La aplicación debe publicar sus controles. Algunas aplicaciones aisladas o con controles personalizados no los exponen.

- **Wayland · permisos del escritorio** permite solicitar atajos al portal GlobalShortcuts. Las combinaciones definitivas las asigna el escritorio. Si no ofrece el portal, usa los botones del panel. La captura con K abre el selector del sistema.
- **Autorizar pantalla y puntero** solicita RemoteDesktop y ScreenCast para un monitor. Necesitas PipeWire y un backend de xdg-desktop-portal compatible con el compositor. Para la vista previa instala `gstreamer1.0-tools gstreamer1.0-plugins-base gstreamer1.0-plugins-good gstreamer1.0-pipewire`. Marca un punto en la vista, confirma la acción y vuelve al monitor. Verifica qué hay debajo del punto. Aquí se comparte el monitor completo y no se aplican exclusiones por aplicación. Una captura caduca a los 45 segundos y la sesión tras 90 segundos de inactividad. Pausa o **Dejar de compartir pantalla** cierran la sesión. No se guardan autorizaciones persistentes.
- Para insertar texto en Wayland, confirma una línea en el panel de control autónomo y enfoca el cuerpo de un editor compatible sin seleccionar texto. Esta acción usa accesibilidad, sin solicitar control global del teclado.
- Las sesiones de pantalla y el modo autónomo son independientes. Si el portal no está disponible, los controles accesibles pueden seguir funcionando.

### Otras plataformas

En Windows se usa UI Automation mediante un script fijo de PowerShell y en macOS, System Events mediante JavaScript for Automation. El modelo solo elige etiquetas. En macOS concede permisos de Automatización y Accesibilidad. La cobertura depende del idioma, de los permisos y de los controles publicados por cada aplicación.

## Iniciar

Con Rust estable y las herramientas de compilación de tu sistema, ejecuta desde la carpeta desktop

```sh
cargo run --locked --release
```

Para compilar en Debian o Ubuntu instala libasound2-dev y libxkbcommon-dev. En Linux necesitas una sesión X11 o Wayland y OpenGL. El botón Capturar usa el portal de escritorio de captura de pantalla. Si tu escritorio no tiene un portal compatible, pega una imagen o arrástrala. En Windows selecciona la zona en Recortes y pulsa Pegar imagen. En macOS concede permiso de grabación de pantalla si se solicita. Las herramientas de captura del sistema pueden dejar copias en disco o en el portapapeles.

## Usar un modelo local

1. Inicia un servidor de inferencia local con API compatible con OpenAI y un modelo descargado. La aplicación no instala modelos. Para probar la interfaz sin servidor, selecciona **Práctica sin conexión**.
2. Abre **Configurar servidor** y ajusta el puerto con doble clic o arrastrando el número. Prueba 11434 para Ollama, 1234 para LM Studio u 8080 para llama.cpp según la configuración del servidor.
3. Pulsa **Detectar** o escribe el identificador exacto. Puedes definir OPENSKYDIVE_PORT y OPENSKYDIVE_MODEL antes de arrancar para cambiar los valores iniciales.
4. Escribe la pregunta. Para consultas visuales, usa un modelo con visión y revisa la captura antes de pulsar **Enviar** (Ctrl o Cmd + Enter). El círculo indica una posición sugerida sobre la vista previa. La pregunta anterior sirve de contexto para correcciones. Para empezar otro tema pulsa Nueva sesión.
5. Puedes editar y copiar un borrador. **Nueva sesión** limpia el panel y conserva el modelo y el puerto. No cancela una solicitud ya enviada ni borra el portapapeles o los registros del servidor.

El cliente consulta GET /v1/models y POST /v1/chat/completions por HTTP exclusivamente en 127.0.0.1, sin proxy, redirecciones ni clave. Elige un servidor de confianza con inferencia local y sin reenvío a la nube. El cliente no controla el destino posterior de los datos. El modelo debe seguir la instrucción de devolver JSON con el campo reply y los campos opcionales mark (x e y de 0 a 1000) y draft.


## Verificación

```sh
cargo test --locked
cargo run --locked -- --screenshot preview.png
```

El segundo comando necesita una sesión gráfica. Guarda únicamente la ventana de la aplicación y sale. Las pruebas de transporte usan un servidor simulado en la interfaz local.

## Voz, atajos y privacidad

Extrae el paquete completo antes de ejecutar el programa. En Linux usa chmod +x openskydive si el ZIP perdió el permiso. El paquete contiene Vosk y el modelo español. El dictado funciona sin servidor. Al compilar desde el código, ejecuta cargo build --locked --release y después python3 package.py desde desktop. Ese paso de empaquetado descarga y comprueba la biblioteca y el modelo. Inicia el programa desde target/package. Puedes cambiar el modelo con OPENSKYDIVE_VOSK_MODEL.

| Atajo global | Función |
| --- | --- |
| Ctrl + Mayús + Espacio | Mantén para hablar y suelta para transcribir. También puedes pulsar Dictar y Detener. |
| Ctrl + Mayús + J | Traer el asistente al frente |
| Ctrl + Mayús + K | Capturar la ventana activa y vincularla al asistente |
| Ctrl + Mayús + P | Pausar o reanudar. Cancela acciones pendientes. |

En el panel, Escape pausa y dos pulsaciones seguidas reinician. En modo supervisado, pausar descarta el resultado de la consulta en curso. El servidor podría seguir procesándola. En Atajos puedes cambiar el dictado a Ctrl + Espacio, revisar conflictos, excluir ventanas, ajustar la espera y limitar consultas. La grabación dura como máximo 30 segundos y se procesa en memoria. Revisa la transcripción antes de enviarla. El modo de órdenes en español limita el vocabulario. Con Permitir control, «abre la calculadora» muestra un botón para confirmar sin consultar al modelo.

X11 registra los atajos al inicio. En Wayland solicítalos en el panel de permisos. En macOS concede los permisos de micrófono, grabación de pantalla y accesibilidad. La aplicación macOS es una compilación ad hoc sin notarizar.

## Control supervisado de una ventana en X11, Windows y macOS

1. Cambia a la aplicación deseada y pulsa Ctrl + Mayús + K. Las exclusiones se aplican a esta captura y al control. Las capturas manuales del sistema, el portapapeles y las imágenes importadas no se filtran ni habilitan acciones.
2. Revisa la imagen. Puedes preguntar al modelo de visión o activar Permitir control y marcar un punto con el ratón. El asistente empieza solo en modo guía.
3. Pulsa Señalar, Confirmar clic, Subir, Bajar o Confirmar inserción. Vuelve a la ventana original antes de que termine la cuenta atrás. Para desplazar, deja el puntero dentro. Para escribir, enfoca previamente el campo correcto. Solo se inserta texto de una línea sin caracteres de control.
4. Si cambia la identidad, el título, la posición o el tamaño de la ventana, se cancela la acción. La autorización se consume tras un intento. Las capturas de más de 90 segundos requieren renovación. Estos controles no identifican todos los campos sensibles ni garantizan que el contenido siga igual. Evita usarlo sobre información privada o botones destructivos.
5. Puedes activar la recaptura opcional para comparar la imagen después de actuar. Una diferencia visual no acredita el éxito. Comprueba el resultado. No hay reintentos automáticos.

La práctica incluye gráfico, apariencia y correo. Puedes pasar un borrador a ese editor y guardarlo como archivo .eml sin enviarlo. Las aplicaciones abiertas desde el panel conservan su propia configuración de red. El asistente no envía correo ni ejecuta órdenes de shell recibidas del modelo.

## Tareas supervisadas de varios pasos

Activa Permitir control y la recaptura opcional. Captura la ventana activa, envía tu objetivo y revisa la sugerencia. Confirma la acción deseada y vuelve a la ventana. Si cambia la imagen, pulsa **Verificar y proponer el siguiente paso** para que el modelo local examine la nueva captura. Si no confirma el cambio, se detiene la propuesta. Hay un máximo de doce pasos por objetivo y un límite configurable de consultas. Cada acción requiere una confirmación humana. Una nueva consulta inicia otro objetivo y admite una corrección sobre la petición anterior.
