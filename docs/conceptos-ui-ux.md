# Conceptos de UI/UX que estas dos apps demuestran

Cada concepto de esta lista existe en el código por una razón concreta, y se puede
proyectar en clase señalando el archivo. La idea no es "mira qué bonito", es
**mira por qué está así**.

---

## 1. La interfaz como máquina de estados

**Qué es.** Una pantalla no es una imagen: es un sistema con estados y transiciones
válidas. Nombrarlos explícitamente elimina la mitad de los bugs de interfaz.

**Dónde vive.** `apps/cuenta_clara/lib/domain/session.dart` (Dart puro), enum
`Phase`: `setup → playing → feedback → summary`.

**Cómo demostrarlo.** Pon la pregunta y presiona *Comprobar*: el estado cambia a
`feedback` y la app **no permite escribir** (el keypad se atenúa y se desactiva).
Eso no es un adorno, es la transición de estado impidiendo una entrada inválida.

**Por qué importa.** Con `Phase` en un solo lugar, la navegación deja de ser rutas
de navegador: en `main.dart` la pantalla se **deriva** del estado. No hay dos
fuentes de verdad que se puedan desincronizar.

---

## 2. Feedback multi-canal (nunca solo color)

**Qué es.** Toda acción necesita respuesta, y la respuesta no puede depender de un
solo canal sensorial. Color solo = inaccesible para daltonismo.

**Dónde vive.** `apps/cuenta_clara/lib/presentation/screens/session_screen.dart`,
`_FeedbackBanner` + la háptica en `SessionNotifier`
(`presentation/state/session_controller.dart`).

**Cómo demostrarlo.** Responde mal a propósito. Al mismo tiempo: fondo y borde rojo,
icono de cancelación, texto con la respuesta correcta ("Era 56") y una vibración
fuerte. Cuatro canales, un solo mensaje.

**Por qué importa.** Si alguien en el salón no distingue verde de rojo, la app
sigue siendo igual de clara.

---

## 3. Prevención de error antes que mensaje de error

**Qué es.** Lo mejor que puede hacer una interfaz con el error es **hacerlo
imposible**; lo segundo mejor es explicarlo; lo peor es dejarlo pasar y reclamar
después.

**Dónde vive.** `presentation/screens/session_screen.dart`, `_Keypad`: el teclado
solo tiene dígitos. En `domain/session.dart`, `press()` limita a 3 caracteres y
normaliza los ceros a la izquierda. El botón de comprobar está deshabilitado con la
entrada vacía (`SessionState.canSubmit`).

**Cómo demostrarlo.** Intenta escribir letras: no existe el botón. Intenta comprobar
vacío: está apagado y se ve apagado.

---

## 4. Momento de validación en formularios

**Qué es.** Validar mientras la persona escribe es regañarla antes de que termine.
El momento correcto es al salir del campo o al enviar.

**Dónde vive.** `apps/presente/lib/presentation/screens/add_student_sheet.dart`,
`_submit()`.

**Cómo demostrarlo.** Abre la hoja de alta y presiona *Agregar* con el campo vacío.
Aparece un error claro; al primer carácter se limpia solo.

**Por qué importa.** Es la diferencia entre un formulario que acompaña y uno que
pelea.

---

## 5. Empty state que enseña, no que informa

**Qué es.** El estado vacío es la primera pantalla que ve un usuario nuevo, y es la
que casi todos olvidan. "Sin datos" es basura; hay que decir qué hacer.

**Dónde vive.** `apps/presente/lib/presentation/screens/attendance_screen.dart`,
`_EmptyRoster`.

**Cómo demostrarlo.** Elimina todos los alumnos con swipe y observa el estado vacío:
explica qué pasa y ofrece la acción directa.

---

## 6. Acción destructiva reversible en lugar de confirmación

**Qué es.** Un `confirm()` interrumpe a todo el mundo para siempre, aunque nadie se
equivoque. Un "Deshacer" solo interrumpe a quien se equivocó, y en el momento en que
se equivocó.

**Dónde vive.** `presentation/screens/attendance_screen.dart`: `Dismissible` con
`_showUndo`, y el `markAll` mutando a todos sin preguntar nada.

