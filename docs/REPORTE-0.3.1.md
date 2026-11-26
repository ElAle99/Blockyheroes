# Blocky Heroes 0.3.1 — Visual Polish

Actualización del proyecto existente sobre Godot 4.7.2.stable, Windows x86_64, renderer Compatibility/OpenGL y RTX 3050 Laptop. Fecha: 5 de noviembre de 2026.

## Preservación

Antes de modificar la fuente se creó `backups/BlockyHeroes-before-0.3.1-20261105-222208.zip`. Excluye cachés, herramientas descargadas y builds duplicadas; los ejecutables y ZIP 0.3.0 siguen intactos en `build/windows-v0.3.0/` y `dist/`. Las pruebas anteriores se archivaron en `tests/v0.3.0/`; antes del desarrollo se repitieron correctamente las 377 comprobaciones anteriores. Los doce recorridos previos se conservan como evidencia y se repiten sobre la nueva exportación.

Los SHA-256 de movimiento del héroe, controlador de poderes, plataformas y los dos archivos de diseño jugable coinciden con los anteriores: `v0.3.1/gameplay-unchanged.json`. No se modificaron aceleración, saltos, colisiones originales, longitud, temporizadores, daño ni condiciones de victoria. Se conservan los cuatro héroes, cinco poderes, impulso energético, persecución, alarma, mecanismos, jefe, checkpoints, guardado y récords.

## Cambios

- Moneda PNG transparente con borde azul oscuro, relieve, brillo y doce fotogramas de giro. Flotación y destellos con fases diferentes por posición. Al recogerla: absorción de 0,23 s, siete partículas doradas, +1 sobre fondo oscuro y sonido original. El contacto no puede cobrarla dos veces.
- Cristales de energía celestes facetados de 36 × 46; estrellas principales de 68 × 68 con halo; poderes conservan sus cinco iconos diferenciados; estrellas extra rosadas independientes. Sus áreas originales de recogida se conservan. La moneda nueva tiene un radio de contacto de 17 píxeles y dibujo de 40 × 40.
- Patrones deterministas y configurables: arco introductorio, arcos sobre huecos cortos reales, grupos en terrazas, monedas que siguen plataformas móviles y guía del portal. Filtrado contra suelo, estrellas, otros objetos, puertas y peligros. No se alteraron las posiciones de energía ni estrellas anteriores.
- Contador independiente de monedas, resultados, puntuación (+20 por moneda) y guardado compatible con resultados antiguos sin ese campo. Se conservan al reaparecer, sin regenerar objetos ya cobrados; reiniciar todo el nivel sí los restablece.
- HUD en dos filas mediante Containers: y=12…110 en lienzo 1280 × 720. Retrato, nombre, nivel, corazones, estrellas, monedas, tiempo y pausa separada. Icono de poder, cargas, duración activa y barra de energía animada con valor numérico; progreso del recorrido discreto. Acentos verde, ámbar y violeta según escenario.
- Una sola tarjeta de notificaciones con fondo oscuro, cola acotada y caducidad. Advertencias urgentes desplazan tutoriales; estrellas y poderes tienen prioridad sobre mensajes ordinarios. Tutoriales contextuales por zona, sin repetición por fotograma. Los controles completos se consultan en menú o pausa. Se retiraron los textos permanentes de suelo, señales, barreras y enemigos, sustituyéndolos por iconos o avisos contextuales.
- Menú interactivo con jerarquía clara, cuatro tarjetas uniformes, retratos originales, borde y movimiento de selección, estados de botones y fondo ambiental animado. Transiciones suaves de interfaz, pulsos de contadores, celebración y resultados con monedas. Las ventanas preservan proporción y márgenes.

## Arquitectura y herramientas

`presentation/hud_strip.gd`, `notifications.gd`, `coin_patterns.gd` y `coin_config.gd` separan la presentación de la física. `resources/presentation/coins.tres` permite ajustar distribución y escala de referencia. Se reutiliza la escena de coleccionables existente; no hay un segundo juego reconstruido.

Se reutilizaron Godot 4.7.2, Python 3.12 e ImageMagick 7.1.2. No se instalaron dependencias ni se usaron IA, créditos, servicios de pago ni recursos descargados. Pillow no es necesario. LibreSprite, Aseprite, Tiled/LDtk y Krita no fueron necesarios para esta actualización. `tools/generate_polish_art.py` genera los PNG y sonidos originales usando Python estándar y el rasterizador existente. Las fuentes SVG editables están en `assets/source/`. Permisos de distribución en `assets/ART_LICENSE.txt`; licencias del motor en el paquete.

## Validación

