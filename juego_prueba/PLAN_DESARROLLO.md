# Plan de desarrollo y seguimiento

Última actualización: 2026-07-26

## Estado por etapas

| Etapa | Estado | Siguiente criterio |
|---|---|---|
| Limpieza del prototipo | Hecha | Se retiraron creador, NPC, enemigos, mapas y arte rechazado. |
| Personaje provisional | Hecha | Conservar el personaje 48×64 actual hasta la etapa final. |
| Menú inicial | Hecha | Menú nuevo con fondo animado, Jugar, Controles y Salir. |
| Mapa base | Hecha | Pradera pequeña nueva con tileset existente y sin enemigos. |
| Controles y cámara | Hecha | WASD, clic para moverse, carrera, giro y zoom con rueda. |
| Inventario y equipo | En curso | Pulir grid, uso, equipar/desequipar y representación visual. |
| Combate | En curso | Espada equipada y ataque de doce cuadros integrados; ampliar después a otras armas. |
| Enemigos | Parcial | Seis slimes normales nuevos rodean el mapa; ampliar gradualmente. |
| NPC | Pendiente | Diseñar y aprobar el primer NPC desde cero antes de integrarlo. |
| Mapas posteriores | Pendiente | Expandir solo después de aprobar el mapa base y su dirección visual. |
| Creador de personaje | Etapa final | Rehacer desde cero usando el estilo y escala aprobados. |

## Orden actualizado

1. Validar el mapa pequeño, menú, controles y personaje actual.
2. Terminar la interfaz clásica esencial, el inventario y el equipo visible.
3. Revisar visualmente la espada y el ataque actual; después ampliar por familia de arma.
4. Diseñar y aprobar un primer NPC 48×64; después crear los demás uno por uno.
5. Añadir nuevas familias de enemigos paulatinamente a partir del slime aprobado.
6. Crear mapas y contenido jugable por etapas.
7. Añadir minimapa, audio, VFX, balance, accesibilidad y guardado completo.
8. Implementar supervivencia para volcán y desierto cuando existan esos biomas.
9. Al final, rehacer el creador de personaje desde cero.

## Interfaz clásica — alcance aceptado

### Ahora, junto con inventario y equipo

- HUD superior izquierdo con nombre del personaje actual y barras dinámicas de HP y MP.
- Ventana conjunta de personaje e inventario con estadísticas actuales, grid de objetos y los siete slots de equipo ya existentes.
- Doble clic para equipar o desequipar; los consumibles mantienen su acción de uso.
- Drag & drop entre el inventario y slots compatibles usando la API nativa de `Control` de Godot.
- Detalle del objeto desde el inventario mediante clic derecho.
- Un único botón o atajo para mostrar y ocultar la ventana, conservando `Tab / I`.
- Reutilizar `HealthComponent`, `PlayerStats`, `InventoryComponent` y `EquipmentComponent`; no duplicar estado en la UI.

### Cuando vuelva a existir contenido que lo necesite

- Panel superior del objetivo y texto de daño flotante: pulirlos al integrar el primer enemigo nuevo.
- Minimapa: mantenerlo en la etapa futura ya prevista.
- Chat y activación con `Enter`: añadirlos solo cuando exista comunicación o contenido jugable que use chat.

### Descartado por ahora

- Nombre fijo “Ikaro”: mostrar el nombre guardado del personaje y conservar el valor provisional actual.
- Pestañas de inventario vacías para categorías futuras.
- Separar HUD, chat, inventario, personaje y drag & drop en módulos nuevos solo por una expansión hipotética.

## Reglas visuales

- Personajes y NPC: diseño pixel art coherente con el héroe provisional.
- Tamaño lógico solicitado a PixelLab: 32×64 o 48×64; usar 48×64 para igualar al personaje actual.
- Nunca aceptar personajes generados a 256×256 como sprites finales de juego.
- Entorno 2.5D: geometría 3D simple con texturas pixel art y filtro nearest.
- Aprobar una muestra pequeña antes de generar una familia completa.

La descripción detallada de estilo está en `DIRECCION_VISUAL_PERSONAJES.md`.

## Sistemas conservados

- Movimiento en ocho direcciones, carrera y destino por clic.
- Cámara giratoria y zoom con rueda.
- Vida, maná, estadísticas, experiencia y niveles.
- Combate cuerpo a cuerpo, proyectiles y daño elemental.
- Inventario, consumibles, equipo y encantamientos.
- Interacción, diálogo, cofres, portales, altares, misiones y guardado.

Estos sistemas se conservan aunque todavía no tengan contenido colocado en el mapa.

## Biomas extremos — etapa futura

- Volcán: exposición al calor y daño progresivo sin protección suficiente.
- Desierto: calor, deshidratación o agotamiento durante exploración prolongada.
- La resistencia podrá venir del personaje, equipo especial, consumibles o encantamientos.
- El HUD mostrará exposición y resistencia.
- Los valores se balancearán cuando existan los mapas; no antes.

## Criterio de cierre actual

- [x] Arte rechazado, NPC y enemigos retirados.
- [x] Creador de personaje retirado y aplazado.
- [x] Mapa anterior retirado.
- [x] Mapa pequeño nuevo creado con el kit de pradera.
- [x] Menú inicial recreado y sin “Escenario 1”.
- [x] Personaje actual y mecánicas principales conservados.
- [ ] Aprobar visualmente el mapa y menú nuevos.
- [ ] Terminar inventario/equipo visible.
- [ ] Diseñar el primer NPC nuevo.
