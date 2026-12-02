# Documentación Técnica y de UI/UX — Asistec

**Asistec** es una aplicación móvil multiplataforma desarrollada en **Flutter** para el pase de lista rápido en aulas universitarias, diseñada para la asignatura *Tópicos Avanzados de Programación* (unidad de programación de dispositivos móviles) del **Instituto Tecnológico de Tuxtepec (ITTUX / TecNM)**. Opera 100 % sin conexión (*offline-first*), guarda la plantilla del grupo en almacenamiento local y demuestra principios verificables de arquitectura limpia y diseño UI/UX móvil centrado en ergonomía con una sola mano.

---

## 1. Ficha técnica y propósito

### Ficha técnica

| Atributo | Detalle |
| --- | --- |
| **Nombre comercial visible** | **Asistec** (Android `android:label`, iOS `CFBundleDisplayName` / `CFBundleName`, Web `<title>` y `manifest.json`, `MaterialApp.title`) |
| **Paquete interno / Application ID** | Paquete Dart: `presente` · Android `applicationId` / `namespace`: `mx.topicos.presente` |
| **Versión** | `1.0.0+1` (`apps/presente/pubspec.yaml`) |
| **Framework y lenguaje** | Flutter (Material 3) · Dart SDK `^3.13.7` |
| **Gestión de estado** | `flutter_riverpod` (`^2.6.1`, resuelta en `2.6.1`) |
| **Persistencia local** | `shared_preferences` (`^2.3.0`, resuelta en `2.5.6`) |
| **Conectividad requerida** | Ninguna (*offline-first*; cero peticiones de red, tipografías y recursos empaquetados) |
| **Sistema visual** | Dual: **Aula Nocturna** (modo oscuro por defecto) + **Campus Pulse** (modo claro con alternancia persistente) |
| **Contexto académico** | *Tópicos Avanzados de Programación* · Ing. en Sistemas Computacionales (ISC), 3er semestre · Instituto Tecnológico de Tuxtepec (S.E.P. · TecNM) |
| **Ubicación del proyecto** | `apps/presente/` |

### Propósito y público objetivo

- **Público objetivo:** Docentes y estudiantes de educación superior que necesitan pasar lista al inicio o cierre de una clase presencial sin fricción ni dependencia de internet en el salón.
- **Caso de uso real:** Registrar la asistencia de un grupo universitario con una sola mano en pocos segundos. Un toque sobre la tarjeta de cualquier estudiante avanza su estado en el ciclo `Ausente → Presente → Retardo → Ausente`; los indicadores de telemetría se actualizan al instante y las acciones masivas o eliminaciones se revierten mediante *Deshacer* sin diálogos que interrumpan el ritmo del aula.
- **Modelo de datos realista para aula:** La aplicación persiste únicamente la **plantilla del grupo** (identificador y nombre del estudiante) y la **preferencia de tema visual**. Los estados de asistencia inician limpios (`Ausente`) en cada apertura porque pasar lista es una tarea diaria; arrastrar marcas de una sesión anterior al día siguiente induciría errores operativos. En una instalación limpia se precargan 12 estudiantes semilla para permitir demostración inmediata.

---

## 2. Identidad de marca (Nombre, Logo e Identidad Institucional)

### 2.1 Evolución del nombre: de *Presente* a **Asistec**

El proyecto nació bajo el nombre preliminar *Presente*. Al evaluar la identidad desde la experiencia de usuario y el contexto académico surgieron dos problemas concretos:

1. **Ambigüedad semántica dentro de la propia interfaz:** La palabra *Presente* es también la etiqueta principal de uno de los tres estados de asistencia (`Presente`, `Retardo`, `Ausente`). Usarla simultáneamente como marca y como estado generaba redundancia visual y menor claridad en pantalla.
2. **Identidad genérica frente al entorno institucional:** Un nombre demasiado literal resultaba poco memorable para una herramienta pensada para el ecosistema de ingeniería y campus tecnológico.

Se adoptó entonces **Asistec**, acrónimo directo de **Asis**tencia + **Tec** (en afinidad con el Tecnológico Nacional de México y el Instituto Tecnológico de Tuxtepec). El cambio se aplicó de forma coherente y disciplinada:

- **Marca visible al usuario:** `Asistec` (y wordmark `ASISTEC` en la portada) en Android (`AndroidManifest.xml`), iOS (`Info.plist`), Web (`index.html`, `manifest.json`), `MaterialApp.title` y encabezado principal (`_AppHead`).
- **Término de dominio intacto:** *Presente* y *presentes* se conservaron exclusivamente para el estado de asistencia del estudiante (`AttendanceStatus.present`), la telemetría (`presentes`) y la acción masiva (`Todos presentes`).
- **Compatibilidad técnica sin pérdida de datos:** Se mantuvieron deliberadamente el nombre del paquete Dart (`presente`), el identificador de aplicación Android (`mx.topicos.presente` en `android/app/build.gradle.kts`) y las llaves de almacenamiento local (`presente.roster.v1` y `presente.theme_mode.v1`). De este modo, actualizar el APK en un teléfono que ya tenía instalada la versión anterior conserva íntegra la lista de alumnos y la preferencia de tema sin migraciones destructivas ni instalaciones duplicadas.

