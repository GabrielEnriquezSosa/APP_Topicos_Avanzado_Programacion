# Documentación Técnica y de Diseño UI/UX — Matik

**Matik** es una aplicación móvil desarrollada en Flutter para practicar suma, resta, multiplicación y división, diseñada específicamente para **niños de preescolar (4 a 6 años)**. Funciona 100 % sin conexión a internet (*offline-first*), sin backend ni inicio de sesión, y forma parte de la práctica de la unidad de *Programación de Dispositivos Móviles* de la asignatura **Tópicos Avanzados de Programación** en el **Instituto Tecnológico de Tuxtepec (ITTUX / TecNM)**.

> **Tesis de diseño:** Matik no es una calculadora; es un entrenador aritmético construido para demostrar cómo el diseño visual, la interacción y la arquitectura móvil se derivan del perfil real del usuario. Junto con la segunda aplicación del curso (*Asistec*), comparte la misma disciplina de ingeniería y capas arquitectónicas bajo lenguajes visuales deliberadamente opuestos.

---

## Índice

1. [Ficha técnica y propósito](#1-ficha-técnica-y-propósito)
2. [Identidad de marca: nombre, logotipo y escudo institucional](#2-identidad-de-marca-nombre-logotipo-y-escudo-institucional)
3. [Tecnologías y paquetes utilizados](#3-tecnologías-y-paquetes-utilizados)
4. [Arquitectura y organización del código](#4-arquitectura-y-organización-del-código)
5. [Diseño UI/UX](#5-diseño-uiux)
   - [5.1 Filosofía centrada en el usuario preescolar](#51-filosofía-centrada-en-el-usuario-preescolar)
   - [5.2 Sistema de diseño Kids](#52-sistema-de-diseño-kids)
   - [5.3 Principios de UI/UX demostrados en código](#53-principios-de-uiux-demostrados-en-código)
   - [5.4 Recorrido pantalla por pantalla](#54-recorrido-pantalla-por-pantalla)
6. [Aseguramiento de calidad, pruebas y empaquetado](#6-aseguramiento-de-calidad-pruebas-y-empaquetado)
7. [Guía rápida de ejecución, pruebas y compilación](#7-guía-rápida-de-ejecución-pruebas-y-compilación)

---

## 1. Ficha técnica y propósito

| Atributo | Detalle |
| --- | --- |
| **Nombre comercial** | Matik |
| **Directorio del proyecto** | `apps/cuenta_clara/` |
| **Paquete Dart / `applicationId`** | `cuenta_clara` / `mx.topicos.cuenta_clara` |
| **Versión** | `1.0.0+1` |
| **Público objetivo** | Niños de preescolar (4 a 6 años) |
| **Propósito educativo** | Entrenamiento guiado de suma, resta, multiplicación y división en rondas de 10 ejercicios |
| **Propósito académico** | Demostrar principios verificables de UI/UX móvil, accesibilidad y arquitectura limpia en aula |
| **Conectividad y backend** | 100 % *offline-first* (cero peticiones HTTP, sin base de datos remota, sin autenticación) |
| **Institución académica** | Tecnológico Nacional de México — Instituto Tecnológico de Tuxtepec (ITTUX) |
| **Plataformas configuradas** | Android (principal para demo física), iOS y Web PWA (respaldo local sin internet) |

### Alcance funcional

Una sesión completa consta de **10 preguntas** (`SessionState.totalQuestions = 10`) de la operación elegida (`Suma`, `Resta`, `Multiplicación` o `División`) en uno de dos niveles de dificultad (`Fácil` o `Más grande`). Al concluir cada ejercicio, la interfaz ofrece retroalimentación inmediata en múltiples canales sensoriales y avanza automáticamente a la siguiente pregunta hasta mostrar un resumen afectivo con calificación en estrellas.

La ausencia total de red, login y backend es una decisión deliberada de ingeniería: garantiza que la demostración presencial en el salón de clases no dependa de la conectividad Wi-Fi ni de servicios externos.

---

## 2. Identidad de marca: nombre, logotipo y escudo institucional

### 2.1 Evolución y elección del nombre **Matik**

La aplicación se concibió inicialmente bajo el nombre *Cuenta Clara*. Aunque el nombre describía la claridad de las cuentas, presentaba dos limitaciones prácticas frente a su público objetivo y entorno móvil:

- **Longitud en pantalla de inicio:** *Cuenta Clara* resultaba extenso debajo de un ícono en el lanzador de Android/iOS, tendiendo a truncarse o perder impacto visual.
- **Recordación infantil:** un niño de 4 a 6 años retiene con mayor facilidad palabras cortas, fonéticas y rítmicas.

Se eligió **Matik** porque sintetiza la raíz de *Matemáticas* en dos sílabas breves, directas, fáciles de pronunciar y con tono lúdico. El nombre comercial se actualizó en todas las superficies visibles para el usuario:

- Android: `android:label="Matik"` en `apps/cuenta_clara/android/app/src/main/AndroidManifest.xml`.
- iOS: `CFBundleDisplayName` y `CFBundleName` como `Matik` en `apps/cuenta_clara/ios/Runner/Info.plist`.
- Web / PWA: `"name": "Matik"` y `"short_name": "Matik"` en `apps/cuenta_clara/web/manifest.json`, además de `<title>Matik</title>` y `apple-mobile-web-app-title` en `apps/cuenta_clara/web/index.html`.
- Aplicación Flutter: `title: 'Matik'` en `MaterialApp` (`lib/main.dart`) y encabezado principal de `CoverScreen`.

> **Nota técnica de compatibilidad:** se conservaron deliberadamente el identificador de paquete Dart (`name: cuenta_clara` en `pubspec.yaml`), el `namespace` y `applicationId` de Android (`mx.topicos.cuenta_clara` en `android/app/build.gradle.kts`) y el directorio `apps/cuenta_clara/`. Esto permite actualizar el APK sobre instalaciones previas en teléfonos Android sin generar aplicaciones duplicadas ni romper importaciones o pruebas existentes.

### 2.2 Evolución y diseño del logotipo (ícono de lanzamiento)

En una primera iteración, el ícono de la aplicación mostraba la nube mascota junto con un signo `+`. Al evaluarlo en la pantalla de inicio de un dispositivo físico surgieron dos problemas de comunicación visual:

1. **Ambigüedad semántica:** una nube con símbolo `+` se confundía fácilmente con aplicaciones de almacenamiento en la nube o clima.
2. **Cobertura incompleta:** solo comunicaba la suma, omitiendo las otras tres operaciones del entrenador.

Para resolverlo, se diseñó el logotipo actual: una **cuadrícula 2×2 estilo *sticker*** que muestra los cuatro operadores aritméticos (`+`, `−`, `×`, `÷`) sobre el mismo degradado vertical del fondo de la app (`KidsCanvas`: `#BFE9FF` hacia `#FFF7E8`):

| Posición | Símbolo | Fondo del mosaico | Color del símbolo | Justificación de diseño |
| --- | :---: | --- | --- | --- |
| Superior izquierda | `+` | Sun (`#FFC93C`) | Ink (`#3B2F2A`) | Tinta oscura sobre amarillo para preservar alto contraste |
| Superior derecha | `−` | Coral (`#FF6B6B`) | Blanco (`#FFFFFF`) | Coincide con el color asignado a Resta en `SetupScreen` |
| Inferior izquierda | `×` | Grass (`#46C878`) | Blanco (`#FFFFFF`) | Coincide con el color asignado a Multiplicación |
| Inferior derecha | `÷` | Grape (`#9B5DE5`) | Blanco (`#FFFFFF`) | Coincide con el color asignado a División |

Cada cuadrante reproduce la firma visual *sticker* de la aplicación (esquinas redondeadas, borde grueso en tinta `#3B2F2A` y sombra sólida desplazada hacia abajo sin difuminado) y mantiene margen seguro perimetral para que las máscaras circulares o *squircle* de Android e iOS no recorten los bordes.

A partir del maestro de `1024×1024 px` se generaron **25 archivos de ícono** distribuidos en todas las plataformas soportadas:

- **Android (5 densidades):** `mipmap-mdpi`, `mipmap-hdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi` y `mipmap-xxxhdpi` (`ic_launcher.png`).
- **iOS (15 resoluciones):** `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-*.png` (desde `20×20@1x` hasta `1024×1024@1x`).
- **Web / PWA (5 archivos):** `web/favicon.png`, `web/icons/Icon-192.png`, `web/icons/Icon-512.png`, `web/icons/Icon-maskable-192.png` y `web/icons/Icon-maskable-512.png`.

### 2.3 Uso institucional del escudo oficial del ITTUX

La portada de la aplicación integra el escudo circular oficial del **Instituto Tecnológico de Tuxtepec** (`apps/cuenta_clara/assets/images/logo_ittux.png`, imagen PNG RGBA de `363×363 px` con transparencia original).

- **Origen verificado:** el recurso se extrajo directamente de un documento oficial del campus (en lugar de recurrir al logotipo horizontal genérico del TecNM), respetando la identidad institucional utilizada en las portadas escolares del ITTUX.
- **Reglas de integridad visual implementadas en `_Crest` (`lib/presentation/screens/cover_screen.dart`):**
  - Nunca se recolorea, recorta, distorsiona ni aplica filtro sobre la imagen.
  - Siempre se renderiza con `BoxFit.contain` dentro de un contenedor `Sticker` de fondo blanco puro (`120×120 px` con margen interno de `8 px`).
  - Se protege la accesibilidad envolviendo el componente en `Semantics(image: true, label: 'Escudo del Instituto Tecnológico de Tuxtepec')` y excluyendo la imagen cruda (`excludeFromSemantics: true`) para evitar lecturas redundantes.

---

## 3. Tecnologías y paquetes utilizados

### 3.1 Stack técnico y dependencias declaradas

| Componente / Paquete | Versión (`pubspec.yaml` / lock) | Tipo | Rol en Matik |
| --- | --- | --- | --- |
| **Flutter SDK** | Probado en `3.47.9` | Framework UI | Motor gráfico multiplataforma y componentes base Material 3 |
| **Dart SDK** | `^3.13.7` | Lenguaje | Lógica de dominio tipada, *pattern matching* (`switch` sobre `Phase`) y UI declarativa |
| **`flutter_riverpod`** | `^2.6.1` (resuelta `2.6.1`) | Dependencia directa | Gestión de estado reactivo (`NotifierProvider`, `StateProvider`) con lectura selectiva |
| **`flutter_test`** | SDK | Dependencia `dev` | Pruebas unitarias de reglas, pruebas de widgets y verificación de layout al 200 % |
| **`flutter_lints`** | `^6.0.0` (resuelta `6.0.0`) | Dependencia `dev` | Conjunto oficial de reglas de análisis estático en `analysis_options.yaml` |
| **Tipografía `Baloo 2`** | Asset local (`assets/fonts/Baloo2.ttf`) | Recurso empaquetado | Tipografía redondeada principal del sistema visual `Kids` |
| **Android Gradle / Kotlin** | Java 17 / JVM 17 | Tooling nativo | Compilación de APK release universal (`com.android.application` + Flutter Gradle Plugin) |

> **Nota sobre fuentes empaquetadas:** `pubspec.yaml` declara `Baloo2` (`assets/fonts/Baloo2.ttf`) y conserva la declaración heredada de `Inter` (`assets/fonts/Inter.ttf`) de la plantilla inicial del curso; sin embargo, todo el tema activo `Kids` (`lib/presentation/theme/kids_theme.dart`) utiliza exclusivamente `Baloo2`.

### 3.2 Justificación técnica: por qué se evitó inflar dependencias

Cada dependencia ausente es una decisión de arquitectura pensada para confiabilidad, peso reducido y legibilidad didáctica:

- **Sin `google_fonts` en tiempo de ejecución:** las fuentes van empaquetadas en el binario. La interfaz luce idéntica sin conexión a internet y sin parpadeos de carga (*FOUT*).
- **Sin `riverpod_generator`, `freezed` ni `build_runner`:** con un solo `SessionState` inmutable y un `SessionNotifier`, escribir Riverpod estándar evita archivos generados y acelera el ciclo de desarrollo y revisión en clase.
- **Sin paquetes de navegación (`go_router`):** la aplicación es una máquina de 4 estados; derivar la pantalla directamente desde `Phase` con `AnimatedSwitcher` elimina la posibilidad de desincronizar pilas de navegación.
- **Sin librerías de animación o confeti (`lottie`, `rive`, `confetti`):** la mascota *Nube*, las estrellas de progreso y la explosión de celebración se dibujan en código con `CustomPainter` y `AnimationController`. Esto aporta escalado vectorial perfecto, cero licencias de terceros y control directo sobre `disableAnimations`.
- **Material 3 como comportamiento, no como piel:** se mantiene `useMaterial3: true` para semántica, accesibilidad y gestión de superficie, pero se define un `ColorScheme.light` explícito (sin `fromSeed`) y componentes propios (`KidsCanvas`, `Sticker`, `PressBounce`).

---

## 4. Arquitectura y organización del código

Matik aplica una **Arquitectura Limpia pragmática** en dos capas (`domain/` y `presentation/`) con dependencias estrictamente dirigidas hacia el interior. Al no existir persistencia ni red en esta aplicación, se omite una capa `data/` artificial y tampoco se crean clases `UseCase` de una sola línea: **`SessionNotifier` cumple directamente el rol de coordinador de casos de uso**.

### 4.1 Separación de capas y flujo unidireccional

1. **Capa de dominio (`lib/domain/session.dart`):**
   - Escrita en **Dart puro** (única importación: `dart:math`). No conoce Flutter, Material ni Riverpod.
   - Define las entidades inmutables (`Question`, `SessionState`), los enumerados (`Operation`, `Difficulty`, `Phase`) y el generador determinista de reglas aritméticas (`QuestionGenerator`).
   - Permite leer y probar las reglas del juego sin instanciar un solo widget.
2. **Capa de presentación (`lib/presentation/`):**
   - `state/`: contiene `sessionProvider` (`SessionNotifier`), responsable de validar transiciones, ejecutar temporizadores de avance, disparar la háptica sincronizada y cancelar timers al abandonar una sesión (`ref.onDispose` y `backToSetup()`). También aloja `showIntroProvider` (`StateProvider<bool>`), aislando el estado visual de la portada para que el dominio jamás dependa de ella.
   - `theme/`: centraliza todos los tokens de color, radios, espaciado, tipografía y movimiento en `kids_theme.dart`. Ningún widget inventa colores aislados.
   - `screens/` y `widgets/`: widgets declarativos que observan estado con `ref.watch` (usando `.select(...)` cuando solo requieren un campo específico) y delegan acciones al `SessionNotifier`.

### 4.2 Máquina de estados explícita y estado derivado

La navegación no depende de rutas imperativas; `_Root` (`lib/main.dart`) deriva la pantalla directamente de `showIntroProvider` y `sessionProvider.select((s) => s.phase)`:

```mermaid
stateDiagram-v2
    [*] --> CoverScreen : showIntroProvider = true
    CoverScreen --> Setup : Tap "¡A jugar!" (showIntro = false)
    Setup --> Playing : start() / Tap "¡Vamos!"
    Playing --> Feedback : submit() (canSubmit = true)
    Feedback --> Playing : Timer 750 ms si acierta / 1700 ms si falla, si answered < 10
    Feedback --> Summary : Timer, si answered == 10
    Playing --> Setup : backToSetup() (cancela Timer)
    Feedback --> Setup : backToSetup() (cancela Timer)
    Summary --> Playing : start() / Tap "Otra vez"
    Summary --> Setup : backToSetup() / Tap "Cambiar modo"
```

Para evitar contadores desincronizados, `SessionState` **calcula en lugar de almacenar** los valores derivados:

- `answered` → `correct + wrong`
- `isFinished` → `answered >= totalQuestions`
- `accuracy` → `answered == 0 ? 0 : correct / answered`
- `progress` → `answered / totalQuestions`
- `canSubmit` → `input.isNotEmpty && phase == Phase.playing`

### 4.3 Mapa de archivos clave

| Ruta (`apps/cuenta_clara/...`) | Capa | Responsabilidad principal |
| --- | --- | --- |
| `lib/main.dart` | Entrada / Presentación | Inicializa `ProviderScope`, `CuentaClaraApp` y `_Root` (conmutador reactivo de pantallas vía `AnimatedSwitcher`) |
| `lib/domain/session.dart` | Dominio (Dart puro) | Enumerados `Operation`, `Difficulty`, `Phase`; modelos `Question`, `SessionState` y `QuestionGenerator` |
| `lib/presentation/state/intro_provider.dart` | Presentación (Estado) | `showIntroProvider` para controlar la portada sin contaminar la máquina de estados |
| `lib/presentation/state/session_controller.dart` | Presentación (Estado) | `SessionNotifier` + `sessionProvider`: manejo de dígitos, validación, háptica y temporizadores |
| `lib/presentation/theme/kids_theme.dart` | Presentación (Tema) | Clase de tokens `Kids`, `kidsTheme()`, `numberStyle()`, `label()`, `KidsCanvas`, `Sticker` y `starPath()` |
| `lib/presentation/screens/cover_screen.dart` | Presentación (Pantalla) | Portada institucional con mascota, escudo ITTUX (`_Crest`), animación `_Entrance` y CTA `¡A jugar!` |
| `lib/presentation/screens/setup_screen.dart` | Presentación (Pantalla) | Selección de operación en cuadrícula 2×2, selector de dificultad y CTA `¡Vamos!` |
| `lib/presentation/screens/session_screen.dart` | Presentación (Pantalla) | Ciclo de práctica: barra superior, mascota, pregunta, `_AnswerBox`, `_FeedbackBanner`, `_Keypad` y `Starburst` |
| `lib/presentation/screens/summary_screen.dart` | Presentación (Pantalla) | Cierre de sesión: mascota, titular afectivo honesto, 3 estrellas, marcador `X de 10` y reinicio |
| `lib/presentation/widgets/mascot.dart` | Presentación (Widget) | Mascota *Nube* (`CustomPainter`) con 3 expresiones (`idle`, `happy`, `surprised`) y flotación senoidal |
| `lib/presentation/widgets/press_bounce.dart` | Presentación (Widget) | Envoltorio táctil con escala elástica (`AnimatedScale`) y contrato `Semantics` integrado |
| `lib/presentation/widgets/progress_stars.dart` | Presentación (Widget) | Fila de 10 estrellas de progreso y pintor reutilizable `KidsStarPainter` |
| `lib/presentation/widgets/starburst.dart` | Presentación (Widget) | Superposición `IgnorePointer` de 12 estrellas giratorias para celebrar aciertos |

---

## 5. Diseño UI/UX

Esta sección concentra el núcleo de la actividad académica: documentar no solo *cómo se ve* Matik, sino **por qué cada decisión visual e interactiva existe en el código**.

### 5.1 Filosofía centrada en el usuario preescolar

El diseño de Matik parte de cuatro restricciones reales de los niños de 4 a 6 años:

1. **Lectura en etapa inicial:** un niño preescolar no lee párrafos de instrucciones. Por ello, cada pantalla presenta una sola decisión clara, símbolos matemáticos sobredimensionados (`56 px` en selección, `88 px` en la pregunta) y etiquetas breves de una o dos palabras (`Sumar`, `Restar`, `Fácil`, `Más grande`, `¡Vamos!`).
2. **Motricidad fina en desarrollo:** requiere objetivos táctiles amplios, separados y anclados en la zona cómoda del pulgar, evitando controles pequeños o dependientes de gestos ocultos.
3. **Necesidad de confirmación inmediata y afectiva:** cada toque debe responder al instante (rebote visual + clic háptico) y cada respuesta requiere un veredicto cálido, claro y nunca punitivo.
4. **Contraste con el enfoque adulto (*Asistec*):** mientras la app universitaria del curso utiliza papel neutro, bordes de `1 px`, densidad informativa y movimiento discreto, Matik opta a propósito por superficies luminosas, bordes de `3 px`, sombras sólidas tipo calcomanía, mascota animada y celebración visible. La estética cambia según el público; las reglas de accesibilidad e ingeniería permanecen constantes.

### 5.2 Sistema de diseño `Kids`

Todos los tokens viven centralizados en `apps/cuenta_clara/lib/presentation/theme/kids_theme.dart`.

#### Paleta cromática y reglas de contraste

| Grupo | Token | Código Hex | Uso principal en la interfaz |
| --- | --- | :---: | --- |
| **Superficies** | `Kids.canvas` | `#FFF7E8` | Base crema cálida del lienzo y fondo de `Scaffold` |
| **Superficies** | `Kids.skyTop` | `#BFE9FF` | Inicio superior del degradado ambiental (`KidsCanvas`, parada `0.55`) |
| **Superficies** | `Kids.surface` | `#FFFFFF` | Fondo de tarjetas `Sticker`, teclas numéricas, escudo ITTUX y nube mascota |
| **Tintas** | `Kids.ink` | `#3B2F2A` | Texto principal, números, contornos de `3 px` y sombras sólidas (16 % alfa) |
| **Tintas** | `Kids.inkSoft` | `#7A6A62` | Subtítulos, marcadores secundarios, ícono de salida y trazo de estrellas pendientes |
| **Acentos** | `Kids.sun` | `#FFC93C` | Operación Suma, estrellas de acierto en progreso y calificación final |
| **Acentos** | `Kids.coral` | `#FF6B6B` | Operación Resta, botones primarios (`¡A jugar!`, `¡Vamos!`, `Otra vez`), error y mejillas |
| **Acentos** | `Kids.grass` | `#46C878` | Operación Multiplicación, tecla `Comprobar` y estado de respuesta correcta |
| **Acentos** | `Kids.grape` | `#9B5DE5` | Operación División y acento en la explosión de estrellas |
| **Acentos** | `Kids.sky` | `#3EC6F0` | Dificultad seleccionada y borde de la caja de respuesta (`_AnswerBox`) |

**Decisiones clave de contraste:**

- **Relleno saturado + texto en tinta oscura (~9:1):** en `_OperationTile` y `_DifficultyOption` (`setup_screen.dart`), al seleccionar una tarjeta el color de acento **rellena el fondo completo** mientras el símbolo y la etiqueta se dibujan en `Kids.ink` (`#3B2F2A`). Así se evita escribir texto amarillo (`sun`) o celeste (`sky`) sobre blanco, donde la legibilidad falla por bajo contraste.
- **Adaptación de subtítulos sobre color:** en `_DifficultyOption`, la pista (`hasta 10` / `hasta 50`) cambia de `Kids.inkSoft` a `Kids.ink` al seleccionarse, porque el tono gris suave descendería cerca de `3:1` sobre `Kids.sky`.
- **Botones primarios de alto impacto:** los CTAs en `Kids.coral` y la tecla `Comprobar` en `Kids.grass` emplean texto o ícono blanco con peso `FontWeight.w800` y tamaño grande (`28–34 px`).

#### Firma visual *sticker*

Definida por el componente `Sticker` y `Kids.stickerShadow({double dy = 6})`:

- **Borde sólido:** `3 px` (`Border.all(color: color, width: 3)`).
- **Sombra sólida sin difuminado:** `BoxShadow(color: Kids.ink.withValues(alpha: 0.16), offset: Offset(0, 6), blurRadius: 0)`.

Esta combinación produce el aspecto táctil de una calcomanía gruesa sobre papel: cada elemento interactivo proyecta un bloque de profundidad nítido que le comunica visualmente al niño *"esto se puede presionar"*.

#### Tipografía, forma, espaciado y presupuesto de movimiento

| Dimensión | Tokens exactos (`kids_theme.dart`) | Propósito UX |
| --- | --- | --- |
| **Tipografía** | `Kids.family = 'Baloo2'`, `numberStyle()` con `FontFeature.tabularFigures()`, `label()` (`letterSpacing: 1.4`) | Trazo amable y redondeado; las **figuras tabulares** garantizan que todos los dígitos tengan el mismo ancho y no provoquen vibración horizontal al escribir o actualizar marcadores |
| **Radios** | `radiusCard = 28.0`, `radiusKey = 22.0`, `radiusPill = 36.0` (y `16.0` en el botón de salida) | Elimina ángulos agresivos y diferencia visualmente tarjetas, teclas y botones de acción principal |
| **Espaciado** | `s4 = 4`, `s8 = 8`, `s12 = 12`, `s16 = 16`, `s24 = 24`, `s32 = 32` | Escala modular base-4 consistente en rellenos y separaciones |
| **Movimiento** | `micro = 160 ms`, `page = 240 ms`, `celebration = 700 ms`; entrada portada `220 ms`; flotación mascota `2200 ms` (±4 px) | Presupuesto explícito donde cada animación comunica un cambio de estado y se anula a `Duration.zero` si `MediaQuery.of(context).disableAnimations` está activo |

### 5.3 Principios de UI/UX demostrados en código

| Principio UI/UX | Implementación verificable en el código | Por qué mejora la experiencia |
| --- | --- | --- |
| **1. Interfaz como máquina de estados** | `enum Phase { setup, playing, feedback, summary }` en `lib/domain/session.dart`; conmutación en `_Root` (`lib/main.dart`) | Elimina estados imposibles: en `Phase.feedback`, `_Keypad` recibe `enabled: false`, se atenúa al 40 % y bloquea entradas accidentales mientras se muestra la retroalimentación |
| **2. Prevención de errores antes que mensajes de error** | `QuestionGenerator.generate()` (`domain/session.dart`); `press()` y `canSubmit` (`session_controller.dart`); `_Keypad` (`session_screen.dart`) | Hace imposible el error de captura: no existen letras en el teclado, no se permiten más de 3 dígitos (`maxInputLength = 3`), los ceros a la izquierda se normalizan (`05 → 5`, `00 → 0`), el botón `Comprobar` permanece deshabilitado en vacío, las restas nunca son negativas (`b <= a`) y las divisiones siempre son exactas (`a = divisor * quotient`) |
| **3. Estabilidad espacial (*zero layout shift*)** | Teclado numérico propio en `SessionScreen`; `SizedBox(height: 52)` para `_FeedbackBanner`; `SizedBox(height: 22)` para el check de `_DifficultyOption` | El teclado del sistema nunca aparece ni comprime la operación; al mostrar el banner de acierto/error o seleccionar una dificultad, ningún elemento superior salta de posición |
| **4. Feedback multi-canal (nunca solo color)** | `_FeedbackBanner`, `ProgressStars`, `Mascot`, `Starburst` (`session_screen.dart`) + `HapticFeedback` (`session_controller.dart`) | Coordina 5 canales a la vez: **color** (`grass`/`coral`), **forma/ícono** (`check_circle_rounded`/`cancel_rounded`), **texto** (`¡Muy bien!` / `Era X`), **háptica** (`lightImpact` / `heavyImpact`) y **expresión de la mascota** (`happy` / `surprised`). Accesible para usuarios con daltonismo |
| **5. Ritmo temporal asimétrico** | `Timer(Duration(milliseconds: isCorrect ? 750 : 1700), _next)` en `SessionNotifier.submit()` | Tras acertar avanza rápido (`750 ms`) para mantener el flujo; tras fallar concede más del doble de tiempo (`1700 ms`) para que el niño alcance a leer la respuesta correcta (`Era X`) |
| **6. Accesibilidad integrada** | `Semantics` en `PressBounce` y `_Crest`; objetivos `≥ 44×44 px`; `FittedBox(fit: BoxFit.scaleDown)` y `SingleChildScrollView` + `ConstrainedBox` en pantallas; `disableAnimations` | Compatible con lectores de pantalla, manos pequeñas, preferencia del sistema de reducir movimiento y aumento de fuente del sistema hasta **200 %** sin desbordamientos (`RenderFlex overflow`) |
| **7. Diseño emocional y honestidad afectiva** | `Mascot` (`widgets/mascot.dart`), `PressBounce` (`widgets/press_bounce.dart`), `Starburst` (`widgets/starburst.dart`) y lógica de `SummaryScreen` | La mascota *Nube* acompaña y reacciona; el rebote físico da sensación de juguete; en el resumen los mensajes alientan sin mentir (`¡Increíble!`, `¡Muy bien!`, `¡Bien hecho!`, `¡Otra vez!`) y el puntaje en tinta oscura evita estigmatizar el error con un cero rojo |

#### Detalle de reglas pedagógicas en la generación de preguntas (`QuestionGenerator`)

| Operación | Nivel `Fácil` (`hasta 10`) | Nivel `Más grande` (`hasta 50`) | Garantía didáctica en código |
| --- | --- | --- | --- |
| **Suma (`+`)** | `a, b ∈ [1, 10]` | `a, b ∈ [1, 50]` | Siempre positivos, sin operandos triviales en cero |
| **Resta (`−`)** | `a ∈ [1, 10]`, `b ∈ [1, a]` | `a ∈ [1, 50]`, `b ∈ [1, a]` | Resultado siempre `≥ 0` (nunca números negativos) |
| **Multiplicación (`×`)** | `a, b ∈ [1, 5]` | `a, b ∈ [1, 10]` | Tablas básicas progresivas acordes a la edad |
| **División (`÷`)** | `divisor, cociente ∈ [1, 5]` | `divisor, cociente ∈ [1, 10]` | Se construye desde `a = divisor * cociente`; división siempre exacta y divisor nunca `0` |

### 5.4 Recorrido pantalla por pantalla

#### 1. Portada institucional (`CoverScreen`)
- **Archivo:** `lib/presentation/screens/cover_screen.dart`
- **Composición:** sobre `KidsCanvas`, una entrada animada (`_Entrance`, `220 ms` con fundido y elevación de `16 px`) presenta juntas a la mascota *Nube* (`width: 96`) y al escudo oficial del ITTUX (`_Crest`, `120×120` sobre `Sticker` blanco). Debajo aparecen el título `Matik` (`40 px`, dentro de `FittedBox`), el subtítulo *"Suma, resta, multiplica y divide jugando"*, un único CTA píldora de `76 px` de altura en la zona del pulgar (`¡A jugar!`) y el pie institucional *"Tecnológico Nacional de México · Instituto Tecnológico de Tuxtepec"*.
- **Captura de referencia:** `docs/capturas/device-kids-portada.png` *(nota: esta captura en dispositivo físico corresponde a la iteración inmediatamente anterior al renombramiento comercial de "Cuenta Clara" a "Matik"; conserva intactos el layout, la mascota, el escudo ITTUX y el botón `¡A jugar!`)*.

#### 2. Configuración / Inicio (`SetupScreen`)
- **Archivo:** `lib/presentation/screens/setup_screen.dart`
- **Composición:** título `¿Qué jugamos?`, cuadrícula 2×2 de operaciones (`Sumar`, `Restar`, `Multiplicar`, `Dividir`) con los cuatro colores del sistema `Kids`, fila de dos píldoras de dificultad (`Fácil` / `Más grande` con subtítulos `hasta 10` / `hasta 50` y ranura fija de `22 px` para la paloma de selección) y botón inferior anclado `¡Vamos!` (`76 px` de alto).
- **Decisión de copy:** el dominio mantiene nombres formales (`Suma`, `Resta`, `Medio`), mientras `SetupScreen` traduce las etiquetas a verbos cercanos al niño (`Sumar`, `Restar`, `Más grande`), separando vocabulario de negocio de voz de interfaz.
- **Capturas de referencia:** `docs/capturas/kids-inicio.png` (renderizado `390×844`) y `docs/capturas/device-kids-inicio.png` (dispositivo Android).

#### 3. Sesión de práctica (`SessionScreen` — `Phase.playing`)
- **Archivo:** `lib/presentation/screens/session_screen.dart`
- **Anatomía vertical de arriba hacia abajo:**
  1. **Barra superior balanceada:** botón de salida `44×44 px` (`Icons.close_rounded`), fila centrada de 10 estrellas (`ProgressStars`) y un `SizedBox(width: 44)` a la derecha que equilibra geométricamente el centrado óptico de las estrellas.
  2. **Mascota *Nube* (`width: 104`):** en estado `MascotMood.idle` con flotación suave.
  3. **Zona de operación (`Expanded(flex: 4)`):** indicador de avance (`X de 10`) y la operación matemática en `88 px` dentro de `FittedBox(fit: BoxFit.scaleDown)`.
  4. **Caja de respuesta (`_AnswerBox`, `height: 72`):** `Sticker` con borde `Kids.sky` que muestra `—` cuando está vacía o los dígitos en `40 px` con figuras tabulares.
  5. **Ranura reservada de retroalimentación (`height: 52`):** invisible (`opacity: 0`) mientras se juega, reservando el espacio exacto para evitar saltos de layout.
  6. **Teclado numérico integrado (`Expanded(flex: 5)`):** cuadrícula `4×3` (`1–9`, `Borrar`, `0`, `Comprobar`). Cada tecla usa `PressBounce` (`pressedScale: 0.94`) y `HapticFeedback.selectionClick()`. La tecla `Comprobar` es la única verde (`Kids.grass`) y permanece atenuada al 40 % hasta que existe al menos un dígito.
- **Capturas de referencia:** `docs/capturas/kids-sesion.png` (renderizado `390×844`) y `docs/capturas/device-kids-sesion.png` (dispositivo Android).

#### 4. Estado de retroalimentación (`SessionScreen` — `Phase.feedback`)
- **Archivo:** `lib/presentation/screens/session_screen.dart` y `lib/presentation/state/session_controller.dart`
- **Comportamiento:** al pulsar `Comprobar`, la fase cambia a `Phase.feedback` sin cambiar de pantalla:
  - El teclado se deshabilita y baja a 40 % de opacidad.
  - `_FeedbackBanner` aparece suavemente (`160 ms`) mostrando `¡Muy bien!` en `Kids.grass` o `Era <respuesta>` en `Kids.coral` junto con su ícono.
  - `ProgressStars` pinta la estrella correspondiente en `Kids.sun` (acierto) o `Kids.coral` (error).
  - La mascota cambia a `MascotMood.happy` (ojos en arco `∩`, sonrisa abierta y mejillas rosadas) o `MascotMood.surprised` (boca en "O").
  - En aciertos (y si las animaciones están habilitadas), se monta `Starburst(key: ValueKey(session.answered), size: 320)`: 12 estrellas que irradian y giran durante `700 ms` dentro de un `IgnorePointer`.
  - Tras `750 ms` (acierto) o `1700 ms` (error), `_next()` genera la siguiente pregunta o transita a `Phase.summary`.

#### 5. Resumen final (`SummaryScreen` — `Phase.summary`)
- **Archivo:** `lib/presentation/screens/summary_screen.dart`
- **Composición:** muestra la mascota (`width: 120`), un titular afectivo acorde a la precisión, tres estrellas grandes de `52×52 px` dibujadas con el mismo `KidsStarPainter`, el puntaje protagonista (`X` en `76 px` + `de 10` en `26 px`, protegido con `FittedBox`) y dos botones apilados en la zona inferior: `Otra vez` (`Kids.coral`, reinicia con la misma operación y dificultad) y `Cambiar modo` (regresa a `SetupScreen`).
- **Escala de veredicto:**

| Precisión (`session.accuracy`) | Estrellas iluminadas | Titular | Ánimo de mascota |
| --- | :---: | --- | --- |
| `≥ 90 %` (9–10 aciertos) | 3 de 3 | `¡Increíble!` | `MascotMood.happy` |
| `≥ 70 %` (7–8 aciertos) | 2 de 3 | `¡Muy bien!` | `MascotMood.happy` |
| `≥ 40 %` (4–6 aciertos) | 1 de 3 | `¡Bien hecho!` | `MascotMood.idle` |
| `< 40 %` (0–3 aciertos) | 1 de 3 | `¡Otra vez!` | `MascotMood.idle` |

- **Captura de referencia:** `docs/capturas/kids-resumen.png` (renderizado `390×844`).

---

## 6. Aseguramiento de calidad, pruebas y empaquetado

### 6.1 Suite de pruebas automatizadas (17 casos)

La aplicación cuenta con **17 pruebas automatizadas** organizadas en tres archivos bajo `apps/cuenta_clara/test/`:

| Archivo | Cantidad | Cobertura verificada |
| --- | :---: | --- |
| `test/domain/session_rules_test.dart` | **8 pruebas** | 200 iteraciones por dificultad garantizando división exacta (divisor ≠ 0) y resta no negativa; tope de 3 dígitos (`maxInputLength`); normalización de ceros a la izquierda (`05 → 5`, `00 → 0`); `erase()` seguro en vacío; transición a `feedback`, conteo y racha en aciertos y errores |
| `test/presentation/layout_test.dart` | **8 pruebas** | Renderizado en superficie móvil `390×844` (densidad `3×`) a escala tipográfica `1.0×` y **`2.0×` (200 %)** para `CoverScreen`, `SetupScreen`, `SummaryScreen` y `SessionScreen`, verificando `tester.takeException() == null` (cero `RenderFlex overflow`), captura de dígitos y salida limpia |
| `test/widget_test.dart` | **1 prueba** | Flujo de entrada completo: apertura en `CoverScreen`, validación de `MaterialApp.title == 'Matik'`, presencia del escudo (`Image`) y navegación a `SetupScreen` al tocar `¡A jugar!` |

### 6.2 Detalle técnico: pruebas deterministas frente a animaciones en bucle

La mascota `Mascot` ejecuta un `AnimationController` continuo (`_float.repeat()` cada `2200 ms`). En pruebas de widgets de Flutter, llamar a `tester.pumpAndSettle()` sobre un árbol con animaciones infinitas provoca un bloqueo por *timeout* porque nunca deja de haber fotogramas programados.

Para resolverlo sin desactivar la animación real de producción:

- Los archivos `test/presentation/layout_test.dart` y `test/widget_test.dart` avanzan el reloj de forma acotada con `tester.pump(const Duration(milliseconds: ...))` (función auxiliar `_settle` con avances de `240 ms` y `700 ms`).
- En `test/domain/session_rules_test.dart`, las pruebas que disparan `submit()` invocan `notifier().backToSetup()` al final para cancelar el `Timer` de avance pendiente y evitar fallos en `tearDown`.

### 6.3 Validación en dispositivo físico y empaquetado de distribución

- **Validación visual y en hardware real:** además de las vistas renderizadas con `Baloo 2` empaquetada a `390×844` (`docs/capturas/kids-*.png`), la aplicación se probó en un teléfono físico Android (`1220×2712`, `docs/capturas/device-kids-*.png`) en modo `--release`, donde se validaron la fluidez de las animaciones, la respuesta háptica y el ajuste de márgenes con `SafeArea`.
- **APK release universal:** la compilación de distribución (`apps/cuenta_clara/build/app/outputs/flutter-apk/app-release.apk`, ~44 MB) empaqueta las tres arquitecturas ABI (`arm64-v8a`, `armeabi-v7a` y `x86_64`), permitiendo instalar Matik en prácticamente cualquier dispositivo o emulador Android sin depender de conexión a internet ni tiendas externas.
- **Respaldo Web autónomo:** es posible compilar una versión web *offline* (`--no-web-resources-cdn`) ejecutable desde un servidor HTTP local en la laptop como plan de contingencia para presentaciones en aula.

---

## 7. Guía rápida de ejecución, pruebas y compilación

Todos los comandos se ejecutan desde `apps/cuenta_clara/`:

```bash
# 1. Instalar dependencias
flutter pub get

# 2. Análisis estático (lints)
flutter analyze

# 3. Ejecutar la suite completa de 17 pruebas
flutter test

# 4. Ejecutar en desarrollo
flutter run

# 5. Ejecutar en dispositivo físico con animaciones a velocidad real (recomendado para demo)
flutter run --release

# 6. Compilar APK release universal (arm64-v8a, armeabi-v7a, x86_64)
flutter build apk --release

# 7. Compilar y servir respaldo Web 100 % offline
flutter build web --release --no-web-resources-cdn
python3 -m http.server 8080 --directory build/web
```
