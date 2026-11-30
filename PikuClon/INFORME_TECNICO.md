# Informe Técnico — PikuClon (Godot 4)

## 1. Niveles de Alemania e Inglaterra

Ninguno de los niveles del proyecto utiliza `TileMap` ni `TileMapLayer`. Ambos niveles están construidos con nodos `StaticBody2D` (con `CollisionShape2D` / `CollisionPolygon2D`) y visuales `ColorRect` / `Polygon2D`, decorados en tiempo de ejecución por `scripts/decorar_terreno.gd` y `scripts/fondo_colinas.gd`.

- **Alemania (Selva Negra)**: `res://escenas/nivel_selva_negra.tscn`
  - **Nodos de mapa**: `StaticBody2D` (`Suelo`, `ParedIzquierda`, `ParedDerecha`, `PlataformaCaja`, etc.) + `Paisaje` (`fondo_colinas.gd`, `estilo = "selva"`) + `Terreno` (`decorar_terreno.gd`, `material = "selva"`).
  - **Tamaño aproximado actual**: `1800 px` de ancho (`camara_limite_derecho = 1800`, `Fondo` de `0` a `1800`), vertical de `-120` a `648` (`Fondo` desde `-150` a `648`).
  - **Capas visuales y de colisión**: No hay `collision_layer` ni `collision_mask` personalizados en el `.tscn` (usan la capa/máscara por defecto `1`). Visualmente los bocadillos/indicadores de NPC usan `z_index = 10` y el resto se ordena por jerarquía de árbol (`Fondo` → `Paisaje` → `Decoracion` → plataformas/objetos → `Jugador`).

- **Inglaterra (Campiña Inglesa)**: `res://escenas/nivel_inglaterra.tscn`
  - **Nodos de mapa**: `StaticBody2D` (`Suelo`, `ParedIzquierda`, `ParedDerecha`, `Rampa` con `CollisionPolygon2D`, `PlataformaMeta`, etc.) + `Path2D` (`RizoCamino`) + `Paisaje` (`estilo = "pueblo"`) + `Terreno` (`material = "hierba"`).
  - **Tamaño aproximado actual**: `2400 px` de ancho (`camara_limite_derecho = 2400`, `Fondo` de `0` a `2400`), vertical de `-260` a `648` (`Fondo` desde `-260` a `648`).
  - **Capas visuales y de colisión**: Sin `collision_layer` / `collision_mask` personalizados (capa `1` por defecto). Orden visual por árbol (`Indicador`/`Bocadillo` con `z_index = 10`).

---

## 2. Mecánicas del jugador

- **Script principal**: `res://scripts/jugador.gd` (apoyado por `res://scripts/componentes/sistema_patada.gd` y `res://scripts/componentes/cinematica_elastica.gd`).

| Mecánica | Funciones / Métodos | Estados / Variables / Señales |
| :--- | :--- | :--- |
| **Caminar** | `_physics_process()` (`Input.get_axis("mover_izquierda", "mover_derecha")`), `_animar_personaje()`, `move_and_slide()` | `velocidad_maxima`, `aceleracion_suelo`, `friccion_suelo`, `aceleracion_aire`, `friccion_aire`, `direccion_mirada`, `tiempo_caminar` |
| **Saltar** | `_hacer_salto(false)` (acción `"saltar"`) | `velocidad_salto`, `temporizador_coyote`, `_temporizador_buffer_salto`, `estaba_en_suelo`, `_saltos_usados` |
| **Doble / Triple salto** | `_hacer_salto(true)`, `_max_saltos()` | `_saltos_usados`, `velocidad_doble_salto`, `GameState.doble_salto_aprendido` (+1 salto), `GameState.genio_completado` (+1 salto = triple salto) |
| **Patada normal** | `_ejecutar_patada()`, `_golpear_zona("normal" / "aereo")`, `SistemaPatada.golpear_zona()` | Acción `"patada"`, `temporizador_patada`, `temporizador_anim_patada`, `zona_patada`, señal `SistemaPatada.patada_impactada(objetivo, posicion, tipo, intensidad)` |
| **Super patada (Patada voladora)** | `_ejecutar_patada_voladora()`, `_golpear_zona("voladora")` | Requiere `!is_on_floor()` y `GameState.patada_voladora_aprendida`; `impulso_patada_voladora`, `enfriamiento_voladora`, `_estela_restante` |
| **Rodar (Bolita)** | `_physics_process()` (acción `"agacharse"`), `_actualizar_colision_bolita()` | `en_bolita`, `velocidad_rodar`, `friccion_rodar` |
| **Grito gutural** | `_ejecutar_grito()` (acción `"grito"`, llama `recibir_grito(direccion_mirada)` en grupos `"destruible"` y `"enemigo"`) | `GameState.grito_aprendido`, `radio_grito`, `enfriamiento_grito`, `_cd_grito` |
| **Poder del frío** | `_ejecutar_hielo()` (acción `"hielo"`, llama `congelar(4.5)` en grupo `"enemigo"`) | `GameState.hielo_aprendido`, `radio_hielo`, `enfriamiento_hielo`, `_cd_hielo` |
| **Talismán protector** | `_activar_talisman()` (acción `"talisman"`), comprobado en `recibir_dano()` | `GameState.talisman_obtenido`, `escudo_activo`, `_escudo_restante`, `duracion_escudo`, `enfriamiento_talisman`, `_cd_talisman`, `_burbuja` |
| **Antorcha / Lámpara** | `_crear_lampara()`, `_actualizar_lampara()` (acción `"alternar_luz"`, llama `GameState.alternar_objeto_mano()`) | `GameState.objeto_mano_sacado`, `GameState.obtener_equipado("lampara")`, `_objeto_mano`, `_luz_mano` (`luz_portatil.gd`) |