### 2.2 Diseño del ícono de lanzamiento

El ícono de la aplicación evolucionó en paralelo con el rediseño visual:

- **Versión anterior (superada):** Letra *"P"* en tipografía con serifa (*Playfair Display*) con línea de latón sobre fondo azul marino sobrio, alineada con la primera estética editorial.
- **Versión actual (Asistec):** Monograma geométrico blanco **"A"** cuya barra transversal se transforma en una palomita (*check*) con degradado de **cian (`#22D3EE`) a esmeralda (`#10B981`)**, asentado sobre el fondo azul medianoche de *Aula Nocturna* (`#090E1A`).
  - **Comunicación inmediata:** La "A" identifica la marca (*Asistec*) y el trazo en palomita comunica el propósito funcional (verificación de asistencia) sin necesidad de texto diminuto ilegible en el lanzador.
  - **Zona segura (*safe zone*):** El monograma se diseñó con margen perimetral generoso para evitar recortes cuando los lanzadores de Android aplican máscaras circulares, cuadradas redondeadas o *squircle*, así como en iconos *maskable* de PWA.
  - **Cobertura multiplataforma completa (25 archivos generados):**
    - **Android (5 densidades):** `mipmap-mdpi`, `mipmap-hdpi`, `mipmap-xhdpi`, `mipmap-xxhdpi` y `mipmap-xxxhdpi` (`ic_launcher.png`).
    - **iOS (15 resoluciones):** conjunto completo de `ios/Runner/Assets.xcassets/AppIcon.appiconset/` desde `20x20@1x` hasta `1024x1024@1x`.
    - **Web / PWA (5 archivos):** `web/favicon.png`, `web/icons/Icon-192.png`, `web/icons/Icon-512.png`, `web/icons/Icon-maskable-192.png` y `web/icons/Icon-maskable-512.png`.

### 2.3 Uso del escudo oficial del ITTUX

La portada (`CoverScreen`) integra el escudo oficial circular del **Instituto Tecnológico de Tuxtepec** (`apps/presente/assets/images/logo_ittux.png`), extraído directamente de documentación institucional del campus conservando su transparencia original.

En el código (`_Crest` en `lib/presentation/screens/cover_screen.dart`), el escudo se presenta bajo una regla estricta de respeto a identidad institucional:

- Se coloca siempre sobre un contenedor circular blanco (`Colors.white`, `112×112 px` con `padding: 8 px`) y `BoxFit.contain`, garantizando contraste limpio tanto en modo oscuro (*Aula Nocturna*) como en modo claro (*Campus Pulse*).
- **Nunca** se recolorea, recorta ni distorsiona su relación de aspecto.
- Incluye etiqueta semántica accesible (`Semantics(label: 'Escudo del Instituto Tecnológico de Tuxtepec')`) y excluye semántica redundante en el widget `Image.asset`.

---

## 3. Tecnologías y paquetes utilizados

Todas las dependencias declaradas en `apps/presente/pubspec.yaml` responden a una necesidad directa de la aplicación; se evitaron librerías accesorias, generación de código innecesaria (`build_runner`) y servicios externos en red.

| Tecnología / Paquete | Versión (`pubspec.yaml` / `lock`) | Rol y justificación técnica |
| --- | --- | --- |
| **Flutter SDK** | `sdk: flutter` (Material 3 activado) | Renderizado nativo multiplataforma (Android, iOS, Web) a 60/120 fps. Material 3 se conserva como capa de **comportamiento y accesibilidad** (`InkWell`, `SnackBar`, `ModalBottomSheet`, `Semantics`), mientras toda la apariencia visual se define explícitamente con tokens propios. |
| **Dart SDK** | `^3.13.7` | Lenguaje tipado con *null safety*, `abstract interface class` para fronteras limpias y enums mejorados (`AttendanceStatus` con etiqueta y transición `.next`). |
| **`flutter_riverpod`** | `^2.6.1` (resuelta `2.6.1`) | Gestión de estado reactiva y desacoplada de la UI (`AsyncNotifierProvider`, `NotifierProvider`, `Provider`, `StateProvider`). Permite inyectar dependencias con `overrides` en `ProviderScope` y `ProviderContainer` para pruebas unitarias y precarga del tema en `main()`. |
| **`shared_preferences`** | `^2.3.0` (resuelta `2.5.6`) | Persistencia clave-valor local y ligera para la plantilla de estudiantes (`presente.roster.v1`) y el modo de tema (`presente.theme_mode.v1`), sin sobrecarga de una base de datos relacional ni permisos especiales. |
| **`flutter_lints`** *(dev)* | `^6.0.0` (resuelta `6.0.0`) | Reglas de análisis estático oficial de Flutter (`analysis_options.yaml`) para mantener código limpio sin advertencias. |
| **`flutter_test`** *(dev)* | `sdk: flutter` | Pruebas unitarias de dominio, pruebas de integración de widgets y validación geométrica de layout a distintas escalas de texto. |
| **Tipografía empaquetada `Inter`** | `assets/fonts/Inter.ttf` | Empaquetada localmente en lugar de usar `google_fonts` en tiempo de ejecución para asegurar funcionamiento 100 % *offline* y soporte de cifras tabulares (`FontFeature.tabularFigures()`). *(Nota: `pubspec.yaml` aún conserva la entrada heredada `PlayfairDisplay.ttf` de una iteración visual anterior, aunque el sistema visual activo emplea exclusivamente `Inter` mediante `Campus.sans`).* |

