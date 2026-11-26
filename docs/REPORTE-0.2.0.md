# Blocky Heroes 0.2.0 — reporte de entrega

Fecha: 5 de noviembre de 2026. Plataforma probada: Windows, NVIDIA RTX 3050 Laptop GPU, renderizador Compatibility / OpenGL 3.3. Motor: 4.7.2.stable.official.ed1daf0bf.

## Respaldo y diagnóstico

Antes de cambiar código se creó `backups/BlockyHeroes-before-0.2.0-20261105-201403.zip`, con el proyecto original y el build portable; se excluyó solamente la caché regenerable `.godot` y la propia carpeta de backups. Se ejecutó la versión 0.1 con gráficos y se repitieron sus 36 verificaciones con salida 0. La prueba original permanece intacta en `tests/smoke_test_v01.gd` y dentro del respaldo; el caso de regresión activo adapta las metas a la mayor longitud, los resultados intermedios y los cuatro corazones de Bloop.

Se revisaron los scripts originales completos, la escena raíz, configuración, preset de exportación, pruebas, capturas y documentación. No había sprites finales ni niveles separados. No se encontró AGENTS.md en el proyecto.

## Herramientas encontradas y utilizadas

| Herramienta | Resultado y uso |
|---|---|
| Godot | 4.7.2, en `Downloads/Godot_v4.7.2-stable_win64.exe/`; editor, pruebas gráficas/headless y exportación |
| Python | 3.12.10 en `AppData/Local/Programs/Python/Python312/python.exe`; generación SVG/audio y empaquetado ZIP |
| Pillow | No instalado; no necesario para el pipeline implementado |
| ImageMagick | 7.1.2-34 en Program Files; rasterización SVG a PNG y comprobación de imágenes |
| Krita | Ejecutable encontrado; no fue necesario abrirlo ni modificar su instalación |
| LibreSprite / Aseprite | No encontrados en PATH ni ubicaciones habituales inspeccionadas; no instalados |
| Tiled / LDtk | No encontrados; se usaron datos de niveles propios y TileMapLayer de Godot |
| IA visual | No utilizada: no se consumieron créditos ni servicios de pago |

No se instaló software adicional. Con autorización explícita del usuario se descargaron las plantillas oficiales gratuitas de Godot 4.7.2. Se extrajeron únicamente las plantillas Windows x86_64 y `version.txt` a `.tools/templates/`, sin modificar la instalación global.

