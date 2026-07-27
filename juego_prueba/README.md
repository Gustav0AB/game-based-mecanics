# Crónicas de la Pradera

Prototipo 2.5D en Godot 4. El proyecto inicia en `scenes/ui/main_menu.tscn` y
**Jugar** abre directamente `scenes/world/small_meadow.tscn`.

## Estado actual

- Personaje provisional conservado con movimiento y animaciones en ocho direcciones.
- Mapa pequeño de pradera recreado con césped, sendero, árboles, arbustos y rocas.
- Menú principal recreado con Jugar, Controles y Salir.
- Inventario, equipo, estadísticas, combate y guardado conservados.
- Creador de personaje, NPC, enemigos y mapas anteriores retirados para rediseñarlos.

## Controles

- WASD / flechas: mover.
- Clic izquierdo en el terreno: caminar al punto.
- Shift: correr.
- Rueda del mouse: acercar o alejar la cámara.
- Mouse derecho o Q/E: girar la cámara.
- Espacio: atacar.
- E / Enter: interactuar.
- Tab / I: inventario.

## Pruebas

```sh
/Users/gusdev/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/test_main_menu.gd
/Users/gusdev/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/test_ui_layout.gd
/Users/gusdev/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/test_player.gd
/Users/gusdev/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/test_combat.gd
/Users/gusdev/Downloads/Godot.app/Contents/MacOS/Godot --headless --path . --script tests/test_inventory.gd
```
