# Tópicos Avanzados de Programación — Unidad de dispositivos móviles

Dos aplicaciones Flutter **separadas**, hechas como práctica ligera para demostrar
UI/UX en móvil: sin backend, sin red, sin login. Todo lo que se ve está pensado
para poder señalarse en clase y explicarse.

| App | Para quién | Qué enseña | Lenguaje visual |
| --- | --- | --- | --- |
| **Matik** | Niños de preescolar (4-6 años) | Bucle de interacción: entrada → feedback inmediato → resumen | Luminoso, saturado, redondeado, con mascota y movimiento |
| **Asistec** | Personal y alumnos de universidad | Datos y lista: formulario, estados, gestos, deshacer | Oscuro nocturno por defecto y modo claro de día; tipografía Inter |

## Cómo empezar

Elige una de las dos formas de tener el proyecto en tu computadora.

**Opción A — clonar con Git** (si ya tienes Git instalado):

```bash
git clone https://github.com/GabrielEnriquezSosa/APP_Topicos_Avanzado_Programacion.git
cd APP_Topicos_Avanzado_Programacion
```

**Opción B — descargar el ZIP** (sin usar la terminal): entra al repositorio, toca el
botón verde **Code** → **Download ZIP**, y descomprímelo en una ruta corta, sin espacios
ni acentos, por ejemplo `C:\topicos`.

### ¿No tienes Flutter instalado todavía?

Sigue la guía paso a paso, escrita para quien nunca ha instalado nada:

**[Guía de instalación en Windows](docs/guia-instalacion-windows.md)**

Te lleva desde una computadora vacía hasta ver las dos apps corriendo, y dice qué hacer
con los errores más comunes. Las dos apps solo necesitan `android/`, `ios/` y `web/`:
no hace falta Visual Studio ni configurar ningún servidor.

### Correr las apps

```bash
cd apps/cuenta_clara && flutter pub get && flutter run -d chrome
```

```bash
cd apps/presente && flutter pub get && flutter run -d chrome
```

`flutter pub get` descarga las dependencias y solo hace falta la primera vez. Para verlas
en un teléfono Android conectado por USB, usa `flutter run` sin el `-d chrome`.

### Instaladores y documentación

| Quiero… | Archivo |
| --- | --- |
| Instalar la app en un Android sin compilar nada | [`APKs-Topicos/Matik.apk`](APKs-Topicos/Matik.apk) · [`APKs-Topicos/Asistec.apk`](APKs-Topicos/Asistec.apk) |
| Documentación técnica y de UI/UX | [`documentacion-matik.pdf`](Documentacion-Topicos/documentacion-matik.pdf) · [`documentacion-asistec.pdf`](Documentacion-Topicos/documentacion-asistec.pdf) |
| La explicación sin tecnicismos | [`guia-matik.pdf`](Documentacion-Topicos/guia-matik.pdf) · [`guia-asistec.pdf`](Documentacion-Topicos/guia-asistec.pdf) |
| Preparar el entorno en Windows | [`guia-instalacion-windows.pdf`](Documentacion-Topicos/guia-instalacion-windows.pdf) |
| Las versiones editables en Markdown | [`docs/`](docs) |

---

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

**Matik — `Kids`** (`lib/presentation/theme/kids_theme.dart`)

```text
canvas #FFF7E8 · skyTop #BFE9FF · surface #FFFFFF
ink #3B2F2A · inkSoft #7A6A62
sun #FFC93C · coral #FF6B6B · grass #46C878 · grape #9B5DE5 · sky #3EC6F0
radios 28/22/36 · movimiento 160/240/700 ms · tipografía Baloo 2
```

Firma visual: **sticker** — borde de 3 px y sombra sólida sin difuminado. La tarjeta
elegida se rellena del color de su operación con texto en tinta (contraste ~9:1);
nunca texto de acento sobre blanco, que es donde el amarillo y el cian se caen.

**Asistec — `PulsePalette`** (`lib/presentation/theme/campus_theme.dart`)

La misma app con dos pieles que se alternan con un toque, y el tema elegido se recuerda
entre reinicios:

```text
Aula Nocturna (oscuro, por defecto)
  canvas #090E1A · surface #131C31 · accent #22D3EE · presente #10B981
Campus Pulse (claro)
  canvas #F2F6FC · surface #FFFFFF · accent #2563EB · presente #059669
ambas: tipografía Inter con cifras tabulares · movimiento 180/400/600 ms
```

Firma visual: **campus tecnológico de noche** — superficies profundas, acentos luminosos
y bordes finos. El estado de cada alumno nunca se distingue solo por color: lleva también
un ícono y una etiqueta, para quien no distingue colores o ve la pantalla con reflejo.

Las dos interfaces se dibujan con `CustomPainter` (mascota, estrellas, sello, anillo):
cero red y cero licencias de imágenes. Las fuentes van empaquetadas como assets, así
que la demo no depende del wifi del salón.

## Requisitos

- Flutter 3.47+ (probado con 3.47.9 / Dart 3.13.7)
- Android SDK para dispositivo; opcional navegador como respaldo

## Correr en release y respaldo sin internet

Los comandos del día a día están en [Cómo empezar](#cómo-empezar). Para presentar en un
teléfono físico conviene el modo release: en debug un Android modesto pierde frames y las
animaciones se ven feas.

```bash
flutter run --release
```

Respaldo sin cable ni Android, autónomo y **sin internet**:

```bash
flutter build web --release --no-web-resources-cdn
cd build/web && python -m http.server 8080
```

> En Windows, `python` levanta el servidor igual. Abre <http://localhost:8080> en el
> navegador cuando la terminal diga que está sirviendo.

## Estructura

```text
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
    lib/presentation/theme/campus_theme.dart   PulsePalette oscuro y claro
    lib/presentation/state/                    asistencia, tema y portada
    lib/presentation/screens/                  portada, pase de lista, alta de alumno
    test/                                      estados, deshacer, tema y layout a 390x844
docs/
  guia-instalacion-windows.md            preparar el entorno desde cero
  documentacion-matik.md                 entrega técnica y de UI/UX
  documentacion-asistec.md
  guia-matik.md                          la misma explicación sin tecnicismos
  guia-asistec.md
  pdf/                                   los cinco PDF listos para imprimir
  conceptos-ui-ux.md                     qué se enseña, dónde vive y cómo se demuestra
  capturas/                              vistas renderizadas a 390x844
APKs-Topicos/                            instaladores listos para Android
Documentacion-Topicos/                   los PDF de entrega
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
- **Fuentes empaquetadas**: Baloo 2 en Matik; Inter en Asistec. Nada de
  `google_fonts` en runtime.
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
| App 2 · UI | Registro, cuadrícula, filtros, tema claro/oscuro y deshacer |
| App 2 · lógica | Estados de asistencia, persistencia, totales derivados |
| Diseño | Tokens Kids y Campus, contraste, tipografía |
| Presentación | Guion de demo, conceptos, respaldo en video |

## Checklist antes de presentar

1. Las dos apps abiertas una vez, para que el primer arranque no sea el de la demo.
2. Batería suficiente (no confíes en el cable: estas apps ya están instaladas).
3. Subir la letra del sistema al 200% y confirmar que nada se rompe.
4. Tener la lista de alumnos real del grupo para Asistec.
5. Respaldo web en la laptop con `--no-web-resources-cdn`, como último recurso.