Origen: [descargas oficiales de Godot](https://godotengine.org/download/windows/), enlace `Export templates` con versión 4.7.2. Endpoint utilizado: `https://downloads.godotengine.org/?flavor=stable&platform=templates&slug=export_templates.tpz&version=4.7.2`. SHA-256 local del TPZ: `F298490B8D44D934BE425A5A65A51BF15F422428B229A06A6E11D9FFEA248011`; el archivo extraído declara `4.7.2.stable`. Es un registro de integridad local, no una afirmación de validación criptográfica contra un checksum firmado del editor.

## Mejoras entregadas

- Cuatro personajes reconocibles con PNG transparentes de 192 × 192 por celda y AnimatedSprite2D/SpriteFrames. Cada hoja contiene idle, walk, run, jump, double_jump, fall, damage, celebrate y die, con seis fotogramas por estado. Se mantienen proporciones y escala común.
- Niko: azul, rostro blanco, gafas y bufanda naranja. Luma: rosa, orejas largas, estrella y mochila. Bloop: verde brillante con antenas. Trix: gris, máscara, casco y herramienta.
- Tres recorridos propios de 5.800, 6.280 y 6.760 píxeles. Rutas elevadas, tres estrellas obligatorias, dos corazones secretos por nivel, checkpoint, portal y límites de cámara.
- Bosque con montañas, agua/cascadas estilizadas, árboles, flores, hongos y capas con paralaje; fábrica con metal, engranajes, tuberías, cadenas y señales; castillo con piedra, banderas, antorchas y lava animada.
- Terreno mediante componentes reutilizables con TileMapLayer y un collider continuo por plataforma. Plataformas elevadas de paso unidireccional y plataforma móvil con transporte físico.
- Patrullas animadas de Pinchín, Bot Travieso y Cubo. Pisotones con rebote, daño e invulnerabilidad temporal; los enemigos derrotados desaparecen con efecto.
- Cajas empujables, cajas rosas destructibles con E, interruptores, compuertas, sierras giratorias, pinchos y lava.
- Jefe final: cinco golpes; alterna disparos y descanso, cambia de color al ser vulnerable, acelera ataques con poca salud y bloquea el portal hasta su derrota. Saltar sobre la corona protegida rebota al jugador sin dañar al jefe; los contactos laterales y proyectiles causan daño.
- Aceleración, control aéreo, caminar con Shift, 120 ms de coyote time y 130 ms de buffer de salto. Bloop resiste más y rebota alto; Trix activa desde 210 px y empuja más; las otras habilidades permanecen disponibles para todos con menor alcance.
- Nuevo logotipo, menú ilustrado, tarjetas animadas, selección de niveles con bloqueo, instrucciones, pausa, reinicio, resultados, derrota y salón de la fama.
- HUD con héroe, salud, estrellas, tiempo, objetivos y progreso. Interfaz con escalado uniforme y bandas cuando cambia la proporción.
- Guardado JSON local con escritura temporal y reemplazo, niveles desbloqueados, mejores resultados y diez récords. El juego avisa si no puede guardar.
- Efectos visuales al correr, saltar, aterrizar, recoger, activar, dañar y ganar. Música y cinco efectos originales sintetizados localmente, con silencio mediante M.
- Release real de Windows x86_64 con PCK embebido, avisos de licencia, manifiesto de integridad y ZIP; reemplaza la necesidad del editor portable para jugar esta versión.

## Pruebas y evidencia

Las verificaciones fallan ante códigos de salida distintos de cero, errores de script o errores de motor distintos del aviso de certificados descrito abajo. No se considera suficiente la salida 0 por sí sola.

| Conjunto | Resultado | Evidencia |
|---|---|---|
| Regresión heredada adaptada | 36 verificaciones | `smoke_test.log` |
| Sistemas | 124 verificaciones | `systems_test.log` |
| Interfaz | 74 verificaciones | `ui_test.log` |
| Teclado y capturas con OpenGL | 10 verificaciones | `graphical_test.log` |
| Recorridos completos | 12/12 combinaciones héroe/nivel | `routes_test.log` |
| Recursos del ejecutable embebido | 12/12 recorridos cargando su PCK desde el motor de pruebas | `packaged-routes-v02.log` |
| Recorrido con gráficos | Niko completa Bosque Saltarín con física y renderizado | `graphical-route-v02.log` |
| Arranque release nativa | Renderiza menú y arena final fuera del editor | `release-graphics-v02.log` y capturas `release/` |
| Tamaños de ventana | Capturas release 960×540 y 1600×900, además de 1280×720 | `window-960/`, `window-1600/` |
| ZIP | CRC de todos los archivos, extracción e inicio gráfico desde otra carpeta | `package-v02.log`, `zip-smoke-v02.log` y manifiesto en el ZIP |

Son **244 verificaciones de sistemas/UI/teclado**, más los recorridos completos. Los bots usan la misma física, corazones, peligros, estrellas y jefe que el juego. No se teletransportan durante los recorridos ni se les añade salud o invulnerabilidad de prueba. Pueden recoger los corazones secretos y usar la protección temporal normal del juego. Las pruebas de sistemas sí sitúan objetos/jugadores directamente para aislar casos; no se presentan como recorridos.

La validación del PCK embebido utiliza el motor de pruebas con `--main-pack` y un controlador de pruebas externo. La release nativa se comprobó gráficamente; no se afirma que el ejecutable release ejecute scripts de prueba externos. Algunas compilaciones release ignoran ese parámetro.

Se verificaron selección y movimiento de los cuatro héroes, nueve animaciones × seis frames, salto/doble salto y bloqueo del tercero, buffer/coyote time, suelo, transporte móvil, secretos, pausa del temporizador, interruptores/puertas, cajas, enemigos, checkpoints, daño, derrota por salud/tiempo, jefe, resultados, desbloqueo, guardado/carga, JSON dañado y top diez ordenado. También se activaron los botones de la UI y se comprobaron sus límites junto con los de las imágenes.

Las capturas de menú, selección de personajes/niveles y los tres mundos se generaron directamente desde Godot. Las vistas `detail`/`boss` colocan la cámara en zonas específicas y no prueban que se haya llegado jugando. `results.png` se obtiene del recorrido gráfico completo del bosque. `graphical_test` genera una pantalla de resultados de prueba al invocar la meta; el recorrido gráfico posterior reemplaza esa captura por un resultado real.

## Errores encontrados y corregidos

- Interferencia de imágenes de tamaño natural sobre tarjetas: se configura el modo de expansión antes de asignar textura/tamaño; se incluyeron TextureRect en las verificaciones.
- Plataforma móvil podía perder su coordenada X al sincronizar física: ahora se asigna la posición completa desde su origen.
- Reinicio del contador de saltos en el frame de despegue: evita saltos adicionales no previstos.
- Daño repetido dentro de huecos: los peligros de caída reaparecen al jugador en inicio/checkpoint tras un solo evento de daño.
- Jefe compartía cooldown de disparos y golpes: temporizadores separados, rebote sobre corona y plataformas laterales de preparación.
- Se ajustó la alineación de TileMapLayer para mantener las texturas exactamente sobre las colisiones.
- El lector de progreso maneja JSON inválido sin emitir un error de parseo ni interrumpir el juego.
- Se detiene el audio antes de cerrar las capturas automáticas para permitir liberar el playback.

## Limitaciones y revisión humana pendiente

El arte PNG es original y mucho más definido que la versión 0.1, pero sigue siendo una ilustración estilizada generada con trazos programáticos; no alcanza la riqueza pictórica, poses ni el acabado de la referencia. Las animaciones tienen seis frames y movimientos simples. Los SVG permiten que un ilustrador los reemplace sin modificar la lógica; la hoja debe conservar sus nueve filas y seis columnas o actualizar `art.gd`.

No se afirma una sesión manual completa con público ni pruebas en otras GPU/PC. Los bots demuestran rutas válidas, no toda combinación posible de acciones. Falta evaluación humana de dificultad, legibilidad, diversión, música y calidad visual antes de la exposición. La música es una composición sintetizada sencilla; no se comprobó auditivamente su mezcla desde este entorno.

No incluye cooperativo, mando, remapeo de teclas, localización múltiple, navegación completa por teclado en menús ni opciones avanzadas de accesibilidad. No se importó un mapa Tiled/LDtk: se usan TileMapLayer y recorridos de datos propios.

El host emite `Failed to read the root certificate store` incluso con Godot vacío. El juego funciona sin red y este aviso no bloqueó importación, pruebas ni exportación. No se cambió el almacén de certificados de Windows. La release no está firmada con un certificado de distribución propio; no se probó el comportamiento de SmartScreen en un equipo limpio.

## Reproducir y reemplazar arte

`tools/verify.ps1 -Graphics` ejecuta las suites y filtra únicamente el aviso ambiental de certificados. `tools/build.ps1` usa el preset Windows Desktop y las plantillas en `.tools/templates/`; `tools/package.py` crea los ZIP, verifica CRC y comprueba el marcador del paquete embebido. Las versiones están fijadas a Godot 4.7.2; las plantillas deben coincidir exactamente.

Para preparar otra máquina, descargar `Export templates` desde la página oficial citada, abrir el TPZ como ZIP y colocar `windows_release_x86_64.exe` y `windows_debug_x86_64.exe` en `.tools/templates/`. No se incluye la descarga de 1,19 GB en el ZIP del proyecto.

Generar ilustraciones: ejecutar Python 3.12 sobre `tools/generate_art.py`, ajustando su ruta de ImageMagick si cambia. El proceso usa solo Python estándar e ImageMagick, conserva SVG y produce PNG con transparencia, hojas uniformes y WAV originales.
