# Cuenta Clara

Entrenador de suma, resta, multiplicación y división para móvil, **diseñado para
niños de preescolar (4-6 años)**. No es una calculadora: es una app que **enseña a
diseñar interfaz**. La diferencia importa, porque una calculadora resuelve el
problema y no demuestra nada de UI/UX.

## Público y lenguaje visual

Un niño de preescolar no lee instrucciones, no tolera texto denso y necesita
confirmación inmediata y afectiva. De ahí la firma visual de **sticker**: canvas
luminoso con cielo degradado, paleta saturada de cinco colores, tipografía
redondeada **Baloo 2**, bordes de 3 px con sombra sólida sin difuminado, y una
mascota que reacciona a lo que haces. Todos los valores viven en
`lib/presentation/theme/kids_theme.dart` (clase `Kids`); ningún widget inventa un
color propio.

## Qué demuestra

- **Máquina de estados explícita**: `setup → playing → feedback → summary`
  (`lib/domain/session.dart`). La pantalla se deriva del estado, no de rutas.
- **Teclado numérico propio**: los dígitos quedan en la zona del pulgar y el layout
  nunca se mueve, porque no aparece el teclado del sistema.
- **Feedback de cuatro canales**: color, icono, texto y vibración. Nunca solo color.
- **Prevención de error**: no se puede escribir una letra, ni enviar vacío, ni pasar
  de tres dígitos.
- **Números tabulares**: el contador de racha no se mueve de lugar al cambiar
  (`numberStyle()` con `FontFeature.tabularFigures()` en `kids_theme.dart`).
- **Movimiento con presupuesto**: 160 ms para micro-transiciones, 240 ms entre
  pantallas, 700 ms para la celebración; y todo se desactiva si el sistema pide
  quitar animaciones.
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
  presentation/theme/kids_theme.dart      tokens del lenguaje visual (Kids)
  presentation/widgets/                   mascota, estrellas, rebote, sticker
  presentation/screens/                   setup, session, summary
test/domain/session_rules_test.dart       reglas del juego
```

`domain/` no importa Flutter ni Riverpod: se puede leer y probar sin dibujar nada.
Esa es toda la arquitectura limpia que este proyecto necesita; un `UseCase` por
acción solo habría agregado archivos.
