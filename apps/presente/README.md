# Presente

Registro de asistencia para el salón. Un toque cambia el estado de cada alumno y
toda acción destructiva se puede deshacer.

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
flutter test                   # 10 pruebas: ciclo de estados, totales y notifier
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
  presentation/theme/grafito.dart  los mismos tokens que Cuenta Clara
  presentation/screens/            asistencia + hoja de alta
test/domain/attendance_test.dart   reglas con repositorio falso
```

## Nota sobre la persistencia

Se guarda **solo la plantilla de alumnos** (id y nombre). Los estados de asistencia
arrancan limpios en cada apertura porque pasar lista es una acción diaria. Guardar
el estado del día pasado como si fuera el de hoy sería un error de diseño, no una
mejora.