---

## 4. Arquitectura y organización del código

Asistec sigue **Arquitectura Limpia (*Clean Architecture*) en 3 capas** con flujo de dependencias estrictamente hacia el interior: `presentation/` y `data/` conocen `domain/`, pero `domain/` es **Dart puro** sin importar `package:flutter` ni `shared_preferences`.

```mermaid
flowchart LR
    subgraph Presentation["Capa de Presentación (Flutter + Riverpod)"]
        UI["Pantallas y Widgets\n(CoverScreen, AttendanceScreen, AddStudentSheet)"]
        State["Estado y Notifiers\n(AttendanceNotifier, ThemeModeNotifier,\nshowIntroProvider, rosterViewModeProvider)"]
        Theme["Sistema de Diseño\n(PulsePalette, StatusVisual, Campus)"]
    end

    subgraph Domain["Capa de Dominio (Dart puro)"]
        Entities["Entidades y Reglas\n(Student, AttendanceStatus,\nAttendanceSummary)"]
        Contract["Interfaz de Persistencia\n(RosterRepository)"]
    end

    subgraph Data["Capa de Datos"]
        Prefs["SharedPreferencesRosterRepository\n(llave: presente.roster.v1)"]
    end

    UI --> State
    UI --> Theme
    State --> Entities
    State --> Contract
    Prefs -. implementa .-> Contract
    Prefs --> Entities
```

### Decisiones arquitectónicas clave

1. **Inversión de dependencias en persistencia:** `AttendanceNotifier` jamás importa `shared_preferences`; consume la interfaz `RosterRepository` a través de `rosterRepositoryProvider`. En producción se resuelve con `SharedPreferencesRosterRepository` (`lib/data/roster_repository_prefs.dart`); en pruebas unitarias y de layout se sustituye por un repositorio en memoria (`FakeRosterRepository`) con un solo `override`.
2. **Estado derivado, nunca duplicado:** `AttendanceSummary` (`lib/domain/attendance_summary.dart`) y `attendanceSummaryProvider` calculan `present`, `late`, `absent`, `total`, `marked`, `ratio` e `isComplete` directamente a partir de la lista de estudiantes. No existen contadores paralelos susceptibles de desincronizarse.
3. **Eliminación del parpadeo en arranque en frío (*cold-start flash*):** En `lib/main.dart`, antes de llamar a `runApp()`, se ejecuta `WidgetsFlutterBinding.ensureInitialized()` y `await loadSavedThemeMode()`. El valor recuperado se inyecta mediante `initialThemeModeProvider.overrideWithValue(initialThemeMode)` en `ProviderScope`. Así, si el usuario eligió modo claro, el primer fotograma se dibuja directamente en modo claro sin destellar primero en oscuro. Si un entorno de pruebas monta `ProviderScope` sin override, `ThemeModeNotifier` hidrata el valor de forma asíncrona de respaldo respetando `_userUpdated` y `_disposed` para evitar condiciones de carrera.
4. **Persistencia real al usar *Deshacer* (`restore()`):** En `AttendanceNotifier.restore(List<Student> students)`, el controlador compara la longitud y la secuencia de identificadores contra el estado actual. Si la restauración revierte una eliminación o un alta (es decir, cambió la membresía del grupo), invoca `unawaited(_persist(students))` para actualizar `SharedPreferences` de inmediato sin bloquear el toque en la interfaz. Si solo revierte marcas de asistencia (`Todos presentes` o `Reiniciar`), actualiza únicamente el estado en memoria.
5. **Separación entre estado de dominio y estado de presentación:** `showIntroProvider` (visibilidad de la portada), `rosterViewModeProvider` (`grid` vs. `list`) y `themeModeProvider` (`dark` vs. `light`) viven en `lib/presentation/state/intro_provider.dart`, totalmente aislados de las reglas de asistencia.

### Mapa comentado de archivos clave (`apps/presente/`)

