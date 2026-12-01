# Apps Tópicos Avanzados — Cuenta Clara + Presente

Dos aplicaciones Flutter separadas para la unidad de *programación de dispositivos móviles*, práctica ligera enfocada en UI/UX. Entrega presencial corriendo en el aula.
Equipo: 4 o más. Fecha: mañana.

## Specs

- **S1** — "necesitas 2 aplicaciones para su materia de topicos avanzados de programacion en la unidad de programacion de dispositivos moviles, una practica ligera, unicamente como para que vean la funcionalidad , enfocandose en la UI/UX"
- **S2** — "son 2 apps separadas"
- **S3** — Stack y forma de entrega: Flutter; "Presencial, corriendo en el aula"; "En equipo" (4 o más); entrega "mañana"; rúbrica "Solo interfaz y experiencia de usuario".
- **S4** — "hazlo con riverpod, ya estoy acostumbrado a ese paquete"
- **S5** — "material 3 siento que es muy simple y general, adecualo mejor al proyecto con una paleta de colores, haz algo mejor mas bonito, minimalista, que se vea super chido como tecnologico pero tambien hermoso"
- **S6** — "aver yo creo que podemos hacer eso y no falta recortarlo, son cosas basicas": alcance completo de tres pantallas por app, sin extras fuera del plan base.
- **S7** — App 1 **Cuenta Clara**: entrenador de suma, resta, multiplicación y división (no calculadora). App 2 **Presente**: registro de asistencia.
- **S8** — "puedes hacerlo con arquitectura limpia para mejor legibilidad?": reestructurar las dos apps en capas con dirección de dependencia hacia adentro, sin cambiar comportamiento observable.
- **S9** — "aver en la app de las cuenta clara( aunque son operaciones aritmeticas), la interfaz parece muy sobria vamos a hacer algo cambia el diseño para una app infantil como si fuera dirigida a un preescolar teniendo animaciones, imagenes, y colores para ese tipo de publico que son niños de preescolar, que sean faciles de utilizar"
- **S10** — "para el otro proyecto de los alumnos tambien cambia el diseño por algo mas universitario, osea que la tematica sea para universidades o escuelas de toda categoria, por lo que un diseño elegante, profesional, teniendo animaciones e imagenes adecuados a ese ambito"
- **S11** — "a las 2 aplicaciones ponle una pantalla principal que sera la portada o la introduccion de la app, ojo las 2 apps deben tener el logo oficial de la escuela de ITTUX recuerda que tenemos documentos que tienen el logo oficial"
- **S12** — "perfecto ahora puedes poner el logo a la app porque el logo de la app de la apk sigue siendo la de flutter, cámbialo por el de la app designada de cada uno"
- **S13** — "la app de registro de asistencia, se ve muy sobrio, recuerda que la tematica es que tenga la mejor UI/UX de la app de acuerdo al tema, y sinceramente se ve muy sobrio y palido nada que ver"

## Decisiones de ingeniería

