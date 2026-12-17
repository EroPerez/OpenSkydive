# OpenSkydive · Escritorio local

Vista previa en Rust y egui para Linux, Windows y macOS. El código Swift original permanece separado. La interfaz está en español.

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

En el panel, Escape pausa y dos pulsaciones seguidas reinician. Pausar descarta el resultado de una consulta en curso. El servidor podría seguir procesándola. En Atajos puedes cambiar el dictado a Ctrl + Espacio, revisar conflictos, excluir ventanas, ajustar la espera y limitar consultas. La grabación dura como máximo 30 segundos y se procesa en memoria. Revisa la transcripción antes de enviarla. El modo de órdenes en español limita el vocabulario. Con Permitir control, «abre la calculadora» muestra un botón para confirmar sin consultar al modelo.

Los atajos y el control en Linux requieren X11. En Wayland usa los botones de dictado y la captura del portal. En macOS concede los permisos de micrófono, grabación de pantalla y accesibilidad. La aplicación macOS es una compilación ad hoc sin notarizar.

## Guiar y actuar

1. Cambia a la aplicación deseada y pulsa Ctrl + Mayús + K. Las exclusiones se aplican a esta captura y al control. Las capturas manuales del sistema, el portapapeles y las imágenes importadas no se filtran ni habilitan acciones.
2. Revisa la imagen. Puedes preguntar al modelo de visión o activar Permitir control y marcar un punto con el ratón. El asistente empieza solo en modo guía.
3. Pulsa Señalar, Confirmar clic, Subir, Bajar o Confirmar inserción. Vuelve a la ventana original antes de que termine la cuenta atrás. Para desplazar, deja el puntero dentro. Para escribir, enfoca previamente el campo correcto. Solo se inserta texto de una línea sin caracteres de control.
4. Si cambia la identidad, el título, la posición o el tamaño de la ventana, se cancela la acción. La autorización se consume tras un intento. Las capturas de más de 90 segundos requieren renovación. Estos controles no identifican todos los campos sensibles ni garantizan que el contenido siga igual. Evita usarlo sobre información privada o botones destructivos.
5. Puedes activar la recaptura opcional para comparar la imagen después de actuar. Una diferencia visual no acredita el éxito. Comprueba el resultado. No hay reintentos automáticos.

La práctica incluye gráfico, apariencia y correo. Puedes pasar un borrador a ese editor y guardarlo como archivo .eml sin enviarlo. Las aplicaciones abiertas desde el panel conservan su propia configuración de red. El asistente no envía correo ni ejecuta órdenes de shell recibidas del modelo.

## Tareas de varios pasos

Activa Permitir control y la recaptura opcional. Captura la ventana activa, envía tu objetivo y revisa la sugerencia. Confirma la acción deseada y vuelve a la ventana. Si cambia la imagen, pulsa **Verificar y proponer el siguiente paso** para que el modelo local examine la nueva captura. Si no confirma el cambio, se detiene la propuesta. Hay un máximo de doce pasos por objetivo y un límite configurable de consultas. Cada acción requiere una confirmación humana. Una nueva consulta inicia otro objetivo y admite una corrección sobre la petición anterior.
