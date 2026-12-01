# Tópicos Avanzados de Programación — Unidad de dispositivos móviles

Dos aplicaciones Flutter **separadas**, hechas como práctica ligera para demostrar
UI/UX en móvil: sin backend, sin red, sin login. Todo lo que se ve está pensado
para poder señalarse en clase y explicarse.

| App | Para quién | Qué enseña | Lenguaje visual |
| --- | --- | --- | --- |
| **Cuenta Clara** | Niños de preescolar (4-6 años) | Bucle de interacción: entrada → feedback inmediato → resumen | Luminoso, saturado, redondeado, con mascota y movimiento |
| **Presente** | Personal y alumnos de universidad | Datos y lista: formulario, estados, gestos, deshacer | Papel, navy, burdeos y latón; serif y movimiento discreto |

## El argumento de la práctica

Las dos apps **comparten la misma arquitectura y las mismas reglas de ingeniería**,
y aun así no se parecen en nada. Eso es el punto:

> El diseño se deriva del público, no del gusto del desarrollador ni de la moda.

Un niño de preescolar no lee instrucciones, no tolera texto denso y necesita
confirmación inmediata y afectiva. Un docente universitario espera densidad,
jerarquía y una interfaz que no lo trate como novato. **Mismo código, dos lenguajes
visuales opuestos, y cada decisión justificable.**

Lo que **no** cambia con el público, porque es ingeniería y no estética:

- Prevención de error antes que mensaje de error.
- Feedback que no depende de un solo canal (color + forma + texto + háptica).
- Acciones destructivas reversibles en lugar de diálogos de confirmación.
- Estado derivado, nunca contadores duplicados.
- Layout que sobrevive a la letra del sistema al 200%.

## Sistemas de diseño

**Cuenta Clara — `Kids`** (`lib/presentation/theme/kids_theme.dart`)

```
canvas #FFF7E8 · skyTop #BFE9FF · surface #FFFFFF
ink #3B2F2A · inkSoft #7A6A62
sun #FFC93C · coral #FF6B6B · grass #46C878 · grape #9B5DE5 · sky #3EC6F0
radios 28/22/36 · movimiento 160/240/700 ms · tipografía Baloo 2
```

Firma visual: **sticker** — borde de 3 px y sombra sólida sin difuminado. La tarjeta
elegida se rellena del color de su operación con texto en tinta (contraste ~9:1);
nunca texto de acento sobre blanco, que es donde el amarillo y el cian se caen.

**Presente — `Campus`** (`lib/presentation/theme/campus_theme.dart`)

```
paper #FAF7F2 · surface #FFFFFF · ink #12233B · inkSoft #5A6B80 · rule #E4DED3
burgundy #7A1F2B · brass #C8A24A · success #1F7A4D · warning #B7791F · danger #9B2C2C
radios 12/10/999 · movimiento 180/400/600 ms · tipografía Playfair Display + Inter
```

Firma visual: **documento** — bordes de 1 px, sin gradientes y sin sombras; la
jerarquía se construye con tipografía y aire. El sello institucional y el anillo de
progreso están dibujados en código.

Las dos interfaces se dibujan con `CustomPainter` (mascota, estrellas, sello, anillo):
cero red y cero licencias de imágenes. Las fuentes van empaquetadas como assets, así
que la demo no depende del wifi del salón.

## Requisitos

- Flutter 3.47+ (probado con 3.47.9 / Dart 3.13.7)
- Android SDK para dispositivo; opcional navegador como respaldo

## Correr

```bash
cd apps/cuenta_clara && flutter pub get && flutter run
cd apps/presente && flutter pub get && flutter run
```

Para presentar, en dispositivo físico y en modo release (en debug un Android modesto
pierde frames y las animaciones se ven feas):

```bash
flutter run --release
```

Respaldo sin cable ni Android, autónomo y **sin internet**:

```bash
flutter build web --release --no-web-resources-cdn
cd build/web && python3 -m http.server 8080
```

## Estructura

```
apps/
  cuenta_clara/                          preescolar
    lib/domain/session.dart              reglas en Dart puro
    lib/presentation/theme/kids_theme.dart
    lib/presentation/widgets/            mascota, estrellas, rebote
    lib/presentation/screens/            inicio → sesión → resumen
    test/                                reglas del juego y layout a 390x844
  presente/                              universitario
    lib/domain/                          entidades, totales, frontera de persistencia
    lib/data/roster_repository_prefs.dart
    lib/presentation/theme/campus_theme.dart
    lib/presentation/widgets/            sello y anillo
    lib/presentation/screens/            registro y alta de alumno
    test/                                estados, undo y layout a 390x844
docs/
  conceptos-ui-ux.md                     qué se enseña, dónde vive y cómo se demuestra
  capturas/                              vistas renderizadas a 390x844
odd/tasks/apps-topicos.md                especificación y bitácora del trabajo
```

## Decisiones que vale la pena defender

- **Riverpod sin codegen** y sin clases `UseCase` de una línea: el `Notifier` es el
  caso de uso. Tres capas con las dependencias hacia adentro; `domain/` no importa
  Flutter, `data/` implementa una interfaz que declara `domain/`.
- **Material 3 como comportamiento, no como piel**: navegación, estados y
  accesibilidad de M3; `ColorScheme` explícito, tipografía y formas propias.
- **Cero red en las dos apps**: ninguna petición HTTP. La demo no puede fallar por el
  internet del aula.
- **Fuentes empaquetadas**: Baloo 2 en Cuenta Clara; Playfair Display + Inter en
  Presente. Nada de `google_fonts` en runtime.
- **Portada con el escudo oficial**: las dos apps abren con una portada propia de su
  lenguaje visual. El escudo del **Instituto Tecnológico de Tuxtepec** se extrajo con
  `pdftoppm`/`pdfimages` de la portada de un documento de la escuela y vive en
  `assets/images/logo_ittux.png`. No se recolorea, no se recorta y siempre se coloca
  sobre blanco. No se usó el logo horizontal de TecNM porque los documentos del
  campus usan el escudo propio — ese detalle es el que se ve profesional.

## Reparto sugerido (equipo de 4 o más)

| Rol | Responsabilidad |
| --- | --- |
| App 1 · UI | Pantallas, mascota, estrellas, movimiento |
| App 1 · lógica | Preguntas, máquina de estados, tiempos de avance |
| App 2 · UI | Registro, sello, anillo, gestos y deshacer |
| App 2 · lógica | Estados de asistencia, persistencia, totales derivados |
| Diseño | Tokens Kids y Campus, contraste, tipografía |
| Presentación | Guion de demo, conceptos, respaldo en video |

## Checklist antes de presentar

1. Las dos apps abiertas una vez, para que el primer arranque no sea el de la demo.
2. Batería suficiente (no confíes en el cable: estas apps ya están instaladas).
3. Subir la letra del sistema al 200% y confirmar que nada se rompe.
4. Tener la lista de alumnos real del grupo para Presente.
5. Respaldo web en la laptop con `--no-web-resources-cdn`, como último recurso.