La tabla exacta de suites, los logs y las huellas de la release se adjuntan en `v0.3.1/validation-summary.json`. Las comprobaciones incluyen 388 de regresión (377 previas con la inspección del HUD ampliada de 77 a 88), 711 de monedas/presentación y 576 gráficas: total **1675**. Muchas de las nuevas comprobaciones son validaciones individuales de posiciones, no partidas humanas independientes.

`polish_test.gd` verifica patrones por nivel, separación geométrica, recogida física real con Area2D, absorción, protección contra cobro duplicado, contador de estrellas independiente, continuidad al reaparecer, cola/prioridad de avisos, tutorial contextual, ayuda en pausa y persistencia de monedas. Las suites previas conservan poderes, obstáculos, enemigos, fases del jefe y progreso. Se repiten además pruebas específicas de poderes y presentación sobre el PCK embebido exportado.

`polish_graphics.gd` abre ventanas reales de **1280 × 720, 1366 × 768 y 1920 × 1080**, renderiza menú, los tres escenarios, controles y resultados, comprueba los límites de todos los textos/botones visibles y las intersecciones entre etiquetas del HUD. Capturas PNG reales en `captures/v0.3.1/`. En 1366 × 768 el lienzo 16:9 renderiza 1365 × 768 y deja un píxel de margen: se comprueba también que la ventana sea exactamente 1366 × 768. No se estiran los sprites.

La release nativa genera capturas propias de menú, tres niveles y fase 3; termina con código 0. Las capturas preparadas de desafíos/jefe son fixtures visuales y no demuestran por sí solas haber terminado el recorrido.

Los doce recorridos completos usan movimiento físico, poderes adquiridos y reintentos normales desde checkpoint. No teletransportan al héroe ni aumentan su salud. Resultados y tiempos por héroe/nivel en `v0.3.1/routes-table.md` y `routes-final.log`; la recopilación de entrega rechaza rutas incompletas. Los doce terminaron correctamente, con tiempos de 335,8 a 444,5 segundos (5:36–7:24), contando los reintentos normales. Cada recorrido recoge las tres estrellas y alcanza la meta; el Castillo exige derrotar al jefe. Las muertes y reintentos se informan, no se ocultan.

Prueba local breve de renderizado: 240 muestras, primera pantalla del bosque a 1920 × 1080, FPS desbloqueado. Media 0.3.0: 2,50 ms; 0.3.1: 2,72 ms; percentil 95: 4,66 y 4,91 ms. Los JSON de benchmark detallan el alcance. No representa el rendimiento del nivel entero ni otros equipos. Se acotan efectos a 240 partículas y 12 indicadores flotantes, y se evita redibujar coleccionables alejados de la cámara.

Godot emite el aviso conocido del almacén de certificados raíz de este entorno. No se usa conexión de red durante las pruebas. Los verificadores solo exceptúan ese mensaje concreto y rechazan cualquier otro error del motor, script, aserción, fallo o suite incompleta.

## Entrega y límites

`build/windows-v0.3.1/BlockyHeroes.exe` es release Windows x86_64 con PCK embebido y plantilla oficial coincidente ya disponible. El ZIP portable incluye ejecutable, README, licencias, capturas, reporte y evidencia. El ZIP del proyecto contiene escenas, recursos, scripts, pruebas, generadores y documentación; excluye cachés, entornos temporales, backups y las plantillas grandes. Se comprueban CRC de ZIP y SHA-256 del ejecutable.

Falta una sesión humana completa para valorar comodidad del tutorial, diversión, dificultad, preferencia visual y equilibrio en un público universitario. No se ha simulado físicamente la recogida individual de cada moneda opcional con cada héroe: su ubicación se valida geométricamente y se prueban contactos representativos; las estrellas y los caminos obligatorios sí forman parte de los doce recorridos. Tampoco se garantiza rendimiento en hardware diferente ni accesibilidad cromática completa. El arte conserva el estilo ilustrado existente; no se afirma una reproducción exacta de la referencia original.

## Repetir

- `tools/verify.ps1 -Graphics -SkipRoutes`: regresión y presentación.
- `tools/verify.ps1 -Graphics`: añade doce recorridos físicos de fuente.
- `tools/build.ps1`: exportación con las plantillas preparadas en `.tools/templates/`.
- `python tools/package.py`: comprueba evidencia completa, empaqueta y verifica ZIP.

Para validar el binario, los scripts de prueba externos se ejecutan con el editor y `--main-pack build/windows-v0.3.1/BlockyHeroes.exe`; la plantilla release no ejecuta scripts externos mediante `--script`. El ejecutable sí se prueba directamente con su opción de captura incorporada y desde la carpeta extraída del ZIP. Las pruebas guardan datos aislados bajo `.runtime`, sin sobrescribir el progreso normal del usuario.