---

## 3. Sistema de misiones y diálogos

- **Implementación de misiones**:
  - **Sistema principal (activo en los niveles)**: Basado en scripts individuales en escena (un script por NPC/objeto) que leen y mutan banderas booleanas y contadores directamente en `res://scripts/game_state.gd`. No usa plugins externos.
  - **Sistema modular paralelo (en desuso en los niveles actuales)**: Existe una arquitectura basada en recursos `.tres` (`mision_data.gd`, `gestor_misiones.gd`, `npc_mision_modular.gd`), con un recurso de ejemplo en `res://recursos/misiones/mision_carta_pueblo.tres`, pero las escenas actuales siguen usando scripts dedicados.
- **Dónde se guardan los diálogos de los NPCs**:
  - En los niveles actuales están hardcodeados como `const DIALOGO_INICIAL`, `DIALOGO_ESPERANDO`, `DIALOGO_FINAL` (`Array[String]`) dentro de cada script de NPC (ej. `scripts/npc_enanito.gd`, `scripts/npc_ingles.gd`).
  - Existen también recursos `.tres` de ejemplo en `recursos/dialogos/` (`ejemplo_alcalde_*.tres`) para el sistema modular (`SecuenciaDialogoData`).
- **Cómo se activa el cambio al siguiente nivel**:
  - **Viaje entre mundos**: Mediante `scripts/globo_viaje.gd` (`DESTINOS`), que comprueba la bandera `"requisito"` de `GameState` (ej. `vaca_completada` → Alemania, `enanito_completado` → Inglaterra, `ingles_completado` → Japón) y llama a `GameState.ir_a_escena(ruta, punto)`.
  - **Portales / Puertas en escena**: Mediante `scripts/puerta_transicion.gd` (con `escena_destino`, `punto_aparicion_destino` y `requiere_bandera`) y `scripts/puerta_casa.gd`, que también llaman a `GameState.ir_a_escena(...)`.

---

## 4. Estado Global (Autoloads)

Definidos en `project.godot`:

1. **`GameState`** (`res://scripts/game_state.gd`): Guarda todo el estado persistente en `user://partida.cfg`:
   - **Habilidades desbloqueadas**: `doble_salto_aprendido`, `patada_voladora_aprendida`, `grito_aprendido`, `hielo_aprendido`, `talisman_obtenido`, `lampara_obtenida`, `objeto_mano_sacado`, además de `genio_completado` (habilita el triple salto).
   - **Ropa / objetos de vestir**: `vestuario_desbloqueado` y `vestuario_equipado` (diccionarios con claves `"sombrero"`, `"gafas"`, `"guantes"`, `"corbata"`, `"camisa"`, `"lampara"`).
   - **Progreso de misiones y juego**: `piezas_brillantes`, `vidas`, `sellos_recogidos`, `sellos_completados`, `deseos_recogidos`, `cueva_abierta`, `boss_derrotado`, `juego_completado`, y banderas/contadores por zona/NPC (`hablo_con_*`, `*_recogida`, `*_completado/a`, `tablones_rotos`, `dianas_golpeadas`, `rocas_rotas`, `yetis_congelados`, `leccion_*_completada`, `escena_guardada`, `pos_guardada`, `zona_actual`, `punto_aparicion`).
2. **`MapaUI`** (`res://escenas/mapa_ui.tscn`): UI del mapa mundial (`M`), lee `GameState.zona_actual` y banderas de misión.
3. **`ArmarioUI`** (`res://escenas/armario_ui.tscn`): UI del armario (`C`/`Tab`) para equipar `vestuario_desbloqueado`.
4. **`HudUI`** (`res://escenas/hud_ui.tscn`): HUD de vidas, piezas, atajos y progreso de lecciones.
5. **`MusicaManager`** (`res://scripts/musica_manager.gd`): Solo estado interno de reproducción (`_tema_actual`, `_ultima_escena`, `_ultimo_completado`).
6. **`Pantalla`** (`res://scripts/pantalla.gd`): Solo `pantalla_completa: bool`.
7. **`PausaUI`** (`res://escenas/pausa_ui.tscn`): Menú de pausa (`Esc`).
8. **`ControlesTactiles`** (`res://scripts/controles_tactiles.gd`): Solo estado efímero de botones/dedos táctiles.

---

## 5. Prefabs y obstáculos existentes

### Escenas reutilizables (`.tscn` en `escenas/`)

- **Transiciones / Viaje**: `puerta_transicion.tscn` (portal entre escenas), `globo_viaje.tscn` (selector de niveles).
- **Botones y puertas**: `interruptor.tscn`, `puerta.tscn` (puerta activable por interruptor).
- **Plataformas y ayudas**: `nube_plataforma.tscn`, `seta_trampolin.tscn`, `vapor_ascendente.tscn`.
- **Enemigos / Jefe**: `boss.tscn`.
- **NPCs / Objetos**: `npc.tscn`, `npc_pastor.tscn`, `objeto_mision.tscn`, `ali_baba.tscn`, `don_quesito.tscn`, `genio.tscn`, `maestro_karate.tscn`, `maestro_lama.tscn`.

### Elementos reutilizables solo mediante script (sin `.tscn` propio)

Se instancian como nodos con script directamente dentro de cada nivel:

- **Enemigos**: `enemigo.gd`, `bicho.gd`, `scripts/ia/enemigo_modular.gd`
- **Plataformas móviles**: `plataforma_movil.gd`
- **Rompibles**: `roca_patada.gd`, `destruible_grito.gd`, `jarron_rompible.gd`
- **Zonas de daño / trampas**: `poza_lava.gd`, `arena_movediza.gd`, `trampilla_suelo.gd`
- **Transiciones de casa**: `puerta_casa.gd`
