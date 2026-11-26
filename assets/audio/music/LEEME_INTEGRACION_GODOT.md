# Blocky Heroes — Música original 0.4.0

Incluye cuatro pistas instrumentales originales, pensadas para reproducirse en bucle en Godot Engine 4:

1. **01_Menu_Aventura_Brillante.ogg** — menú y selección de héroes. 140 BPM.
2. **02_Bosque_Saltarin_Salta_y_Brilla.ogg** — bosque, alegre y saltarina. 154 BPM.
3. **03_Fabrica_de_Trampas_Engranajes.ogg** — fábrica, rítmica e industrial. 148 BPM.
4. **04_Castillo_del_Caos_Batalla_Final.ogg** — castillo y jefe, dramática y veloz. 160 BPM.

Los archivos .ogg están diseñados como loops continuos. Los archivos .mid son versiones editables de la composición (algunos instrumentos dependen del soundfont). Se incluye un MP3 de muestra de la pista del bosque.

## Integración Godot

1. Copia los .ogg a `res://assets/audio/music/` dentro de tu proyecto.
2. Crea o reutiliza un autoload llamado `MusicManager` con un `AudioStreamPlayer` persistente.
3. Cambia de tema al abrir menú / bosque / fábrica / castillo, configurando `AudioStreamOggVorbis.loop = true` o la propiedad de importación equivalente en tu versión de Godot.
4. Usa un bus de audio `Music` separado de `SFX`. Comienza con Music a -14 dB y SFX a -4 dB, después balancea escuchando el juego.
5. Añade controles de volumen de música y efectos en Pausa/Ajustes; guarda preferencias en `user://`.
6. Evita superponer dos pistas. Puedes usar fundidos de 0.5 a 1 segundo al cambiar entre niveles.
7. Pausa y reanuda limpiamente la música con el juego; no reinicies el tema al morir/reaparecer.
8. Verifica el loop completo en un build exportado para Windows. El códec OGG se importa de forma nativa en Godot 4.

## Licencia

Composiciones originales creadas específicamente para Blocky Heroes. Sin melodías copiadas de videojuegos comerciales. Puedes usarlas y modificarlas en el proyecto. La interpretación/render fue sintetizada con un soundfont GM del sistema; verifica sus términos de distribución si vas a publicar comercialmente el audio. Los .mid permiten volver a renderizar con tu propio banco de instrumentos.

## Nota técnica

Loop de 32 compases en 4/4. Cada OGG fue renderizado con ciclos previos para preservar el decaimiento de las notas que cruzan el punto de repetición. El MP3 es solo para escuchar; para el juego usa OGG.
