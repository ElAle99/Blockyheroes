# Blocky Heroes 0.3.4 — Corazones de recuperación

Se añaden **39 corazones nuevos**: 13 en Bosque Saltarín, 12 en Fábrica de Trampas y 14 en Castillo del Caos. Permanecen los corazones secretos y el dispensador renovable del jefe que ya existían.

Se distribuyen junto a puntos de control, filtrando huecos, agua/lava, prensas, láseres, engranajes, troncos, robots, barreras y otros objetos cercanos. Sus coordenadas se registran en `v0.3.4/hearts-audit.json`. El terreno, distancias, estrellas, poderes, obstáculos, tres tramos y música de 0.3.3 se conservan.

Cada corazón recupera una vida y respeta el máximo de tres corazones, o cuatro para Bloop. Si el héroe está sano, no lo consume: puede regresar después. Los nuevos corazones se consumen una vez y no se duplican por reaparecer en un checkpoint. Reiniciar todo el nivel los restaura. La curación tiene brillo rosado, partículas, sonido, indicador +1 y pulso del HUD; el dibujo aumenta de 38 a 50 píxeles para distinguirlo mejor.

## Verificación

`hearts_test.gd`: 228 comprobaciones de distribución y suelo, recogida física con los cuatro héroes en los tres niveles, vida llena, límite de salud, protección contra cobro doble, persistencia tras checkpoint y separación de estrellas/monedas.

`hearts_graphics.gd`: nueve comprobaciones gráficas sobre el PCK exportado, con capturas antes/después y recogida caminando en cada escenario. Los escenarios gráficos colocan al héroe para mostrar el objeto; no se presentan como recorridos completos.

Se repiten las suites anteriores y doce recorridos físicos completos con todos los personajes sobre el ejecutable exportado. Se exigen las tres estrellas, mecanismos, jefe derrotado y llegada al portal. Las pruebas mantienen daño y reintentos normales. La música y su implementación no se modifican; se repiten las pruebas breves de reproducción y preferencias, conservando como referencia explícita la reproducción íntegra ya validada en 0.3.2.

Resultado final: 1963 comprobaciones aprobadas y doce recorridos completos. El portable extraído abrió y renderizó el menú con salida 0 y huella coincidente.

Resumen y huella final en `v0.3.4/validation-summary.json`; tiempos en `routes-table.md`. El número de comprobaciones de posiciones de monedas pasa de 319 a 318 porque se evita una coincidencia con un corazón; las aserciones de comportamiento permanecen.

## Entrega

Respaldo antes de modificar: `backups/BlockyHeroes-before-0.3.4-20261106-001945.zip`. Se conservan ejecutable y ZIP 0.3.3. Nueva release Windows x86_64 con PCK embebido en `build/windows-v0.3.4/BlockyHeroes.exe`, portable y fuente en `dist/`. Se verifican CRC, SHA-256 y arranque desde el ZIP extraído. No se instalan herramientas ni se usan servicios de pago.

Pendiente: valoración humana de cuántos corazones resultan ideales para la dificultad deseada. La curación y la finalización se verifican automáticamente; no se afirma una sesión humana completa de equilibrio.
