# Blocky Heroes 0.3.2 — Metas y Banda Sonora

Esta entrega reúne la corrección de orientación/finalización y la integración de las cuatro canciones originales proporcionadas por el usuario. Se trabaja sobre 0.3.1, sin reconstruir el proyecto.

## Causa encontrada

Los tres niveles **sí eran finitos** y sus tres estrellas existían. El terreno se construye una vez con datos de `levels.gd` y encuentros deterministas de `adventure_layout.gd`; no hay un generador infinito. Cada reinicio crea arrays nuevos. No se encontró ninguna estrella dentro de sólidos ni fuera del escenario, y el desplazamiento de cámara no las elimina.

El problema de jugabilidad era de escala y orientación: la primera estrella aparece a menos del 1 % del mapa, mientras que las siguientes están a decenas de pantallas de distancia. El indicador de progreso anterior era demasiado discreto; no señalaba la posición ni la dirección de las estrellas pendientes. El portal estaba al final, pero sin una llegada suficientemente reconocible. También existían dos condiciones de victoria: el Area2D del portal y una comparación de X que podía ganar sin tocarlo realmente.

No se añadieron estrellas de sustitución ni se duplicaron las existentes. Se conserva el recorrido con poderes, mecanismos, persecución y jefe. Las duraciones se evalúan mediante los doce recorridos físicos, no convirtiendo arbitrariamente píxeles en minutos.

## Corrección

- HUD con estrella pendiente, flecha, porcentaje objetivo, zona de 1 a 8 y avance actual. Si una estrella quedó atrás, la flecha apunta a la izquierda.
- Señales de zona, indicación previa de las terrazas de estrellas, flecha vertical sobre cada estrella pendiente y llegada señalizada a la meta. No son coordenadas de depuración.
- Pausa incluye un resumen de las tres estrellas, posiciones porcentuales, marcas de recogida y portal al 100 %.
- Portal más visible, halo animado, rótulo META y estado bloqueado/abierto. La única finalización automática del recorrido ahora pasa por `portal.try_finish()`: contacto espacial, tres estrellas y jefe derrotado en el Castillo. No basta con cruzar una coordenada horizontal.
- Al llegar sin estrellas suficientes, una tarjeta prioritaria indica exactamente cuántas faltan. E junto al portal ofrece un regreso asistido opcional a suelo firme antes de la estrella pendiente más cercana. Hay que subir las plataformas y recogerla jugando; no se concede el objeto. Se conserva lo recogido y los mecanismos abiertos. Las persecuciones ya completadas no se reactivan. El punto de control se mueve al desafío para que una muerte no expulse al jugador otra vez al final.
- El regreso concede, como máximo una vez por estrella, el tiempo de recuperación necesario para regresar a la meta. Se amplían por igual tiempo total y restante: no se borra el tiempo ya empleado para la puntuación.
- Resultados identifican explícitamente al héroe, nivel, tres estrellas, monedas, tiempo y puntuación; se conserva el avance al nivel siguiente.

`navigation.gd` separa la orientación y recuperación del controlador del héroe. No se cambiaron aceleración, salto, doble salto, efectos de poderes, enemigos, daño ni fases del jefe. Las monedas, HUD, animaciones, récords y progreso anteriores permanecen.

## Coordenadas verificadas

Todas las posiciones están expresadas en píxeles del mundo. El JSON de auditoría completo está en `v0.3.2/level-audit.json`; el log de recorridos registra también la posición de cada recogida y la llegada al portal.

| Nivel | Estrella 1 | Estrella 2 | Estrella 3 | Portal | Límite horizontal |
|---|---|---|---|---|---|
| Bosque | (950, 335) | (50045, 315) | (97182, 335) | (107870, 520) | 0–108000 |
| Fábrica | (850, 335) | (48750, 315) | (94500, 335) | (113870, 520) | 0–114000 |
| Castillo | (850, 335) | (47654, 315) | (92231, 335) | (119870, 520) | 0–120000 |

La primera está sobre las plataformas elevadas del tutorial. La segunda se obtiene subiendo una terraza de dos escalones cercana a la mitad del recorrido. La tercera está sobre otra terraza de la sección avanzada; bosque y fábrica la vinculan a la salida de la persecución/alarma. Los cuatro héroes pueden ascender sin una habilidad exclusiva. Para salir, sigue avanzando hacia el 100 %; en el Castillo derrota primero al Cubo. La cámara respeta estos límites y el portal completo queda dentro del encuadre final.

## Banda sonora

Se inspeccionaron los cuatro OGG: Vorbis estéreo a 44100 Hz, páginas completas y duraciones coherentes con el manifiesto original. Los originales no se recortaron ni alteraron; sus SHA-256 están en `music-audit.json`.

| Contexto | Archivo | Duración |
|---|---|---:|
| Menú y selección | 01_Menu_Aventura_Brillante.ogg | 54,857 s |
| Bosque | 02_Bosque_Saltarin_Salta_y_Brilla.ogg | 49,870 s |
| Fábrica | 03_Fabrica_de_Trampas_Engranajes.ogg | 51,892 s |
| Castillo y jefe | 04_Castillo_del_Caos_Batalla_Final.ogg | 48,000 s |

El MusicManager es un hijo persistente del sistema de sonido, que no se destruye al reconstruir el mundo. Mantiene dos reproductores fijos para el crossfade de 0,8 s. La superposición solo ocurre deliberadamente durante esa transición; después queda una sola canción. Una nueva solicitud de la misma pista no reinicia su cursor. Cambios rápidos cancelan el fundido anterior sin dejar canciones huérfanas. Los reintentos, checkpoints y resultados conservan la canción del nivel. Menú/selección recuperan el tema del menú.

