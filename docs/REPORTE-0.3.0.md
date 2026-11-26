# Blocky Heroes 0.3.0 — Aventura y Poderes

Fecha: 5 de noviembre de 2026. Desarrollo sobre el proyecto 0.2.0 existente. Motor instalado y probado: Godot 4.7.2.stable.official.ed1daf0bf. Plataforma: Windows, Compatibility/OpenGL 3.3, NVIDIA RTX 3050 Laptop GPU.

## Preservación y herramientas

Antes de modificar código se creó `backups/BlockyHeroes-before-0.3.0-20261105-205726.zip` y se volvieron a ejecutar las 244 comprobaciones de 0.2.0 con resultado positivo, además de sus recorridos. El respaldo incluye fuente y builds existentes; excluye caché `.godot`, entorno de pruebas `.runtime`, herramientas descargadas `.tools` y ZIP de distribución duplicados. Las pruebas originales también permanecen en `tests/v0.2.0/`. La release y los ZIP 0.2.0 se conservan.

Se reutilizaron Godot 4.7.2, Python 3.12.10 e ImageMagick 7.1.2-34. No fue necesario instalar dependencias. Pillow no está instalado; LibreSprite/Aseprite/Tiled/LDtk no fueron necesarios. Krita sigue disponible sin cambios. No se usaron IA visual, créditos ni servicios de pago.

Las plantillas oficiales 4.7.2 de Windows x86_64 preparadas en la etapa anterior se reutilizan desde `.tools/templates/`. El preset genera una **release real con PCK embebido**, no una copia del editor. No se alteró la instalación global de Godot. La licencia MIT del motor y sus avisos oficiales de terceros se incluyen en el ZIP.

## Sistemas implementados

Los cinco poderes se configuran con recursos `.tres` y se ejecutan en `power_controller.gd`, separado del movimiento. Duraciones, cargas, magnitudes y color provienen de datos reutilizables. Se adquieren mediante Area2D; el inventario comienza vacío, almacena un poder y E permite sustituirlo explícitamente. Q consume una carga. Los efectos activos pueden coexistir temporalmente; guardar un orbe no lo activa.

| Poder | Efecto funcional comprobado |
|---|---|
| Superimpulso | Velocidad física de 960 px/s, 1030 para Niko, durante 1,1 s; rotura de barreras azules y enemigos sin armadura |
| Escudo | Diez segundos o tres impactos; consume una carga por golpe separado por protección breve; no protege del vacío, lava o prensas |
| Superrebote | Saltos de magnitud base 960 y pisotones reforzados; permite alcanzar y recoger una estrella en terraza elevada con los cuatro héroes |
| Golpe | Dos cargas, ventana de 0,5 s, abre barreras de acero, golpea guardianes, empuja objetos y daña al jefe vulnerable; mayor alcance de Trix |
| Planeo | Limita la caída a 85 px/s, 65 para Luma; mejora desplazamiento aéreo y permite ascender en corrientes físicas para abrir el sello |

La energía se almacena aparte: cada fragmento aporta 20 hasta 100 y F la consume para impulsar sin gastar el orbe equipado. Q sin un orbe también ofrece ese impulso si hay energía completa. Se muestran ranura, cargas, efectos activos, energía y estrellas extra sin modificar el contador de tres estrellas principales.

Hay dispensadores renovables antes de las barreras obligatorias. Se rearman a los cuatro segundos y tras reaparecer. Los checkpoints guardan inventario y energía; restablecen trampas con dos segundos de margen, mantienen mecanismos abiertos y permiten volver a intentar la persecución/alarma. No se exige escoger un héroe específico.

## Diseño y obstáculos

Se conservó el terreno introductorio de 0.2 y se añadieron encuentros en recorridos de 108.000, 114.000 y 120.000 píxeles. Las secciones principales están colocadas por datos; entre ellas se intercalan saltos, plataformas elevadas, huecos y obstáculos cortos, reservando zonas seguras alrededor de dispensadores, barreras y checkpoints. Los huecos de agua/lava son discontinuidades reales del suelo con plataformas físicas, no imágenes pintadas sobre suelo sólido.