| Ruta | Capa | Responsabilidad |
| --- | --- | --- |
| `lib/main.dart` | Arranque | Precarga `ThemeMode` guardado, configura `ProviderScope`, `MaterialApp` (`title: 'Asistec'`), temas claro/oscuro y conmutación entre `CoverScreen` y `AttendanceScreen`. |
| `lib/domain/student.dart` | Dominio | Define `AttendanceStatus` (etiquetas y ciclo `.next`) y la entidad inmutable `Student` con serialización JSON que omite deliberadamente el estado diario. |
| `lib/domain/attendance_summary.dart` | Dominio | Modelo inmutable de métricas derivadas (`total`, `marked`, `ratio`, `isComplete`). |
| `lib/domain/roster_repository.dart` | Dominio | Contrato `abstract interface class RosterRepository` (`load()` y `save()`). |
| `lib/data/roster_repository_prefs.dart` | Datos | Implementación `SharedPreferencesRosterRepository` con llave `presente.roster.v1` y plantilla inicial de 12 alumnos semilla. |
| `lib/presentation/state/attendance_controller.dart` | Presentación (Estado) | `rosterRepositoryProvider`, `attendanceProvider` (`AttendanceNotifier`) y `attendanceSummaryProvider`. |
| `lib/presentation/state/intro_provider.dart` | Presentación (Estado) | `loadSavedThemeMode()`, `initialThemeModeProvider`, `themeModeProvider` (`ThemeModeNotifier`, llave `presente.theme_mode.v1`), `showIntroProvider` y `rosterViewModeProvider`. |
| `lib/presentation/theme/campus_theme.dart` | Presentación (Tema) | Tokens `Campus`, `StatusVisual`, `PulsePalette` (`dark` y `light`), `campusTheme()`, `formatTodayLabel()`, `studentInitials()` y `tabularStyle()`. |
| `lib/presentation/screens/cover_screen.dart` | Presentación (UI) | Portada institucional ITTUX con fondo radial `_CoverBackdropPainter`, escudo oficial `_Crest`, tarjeta `_GroupPreview` con fecha y conteo en vivo y CTA degradado. |
| `lib/presentation/screens/attendance_screen.dart` | Presentación (UI) | Pantalla principal: `_AppHead`, `_TelemetryCard`, `_RosterGrid` (2 columnas), `_RosterList` (lista compacta), `_StudentCard`, `_ActionBar`, `_EmptyRoster` y `_ErrorState`. |
| `lib/presentation/screens/add_student_sheet.dart` | Presentación (UI) | Hoja modal inferior (`showAddStudentSheet`) con validación al enviar y adaptación al teclado. |
| `test/domain/attendance_test.dart` | Pruebas | 10 pruebas unitarias de dominio y `AttendanceNotifier` con `FakeRosterRepository`. |
| `test/widget_test.dart` | Pruebas | 3 pruebas de integración de portada, alta con validación y persistencia de tema entre reinicios. |
| `test/presentation/layout_test.dart` | Pruebas | 11 pruebas de layout en `390×844`, 12 alumnos sin scroll a `1.0x`, resiliencia a `2.0x`, tema claro/oscuro, vista lista y eliminación con *Deshacer*. |

---

## 5. Diseño UI/UX

El diseño de interfaz y experiencia de usuario es el eje central de Asistec. Cada decisión visual y de interacción responde a un problema real del salón de clases y se encuentra respaldada directamente en el código.

### 5.1 Evolución del diseño: del enfoque sobrio a **Aula Nocturna + Campus Pulse**

La identidad visual no se eligió por intuición aislada; atravesó un proceso iterativo documentado en el repositorio:

1. **Etapa inicial (superada) — Estética editorial sobria:** Las primeras iteraciones utilizaron una metáfora de "documento de papel" (fondos claros pálidos, tinta azul marino, tipografía con serifa *Playfair Display* y controles discretos). Al probarla frente al objetivo académico, la interfaz se percibió excesivamente sobria, apagada y con poca diferenciación táctil para un entorno de ingeniería móvil moderno.
2. **Exploración en prototipos HTML interactivos (`design/presente-redesign/`):** Antes de reescribir el código Flutter, se prototiparon tres direcciones completas en HTML/CSS para comparar compromisos reales de usabilidad:
   - **`01-campus-pulse.html` (*Campus Pulse*):** Tema claro vibrante en azul cobalto (`#2563EB`) sobre lienzo frío (`#F2F6FC`), tarjetas blancas, barra segmentada y franja de filtros por estado (`Todos`, `Presentes`, `Retardos`, `Ausentes`).
   - **`02-aula-nocturna.html` (*Aula Nocturna*):** Modo oscuro de campus tecnológico (`#090E1A`) con acento cian (`#22D3EE`), portada centrada, tarjeta de telemetría compacta en vivo y cuadrícula táctil de 2 columnas diseñada para mostrar a los 12 alumnos sin desplazamiento vertical.
   - **`03-campus-vivo.html` (*Campus Vivo*):** Estilo *neo-bento* cálido con tres botones directos (`✓ / ⏱ / ✕`) en cada tarjeta para evitar el ciclo por toque, a costa de multiplicar los controles visibles por fila.
