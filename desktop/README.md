# OpenSkydive · Escritorio local

Vista previa en Rust y egui para Linux, Windows y macOS. El código Swift original permanece separado. La interfaz está en español.

## Iniciar

Con Rust estable y las herramientas de compilación de tu sistema, ejecuta desde la carpeta desktop

```sh
cargo run --locked --release
```

En Linux necesitas una sesión X11 o Wayland y OpenGL. El botón Capturar usa el portal de escritorio de captura de pantalla. Si tu escritorio no tiene un portal compatible, pega una imagen o arrástrala. En Windows selecciona la zona en Recortes y pulsa Pegar imagen. En macOS concede permiso de grabación de pantalla si se solicita. Las herramientas de captura del sistema pueden dejar copias en disco o en el portapapeles.

## Usar un modelo local

1. Inicia un servidor de inferencia local con API compatible con OpenAI y un modelo descargado. La aplicación no instala modelos. Para probar la interfaz sin servidor, selecciona **Práctica sin conexión**.
2. Abre **Configurar servidor** y ajusta el puerto con doble clic o arrastrando el número. Prueba 11434 para Ollama, 1234 para LM Studio u 8080 para llama.cpp según la configuración del servidor.
3. Pulsa **Detectar** o escribe el identificador exacto. Puedes definir OPENSKYDIVE_PORT y OPENSKYDIVE_MODEL antes de arrancar para cambiar los valores iniciales.
4. Escribe la pregunta. Para consultas visuales, usa un modelo con visión y revisa la captura antes de pulsar **Enviar** (Ctrl o Cmd + Enter). El círculo indica una posición sugerida sobre la vista previa. Verifica el resultado y realiza tú la acción. Cada consulta es independiente.
5. Puedes editar y copiar un borrador. **Nueva sesión** limpia el panel y conserva el modelo y el puerto. No cancela una solicitud ya enviada ni borra el portapapeles o los registros del servidor.

El cliente consulta GET /v1/models y POST /v1/chat/completions por HTTP exclusivamente en 127.0.0.1, sin proxy, redirecciones ni clave. Elige un servidor de confianza con inferencia local y sin reenvío a la nube. El cliente no controla el destino posterior de los datos. El modelo debe seguir la instrucción de devolver JSON con el campo reply y los campos opcionales mark (x e y de 0 a 1000) y draft.

Esta versión no incluye dictado, atajos globales, superposiciones en otras aplicaciones ni automatización de acciones.

## Verificación

```sh
cargo test --locked
cargo run --locked -- --screenshot preview.png
```

El segundo comando necesita una sesión gráfica. Guarda únicamente la ventana de la aplicación y sale. Las pruebas de transporte usan un servidor simulado en la interfaz local.