- **Bosque:** energía/tutorial, dos barreras de impulso, puentes de pisada que colapsan y se regeneran, plataformas que caen, troncos móviles, lianas de balanceo con E y salida con impulso mediante Espacio, hongos automáticos, agua y flotadores, terraza de Superrebote, estrellas extra y persecución. La roca tiene aviso de tres segundos, posición física, avance y daño; el impulso desbloquea un tramo de la fuga.
- **Fábrica:** acero obligatorio, cintas que desplazan al personaje incluso detenido, elevadores, prensas anunciadas, láseres con aviso/ataque/descanso, engranajes, sierras móviles heredadas, botón que detecta una caja mediante Area2D, compuertas y un interruptor de seguridad de 15 segundos. Los robots patrullan, disparan con aviso o protegen con armadura. El escape activa cuenta de 65 s, audio, cambio musical y luz roja; al agotarse se cierra una compuerta con colisión, se anuncia el fallo y se permite reaparecer sin bloquear el nivel.
- **Castillo:** sello de Planeo y viento, suelo intermitente con aviso, columnas, proyectiles, plataformas sobre lava, rutas altas con recompensas y barreras consecutivas de impulso/golpe. El Cubo tiene cinco puntos de vida repartidos en tres fases: dos golpes en fase 1, dos en fase 2 y el último en fase 3. Se añaden proyectiles y trampas, y las plataformas de arena cambian de colisión; no se deja una plataforma sólida invisible debajo. En fase final un pisotón normal rebota pero no causa daño: hace falta poder. Hay suministros renovables junto a la arena y checkpoint cercano. La derrota del jefe activa celebración protegida y abre el portal.

Las rutas altas y plataformas móviles ofrecen alternativas y bonificaciones; varias son opcionales. No se afirma que cada plataforma sea obligatoria ni que todos los secretos se recorran en la prueba automática principal.

## Movimiento, cámara y presentación

Se conserva el doble salto, con aceleración/frenado ajustados, control aéreo, 120 ms de coyote time y 130 ms de buffer. Soltar Espacio reduce la altura. Los poderes modifican la física real; no hay carrera automática permanente. La cámara anticipa el sentido de avance, sigue suavemente y acompaña saltos extraordinarios sin ocultar al héroe bajo el HUD.

Se mantienen las hojas PNG originales y nueve animaciones de seis frames. Las habilidades reutilizan poses con velocidad de animación, inclinación, estelas, halo, arco de planeo y partículas; **no se crearon nueve hojas nuevas de animación dibujadas a mano**. El héroe pasó de escala 0,52 a 0,59. Se añadieron iconos PNG, atlas de obstáculos y efectos de audio originales generados con SVG/Python/ImageMagick. Música y arte conservan las licencias del proyecto. Las capturas no usan composiciones externas ni imágenes de otro juego.

Las nuevas escenas reutilizables están en `scenes/components/`: plataforma, trampa, botón, barrera, enemigo, caja, coleccionable, checkpoint y portal. El coordinador de encuentros está en `scripts/adventure/`; el personaje no contiene toda la lógica de niveles.

## Progreso y compatibilidad

El esquema de guardado pasa a versión 3 en el mismo archivo local `progress_v2.json`. La migración conserva desbloqueos, aparta los récords anteriores como histórico y crea `progress_v2.json.v02.bak` antes de escribir datos nuevos. La puntuación nueva considera estrellas principales, extras, salud, secretos, tiempo y reapariciones. El histórico 0.2 sigue accesible en el salón de la fama. La migración se comprobó con archivos de prueba; no se modificó manualmente el perfil real del usuario.

## Verificación

La suite conserva las comprobaciones anteriores. El caso de cinco golpes al jefe ahora indica explícitamente un ataque potenciado para su última fase; no se elimina la comprobación de derrota. Los nuevos campos del HUD añaden tres verificaciones de límites.

| Conjunto | Comprobaciones | Archivo en `docs/v0.3.0/` |
|---|---:|---|
| Regresión básica | 36 | `smoke_test.log` |
| Sistemas heredados | 124 | `systems_test.log` |
| UI y navegación por botones | 77 | `ui_test.log` |
| Poderes, adquisición, agotamiento y desafíos por héroe | 61 | `powers_test.log` |
| Trampas, mecanismos, alarma y jefe | 25 | `adventure_test.log` |
| Movimiento, fragmentos y acceso a plataformas principales | 25 | `movement_test.log` |
| Migración y guardado | 6 | `progress_v03_test.log` |
| Teclado/renderizado heredado | 10 | `graphical_test.log` |
| Q, proyectil, planeo, golpe final y capturas | 13 | `graphical_powers.log` |
| **Total** | **377** | |

Además se ejecutan recorridos completos de las **12 combinaciones héroe/nivel**, con tres estrellas, barreras, puzzle de caja, persecución/alarma, jefe y meta. El controlador usa física, poderes adquiridos y los reintentos normales del juego; **no teletransporta al personaje durante el recorrido ni altera su salud para pasar**. Si se agotan los corazones selecciona el equivalente a reanudar desde el checkpoint. El límite es de seis reintentos por combinación y 700 s de simulación. Estos reintentos sí restablecen corazones y suministros mediante la mecánica normal; no se confunden con una partida sin muertes.

