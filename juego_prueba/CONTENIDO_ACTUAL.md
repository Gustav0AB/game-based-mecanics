# Contenido actual del juego

Documento de consulta para Obsidian. Refleja recursos y sistemas presentes en el proyecto; una mecánica existente puede seguir necesitando pulido visual.

## Mecánicas

| Sistema | Estado | Descripción |
|---|---|---|
| Movimiento | Implementado | Movimiento en ocho direcciones, caminar, correr, dirección relativa a la cámara y destino por clic sobre el terreno. |
| Cámara | Implementado | Cámara 3D superior con giro mediante mouse, teclado o control. |
| Combate | Parcial | Espada visible al equiparla, ataque fluido de doce cuadros, proyectiles, objetivo automático y daño físico/mágico/elemental. |
| Vida y maná | Implementado | HP, MP, curación, consumo de maná, muerte e interfaz de estado. |
| Estadísticas | Implementado | Fuerza, defensa, destreza, inteligencia, ataques, resistencias y bonificaciones de equipo. |
| Experiencia y nivel | Implementado sin contenido | El sistema mejora estadísticas y HP; no hay enemigos colocados actualmente. |
| Inventario | Implementado | Cantidades, selección, consumibles, equipar y desequipar desde el menú. |
| Equipo | Parcial | Siete ranuras y estadísticas funcionales; los visuales equipados aún requieren corrección. |
| Encantamientos | Implementado | Los objetos admiten nivel de encantamiento y valor adicional. |
| Elementos | Implementado | Fuego, agua, luz y tinieblas con daño, resistencias, almas, esencias y altares. |
| Interacción | Implementado sin contenido | Soporta señales, cofres, portales, altares, NPC y diálogos; el mapa limpio no coloca NPC. |
| Misiones | Implementado sin contenido | Objetivos, progreso, recompensas y panel; no hay misión activa en el mapa nuevo. |
| Guardado | Implementado | Apariencia, clase, inventario, equipo, progreso, escena y posición. |
| Creador de personaje | Retirado / etapa final | La escena y el arte anterior fueron retirados; se rehacerá desde cero al final. |
| Menú principal | Recreado | Menú nuevo con fondo animado y únicamente Jugar, Controles y Salir. |
| Mapa actual | Recreado | Pradera pequeña sin NPC ni enemigos, construida con tiles de césped/sendero, árboles, arbustos y rocas existentes. |
| NPC | Sin contenido | Los NPC anteriores fueron retirados; el próximo se diseñará desde cero a 48×64. |
| Enemigos | Parcial | Seis slimes verdes simples aparecen en los bordes, persiguen, atacan, reciben daño y entregan experiencia. |
| Biomas extremos | Futuro | Volcán y desierto exigirán resistencia del personaje, equipo especial, consumibles o encantamientos. |

## Objetos

| Categoría | Objeto | Descripción / efecto |
|---|---|---|
| Consumible | Poción | Restaura 30 HP. |
| Consumible | Poción de salud | Recupera 50 HP. |
| Consumible | Poción antigua | Restaura 60 HP. |
| Consumible | Poción de maná | Recupera 30 MP. |
| Arma | Espada básica | Arma inicial; ataque físico +5. |
| Arma | Espada de hierro | Ataque +5. |
| Arma | Arco básico | Ataque físico +5 y destreza +3. |
| Arma | Bastón básico | Ataque mágico +5 e inteligencia +3. |
| Pecho | Pechera de espadachín | Defensa +3 y HP +10. |
| Piernas | Pantalones de espadachín | Defensa +2. |
| Pecho | Pechera de arquero | Defensa +2 y destreza +2. |
| Piernas | Pantalones de arquero | Velocidad +2. |
| Pecho | Túnica básica | Defensa +2 y MP +10. |
| Piernas | Pantalones de mago | Inteligencia +2. |
| Accesorio | Amuleto del explorador | HP máximo +10. |
| Equipo elemental | Guantes de fuego | Ataque +2 y resistencia al fuego +10. |
| Equipo elemental | Botas de fuego | Velocidad +2 y resistencia al fuego +10. |
| Equipo elemental | Guantes de agua | Defensa +2 y resistencia al agua +10. |
| Equipo elemental | Botas de agua | Velocidad +2 y resistencia al agua +10. |
| Equipo elemental | Guantes de luz | Ataque mágico +2 y resistencia a luz +10. |
| Equipo elemental | Botas de luz | Defensa +2 y resistencia a luz +10. |
| Equipo elemental | Guantes de tinieblas | Ataque +2 y resistencia a tinieblas +10. |
| Equipo elemental | Botas de tinieblas | Ataque mágico +2 y resistencia a tinieblas +10. |
| Alma elemental | Alma de fuego | Equipa daño elemental de fuego +8. |
| Alma elemental | Alma de agua | Equipa daño elemental de agua +8. |
| Alma elemental | Alma de luz | Equipa daño elemental de luz +8. |
| Alma elemental | Alma de tinieblas | Equipa daño elemental de tinieblas +8. |
| Material | Esencia de fuego | Material elemental de fuego. |
| Material | Esencia de agua | Material elemental de agua. |
| Material | Esencia de luz | Material elemental de luz. |
| Material | Esencia de tinieblas | Material elemental de tinieblas. |
| Misión | Llave de las ruinas | Llave antigua todavía sin uso. |
| Misión | Gema extraña | Gema encontrada cerca de las ruinas. |

## Relaciones

```mermaid
flowchart LR
    J[Jugador] --> E[Estadísticas]
    J --> I[Inventario]
    I --> C[Consumibles]
    I --> Q[Equipo]
    Q --> E
    Q --> R[Resistencias elementales]
    Q --> A[Alma elemental]
    A --> D[Daño elemental]
    M[Misiones y cofres] --> I
    X[Experiencia] --> N[Nivel]
    N --> E
    B[Biomas extremos futuros] --> R
    B --> S[Equipo especial]
    B --> K[Encantamientos]
```

## Supervivencia futura por bioma

```mermaid
flowchart TD
    V[Volcán] --> H[Exposición al calor]
    D[Desierto] --> H
    H --> T{Resistencia suficiente}
    T -- Sí --> P[Exploración normal]
    T -- No --> G[Advertencia y penalización progresiva]
    Q[Equipo especial] --> T
    E[Encantamientos] --> T
    C[Consumibles temporales] --> T
    R[Resistencia base del personaje] --> T
```
