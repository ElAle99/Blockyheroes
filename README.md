# Blocky Heroes 0.3.4 — Aventura Ágil

Plataformas 2D para Windows x86_64. Conserva los cuatro héroes y el arte de 0.2.0 y añade cinco poderes obtenibles, energía, desafíos físicos, persecución, alarma industrial y un jefe de tres fases. Sin cuentas ni conexión necesaria.

## Descargar y jugar en Windows

1. [Descarga Blocky Heroes 0.3.4 para Windows de 64 bits (ZIP, 56 MB)](https://github.com/ElAle99/Blockyheroes/raw/refs/heads/main/downloads/BlockyHeroes-v0.3.4-Windows.zip).
2. Haz clic derecho sobre el ZIP y selecciona **Extraer todo**.
3. Abre la carpeta `BlockyHeroes-v0.3.4` que se extrajo y haz doble clic en `BlockyHeroes.exe`.

Puedes jugar sin instalar Godot ni Python. Mantén la carpeta `LICENSES/` si redistribuyes el juego.

## Corazones de recuperación

Se añaden 13 corazones al Bosque, 12 a la Fábrica y 14 al Castillo, cerca de checkpoints y en suelo accesible. Cada uno recupera una vida: máximo tres para Niko, Luma y Trix, cuatro para Bloop. Si tienes la vida llena, el corazón permanece disponible. Los nuevos corazones son de un solo uso por intento de nivel y no reaparecen al volver a un checkpoint. El dispensador renovable del jefe se conserva.

La versión anterior permanece en `build/windows-v0.3.3/` y `dist/`.

## Aventura más ágil

Ahora cada nivel tiene **tres tramos en lugar de ocho**. Bosque mide 66000 píxeles, Fábrica 70000 y Castillo 74000: aproximadamente un 39 % menos de recorrido. Se reducen los encuentros repetidos entre los desafíos principales, conservando poderes, mecanismos, persecución, jefe, checkpoints y las tres estrellas. Los límites de tiempo son 7, 7:30 y 8 minutos, con margen para explorar.

La versión anterior permanece en `build/windows-v0.3.2/` y `dist/`.

## Metas, orientación y música

Cada nivel tiene tres estrellas principales y un portal al final. El HUD indica la estrella pendiente, su posición aproximada en porcentaje y la dirección. Las señales numeradas y el mapa resumido de pausa ayudan a orientarse. La meta exige contacto real con el portal; en el Castillo también hay que derrotar al Cubo. Si faltan estrellas, E junto al portal devuelve al comienzo del desafío pendiente, sin recogerla automáticamente y conservando monedas y estrellas.

Cuatro temas OGG originales acompañan menú, bosque, fábrica y castillo. Un MusicManager persistente usa dos slots fijos para un cruce de volumen controlado de 0,8 segundos. En reposo solo queda una pista. Reiniciar o reaparecer conserva el cursor musical.

En **Pausa → Sonido** puedes ajustar Música y Efectos por separado, silenciar todo y elegir si la música se pausa con el juego. Los cambios se guardan en `user://audio_settings.cfg`, separados del progreso. Por defecto: música 70 %, efectos 85 %, pausa musical activada. M sigue silenciando ambos buses. No se requieren reproductores ni códecs externos.

## Novedades visuales

Monedas doradas animadas de doce fotogramas, cristales celestes y estrellas principales grandes. Las monedas son opcionales y añaden 20 puntos cada una; no dan energía ni sustituyen las tres estrellas. Arcos sobre saltos, grupos elevados, recompensas en plataformas móviles y guías al portal se configuran en `resources/presentation/coins.tres` y `scripts/presentation/coin_patterns.gd`.

HUD compacto de 98 píxeles (de y=12 a y=110), retrato, corazones, monedas, estrellas, tiempo, icono de poder y energía. Los tutoriales aparecen una vez por zona; los avisos urgentes tienen prioridad. Los controles completos están en el menú y en Pausa → Controles. No hay instrucciones permanentes sobre el suelo.

## Controles

En el workspace, abre `build/windows-v0.3.4/BlockyHeroes.exe`. La versión 0.3.1 sigue en `build/windows-v0.3.1/` y `dist/`. La versión 0.3.0 sigue en `build/windows-v0.3.0/` y sus ZIP en `dist/`. La release 0.2.0 sigue en `build/windows/` y sus ZIP originales en `dist/`. El respaldo previo al desarrollo está en `backups/BlockyHeroes-before-0.3.4-20261106-001945.zip`.

| Tecla | Acción |
|---|---|
| A/D o flechas | Movimiento manual |
| Espacio | Salto de altura variable y doble salto; soltar liana |
| Shift | Caminar con precisión |
| Q | Activar el poder equipado; sin poder, consume energía completa para impulsar |
| F | Superimpulso con 100 de energía, conservando el poder equipado |
| E | Interactuar, cambiar un orbe, agarrar liana, empujar o romper cajas rosas |
| Esc / P | Pausa / continuar |
| R | Reiniciar todo el nivel |
| M | Silenciar / activar sonido |
| F11 | Pantalla completa / ventana |

Mantén Espacio para saltar alto; suéltalo antes para un salto corto. Los orbes equipan **un poder**. Si ya llevas uno, pulsa E junto al orbe para reemplazarlo. Los dispensadores renovables se recuperan tras cuatro segundos y después de reaparecer. El HUD diferencia el poder guardado de los efectos activos y muestra energía, estrellas principales y extras.

## Poderes

| Poder | Uso real | Duración / cargas |
|---|---|---|
| Superimpulso | Acelera, rompe barreras azules y arrolla enemigos sin armadura | 1,1 s; un uso por orbe |
| Escudo mágico | Absorbe contactos, disparos, sierras y láseres | 10 s o tres impactos; no evita vacío, lava ni prensas |
| Superrebote | Amplía saltos y pisotones para alcanzar terrazas secretas | 8 s |
| Golpe poderoso | Abre acero, derrota guardianes, empuja cajas y ataca al jefe vulnerable | Dos golpes; efecto de 0,5 s cada uno |
| Planeo mágico | Reduce la caída y permite ascender en corrientes | 9 s |

Cinco fragmentos de 20 unidades llenan la energía. F consume 100 para un impulso adicional; los fragmentos no incrementan las tres estrellas principales. Puedes guardar un poder mientras otro efecto temporal sigue activo.

Niko corre e impulsa más rápido. Luma salta más alto y planea mejor. Bloop tiene cuatro corazones y rebotes más fuertes. Trix empuja mejor, activa desde más lejos y tiene mayor alcance de golpe. **Todos pueden completar los tres mundos.**

## Aventuras

- **Bosque Saltarín:** tutorial de movimiento/energía, barreras de impulso, troncos, puentes que colapsan y se recuperan, plataformas que caen, hongos, lianas, agua con plataformas flotantes, terrazas de Superrebote y persecución de una roca.
- **Fábrica de Trampas:** acero que necesita Golpe Poderoso, cintas físicas, elevadores, prensas anunciadas, láseres con ventanas seguras, engranajes, robots tiradores/guardianes, caja sobre botón y escape con alarma de 65 segundos. E en el interruptor de seguridad detiene peligros cercanos durante 15 segundos.
- **Castillo del Caos:** sello de Planeo con corriente ascendente, suelo intermitente, columnas, lava, rutas elevadas, combinación de impulso y golpe, y Cubo Corrupto Gigante. En fase 2 cambian las plataformas y se activan trampas; en fase 3 necesitas un poder para dañarlo. Ataca cuando brille azul. Hay suministros renovables y un corazón cerca de la arena.

Recoge **tres estrellas doradas principales** y alcanza el portal. Las estrellas rosadas son bonificaciones separadas. Las banderas guardan el punto de reaparición, inventario y energía. Los mecanismos resueltos permanecen abiertos. Si pierdes los corazones, **Volver a jugar** reanuda desde la bandera; R reinicia el recorrido completo.

Los niveles apuntan a **3–5 minutos** para quien conoce los controles. Los recorridos automáticos completos sirven de referencia técnica; el ritmo, la dificultad y la diversión necesitan revisión humana.

## Guardado

Progreso, mejores resultados, estadísticas y top diez local se guardan en `%APPDATA%/Godot/app_userdata/Blocky Heroes/progress_v2.json`. La versión 0.3 migra el esquema anterior, conserva los niveles desbloqueados y separa los récords 0.2 en un histórico accesible desde el menú. Antes de migrar crea `progress_v2.json.v02.bak`. No se envían datos a Internet.

## Proyecto y pruebas

Abre `project.godot` con **Godot 4.7.2 estable** y pulsa F5. No necesitas instalar herramientas de arte para jugar ni abrir el proyecto.

```text
scripts/abilities/       controlador de poderes y Resource configurable
resources/powers/       cinco definiciones .tres: duración, cargas, magnitud y color
scripts/adventure/      objetos, barreras, sensores, trampas, lianas y persecución
scenes/components/      escenas reutilizables de plataformas, trampas y objetos
levels/                 datos de terreno y encuentros de cada aventura
scripts/components/     héroes auxiliares, enemigos, jefe, cajas, lava y efectos
scripts/systems/        UI, progreso, arte, sonido y paralaje
scripts/presentation/   HUD, notificaciones y patrones de monedas
resources/presentation/ configuración de coleccionables
assets/                 PNG transparentes, fuentes SVG editables y WAV originales
tests/                  regresión, poderes, trampas, movimiento, guardado y recorridos
tests/v0.2.0/, v0.3.0/, v0.3.1/   pruebas anteriores conservadas
captures/v0.3.4/         capturas gráficas y capturas de la release nativa
docs/REPORTE-0.3.4.md    evidencia, resultados y limitaciones
```

```powershell
# Comprobaciones locales y gráficas; sin recorridos largos:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify.ps1 -Graphics -SkipRoutes
# Añade las doce combinaciones de recorrido completo:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify.ps1 -Graphics
# Exportar y empaquetar:
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1
& "$env:LOCALAPPDATA/Programs/Python/Python312/python.exe" tools/package.py
```

Los scripts aceptan `-Godot ruta/al/motor.exe`. Exportar requiere las plantillas oficiales coincidentes en `.tools/templates/`; ya están preparadas en este workspace, pero no se redistribuyen en el ZIP del proyecto. Los generadores `tools/generate_polish_art.py` y `tools/generate_adventure_art.py` usa Python estándar e ImageMagick; no necesita Pillow ni servicios de IA.

Consulta el [reporte de entrega](docs/REPORTE-0.3.4.md). Las pruebas físicas y de teclado no sustituyen una sesión humana completa ni pruebas en otros equipos.
