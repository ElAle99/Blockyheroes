# Blocky Heroes 0.2.0

Juego de plataformas 2D para Windows x86_64, creado con Godot 4.7.2 y GDScript. Cuatro héroes, tres mundos, estrellas, secretos y un enfrentamiento final. Versión local sin cuentas ni servicios de pago.

## Jugar en Windows

Descomprime **BlockyHeroes-v0.2.0-Windows.zip** y abre **BlockyHeroes.exe**. La exportación release incluye los recursos dentro del ejecutable; no necesita el editor, Python ni el archivo PCK del prototipo anterior. Conserva la carpeta `LICENSES` del ZIP al redistribuir.

En este workspace, la versión actual está en `build/windows/BlockyHeroes.exe`. El ejecutable situado directamente en `build/` pertenece al prototipo 0.1 y se conservó como histórico.

1. Selecciona a Niko, Luma, Bloop o Trix.
2. Pulsa **Elegir aventura** y entra en Bosque Saltarín.
3. Recoge las tres estrellas y alcanza el portal. Completar cada nivel desbloquea el siguiente.
4. En fábrica/castillo, pulsa E cerca del interruptor para abrir la compuerta. En el castillo debes derrotar al Cubo Corrupto antes de salir.

| Control | Acción |
|---|---|
| A/D o flechas | Moverse |
| Espacio | Salto y doble salto |
| Shift | Caminar con precisión |
| E | Activar mecanismos, empujar cajas y romper cajas rosas |
| Esc / P | Pausa / continuar |
| R | Reiniciar el nivel |
| M | Silenciar / activar música y efectos |
| F11 | Pantalla completa / ventana |

Niko es el más rápido. Luma salta más alto. Bloop tiene cuatro corazones y rebota más al pisar enemigos. Trix empuja con mayor fuerza y activa mecanismos desde más lejos. Todos pueden completar los tres mundos.

El Cubo alterna disparos con descanso. Esquiva el fuego y salta sobre él cuando brille azul. Las plataformas laterales permiten preparar el salto. Los corazones secretos recuperan salud y suman puntos; las banderas activan checkpoints.

## Progreso y puntuación

El juego guarda niveles desbloqueados, mejores resultados y diez récords locales en `%APPDATA%/Godot/app_userdata/Blocky Heroes/progress_v2.json`. Al reiniciar se conservan esos datos. La puntuación combina estrellas, salud restante, tiempo y secretos. No se envían datos a Internet.

## Proyecto y herramientas

Abre `project.godot` con Godot **4.7.2 estable** y pulsa F5. Las imágenes PNG y el audio ya están incluidos. Los SVG editables están en `assets/source/` y el generador local en `tools/generate_art.py` (Python estándar + ImageMagick). No hace falta Pillow para ejecutar ni regenerar los recursos.

```text
assets/characters   hojas PNG: 9 animaciones × 6 frames por héroe
assets/enemies      Pinchín, Bot Travieso y Cubo Corrupto
assets/world        fondos, tiles y decoraciones
assets/ui           logotipo
assets/audio        música y efectos originales sintetizados
assets/source       ilustraciones SVG editables
levels/levels.gd    recorridos y posiciones de objetos
scripts/components plataformas TileMapLayer, enemigos, jefe, cajas, lava y efectos
scripts/systems    arte, interfaz, sonido, fondo y progreso
tests/              sistemas, recorridos, UI y prueba gráfica
tools/              generación, regresión, verificación, exportación y ZIP
captures/v0.2.0/    capturas reales de Godot y de la release
docs/               resultados y evidencia
```

Para repetir las comprobaciones desde PowerShell:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tools/verify.ps1 -Graphics
powershell -NoProfile -ExecutionPolicy Bypass -File tools/build.ps1
& "$env:LOCALAPPDATA/Programs/Python/Python312/python.exe" tools/package.py
```

`verify.ps1` acepta `-Godot ruta/al/motor.exe`; `build.ps1` requiere las plantillas oficiales coincidentes en `.tools/templates/`. El ZIP del proyecto no incluye el motor ni las plantillas descargadas. Consulta su preparación en [el reporte](docs/REPORTE-0.2.0.md).

## Estado y créditos

Los doce recorridos héroe/nivel se completaron mediante física real; se añadieron comprobaciones de teclado, interfaz, persistencia, colisiones y jefe. Consulta [resultados y límites de las pruebas](docs/REPORTE-0.2.0.md).

El arte es original, generado localmente a partir de ilustraciones SVG propias y rasterizado a PNG. Conserva colores, accesorios y personalidad de las referencias; **no reproduce su acabado ilustrado profesional ni se presenta como una copia exacta**. Música y efectos fueron sintetizados para el proyecto. Godot se distribuye bajo MIT; sus avisos oficiales se incluyen en la release. No se usaron servicios de IA de pago ni recursos de stock sin licencia.