- **D1** — Dos proyectos Flutter independientes (`apps/cuenta_clara`, `apps/presente`), sin monorepo ni paquete compartido: el tema se copia. Argumento: los pidieron separadas y un paquete compartido es ceremonia que nadie califica.
- **D2** — Riverpod sin `riverpod_generator` ni `build_runner`: `NotifierProvider` para la sesión del juego, `AsyncNotifierProvider` para la lista, `Provider` para valores derivados.
- **D3** — Persistencia con `shared_preferences`. En Presente se guarda la plantilla de alumnos; los estados de asistencia arrancan limpios en cada día.
- **D4** — Material 3 se conserva como *comportamiento* (navegación, estados, accesibilidad) y se reemplaza la *piel*: `ColorScheme` explícito sin `fromSeed`, `TextTheme` propio, `Shapes` propias, elevación por borde en vez de sombra difusa.
- **D5** — Dirección visual **Grafito**: casi-negro cálido, un solo acento menta, violeta para progreso/racha, números tabulares. Decidida por el agente porque el usuario delegó el criterio.
- **D6** — Fuentes empaquetadas como assets (Inter + JetBrains Mono), nunca `google_fonts` en runtime: la demo es presencial y sin red garantizada.
- **D7** — Sin red en ninguna de las dos apps. Cero peticiones HTTP: la demo no puede fallar por wifi.
- **D8** — Arquitectura en tres capas: `domain/` (Dart puro, sin Flutter ni plugins), `data/` (solo donde existe una frontera real de persistencia), `presentation/` (pantallas, widgets y notifiers). El `Notifier` de Riverpod es el caso de uso: no se crean clases `UseCase` de una línea. La inversión de dependencias se aplica en la persistencia de Presente, que es la única frontera real.
- **D9** — El refactor de S8 no cambia comportamiento: se verifica con `flutter analyze` limpio en ambas apps, arranque en web y prueba del ciclo de estados.
- **D10** — Las dos apps dejan de compartir lenguaje visual (S9, S10). Cuenta Clara pasa a **preescolar**: fondo luminoso, paleta saturada (sol, coral, pasto, uva), tipografía redondeada Baloo 2, tarjetas con sombra sólida, mascota que reacciona y movimiento abundante. Presente pasa a **universitario**: papel cálido, tinta navy, burdeos y latón, títulos en Playfair Display, sello institucional y movimiento discreto. Los tokens de cada app viven en su propio `presentation/theme/`.
- **D11** — Las ilustraciones se dibujan en código con `CustomPainter` en vez de empacar imágenes: cero red, escalan a cualquier densidad y no hay licencias de por medio.
- **D12** — Fuentes empaquetadas por app: Baloo 2 en Cuenta Clara; Playfair Display + Inter en Presente. Sigue sin haber `google_fonts` en runtime.
- **D13** — El rediseño es de piel, no de comportamiento: las reglas, la máquina de estados y la persistencia no cambian, y las pruebas existentes deben seguir pasando.
- **D14** — El logo oficial es el **escudo circular del Instituto Tecnológico de Tuxtepec**, extraído de un documento propio de la escuela (`pdfimages` sobre la portada de *Actividad 3 – Desarrollo Sustentable*, 363×363 con transparencia) y guardado como `assets/images/logo_ittux.png` en las dos apps. Regla de marca: nunca se recolorea, se recorta ni se deforma, y siempre se coloca sobre superficie blanca. No se usa el logo horizontal de TecNM porque los documentos de la escuela usan el escudo del campus.
- **D15** — La portada es estado **de presentación** (`showIntroProvider`), no parte de la máquina de estados de la sesión ni de la asistencia: apagarla no debe alterar dominio ni persistencia.
- **D16** — Ícono de lanzamiento propio por app, dibujado con PIL a 1024 px y exportado a las cinco densidades de Android (`mdpi 48` a `xxxhdpi 192`): nube mascota con globo de suma sobre cielo para Cuenta Clara, y "P" en Playfair con regla de latón sobre navy para Presente. Contenido centrado con margen seguro para que la máscara del lanzador no corte nada.
- **D17** — Presente tenía poca energía visual: casi todo era blanco sobre papel y el único color saturado era el botón. El navy pasa de tinta a **superficie**: masthead sólido con el escudo, tarjetas de estado tintadas con barra de acento, anillo grueso y hairlines de latón. Se conserva la identidad (Playfair, navy, burdeos, latón) y se sube el contraste; elegancia no es ausencia de color.

## Tasks

| ID | Tarea | Spec | Ruta | Commit |
| --- | --- | --- | --- | --- |
| T1 | Sistema de diseño Grafito + tema compartido (copiado) | S5, D4, D5, D6 | `apps/*/lib/core/theme.dart` | sí |
| T2 | Cuenta Clara: pantalla de configuración | S7 | `apps/cuenta_clara/lib/screens/setup_screen.dart` | sí |
| T3 | Cuenta Clara: sesión con teclado propio y feedback multi-canal | S7 | `apps/cuenta_clara/lib/screens/session_screen.dart` | sí |
| T4 | Cuenta Clara: resumen y reinicio | S7 | `apps/cuenta_clara/lib/screens/summary_screen.dart` | sí |
| T5 | Presente: lista, ciclo de estado y resumen derivado | S7 | `apps/presente/lib/screens/attendance_screen.dart` | sí |
| T6 | Presente: alta de alumno, todos presentes, deshacer y swipe | S7 | `apps/presente/lib/screens/*` | sí |
| T7 | Documentación: README por app + conceptos UI/UX | S1, S3 | `docs/`, `README.md` | sí |
| T8 | Verificación: `flutter analyze`, build y arranque en emulador | S3 | — | — |
| T9 | Cuenta Clara: reestructurar en `domain/` + `presentation/` sin cambiar comportamiento | S8, D8 | `apps/cuenta_clara/lib/` | sí |
| T10 | Presente: reestructurar en `domain/` + `data/` + `presentation/` sin cambiar comportamiento | S8, D8 | `apps/presente/lib/` | sí |
| T11 | Verificar refactor: analyze limpio, build web y prueba de reglas de dominio | S8, D9 | — | — |
| T12 | Rediseño preescolar de Cuenta Clara: paleta, Baloo 2, mascota, estrellas y teclas animadas | S9, D10, D11, D12 | `apps/cuenta_clara/lib/` | sí |
| T13 | Rediseño universitario de Presente: papel, navy/burdeos/latón, Playfair, sello y transiciones discretas | S10, D10, D11, D12 | `apps/presente/lib/` | sí |
| T14 | Verificar rediseño: analyze, pruebas, build y captura en dispositivo | S9, S10, D13 | — | sí |
| T15 | Cuenta Clara: portada infantil con escudo ITTUX, mascota y CTA | S11, D14, D15 | `apps/cuenta_clara/lib/` | sí |
| T16 | Presente: portada institucional con escudo ITTUX y CTA | S11, D14, D15 | `apps/presente/lib/` | sí |
| T17 | Verificar portadas: analyze, pruebas, build y captura en dispositivo | S11, D14 | — | sí |
| T18 | Ícono de lanzamiento propio en las dos apps | S12, D16 | `apps/*/android/app/src/main/res/mipmap-*` | sí |
| T19 | Presente: subir la energía visual conservando la identidad universitaria | S13, D17 | `apps/presente/lib/` | sí |

