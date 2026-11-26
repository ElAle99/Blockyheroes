# Entorno, pruebas y pendientes

Fecha: 2026-11-05. Windows. Carpeta inicial vacía; no existía proyecto que preservar. Las imágenes adjuntas al chat se usaron como guía visual; no se encontró una referencia como archivo local dentro de esta carpeta.

## Herramientas

| Herramienta | Resultado |
|---|---|
| Godot | 4.7.2 estable, ejecutado desde Descargas |
| Python | 3.12.10, ejecutado desde AppData/Local/Programs/Python/Python312; alias del PATH no funciona |
| ImageMagick | 7.1.2-34, ejecutado desde Program Files |
| Krita | Ejecutable encontrado en Program Files/Krita (x64)/bin; no se abrió su interfaz |
| Aseprite / LibreSprite | No encontrados en PATH y ubicaciones inspeccionadas |
| Tiled / LDtk | No encontrados en PATH y ubicaciones inspeccionadas |
| Plantillas Windows Godot | Ausentes para 4.7.2.stable |

No se instalaron herramientas ni se contrataron servicios. La ausencia en las rutas inspeccionadas no descarta instalaciones en otras ubicaciones.

## Resultado comprobado

- Importación y compilación GDScript tras corregir dos conflictos de tipado/API.
- Prueba automática `tools/smoke_test.gd`: 36 verificaciones aprobadas; salida 0. Menú; cuatro selecciones; primer y segundo salto; bloqueo del tercero; tres estrellas/peligros por nivel; recolección; daño; invulnerabilidad; metas; transiciones; victoria; derrota por tiempo.
- Estas verificaciones invocan parte de la lógica directamente; no prueban por sí solas accesibilidad completa, controles físicos ni equilibrio.
- Capturas gráficas reales de menú, bosque, fábrica y castillo con OpenGL/NVIDIA. Menú y bosque inspeccionados visualmente.
- Paquete PCK generado. Copia del motor/editor instalada más PCK ejecutada en Windows con salida 0, tanto headless como con gráficos. No equivale a una exportación release.
- Exportación release intentada: falló por ausencia de las plantillas. Evidencia: `export.log`.
- El entorno registra errores de certificados y escritura de cachés/configuración fuera del workspace. No impidieron las pruebas del juego; quedan registrados.

## Pendiente para el juego solicitado

1. Validar cada recorrido manualmente, salto por salto; cámara suavizada, checkpoints y temporizador ajustado.
2. Reemplazar dibujo procedural por sprites y seis animaciones diferenciadas por héroe; acercar fondos, personajes e interfaz a la calidad de las referencias.
3. Separar datos y escenas de niveles; dar geometría propia a cada mundo y conectar Tiled/LDtk si se decide usarlo.
4. Implementar cajas empujables, mecanismos exclusivos de Trix, rebote propio de Bloop, sierras, fuego, bloques móviles peligrosos y jefe final. Actualmente hay pinchos/lava, patrullas simples y plataforma activable; no son implementaciones finales de todos los enemigos solicitados.
5. Añadir sonidos, música, opciones y guardado. Cooperativo de las diapositivas no implementado.
6. Completar pruebas de recorrido, daño por todos los peligros y transporte sobre plataformas.
7. Instalar plantillas oficiales coincidentes y obtener release optimizada. No hace falta instalar software adicional para probar la base actual.

## Preparar exportación final

En Godot: Editor → Administrar plantillas de exportación → instalar las plantillas que coincidan exactamente con 4.7.2 estable. Su descarga/instalación queda pendiente; no se ejecutó ningún instalador.

Una vez disponibles, desde PowerShell en la raíz:

```powershell
& "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --export-release 'Windows Desktop' build/BlockyHeroes.exe
```

Para repetir las pruebas:

```powershell
& "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe" --headless --path . --script tools/smoke_test.gd
```
