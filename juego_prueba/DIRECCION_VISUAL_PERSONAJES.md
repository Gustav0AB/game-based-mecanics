# Dirección visual de personajes

Referencia aprobada: `assets/characters/character.gif`, usando únicamente los cuadros 1–7. El cuadro 0 se descarta porque tiene otra resolución visual, sombreado y anatomía.

## Personaje de referencia

Joven aventurero de apariencia andrógina y silueta ágil. Cabello muy abundante, corto y escalonado, de color blanco plateado con sombras lavanda; flequillo largo que enmarca y cubre parcialmente el rostro. Chaqueta corta rojo carmesí sobre camiseta o coraza ligera negra, cuello o pañuelo rojo, pantalones ajustados azul petróleo oscuro, cinturón utilitario con pequeñas bolsas, brazales segmentados gris acero, guantes sin dedos y botas negras altas. Sin arma visible.

Proporciones compactas de RPG: aproximadamente cuatro cabezas y media de altura, cabeza y cabello grandes, torso corto, piernas legibles y manos simplificadas. La identidad debe conservarse en las ocho direcciones: mismo volumen de cabello, altura, ancho de hombros, ropa, colores y posición de accesorios.

## Estilo común para jugador y NPC

- Tamaño de generación obligatorio: figura de `48×64 px` mediante `image_size: 48×64`.
- El modo Pro de PixelLab exporta esta configuración sobre un lienzo transparente de `124×124 px`. Todos los NPC usarán ese mismo lienzo, figura, punto de apoyo y escala de importación.
- No generar personajes a `256×256` ni escalar automáticamente cada archivo según su lienzo.
- Pixel art moderno de 32 bits con píxeles deliberadamente grandes y nítidos.
- Sin suavizado, desenfoque, interpolación ni detalle fotográfico.
- Contorno oscuro selectivo de uno o dos píxeles.
- Sombreado plano por grupos de color, con pocos niveles de luz y sombra.
- Vista ortográfica baja desde arriba, propia de un RPG 2.5D.
- Personaje completo centrado, pies visibles, fondo transparente y margen uniforme.
- Misma escala de píxel, anatomía y punto de apoyo en todas las direcciones.
- Paleta natural y contenida; cada NPC puede cambiar silueta, ropa y colores sin cambiar la técnica.

## Prompt base para NPC

```text
Original [rol y edad aparente] NPC for a fantasy 2.5D action RPG, [rasgos físicos],
[cabello], [ropa y accesorios], compact four-and-a-half-head RPG proportions,
large readable hair and clothing shapes, crisp modern 32-bit pixel art, deliberate
large pixel clusters, hard one-to-two-pixel selective dark outline, flat controlled
shading with few color levels, low top-down orthographic view, identical anatomy,
scale, palette and equipment across all eight directions, full body centered with
feet visible, transparent background, no text, no scenery.
```

## Reglas para el futuro creador

La base del creador deberá respetar esta escala y técnica. Cuerpo, cabello, ojos, ropa y equipo deben diseñarse sobre el mismo punto de apoyo y lienzo. Ninguna opción podrá cambiar el tamaño de píxel, la perspectiva ni la altura total. La base nueva se aprobará primero en ocho direcciones antes de generar animaciones.

## Validación obligatoria

Antes de aceptar un NPC se compararán juntas sus ocho rotaciones. Se rechazará si una dirección cambia de resolución aparente, anatomía, tamaño, ropa o sombreado. La vista sur no se reutilizará automáticamente cuando provenga de una imagen con estilo diferente.