3. **Síntesis final implementada en Flutter:** A partir de la retroalimentación directa sobre los prototipos (`design/presente-redesign/comments.json` y `handoffs.json`), la versión final integró lo mejor de las direcciones 01 y 02:
   - **Tema dual con identidad propia:** **Aula Nocturna** (`ThemeMode.dark`) como experiencia predeterminada de alto contraste y baja fatiga visual, combinada con **Campus Pulse** (`ThemeMode.light`) como contraparte diurna vibrante en azul cobalto, alternables con un toque y persistidas entre sesiones.
   - **Compromiso consciente sobre densidad vs. filtros:** Frente a la franja de filtros por estado explorada en `01-campus-pulse.html`, la implementación final adoptó la **tarjeta de telemetría compacta** de `02-aula-nocturna.html` con barra discreta de un segmento por alumno y tres contadores en vivo (`presentes`, `retardos`, `ausentes`). Eliminar una fila extra de botones de filtro liberó exactamente el espacio vertical necesario para que **los 12 alumnos en cuadrícula de 2 columnas quepan simultáneamente en un teléfono de `390×844` a escala `1.0x` sin hacer scroll**, reduciendo la interacción de pase de lista al mínimo esfuerzo posible.

### 5.2 Sistema de diseño dual (`lib/presentation/theme/campus_theme.dart`)

El sistema visual se implementa mediante `ThemeExtension<PulsePalette>` y la estructura inmutable `StatusVisual` (ambas con interpolación `lerp()` para transiciones fluidas entre tema oscuro y claro), complementadas con las constantes geométricas y temporales de la clase `Campus`.

#### Paleta de superficies, tintas y acentos

| Rol del token | **Aula Nocturna** (`PulsePalette.dark`) | **Campus Pulse** (`PulsePalette.light`) | Uso principal |
| --- | --- | --- | --- |
| `canvas` | `#090E1A` | `#F2F6FC` | Fondo principal del `Scaffold` |
| `canvasDeep` | `#070C16` | `#E8EFFA` | Base inferior del degradado en portada |
| `surface` | `#131C31` | `#FFFFFF` | Tarjetas de alumno, controles de cabecera y dock claro |
| `surface2` | `#1B2642` | `#F8FAFF` | Superficie secundaria, degradado superior de telemetría |
| `surface3` | `#111A2E` | `#FFFFFF` | Fondo de la hoja modal `AddStudentSheet` |
| `inputFill` | `#0B1222` | `#FFFFFF` | Relleno del campo de texto en alta de alumno |
| `line` / `lineStrong` | `#2994A3B8` / `#4D94A3B8` | `#E2EAF4` / `#CBD5E1` | Bordes sutiles de 1 px y divisores |
| `accent` / `accentBright` | `#06B6D4` / `#22D3EE` | `#2563EB` / `#1D4ED8` | Identidad interactiva, `% ASISTENCIA`, botón `+` y CTA |
| `primaryInk` | `#042F2E` | `#FFFFFF` | Texto sobre botones primarios con contraste reforzado |
| `ink` / `ink2` / `ink3` | `#F8FAFC` / `#CBD5E1` / `#94A3B8` | `#0F172A` / `#334155` / `#5A6A80` | Jerarquía tipográfica primaria, secundaria y auxiliar |
| `snackbarBg` / `snackbarAction` | `#1B2642` / `#67E8F9` | `#0F172A` / `#93C5FD` | Barra flotante de confirmación y acción *Deshacer* |

#### Paleta semántica por estado (`StatusVisual`)

Cada estado agrupa 9 tokens coordinados (color principal, versión brillante, borde, halo ambiental, fondo de insignia, texto de insignia, inicio y fin del gradiente de avatar, y tinta de iniciales):

| Estado | `main` (Dark / Light) | `badgeBg` (Dark / Light) | `badgeInk` (Dark / Light) | Avatar gradiente (`start → end`) |
| --- | --- | --- | --- | --- |
| **Presente** | `#10B981` / `#059669` | `#2E10B981` / `#D1FAE5` | `#6EE7B7` / `#047857` | Dark: `#34D399 → #10B981` · Light: `#34D399 → #059669` |
| **Retardo** | `#F59E0B` / `#D97706` | `#2EF59E0B` / `#FEF3C7` | `#FCD34D` / `#92400E` | Dark: `#FCD34D → #F59E0B` · Light: `#FBBF24 → #D97706` |
| **Ausente** | `#F43F5E` / `#E11D48` | `#2EF43F5E` / `#FFE4E6` | `#FDA4AF` / `#BE123C` | Dark: `#FB7185 → #F43F5E` · Light: `#FB7185 → #E11D48` |

> **Contraste y legibilidad (WCAG AA):** Tanto los pares de tinta sobre superficie (`#F8FAFC` sobre `#131C31` en oscuro y `#0F172A` sobre `#FFFFFF` en claro) como las tintas de insignias (`#6EE7B7`/`#047857`, `#FCD34D`/`#92400E`, `#FDA4AF`/`#BE123C`) y los botones primarios (`#042F2E` sobre cian brillante en oscuro, `#FFFFFF` sobre azul cobalto en claro) se calibraron para superar consistentemente los umbrales de contraste WCAG AA.

