# Tópicos Avanzados de Programación — Unidad de dispositivos móviles

Dos aplicaciones Flutter **separadas**, hechas como práctica ligera para demostrar
UI/UX en móvil: no hay backend, no hay red, no hay login. Todo lo que se ve está
pensado para poder señalarse en clase y explicarse.

| App | Qué es | Patrón que enseña |
| --- | --- | --- |
| **Cuenta Clara** | Entrenador de suma, resta, multiplicación y división | Bucle de interacción: entrada → feedback inmediato → resumen |
| **Presente** | Registro de asistencia | Datos y lista: formulario, estados, gestos, deshacer |

Las dos comparten un mismo lenguaje visual (**Grafito**), con los mismos tokens de
color, tipografía, radios y espacio. Esa consistencia es una decisión de
arquitectura, no casualidad.

## Requisitos

- Flutter 3.47+ (probado con Flutter 3.47.9 / Dart 3.13.7)
- Android SDK para correr en dispositivo; opcional navegador para la versión web

## Correr las apps

```bash
cd apps/cuenta_clara && flutter pub get && flutter run
cd apps/presente && flutter pub get && flutter run
```

Para la presentación, en dispositivo físico y en modo release (en debug un Android
modesto pierde frames y las animaciones se ven feas):

```bash
flutter run --release
```

Versión de respaldo sin cable ni Android. Con `--no-web-resources-cdn` el motor
(CanvasKit) queda dentro del build, así que **tampoco necesita internet**:

```bash
flutter build web --release --no-web-resources-cdn
cd build/web && python3 -m http.server 8080
```

## Estructura

```
apps/
  cuenta_clara/
    lib/domain/session.dart                 entidades y reglas en Dart puro
    lib/presentation/state/                 SessionNotifier + provider (Riverpod)
    lib/presentation/theme/grafito.dart     tokens Grafito + ThemeData
    lib/presentation/screens/               setup → session → summary
    test/domain/session_rules_test.dart     división exacta, resta no negativa, entrada
  presente/
    lib/domain/student.dart                 AttendanceStatus + Student
    lib/domain/attendance_summary.dart      totales derivados, nunca duplicados
    lib/domain/roster_repository.dart       frontera de persistencia (interfaz pura)
    lib/data/roster_repository_prefs.dart   implementación con shared_preferences
    lib/presentation/state/                 AttendanceNotifier + providers
    lib/presentation/theme/grafito.dart     los mismos tokens, copiados a propósito
    lib/presentation/screens/               asistencia + hoja de alta de alumno
    test/domain/attendance_test.dart        ciclo de estados y undo con repo falso
docs/
  conceptos-ui-ux.md                 qué se enseña, dónde vive y cómo se demuestra
  capturas/                           vistas renderizadas a 390x844 para el reporte
odd/tasks/apps-topicos.md            especificación y bitácora del trabajo
```

## Decisiones que vale la pena defender en la presentación

- **Riverpod sin codegen**: `NotifierProvider` para la sesión del juego,
  `AsyncNotifierProvider` para la lista, `Provider` para los totales derivados.
  Menos ceremonia, y el estado queda separado de la interfaz.
- **Tres capas con las dependencias hacia adentro**: `domain/` no importa Flutter,
  `data/` implementa una interfaz que declara `domain/`, y `presentation/` es lo
  único que conoce widgets y plugins. El `Notifier` de Riverpod es el caso de uso:
  no hay clases `UseCase` de una línea, que solo agregan archivos y no legibilidad.
- **Material 3 como comportamiento, no como piel**: se conservan navegación,
  estados y accesibilidad de M3, pero el `ColorScheme` es explícito (nunca
  `fromSeed`), la tipografía es propia y la elevación se expresa con bordes de 1px
  en lugar de sombras difusas.
- **Fuentes empaquetadas como assets**: `Inter` + `JetBrains Mono` van dentro del
  binario. Nada de `google_fonts` en runtime: el salón puede no tener wifi.
- **Dos proyectos separados, tema copiado**: los pidieron separados y un paquete
  compartido habría sido ceremonia que nadie califica.
- **Cero red**: ninguna de las dos apps hace una sola petición HTTP. La demo no
  puede fallar por el internet del aula.

## Reparto sugerido (equipo de 4 o más)

| Rol | Responsabilidad |
| --- | --- |
| App 1 · UI | Pantallas de Cuenta Clara, keypad, feedback, motion |
| App 1 · lógica | Generación de preguntas, máquina de estados, timing de avance |
| App 2 · UI | Lista, resumen, hoja de alta, gestos y deshacer |
| App 2 · lógica | Estados de asistencia, persistencia, resumen derivado |
| Sistema de diseño | Tokens Grafito, contraste, tipografía, revisar que nadie hardcodee color |
| Presentación | Guion de demo, conceptos, respaldo en video |

## Checklist antes de presentar

1. Las dos apps instaladas y abiertas una vez, para que el primer arranque no sea
   el de la demo.
2. Batería y cable de datos; probar el cable que se va a usar.
3. APK de respaldo instalado, por si el cable falla.
4. Versión web en la laptop con `--no-web-resources-cdn`, como último recurso.
5. Subir el tamaño de letra del sistema al 200% y confirmar que nada se rompe.
6. Tener a la mano la lista de alumnos real del grupo para Presente.