## Log

- **L1** — "mira tenemos trabajo, resulta que me pidieron 2 apps para una materia que se llama topicos avanzados de programacion, esas 2 apps tiene que ser basicas, puede ser 1 app donde enseñe las sumas, restas, multiplicacion y division, y otra app donde sea algo sencillo como un registro de algo, no se necesito ideas para esas 2 apps, te di 2 ejemplos pero necesariamente deben ser esas, quiero que me des ideas para hacer esas 2 apps, debe ser sencillo, lo haremos rapido las apps, y de que trata esa materia de topicos avanzados de programación, basicamente se trata de enseñar la realizacion y adecuacion de interfacez, como si fuera el apredizaje de UI/UX en sistemas en general, de eso trata la materia y para eso quiere las apps, para enseñar a los demas estudiantes, maestros y gente, la realizacion de esos proyectos en el entorno de esa materia, lo que necesito es que primero pensemos en que ideas de apps hacer con conceptos sencillos pero con buena UI/UX y los nombres de esa app"
- **L2** — Cambio de eje: la maestra pidió unidad de dispositivos móviles, Flutter, entrega presencial y rúbrica de pura UI/UX. Se descarta Chuleta (su mejor truco, `cmd+K`, no existe en móvil).
- **L3** — "un talonario siento que no es la idea que busco, porque ni yo sabia que es eso imaginame los demas, mejor otra idea" → se reemplaza el registro de gastos por **Presente** (asistencia), nombre que se entiende sin diccionario.
- **L4** — "hazlo con riverpod, ya estoy acostumbrado a ese paquete" → D2.
- **L5** — "material 3 siento que es muy simple y general..." → D4, D5.
- **L6** — "aver yo creo que podemos hacer eso y no falta recortarlo, son cosas basicas" → S6: se mantiene el alcance de tres pantallas; no se agregan extras.
- **L7** — "puedes hacerlo con arquitectura limpia para mejor legibilidad?" → S8, D8, D9: tres capas con dependencias hacia adentro, sin clases `UseCase` de una línea; el refactor no cambia comportamiento.
- **L8** — "aver en la app de las cuenta clara( aunque son operaciones aritmeticas), la interfaz parece muy sobria vamos a hacer algo cambia el diseño para una app infantil como si fuera dirigida a un preescolar teniendo animaciones, imagenes, y colores para ese tipo de publico que son niños de preescolar, que sean faciles de utilizar, para el otro proyecto de los alumnos tambien cambia el diseño por algo mas universitario, osea que la tematica sea para universidades o escuelas de toda categoria, por lo que un diseño elegante, profesional, teniendo animaciones e imagenes adecuados a ese ambito" → S9, S10, D10-D13. Se abandona el lenguaje visual único: cada app tiene su público y su paleta.
- **L9** — "a las 2 aplicaciones ponle una pantalla principal que sera la portada o la introduccion de la app, ojo las 2 apps deben tener el logo oficial de la escuela de ITTUX recuerda que tenemos documentos que tienen el logo oficial" → S11, D14, D15. El logo no se inventó: se extrajo de la portada de un documento de la escuela, y se descartó el logo nacional de TecNM porque los documentos del campus usan el escudo propio.
- **L10** — "perfecto ahora puedes poner el logo a la app porque el logo de la app de la apk sigue siendo la de flutter, cámbialo por el de la app designada de cada uno" → S12, D16. Íconos propios por app sobre las cinco densidades de Android.
- **L11** — "la app de registro de asistencia, se ve muy sobrio, recuerda que la tematica es que tenga la mejor UI/UX de la app de acuerdo al tema, y sinceramente se ve muy sobrio y palido nada que ver" → S13, D17. Crítica aceptada: el diseño anterior confundió elegancia con ausencia de color.