Los OGG tienen loop activado tanto en importación como en reproducción. `default_bus_layout.tres` define Music y SFX independientes. Música: ganancia de pista -14 dB y preferencia inicial 70 %. Efectos: preferencia 85 %; alertas y daño reciben mayor nivel que los efectos ordinarios. Los controles de Pausa → Sonido cambian ambos buses independientemente; música a cero no silencia SFX. Se guardan volúmenes, silencio y preferencia de pausa en `audio_settings.cfg`, sin modificar el archivo de progreso. Por defecto la música pausa su cursor; puede mantenerse sonando mediante la opción correspondiente.

La exportación incluye los cuatro OGG y su información original. MID y MP3 de referencia permanecen en el proyecto, pero se excluyen del ejecutable. Se conserva `LEEME_INTEGRACION_GODOT.md` y su texto de licencia en el paquete; ese documento señala que no identifica los términos del soundfont usado para renderizar. No se amplía ni se certifica una licencia comercial adicional. No se descargaron recursos, contrataron servicios ni consumieron créditos.

## Pruebas y evidencia

Las suites previas se conservan en `tests/v0.3.1/`; las activas amplían sus comprobaciones. La prueba antigua de victoria que solo cambiaba X ahora coloca al héroe en el portal: se añade una comprobación contraria que exige que cruzar X a otra altura NO gane.

`ending_test.gd` cubre 252 verificaciones: tres estrellas únicas dentro de límites, distribución y sólidos; contador sin duplicados; portal bloqueado; aviso de faltantes; recuperación sin regalar la estrella; ascenso físico de la terraza con cada héroe; checkpoints, monedas y persecuciones; cámara; guardado/carga; contacto válido y victoria única. Los escenarios aislados preparan posiciones y estados explícitamente: no se presentan como recorridos completos.

Los doce recorridos de `routes_test.gd` sí parten del inicio y usan movimiento físico, poderes recogidos y reintentos normales desde checkpoints. No teletransportan al héroe, aumentan su vida ni fuerzan al jefe a morir. Para aprobar deben reunir las tres estrellas, derrotar al jefe cuando corresponda y terminar a menos de 110 píxeles del portal. Coordenadas y recogidas quedan registradas. Tabla y tiempos finales: `routes-table.md` y `route-summary.json`.

`music_test.gd` verifica reproducción, cuatro bucles cruzando su unión, señal capturada sin huecos de 100 ms, una sola pista estable, cambios rápidos, continuidad al reiniciar, pausa/reanudación, sliders reales y preferencias persistentes. `music_full_loops.gd` reproduce cada canción completa desde el PCK exportado, espera el bucle natural y captura millones de muestras: no se limita a comprobar que el archivo existe. `audio-validation.json` y `full-music-validation.json` contienen amplitudes, duraciones y muestras. No se detecta clipping en el bus Music de estas reproducciones.

Se revisan menú, HUD, controles, resultados y ajustes de sonido en ventanas reales de 1280×720, 1366×768 y 1920×1080. La resolución intermedia conserva 16:9 con un margen de un píxel. Se generan capturas del inicio, mitad y final de los tres niveles y resultados. Las capturas de posición son fixtures visuales identificados; la prueba de terminación y jefe procede de los recorridos físicos. Las pruebas de audio usan el dispositivo real de Windows, no el driver Dummy.

Resultado final: **2127 comprobaciones aprobadas**, doce recorridos completos y las cuatro canciones reproducidas íntegramente con bucle natural. Los recorridos duran de 335,8 a 444,5 segundos (5:36–7:24), incluidos los reintentos normales. El ZIP extraído abrió el ejecutable y renderizó el menú con salida 0 y SHA-256 coincidente.

El recuento exacto de suites y huella del ejecutable queda en `validation-summary.json`. El empaquetador rechaza errores, suites incompletas y cualquier ruta faltante. Solo exceptúa el aviso conocido del almacén de certificados de este entorno; no usa red para jugar.

## Respaldo, entrega y límites

Respaldo fuente antes de la corrección: `backups/BlockyHeroes-before-0.3.2-20261105-231658.zip`, con CRC comprobado. La release y ZIP 0.3.1 se conservan. Se reutilizan Godot 4.7.2 y sus plantillas oficiales ya autorizadas, Python estándar e ImageMagick existente; no se instalan dependencias.

Entrega: `build/windows-v0.3.2/BlockyHeroes.exe`, ZIP Windows con PCK embebido, ZIP del proyecto, README, capturas y evidencia. Se comprueban CRC y SHA-256; el portable se extrae y se ejecuta desde su propia carpeta sin editor ni archivos del proyecto.

Pendiente: una sesión humana completa para valorar ritmo, orientación y balance musical con distintos altavoces o auriculares. Se comprueba técnicamente la señal y el nivel; no se afirma haber realizado una escucha humana crítica. No se ha recorrido toda la longitud en sentido inverso con cada héroe; el regreso asistido y su desafío de recogida sí se prueban con los cuatro. Cargar progreso conserva récords y desbloqueos; como antes, cerrar el juego no guarda una sesión de nivel a medias: una partida nueva restaura sus tres estrellas. No se promete reproducción exacta del arte de referencia ni rendimiento en hardware diferente.

Repetir: `tools/verify.ps1 -Graphics -SkipRoutes`; añadir `-FullMusic` para las cuatro canciones completas. Sin `-SkipRoutes` se incluyen los doce recorridos. Exportación: `tools/build.ps1`. Empaquetado: `python tools/package.py`. Prueba del ZIP extraído: `tools/smoke_portable.ps1`.