#### Tipografía, geometría, elevación y presupuesto de movimiento

- **Tipografía geométrica y cifras tabulares:** Toda la interfaz emplea `Inter` (`Campus.sans`). Todos los contadores, porcentajes y métricas (`_TelemetryCard`, `_TelemetryCount`, `_GroupPreview`) aplican `tabularStyle()` con `FontFeature.tabularFigures()`. Así, cada dígito ocupa exactamente el mismo ancho horizontal y los números nunca "tiemblan" ni desplazan el layout al incrementar o disminuir.
- **Escala de radios y espaciado:** Radios consistentes (`radiusRow: 12`, `radiusControl: 13`, `radiusTile: 14`, `radiusTelemetry: 16`, `radiusPreview: 18`, `radiusSheet: 26`, `radiusPill: 999`) y escala modular de espaciado (`s4` a `s24`).
- **Elevación diferenciada por tema:** En *Aula Nocturna* la profundidad se construye con capas tonales (`canvas → surface → surface2`), bordes coloreados por estado (`role.border`) y un halo ambiental sutil (`role.glow`, opacidad `0.28`) debajo de cada tarjeta. En *Campus Pulse* las tarjetas blancas usan borde limpio y una sombra suave de baja dispersión (`blurRadius: 8`, `offset: (0, 2)`).
- **Presupuesto de movimiento accesible:** Tres duraciones explícitas en `Campus`: `fast` (`140 ms`), `state` (`180 ms`) y `bar` (`240 ms`). Todos los widgets animados (`AnimatedContainer`, `AnimatedSwitcher` y el desplazamiento `_revealLastStudent`) consultan `MediaQuery.of(context).disableAnimations` (o `MediaQuery.disableAnimationsOf(context)`) para volverse instantáneos cuando el usuario activa la preferencia de accesibilidad *Quitar animaciones* del sistema operativo.

### 5.3 Principios de UI/UX demostrados en código

| Principio UI/UX | Implementación exacta en código | Por qué mejora la experiencia |
| --- | --- | --- |
| **Densidad controlada y ergonomía a una mano** | `_RosterGrid` (cuadrícula de 2 columnas con filas pareadas) y `_RosterList` con alternador `Lista` / `Cuadrícula` en `attendance_screen.dart` | En `390×844` a escala `1.0x`, los 12 alumnos caben sin scroll en cuadrícula, permitiendo marcar al grupo entero desde la zona natural del pulgar; si un grupo crece o se prefieren nombres completos en una línea, el docente cambia a vista de lista en un toque. |
| **Telemetría en vivo con barra discreta por alumno** | `_TelemetryCard` y `_TelemetryCount` en `attendance_screen.dart` + `attendanceSummaryProvider` | Muestra el avance en tres niveles simultáneos: proporción `presentes / total`, porcentaje `% ASISTENCIA` y una barra horizontal donde **cada segmento representa a un alumno individual** y cambia de color suavemente al instante, seguida de los conteos con icono de `presentes`, `retardos` y `ausentes`. |
| **Semántica multi-canal (nunca solo color)** | `_StudentCard`, `_StatusTag`, `_stateIcon()`, `HapticFeedback` y `Semantics` en `attendance_screen.dart` | Ningún estado depende únicamente del color (accesible para daltonismo): cada estado combina **icono** (`check_rounded`, `schedule_rounded`, `close_rounded`), **etiqueta textual** (`Presente`, `Retardo`, `Ausente`), **color + franja lateral de 3 px**, **avatar circular degradado con iniciales**, **respuesta háptica** (`selectionClick` al ciclar, `mediumImpact` en acciones masivas) y **anuncio para lector de pantalla** (`"<Nombre>, <Estado>. Toca para cambiar el estado."`). |
| **Acciones destructivas y masivas reversibles** | `_DeleteButton`, `_showUndo()`, `markAll()` y `restore()` en `attendance_screen.dart` y `attendance_controller.dart` | En lugar de diálogos modales de confirmación que frenan a todos los usuarios incluso cuando no se equivocan, eliminar un alumno, agregarlo, marcar `Todos presentes` o `Reiniciar` ejecutan la acción de inmediato y muestran un `SnackBar` flotante de 5 segundos con `Deshacer`. Al revertir una eliminación o alta, `restore()` persiste automáticamente la membresía restaurada. |
| **Prevención de error y validación no intrusiva** | `_AddStudentSheet._submit()` en `add_student_sheet.dart` | No regaña al usuario mientras escribe: valida solo al presionar *Agregar* (o `TextInputAction.done`), recorta espacios en blanco (`trim()`), muestra `"Escribe un nombre"` si está vacío y limpia el error al primer carácter escrito. Además habilita `autofocus`, `TextCapitalization.words` y compensa la altura del teclado con `MediaQuery.viewInsetsOf(context).bottom`. |
| **Estado vacío instructivo y estado de error claro** | `_EmptyRoster` y `_ErrorState` en `attendance_screen.dart` | Si la lista queda vacía, evita mensajes inertes como *"Sin datos"*: explica qué ocurrió, recuerda que puede recuperarse con *Deshacer* y ofrece directamente el botón `Agregar alumno`. Si fallara la carga, `_ErrorState` comunica el problema de forma legible. |
| **Preferencia de tema persistente sin parpadeo** | `loadSavedThemeMode()` en `main.dart` + `ThemeModeNotifier` en `intro_provider.dart` | Respeta el entorno lumínico del aula (salón con proyector oscuro vs. luz solar directa) recordando la elección entre reinicios sin destello de color al arrancar. |
| **Objetivos táctiles y resiliencia al 200 % de fuente** | `_AppHead`, `_ActionBar`, `_CoverCta`, `FittedBox` y `ConstrainedBox` en `cover_screen.dart` y `attendance_screen.dart` | Todos los controles primarios y de navegación cumplen `≥44×44 px` (botones de cabecera `44×44 px`, barra inferior y hoja modal `48 px`, CTA de portada `54 px`, tarjetas `≥74 px` / `≥54 px`). Como decisión ergonómica deliberada, `_DeleteButton` mide `30×30 px` en cuadrícula (`32×32 px` en lista) en la esquina inferior derecha para reducir eliminaciones accidentales al marcar rápido, compensado por el *Deshacer* inmediato. Al subir el texto del sistema al `200%` (`>1.3x`), `_AppHead` apila sus controles en un `Wrap`, el bloque cabecera+telemetría se acota al `45%` de la altura disponible con scroll propio y `FittedBox` evita desbordamientos (`RenderFlex overflow`). |