**Cómo demostrarlo.** Desliza un alumno para eliminarlo y **deshaz** en el mismo
SnackBar. Luego "Marcar presentes" con el grupo completo y deshaz también.

**Por qué importa.** El patrón aparece en Gmail móvil, en iOS, en Material. Aquí está
implementado en 20 líneas.

---

## 7. Jerarquía tipográfica y números que no tiemblan

**Qué es.** En una pantalla hay un solo rey. En Cuenta Clara es la operación; en
Presente son los totales. Todo lo demás se ordena debajo de eso.

**Dónde vive.** `lib/presentation/theme/grafito.dart`, `monoText()` con
`FontFeature.tabularFigures()`.

**Cómo demostrarlo.** Mientras la sesión avanza, mira el contador de racha: los
dígitos **no se mueven** de lugar aunque cambien. Eso es porque todos ocupan el mismo
ancho. Sin esa propiedad, cada número nuevo empuja el layout.

---

## 8. Elevación sin sombras

**Qué es.** Profundidad no significa "sombra difusa". Se puede comunicar jerarquía
con variación de superficie, bordes de 1px y contraste.

**Dónde vive.** `presentation/theme/grafito.dart`: `canvas`, `surface`, `raised`,
`border`.

**Cómo demostrarlo.** Compara la app contra un template de Flutter sin tocar: el
template tiene sombras y azul de fábrica. Aquí el fondo es casi negro, las tarjetas
son casi el mismo negro un paso arriba, y una línea de 1px hace todo el trabajo.

---

## 9. Accesibilidad que no se ve pero se nota

**Qué es.** Etiquetas semánticas, tamaños de toque y contraste suficiente son parte
del diseño, no un extra del final.

**Dónde vive.**
- `Semantics` en cada tecla (`presentation/screens/session_screen.dart`, `_Key`) y
  en cada alumno (`presentation/screens/attendance_screen.dart`, `_StudentRow`): un
  lector de pantalla anuncia "Borrar", "Comprobar" o "Ana Ruiz, Presente".
- Teclas de 42 a 58 puntos: el mínimo recomendado es 44.
- El estado nunca se comunica solo con color: siempre lleva etiqueta e icono.

**Cómo demostrarlo.** Sube el tamaño de letra del sistema al 200%. La app no se
rompe: los textos grandes van dentro de `FittedBox` o de contenedores con espacio
elástico.

---

## 10. Presupuesto de movimiento

**Qué es.** La animación comunica (de dónde vino algo), no decora. Por eso tiene
duración explícita y se puede desactivar.

**Dónde vive.** `Grafito.quick` (160 ms) y `Grafito.page` (220 ms) en
`presentation/theme/grafito.dart`; `MediaQuery.of(context).disableAnimations` en
`main.dart` y en las pantallas.

**Cómo demostrarlo.** Activa "Quitar animaciones" en el teléfono y corre la app: las
transiciones se vuelven instantáneas, porque la interfaz respeta una preferencia del
sistema. La mayoría de los proyectos de la clase no lo hacen y no cuesta nada.

---

## 11. Estado derivado, no duplicado

**Qué es.** Si un dato se puede calcular, no se guarda. Guardarlo significa
actualizarlo en dos lugares y equivocarse en uno.

**Dónde vive.** `apps/presente/lib/domain/attendance_summary.dart` y
`attendanceSummaryProvider` en `presentation/state/attendance_controller.dart`: los
totales se cuentan desde la lista. No existe un contador propio que se pueda
desincronizar.

**Cómo demostrarlo.** Cambia el estado de un alumno y los totales de arriba cambian
solos. Nadie escribió código para actualizarlos.

---

## 12. El estado vive fuera de la pantalla

**Qué es.** Separar estado de interfaz permite probar la lógica sin dibujar nada y
cambiar el diseño sin tocar las reglas.

**Dónde vive.** Riverpod: `sessionProvider` y `attendanceProvider`, en
`presentation/state/` de cada app. Los widgets solo dibujan y llaman métodos. En
Presente, además, el notifier pide un `RosterRepository` por provider: la
persistencia es sustituible y por eso hay pruebas con un repositorio en memoria.

**Cómo demostrarlo.** En la presentación, enseña `session_state.dart` sin la
pantalla: se entiende el juego completo sin ver un solo píxel. Eso es arquitectura.