La evidencia final está en `routes-final.log`, cargando los recursos del ejecutable embebido con el motor de pruebas. `routes.log`, `routes-before-steps.log` y `packaged-routes.log` son pasadas de diagnóstico/calibración. `packaged-powers.log` y `packaged-graphics.log` comprueban además poderes y teclado/renderizado contra ese PCK. El ejecutable release nativo se abre y captura por separado: no se afirma que permita ejecutar scripts externos de pruebas.

Después de los recorridos se ajustó únicamente el dibujo de plataformas para alinear su superficie visible con la colisión y el rótulo de las prensas para que no quedara bajo el HUD. Se repitió la comprobación gráfica del paquete tras esos ajustes; no cambió la lógica física de los recorridos.

Los tests aislados colocan al jugador cerca del desafío para comprobar condiciones concretas. Los tests gráficos inyectan eventos de teclado y esperan el procesamiento real de input antes de verificar Q. Esa preparación de escenario no se presenta como un recorrido completo ni como una sesión humana.

Las capturas `captures/v0.3.0/` y `release/` salen de Godot/OpenGL. Los argumentos `--capture` colocan cámara/personaje en encuentros para documentarlos; **una captura por sí sola no demuestra que la mecánica funcione**. La prueba física separada comprueba rotura, escudo, viento, terrazas, cintas, puentes, caja/botón, alarmas y fases. La adquisición de orbes y fragmentos también se comprobó por Area2D.

El verificador exige marcador final de éxito, código de salida válido y ausencia de errores de script/motor, salvo el aviso ambiental de certificados que ya existía en 0.2. No se acepta una prueba que simplemente agotó el tiempo y salió sin completar.

## Duración y revisión humana pendiente

El objetivo es **5–8 minutos por nivel**. La calibración automática observa aproximadamente 336–445 s según héroe y recorrido, incluyendo reintentos en varios casos; no mide diversión ni predice a todos los jugadores. Los tiempos exactos de la pasada final están en su log y en `route-summary.json` cuando se genera el paquete de evidencia.

Antes de presentarlo conviene jugar manualmente con cada héroe para valorar ritmo entre encuentros, repetición, secretos, dificultad de persecución, legibilidad de avisos, sensación del planeo y música. La longitud grande cumple un presupuesto de desplazamiento, pero **no garantiza por sí sola cinco minutos de contenido igualmente interesante**. Hay encuentros generados a partir de patrones reutilizables y deben recibir revisión editorial humana. No se oculta esa limitación.

No se han probado otras GPU/PC, mandos, accesibilidad avanzada, remapeo de teclas o cooperativo. Las animaciones de poderes usan transformación/efectos sobre el arte 0.2; un animador puede mejorar poses específicas. No se comprobó auditivamente la mezcla desde este entorno.

## Exportación y reproducción

`tools/build.ps1` exporta `build/windows-v0.3.0/BlockyHeroes.exe` con plantilla oficial Windows release x86_64. `tools/package.py` comprueba el marcador del PCK embebido, copia README/capturas/licencias, crea ZIP de juego y fuente y verifica CRC. La release extraída se prueba desde otra carpeta; el manifiesto incluye SHA-256 del ejecutable.

Se extrajo el ZIP en `.runtime/zip-smoke-v03/`, se comparó el ejecutable con el SHA-256 del manifiesto y se abrió desde esa carpeta, renderizando la zona de láser de la fábrica con salida 0. La evidencia está en `docs/v0.3.0/zip-smoke.log` y `captures/v0.3.0/zip-extracted/1-laser.png`. También se verificó por CRC el respaldo previo al desarrollo y la presencia de las escenas, poderes y herramientas de empaquetado en el ZIP del proyecto.

Para repetir pruebas rápidas: `tools/verify.ps1 -Graphics -SkipRoutes`. Sin `-SkipRoutes` también ejecuta los doce recorridos largos. El ZIP del proyecto incluye recursos listos y generadores; no incluye Godot, las plantillas de 1,19 GB ni la caché. Para exportar en otra máquina se necesitan las plantillas oficiales exactas 4.7.2 en `.tools/templates/` o adaptar el preset.

El host sigue emitiendo `Failed to read the root certificate store`, incluso con Godot vacío; no impidió el juego local ni se cambió el almacén de certificados de Windows. No se firma el ejecutable con un certificado propio ni se ha comprobado SmartScreen en un Windows limpio.