### 5.4 Recorrido pantalla por pantalla

#### 1. Portada institucional (`lib/presentation/screens/cover_screen.dart`)
- **Atmósfera visual:** `_CoverBackdropPainter` dibuja un fondo con degradado vertical y tres halos radiales sutiles (cian/esmeralda en oscuro; cobalto/esmeralda/índigo en claro), envuelto en `ExcludeSemantics` por ser decorativo.
- **Identidad ITTUX:** Escudo oficial (`_Crest`) en círculo blanco de `112×112 px`, rótulo superior `S.E.P. · TECNOLÓGICO NACIONAL DE MÉXICO`, wordmark `ASISTEC` dentro de `FittedBox` (escala limpia al 200 % de texto) y píldora de carrera `Ing. en Sistemas Computacionales (ISC)`.
- **Vista previa viva del grupo (`_GroupPreview`):** Muestra la insignia `en vivo`, los tres chips informativos de estado (`Presente`, `Retardo`, `Ausente`), la **fecha real del día en español** generada con `formatTodayLabel()` (por ejemplo, *Martes 1 de diciembre*) y el conteo reactivo del grupo (`ISC · 3er semestre · 12 alumnos en lista`).
- **Entrada directa:** Botón principal en píldora con degradado `Iniciar pase de lista` (`minHeight: 54 px`), que actualiza `showIntroProvider` a `false`, más pie institucional `Instituto Tecnológico de Tuxtepec`.

#### 2. Pantalla principal de pase de lista (`lib/presentation/screens/attendance_screen.dart`)
- **Cabecera integrada (`_AppHead`):** A la izquierda muestra `Asistec`, el subtítulo del grupo (`ISC · 3er semestre`) y la fecha local actual. A la derecha presenta tres controles de `44×44 px` mínimo: alternador de tema claro/oscuro (`light_mode_outlined` / `dark_mode_outlined`), alternador de vista `Lista` / `Cuadrícula` y botón `+` (`Agregar alumno`). Si la escala tipográfica supera `1.3x`, los controles pasan ordenadamente a una segunda fila.
- **Tarjeta de telemetría (`_TelemetryCard`):** Presenta el cociente `presentes / total`, el porcentaje de asistencia (`% ASISTENCIA`), la barra segmentada discreta (un segmento animado por estudiante) y los tres contadores resumidos con ícono y cifra tabular.
- **Roster interactivo (`_RosterGrid` / `_RosterList`):**
  - En **cuadrícula de 2 columnas** (predeterminada), cada `_StudentCard` (mínimo `74 px` de alto) incluye una franja vertical de acento de `3 px` a la izquierda, avatar circular degradado de `30×30 px` con iniciales (`studentInitials()`), insignia de estado animada (`_StatusTag`), nombre completo del alumno y botón explícito de papelera en la esquina inferior derecha.
  - En **vista de lista**, cada tarjeta pasa a fila horizontal compacta (mínimo `54 px` de alto) alineando avatar, nombre expandido, insignia de estado y papelera.
  - Al tocar cualquier parte de la tarjeta se dispara `HapticFeedback.selectionClick()` y el estado rota inmediatamente (`Ausente → Presente → Retardo → Ausente`).
