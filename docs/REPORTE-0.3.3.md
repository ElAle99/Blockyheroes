# Blocky Heroes 0.3.3 — Aventura Ágil

Actualización solicitada para reducir las zonas y hacer el juego más directo. Respaldo previo: `backups/BlockyHeroes-before-0.3.3-20261106-000423.zip`. El ejecutable y los paquetes 0.3.2 permanecen intactos.

## Ritmo y longitud

| Nivel | Antes | Ahora | Reducción |
|---|---:|---:|---:|
| Bosque Saltarín | 108000 px | 66000 px | 38,9 % |
| Fábrica de Trampas | 114000 px | 70000 px | 38,6 % |
| Castillo del Caos | 120000 px | 74000 px | 38,3 % |

Cada nivel pasa de ocho zonas a **tres tramos**. HUD y señales utilizan los mismos cortes: primer tramo hasta el 33 %, segundo hasta el 70 % y último hasta la meta. Los avisos de mecanismos se presentan como desafíos, sin anunciar más zonas.

Se acortan los desplazamientos entre encuentros y se reduce la densidad de obstáculos de relleno: el espaciado de candidatos repetidos pasa de 900 a 1500 unidades de diseño. Permanecen los desafíos principales del bosque, fábrica y castillo, sus cinco poderes, trampas, enemigos, mecanismos, persecución/alarma y jefe final. Se mantienen las tres estrellas principales, los checkpoints, el regreso asistido y la meta visible. No se cambia el movimiento del personaje ni se añade carrera automática.

Las terrazas de estrellas cuentan con margen libre de obstáculos repetidos. En el Castillo se mantiene una separación física de 430 píxeles entre la corriente y el sello de planeo: comprimir posiciones sin proteger esa distancia dejaba el punto de ascenso dentro de la barrera. Las pruebas de planeo y de los cuatro héroes validan el ajuste.

El objetivo de ritmo pasa a **3–5 minutos por nivel**, con límites permisivos de 7, 7:30 y 8 minutos. Los tiempos reales de recorridos automatizados se adjuntan en `v0.3.3/routes-table.md`; no equivalen a una sesión humana ni garantizan un tiempo exacto para cada jugador.

## Validación

Se ejecutan de nuevo las suites de movimiento, poderes, enemigos, mecanismos, estrellas, portal, progreso, UI y sonido; también los doce recorridos físicos con cuatro héroes y tres niveles sobre la exportación. Deben recoger las tres estrellas, superar mecanismos y derrotar al jefe para terminar en el portal. Conservan daño y reintentos normales. El conductor de pruebas ahora mantiene su objetivo de recoger un poder al retroceder: evita una oscilación artificial alrededor de su umbral de búsqueda, sin teletransportes ni cambios de salud.

Las comprobaciones individuales de monedas disminuyen porque hay menos plataformas y objetos opcionales; se mantienen las comprobaciones de recogida, separación de estrellas, guardado y accesibilidad geométrica. No se eliminan pruebas de funcionalidad para ocultar fallos. Resultado final: 1727 comprobaciones nuevas aprobadas y 12/12 recorridos completos. Los tiempos por nivel fueron de 195,3 a 282,5 segundos (aproximadamente 3:15–4:43), incluidos reintentos normales. El ZIP extraído abrió y renderizó el menú con salida 0. El resumen generado contiene el recuento exacto y rechaza errores o recorridos incompletos.

La música, los OGG y MusicManager no se modifican. Se repiten las 42 comprobaciones de sonido y sus bucles breves, también desde el PCK nuevo. La auditoría de reproducción completa de las cuatro canciones procede de 0.3.2 y se conserva como referencia explícita, sin sumarla como una nueva ejecución en esta entrega. Los SHA-256 de los OGG coinciden; buses independientes, preferencias y continuidad se conservan.

Capturas gráficas de inicio, mitad, meta, resultados y ajustes de sonido en `captures/v0.3.3/`. Las capturas preparadas son evidencia visual; la prueba de terminación proviene de los recorridos físicos. Se conserva el chequeo de las tres resoluciones anteriores.

## Entrega

Godot 4.7.2, release Windows x86_64 con PCK embebido. Ejecutable nuevo en `build/windows-v0.3.3/`, ZIP portable y ZIP del proyecto en `dist/`. Se comprueban CRC, huella del ejecutable y apertura desde el ZIP extraído. No se instalan herramientas ni se utilizan servicios de pago.

Pendiente: revisión humana del ritmo y la diversión. El jugador conserva libertad de explorar y puede tardar más si busca todos los secretos. Los resultados previos se conservan, aunque sus tiempos pertenecen a recorridos más largos.
