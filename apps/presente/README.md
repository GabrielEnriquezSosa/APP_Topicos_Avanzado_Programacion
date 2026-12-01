# Presente

Registro de asistencia para el salón, **diseñado para personal y alumnos de
universidad**. Un toque cambia el estado de cada alumno y toda acción destructiva
se puede deshacer.

## Público y lenguaje visual

Un docente universitario espera densidad, jerarquía y una interfaz que no lo trate
como novato. De ahí la firma visual de **documento**: papel cálido, tinta navy,
burdeos para las acciones y latón para la identidad; títulos en **Playfair
Display** y datos en **Inter**; bordes de 1 px y sin sombras (la única permitida
vive en la barra inferior). La jerarquía se construye con tipografía y aire, no con
adornos. El sello institucional y el anillo de progreso están dibujados en código
con `CustomPainter`. Todos los valores viven en
`lib/presentation/theme/campus_theme.dart` (clase `Campus`): **tokens propios de
esta app, no compartidos con Cuenta Clara** — cada app tiene su público y su
lenguaje visual.

## Qué demuestra

- **Estado derivado, no duplicado**: los totales de presentes, retardos y ausentes
  se calculan desde la lista (`domain/attendance_summary.dart`). No existe un
  contador aparte que se pueda desincronizar.
- **Acción destructiva reversible**: borrar por deslizamiento y marcar a todos
  ofrecen "Deshacer" en lugar de un diálogo de confirmación que interrumpe a todos
  aunque nadie se equivoque.
- **Empty state que enseña**: con la lista vacía no dice "sin datos", explica qué
  hacer y da la acción.
- **Validación al enviar**: la hoja de alta no regaña mientras escribes; avisa
  cuando intentas guardar vacío.
- **El estado nunca se comunica solo con color**: cada estado lleva etiqueta e icono.
- **Frontera de persistencia invertida**: el notifier pide un `RosterRepository`;
  `shared_preferences` es una implementación, no una dependencia del dominio. Por eso
  las pruebas usan un repositorio en memoria.

## Correr

```bash
flutter pub get
flutter run                    # desarrollo
flutter run --release          # para presentar
flutter test                   # 16 pruebas: estados, totales, notifier y layout
flutter build web --release --no-web-resources-cdn   # respaldo sin internet
```

## Estructura

```
lib/
  domain/student.dart              AttendanceStatus (con su ciclo) y Student
  domain/attendance_summary.dart   totales derivados
  domain/roster_repository.dart    interfaz de persistencia (Dart puro)
  data/roster_repository_prefs.dart  implementación con shared_preferences
  presentation/state/attendance_controller.dart  notifier + providers
  presentation/theme/campus_theme.dart  tokens del lenguaje visual (Campus)
  presentation/widgets/            sello y anillo
  presentation/screens/            asistencia + hoja de alta
test/domain/attendance_test.dart   reglas con repositorio falso
```

## Nota sobre la persistencia

Se guarda **solo la plantilla de alumnos** (id y nombre). Los estados de asistencia
arrancan limpios en cada apertura porque pasar lista es una acción diaria. Guardar
el estado del día pasado como si fuera el de hoy sería un error de diseño, no una
mejora.