- **Dock inferior de acciones rápidas (`_ActionBar`):** Barra fija en la parte inferior con dos botones en píldora de `48 px` de altura: `Todos presentes` (degradado cian→esmeralda en modo oscuro; cobalto sólido en modo claro) y `Reiniciar` (botón delineado que regresa a todos a `Ausente`). Ambos se deshabilitan visual y funcionalmente cuando la lista está vacía y ofrecen `Deshacer` inmediato en `SnackBar`.

#### 3. Hoja modal de registro de alumno (`lib/presentation/screens/add_student_sheet.dart`)
- **Presentación contextual:** Se despliega como `ModalBottomSheet` con bordes superiores redondeados (`26 px`), tirador superior de arrastre, título `Agregar alumno` y contexto del dispositivo (`Se sumará al grupo ISC · 3er semestre en este dispositivo.`).
- **Captura rápida y accesible:** Campo `NOMBRE Y APELLIDO` con `autofocus: true`, capitalización automática por palabra y ejemplo guía (`Ej. Mariana Cortés`). Botones inferiores de `48 px`: `Cancelar` y `Agregar`.
- **Retroalimentación tras guardar:** Al confirmar un nombre válido, la hoja se cierra, el alumno se agrega al final de la plantilla persistida, `_revealLastStudent()` desplaza suavemente el scroll para hacerlo visible y el `SnackBar` confirma `"<Nombre> agregado · <N> en lista"` con opción `Deshacer`.

---

## 6. Otras mejoras técnicas y aseguramiento de calidad

Más allá de la interfaz visible, el proyecto incorpora controles de calidad automatizados y verificaciones de despliegue real:

### 6.1 Análisis estático
El proyecto utiliza `package:flutter_lints/flutter.yaml` (`flutter_lints: ^6.0.0`, configurado en `apps/presente/analysis_options.yaml`) y se mantiene libre de errores y advertencias con `flutter analyze`.

### 6.2 Suite de 24 pruebas automatizadas

| Archivo de pruebas | Cantidad | Cobertura verificada |
| --- | --- | --- |
| `test/domain/attendance_test.dart` | **10 pruebas** | Ciclo completo de `AttendanceStatus.next`; cálculo de `total`, `marked`, `ratio` (incluyendo lista vacía) e `isComplete` en `AttendanceSummary`; operaciones de `AttendanceNotifier` con `FakeRosterRepository` (`cycleStatus`, `markAll`, `restore`, `add` con recorte y rechazo de espacios en blanco, `remove` selectivo y persistencia real en disco al ejecutar `restore()` tras una eliminación). |
| `test/widget_test.dart` | **3 pruebas** | Flujo completo de portada institucional → pantalla de pase de lista; apertura de hoja de alta, validación de nombre vacío y alta exitosa con `Deshacer`; persistencia real del cambio de tema oscuro ↔ claro entre reinicios simulados con nuevos `ProviderScope`. |
| `test/presentation/layout_test.dart` | **11 pruebas** | Pruebas geométricas en viewport móvil `390×844` (densidad `3x`): portada, cuadrícula de 12 alumnos con nombres largos y estado vacío tanto a escala **`1.0x` como `2.0x`** sin excepciones de `RenderFlex` overflow; comprobación geométrica de que **los 12 alumnos caben sin scroll a `1.0x`** (`lastCardBottom < dockTop`); actualización en vivo de telemetría al tocar y usar `Todos presentes` + `Deshacer`; cambio a modo claro y vista de lista sin overflow; eliminación por botón de papelera y restauración con `Deshacer`. |

### 6.3 Validación en dispositivo real, Web y APK universal

- **Verificación en dispositivo físico Android:** Validación visual y táctil de la portada con el escudo del ITTUX, respuesta háptica, fluidez en cambios de estado, persistencia tras cerrar la aplicación e ícono de lanzamiento propio en el cajón de aplicaciones.
- **Compilación Web autónoma sin internet:** Compilada con `--release --no-web-resources-cdn` para servir como respaldo demostrable en navegador local sin depender de CDN ni red externa.
- **Empaquetado Android Release:** Generación de APK release universal compatible con arquitecturas `arm64-v8a`, `armeabi-v7a` y `x86_64`, listo para instalación directa en equipos físicos durante la presentación presencial.

---

## 7. Guía rápida de ejecución, pruebas y compilación

Todos los comandos siguientes se ejecutan desde el directorio `apps/presente/`:

```bash
# 1. Instalar dependencias
flutter pub get

# 2. Verificar análisis estático (0 issues esperados)
flutter analyze

# 3. Ejecutar la suite completa de 24 pruebas automatizadas
flutter test

# 4. Ejecutar en dispositivo o emulador (desarrollo / presentación)
flutter run
flutter run --release

# 5. Compilar APK release universal para Android (arm64-v8a, armeabi-v7a, x86_64)
flutter build apk --release

# 6. Compilar versión Web autónoma sin dependencias de CDN (respaldo offline)
flutter build web --release --no-web-resources-cdn
```
