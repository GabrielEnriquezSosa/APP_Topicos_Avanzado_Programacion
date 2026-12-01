# Cuenta Clara

Entrenador de suma, resta, multiplicación y división para móvil. No es una
calculadora: es una app que **enseña a diseñar interfaz**. La diferencia importa,
porque una calculadora resuelve el problema y no demuestra nada de UI/UX.

## Qué demuestra

- **Máquina de estados explícita**: `setup → playing → feedback → summary`
  (`lib/domain/session.dart`). La pantalla se deriva del estado, no de rutas.
- **Teclado numérico propio**: los dígitos quedan en la zona del pulgar y el layout
  nunca se mueve, porque no aparece el teclado del sistema.
- **Feedback de cuatro canales**: color, icono, texto y vibración. Nunca solo color.
- **Prevención de error**: no se puede escribir una letra, ni enviar vacío, ni pasar
  de tres dígitos.
- **Números tabulares**: el contador de racha no se mueve de lugar al cambiar.
- **Movimiento con presupuesto**: 160 ms para micro-transiciones, 220 ms entre
  pantallas, y todo se desactiva si el sistema pide quitar animaciones.
- **División siempre exacta y resta nunca negativa**: la pregunta se construye desde
  el producto y desde el minuendo, no al azar.

## Correr

```bash
flutter pub get
flutter run                    # desarrollo
flutter run --release          # para presentar: en debug un Android modesto pierde frames
flutter test                   # 15 pruebas: reglas del juego y layout a 390x844
flutter build web --release --no-web-resources-cdn   # respaldo sin internet
```

## Estructura

```
lib/
  domain/session.dart                     reglas y entidades (Dart puro)
  presentation/state/session_controller.dart   SessionNotifier + provider
  presentation/theme/grafito.dart         tokens del sistema de diseño
  presentation/screens/                   setup, session, summary
test/domain/session_rules_test.dart       reglas del juego
```

`domain/` no importa Flutter ni Riverpod: se puede leer y probar sin dibujar nada.
Esa es toda la arquitectura limpia que este proyecto necesita; un `UseCase` por
acción solo habría agregado archivos.
