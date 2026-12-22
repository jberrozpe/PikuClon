# Reglas de estilo ¡Piku Chispazo! (v3 · Cel-Shading Ilustrado)

> Versión 3.0 · documento normativo unificado. Toda pieza de arte 2D/SVG nueva o rediseñada debe cumplirlo. Para modelos y representación 2.5D, aplicar también [ESTILO_25D.md](ESTILO_25D.md) en su ámbito.
> Se valida automáticamente con `python tools/validar_estilo.py`.

Objetivo estético: **estética limpia estilo Pikuniku, pero con detalle expresivo y volumen claro en las formas creado a partir de trazos homogéneos y capas planas de color (cel-shading en 2–3 tonos)**.

---

## 1. Color y Volumen (Cel-Shading plano)

- **Volumen en 2–3 tonos sólidos por elemento principal:**
  1. **Color base** vibrante y limpio (coherente con el bioma).
  2. **Sombra cel-shaded** (media luna, franja lateral o sombra bajo alero): el mismo tono oscurecido un **18–25%**, en forma sólida (sin `opacity` ni degradados).
  3. **Brillo / luz superior-izquierda**: arco fino o bisel del mismo tono aclarado un **18–30%** (o reflejo diagonal limpio en cristales y metales).
- **Prohibido el negro puro** (`#000000`, `#000`). La tinta oscura más profunda es `#1D1E26` o `#2B2D42` (ojos/pupilas).
- **Prohibidos los degradados** (`<linearGradient>`, `<radialGradient>`), filtros (`<filter>`) y atributos `style=`.

---

## 2. Trazo homogéneo y redondeado

- **Contorno tintado obligatorio** en todas las formas exteriores principales: tono base oscurecido un **35–45%** (ej. rojo `#E8434A` → `#A82830`, madera `#A86E3E` → `#5E3A1E`, nieve `#F4F9FF` → `#7FA3C2`, piedra `#7D788E` → `#464154`).
- **Grosor estándar en formas rellenas:** **`1.8–2.5 px`** (estándar **`2.0–2.2 px`**).
- **Trazos sin relleno (`fill="none"`):** patas, brazos, reflejos y costuras **`2.0–4.5 px`**.
- **Remates siempre redondeados:** `stroke-linecap="round"` y `stroke-linejoin="round"` en todos los trazos (o heredados en un grupo raíz `<g>`).

---

## 3. Forma, Proporción y Personajes

- **Presupuesto de formas:** hasta **28 primitivas** en personajes, enemigos y props con cel-shading; hasta **48 primitivas** en edificios y escenas complejas.
- **Personajes:**
  - Cuerpo elástico expresivo con brillo superior y sombra inferior sutil.
  - Ojos claros y expresivos (`#2B2D42` o `#1D1E26` con pequeño destello blanco `#FFFFFF` cuando encaje).
  - **Dibujos originales de Elia** (`elia_pastor.svg`, `maestro_karate.svg`, `alcalde.svg`, `npc.svg`): se respeta al 100% su diseño original, normalizando trazos `round` y añadiendo volumen cel-shaded sutil.
- **Arquitectura y Naturaleza:**
  - Edificios con sombra proyectada bajo el tejado, tejas/tablas limpias, ventanas con reflejo diagonal y puerta enmarcada con pomo.
  - Árboles y rocas con masa base, sombra inferior/derecha y copa o faceta iluminada, todos con contorno tintado homogéneo.

---

## 4. Prohibido (falla automáticamente en `validar_estilo.py`)

`<text>`, `<linearGradient>`, `<radialGradient>`, `<filter>`, `<image>`, `style=`, `stroke-dasharray`, `#000000` / `#000`, `opacity < 0.35`, contornos fuera de rango, o trazos sin `round`.

---

## 5. Validación automática

```bash
python tools/validar_estilo.py            # revisa sprites y vestuario
python tools/validar_estilo.py --escenas  # + repetición en niveles
```
