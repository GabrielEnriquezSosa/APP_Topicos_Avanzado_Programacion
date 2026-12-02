# Guía de instalación en Windows: Flutter y Dart desde cero

Esta guía te lleva de una computadora vacía a poder abrir, correr y mostrar las dos
apps de la práctica. No necesitas saber programar para seguirla. Vamos paso por paso,
y en cada paso te digo **qué hace** el comando antes de que lo escribas.

> Regla de oro: si algo falla, **no borres nada ni empieces de nuevo**. Busca el mensaje
> en la sección 12 (Problemas comunes). Casi todo tiene arreglo en un minuto.

---

## 1. Qué vas a instalar y para qué

Piensa que vas a armar un taller. Cada herramienta tiene un trabajo:

| Herramienta | Qué es, en palabras normales |
| --- | --- |
| **Flutter** | El kit que convierte el código en una app que se ve y se siente en un teléfono. |
| **Dart** | El idioma en el que está escrito el código. Viene incluido con Flutter, no se instala aparte. |
| **Git** | Sirve para bajar cosas de internet y para llevar control de cambios. Flutter lo necesita por dentro. |
| **Android Studio** | Trae el "kit de Android" y un teléfono falso dentro de la computadora (el emulador). |
| **VS Code** | El programa donde vas a abrir el código y darle "play". Es el más ligero y el que usaremos. |

Hoy no vas a aprender a programar. Hoy preparas el taller para que **mañana solo abras
la carpeta, presiones play y la app aparezca**.

---

## 2. Antes de empezar: revisa tu computadora

No instales nada hasta confirmar esto. Si algo no cumple, avísale a tu profesor antes
de gastar tiempo.

**a) Windows 10 u 11, de 64 bits.**
Toca la tecla Windows, escribe `Acerca de` y ábrelo. Ahí debe decir "Sistema operativo:
Windows 10/11" y "Tipo de sistema: sistema operativo de 64 bits".

**b) Al menos 8 GB de memoria RAM (16 es lo ideal).**
Abre el Administrador de tareas con `Ctrl + Shift + Esc`, pestaña **Rendimiento** y
luego **Memoria**. Ahí ves el total.

**c) Entre 10 y 15 GB libres en el disco.**
Abre "Este equipo". Fíjate en la barra azul del disco `C:`. Debe quedar ese espacio libre,
porque Android Studio y el emulador pesan bastante.

**d) La virtualización activada.**
En el Administrador de tareas, pestaña **Rendimiento**, luego **CPU**, busca la línea
**Virtualización**. Debe decir **Habilitada**.
Si dice "Deshabilitada", hay que activarla en el BIOS de la computadora (tecla `F2`,
`F10` o `Supr` al encender). Esa parte cambia según la marca; pídele ayuda a alguien
si nunca lo has hecho. Sin esto el emulador de Android va a ir lentísimo o no va a abrir.

**e) Una cuenta de Windows que pueda instalar programas.** La tuya normalmente sirve.

---

## 3. Descargar Flutter y colocarlo donde debe ir

### La regla más importante de toda la guía

Flutter debe vivir en una ruta **corta, sin espacios y sin acentos**:

```
C:\src\flutter
```

Por qué: si lo pones en `C:\Users\José Pérez\Documents\Mi carpeta\flutter`, los espacios
y los acentos rompen las herramientas internas y vas a tener errores rarísimos que
nadie sabe explicar. **Tampoco** lo pongas en `Program Files` (Windows lo protege y no
deja escribir) ni dentro de **OneDrive** (se sincroniza y rompe las compilaciones).

### Pasos

1. Abre el navegador y entra a la página oficial de descarga de Flutter para Windows:
   <https://docs.flutter.dev/get-started/install/windows>
2. Descarga el archivo **.zip** de la versión **stable** (estable) para Windows.
3. Abre el Explorador de archivos y crea la carpeta `C:\src` (si no existe).
4. Descomprime el zip **dentro** de `C:\src`. Te va a quedar una carpeta llamada algo
   como `flutter`. Si quedó doble, por ejemplo `C:\src\flutter\flutter`, mueve la de
   adentro para que la ruta final sea exactamente `C:\src\flutter`.
5. Comprueba que existe este archivo:

   ```
   C:\src\flutter\bin\flutter.bat
   ```

   Si lo ves, ya está. **No hagas doble clic en él**, ese archivo se usa desde la terminal.

> **¿Dónde ponerlo?** La documentación oficial sugiere `C:\Users\TU_USUARIO\develop`.
> También sirve, siempre que tu nombre de usuario de Windows **no** tenga acentos ni
> espacios. Si tu usuario es algo como `José Pérez`, quédate con `C:\src\flutter`:
> así evitas el problema de raíz.

Si algún día te aparece este mensaje:

```
The Flutter SDK is installed in a protected folder and may not function correctly.
```

es porque lo pusiste en `C:\Program Files` o en otra carpeta protegida. Muévelo a
`C:\src\flutter` y vuelve a abrir la terminal.

---

## 4. Poner Flutter "en el PATH" (el paso que asusta)

### Qué es el PATH, en palabras normales

El PATH es una **lista de lugares** donde Windows busca los programas cuando escribes
un nombre en la terminal. Si Flutter no está en esa lista, Windows te contesta
"no conozco ese comando". Nada más. No se rompe nada.

### Pasos

1. Presiona `Windows + R`, escribe `sysdm.cpl` y presiona Enter.
2. Ve a la pestaña **Opciones avanzadas** y toca el botón **Variables de entorno**.
3. En la lista de arriba (**Variables de usuario**), selecciona la que se llama **Path**
   y toca **Editar**.
4. Toca **Nuevo** y escribe exactamente:

   ```
   C:\src\flutter\bin
   ```

5. Con esa entrada seleccionada, toca **Subir** hasta que quede **hasta arriba** de la
   lista. Así te aseguras de que no gane otra versión vieja de Flutter que tengas por ahí.
6. Acepta en todas las ventanas con **Aceptar**.
7. **Cierra la terminal si la tenías abierta** y abre una nueva. Esto es obligatorio:
   la terminal vieja no se enteró del cambio.

### Comprobarlo

Abre **PowerShell** (tecla Windows, escribe `PowerShell`, Enter) y escribe:

```powershell
flutter --version
dart --version
```

Deben contestarte las dos, algo parecido a esto (los números pueden ser más nuevos,
está bien):

```
Flutter 3.47.9 • channel stable
...
```

Si en cambio dice **"El término 'flutter' no se reconoce..."**, revisa la sección 12.

> Nota: si usas el **Símbolo del sistema (cmd)** en lugar de PowerShell, es lo mismo,
> los comandos se escriben igual.

---

## 5. Instalar Git

1. Entra a <https://git-scm.com/download/win> y descarga el instalador.
2. Ejecútalo y **acepta todo tal como viene** (siguiente, siguiente, instalar). Las
   opciones que trae por defecto son las correctas.
3. Cierra y vuelve a abrir PowerShell, y comprueba:

```powershell
git --version
```

Debe responder algo como `git version 2.x.x`.

---

## 6. Instalar Android Studio y el kit de Android

Esta es la parte más pesada (descarga de varios GB). Ten paciencia y buen internet.

1. Entra a <https://developer.android.com/studio> y descarga Android Studio para Windows.
2. Instálalo con las opciones que trae (siguiente, siguiente, finalizar).
3. **Ábrelo una vez.** La primera vez tarda y te va a ofrecer descargar componentes:
   acepta el **setup estándar** y deja que termine. Si te pide iniciar sesión, puedes
   omitirlo; para esta práctica no se necesita cuenta.
4. Cuando ya esté abierto, ve a **More Actions** (o el menú de los tres puntitos) →
   **SDK Manager**.
5. En la pestaña **SDK Platforms**, marca la primera entrada que tenga **API Level 36**
   (si dice "Update available" o "Not installed", selecciónala y toca **Apply**).
6. Cambia a la pestaña **SDK Tools** y confirma que estén marcados **todos** estos:
   - **Android SDK Build-Tools**
   - **Android SDK Command-line Tools (latest)**
   - **Android Emulator** ← sin este no hay teléfono falso
   - **Android SDK Platform-Tools**
   - **CMake**
   - **NDK (Side by side)**

   Marca lo que falte, toca **Apply**, acepta y espera a que descargue. Son varios GB.

### Aceptar las licencias

Abre PowerShell y escribe:

```powershell
flutter doctor --android-licenses
```

Te va a ir preguntando una por una. Responde **`y`** y Enter a todas. Es normal que sean
varias y que el texto se vea enorme: es puro trámite legal de Google.

Al final debe decir: `All SDK package licenses accepted.`

### Crear el teléfono falso (emulador)

El emulador es un teléfono Android que vive dentro de tu computadora. Sirve para probar
sin tener un celular a la mano.

1. Abre **Android Studio**.
2. En la pantalla de bienvenida toca **More Actions** → **Virtual Device Manager**.
   Si ya tienes un proyecto abierto, ve a **Tools** → **Device Manager**.
3. Toca el botón **+** (**Create Virtual Device**).
4. Elige **Phone** y un modelo cualquiera, por ejemplo **Pixel 7**. Toca **Next**.
5. Elige una imagen del sistema (por ejemplo la más reciente de Android). Si tiene un
   ícono de descarga a la izquierda, tócalo y espera; luego **Finish**.
6. Toca **Additional settings** y baja hasta **Emulated Performance**. En
   **Graphics acceleration** elige la opción que diga **Hardware**. Esto es lo que hace
   que el emulador no vaya a dos cuadros por segundo.
7. Toca **Finish**.

Para comprobar que Flutter lo ve:

```powershell
flutter emulators
```

Debe aparecer tu emulador en la lista. Para encenderlo desde la terminal:

```powershell
flutter emulators --launch <el-nombre-que-aparecio>
```

> Si el emulador no arranca, casi siempre es la virtualización (sección 2, punto d).
> Y si de plano no quiere, no pasa nada: usa **Chrome** o un **teléfono por USB**.

---

## 7. Instalar un editor: VS Code

Android Studio ya sirve, pero VS Code es más ligero y más cómodo para ver el código.

1. Entra a <https://code.visualstudio.com> y descarga la versión para Windows.
2. Instálalo con las opciones por defecto.
3. Ábrelo y en la barra de la izquierda toca el ícono de **Extensiones** (cuatro cuadritos).
4. Busca e instala estas dos, una por una:
   - **Flutter** (la de la palomita azul, publicada por Dart Code)
   - **Dart** (se instala casi sola junto con la anterior, pero confirma que esté)

Con esto, VS Code ya sabe darle "play" a una app Flutter.

---

## 8. El examen final: `flutter doctor`

Este comando revisa que todo esté en orden y te lo entrega como una lista de chequeo.
En PowerShell escribe:

```powershell
flutter doctor
```

### Cómo leer la respuesta

| Marca | Qué significa |
| --- | --- |
| `[✓]` | Ese punto está bien. Nada que hacer. |
| `[!]` | Advertencia. Muchas veces se puede ignorar sin problema. |
| `[✗]` | Falta algo. Hay que arreglarlo (mira la sección 12). |

Un resultado sano en Windows con Android se ve más o menos así:

```
[✓] Flutter (Channel stable, ...)
[✓] Windows Version (...)
[✓] Android toolchain - develop for Android devices (...)
[✓] Chrome - develop for the web
[✓] Android Studio (...)
[✓] VS Code (...)
[✓] Connected device (...)
```

**Importante para esta práctica:** si te aparece una `[✗]` que habla de **Visual Studio**
(de escritorio, no Android Studio), **puedes ignorarla**. Eso solo se necesita para hacer
apps de Windows de escritorio, y nuestras dos apps son para teléfono y navegador.

Si quieres el detalle completo de cualquier punto:

```powershell
flutter doctor -v
```

---

## 9. Tu primer proyecto de prueba

Antes de tocar las apps de la práctica, comprobemos que el taller funciona con un
proyecto desechable.

```powershell
cd C:\
flutter create demo_app
cd demo_app
flutter run -d chrome
```

Qué hace cada línea:

- `cd C:\` — te mueve a la raíz del disco C.
- `flutter create demo_app` — crea una app de ejemplo dentro de la carpeta `demo_app`.
  Tarda un poco la primera vez porque descarga cosas.
- `cd demo_app` — entra a esa carpeta.
- `flutter run -d chrome` — abre la app en el navegador Chrome. Es la forma más rápida
  de ver que todo funciona, sin necesidad de teléfono.

Para cerrarla, haz clic en la terminal y presiona la letra **`q`** y Enter.

Cuando termines, puedes borrar `C:\demo_app` si quieres; era solo de prueba.

---

## 10. Un teléfono de verdad (opcional, pero se ve mucho mejor en la exposición)

Correr la app en un teléfono real siempre impresiona más que en el navegador.

### Preparar el teléfono (Android)

1. Abre **Ajustes** → **Información del teléfono** (o "Acerca del teléfono").
2. Busca **Número de compilación** y tócalo **7 veces seguidas**. Te va a decir
   "Ya eres desarrollador".
3. Regresa a Ajustes → **Sistema** → **Opciones de desarrollador** y activa
   **Depuración por USB**.
4. **Solo en Windows:** instala el controlador USB del fabricante de tu teléfono. Sin
   él, la computadora puede no reconocerlo. Busca "OEM USB driver" más el nombre de tu
   marca (Samsung, Xiaomi, Motorola…) en el sitio del fabricante. Muchas veces Windows
   ya lo trae y este paso no hace falta; si el teléfono aparece en el paso 6, ya estabas bien.
5. Conecta el teléfono a la computadora con el cable.
6. En el teléfono va a salir un aviso: **"¿Permitir depuración por USB?"**. Toca
   **Permitir** (marca la casilla de "recordar" si aparece).
7. En PowerShell comprueba que Windows lo ve:

```powershell
flutter devices
```

Debe aparecer tu teléfono en la lista. Entonces:

```powershell
flutter run
```

Si hay un solo dispositivo conectado, Flutter lo usa solo, sin preguntar.

> Si el cable es de los que solo cargan (los baratos), el teléfono no va a aparecer.
> Prueba con otro cable antes de pensar que algo se rompió.

---

## 11. Correr las DOS apps de esta práctica

Aquí está lo importante para la entrega.

### Dónde conseguir la carpeta y dónde ponerla

El proyecto vive en este repositorio:

```
https://github.com/GabrielEnriquezSosa/APP_Topicos_Avanzado_Programacion
```

Tienes dos formas de bajarlo. Elige una.

**Opción A — con Git** (recomendada si ya instalaste Git en la sección 5):

```powershell
cd C:\
git clone https://github.com/GabrielEnriquezSosa/APP_Topicos_Avanzado_Programacion.git
ren APP_Topicos_Avanzado_Programacion topicos
```

La primera línea te mueve a la raíz del disco. La segunda descarga el proyecto. La
tercera le cambia el nombre por **topicos**, así te queda `C:\topicos` y no una ruta
larguísima que después causa problemas.

**Opción B — sin terminal** (descargar el ZIP): entra a la página del repositorio, toca
el botón verde **Code**, elige **Download ZIP** y descomprímelo en `C:\topicos`.

En cualquiera de los dos casos, la ruta final debe ser una corta y sin espacios,
por ejemplo:

```
C:\topicos
```

Dentro deben quedar las carpetas `apps\cuenta_clara` (la app **Matik**) y
`apps\presente` (la app **Asistec**). Si al abrir `C:\topicos` ves otra carpeta
adentro con el mismo nombre, entra a esa; eso pasa cuando el ZIP se descomprime con
doble carpeta.

### Buena noticia: no hay nada más que configurar

Las dos apps **no usan internet, ni login, ni servidor**. Todo lo que muestran y guardan
vive en el mismo dispositivo. Por eso no hay que configurar base de datos ni cuentas.

### Correr Matik (la de los niños)

En PowerShell:

```powershell
cd C:\topicos\apps\cuenta_clara
flutter pub get
flutter run -d chrome
```

- `cd ...` — entra a la carpeta de la app.
- `flutter pub get` — descarga las piezas que la app necesita. **Solo se hace la primera
  vez** (o cuando alguien cambia la lista de piezas).
- `flutter run -d chrome` — abre la app en Chrome.

### Correr Asistec (la de asistencia)

```powershell
cd C:\topicos\apps\presente
flutter pub get
flutter run -d chrome
```

### Qué deberías ver

| App | Carpeta | Lo que aparece al abrir |
| --- | --- | --- |
| **Matik** | `apps\cuenta_clara` | Portada con el escudo del Tecnológico, el nombre **Matik** y un botón grande "¡A jugar!". Al entrar, un bloque amarillo con `+` y carita. |
| **Asistec** | `apps\presente` | Portada oscura con el escudo, el nombre **ASISTEC** y un listado de estados del grupo. Al entrar, la lista de alumnos con botones Presente / Retardo / Ausente. |

### Si prefieres el teléfono o el emulador

```powershell
flutter devices
flutter run
```

Con la app corriendo, en la terminal:
- `r` recarga los cambios (hot reload).
- `q` cierra la app.

### Hacer una versión que abra sin cable (muy útil para exponer)

```powershell
flutter build web
```

Al terminar te dice dónde quedó. Es una carpeta llamada `build\web`. Ábrela y adentro
está `index.html`; puedes copiar esa carpeta a una USB y abrirla en cualquier computadora.
(Si al abrirla con doble clic no carga, súbela a un servidor local con
`python -m http.server` o pídele a tu profesor la versión ya compilada.)

### Hacer el instalador para Android (APK)

```powershell
flutter build apk --release
```

El archivo queda en:

```
C:\topicos\apps\cuenta_clara\build\app\outputs\flutter-apk\app-release.apk
```

Para pasarlo al teléfono: conecta el teléfono por USB, copia ese archivo a la carpeta
**Descargas** del teléfono, y ábrelo desde ahí. Android te va a pedir permitir
"instalar apps de esta fuente"; es normal, es porque no viene de la Play Store.

---

## 12. Problemas comunes y cómo salir de ellos

| Lo que ves | Qué significa y qué hacer |
| --- | --- |
| `El término 'flutter' no se reconoce...` o `flutter : no se reconoce` | El PATH no quedó bien, o no cerraste la terminal. Cierra **todas** las ventanas de PowerShell, abre una nueva y vuelve a probar. Si sigue, repite la sección 4 y confirma que la entrada es exactamente `C:\src\flutter\bin`. |
| `flutter : El término ... no se reconoce como nombre de un cmdlet` | Es el mismo problema, pero en PowerShell. Mismo arreglo: PATH + terminal nueva. |
| `cmdline-tools component is missing` | Falta una pieza de Android. Abre Android Studio → **SDK Manager** → pestaña **SDK Tools** → marca **Android SDK Command-line Tools (latest)** → Apply. Luego `flutter doctor --android-licenses`. |
| `Android license status unknown` | No aceptaste las licencias. Corre `flutter doctor --android-licenses` y responde `y` a todo. |
| `Unable to locate Android SDK` | Flutter no encuentra el kit. Averigua la ruta (normalmente `C:\Users\TU_USUARIO\AppData\Local\Android\Sdk`) y dile a Flutter dónde está:<br>`flutter config --android-sdk "C:\Users\TU_USUARIO\AppData\Local\Android\Sdk"` |
| El emulador no abre o va a 2 cuadros por segundo | Falta la virtualización. Revisa la sección 2 (d). Si no puedes activarla, usa el **teléfono por USB** o **Chrome**; las dos apps se ven bien así. |
| `Waiting for another flutter command to release the startup lock` | Quedó un candado de un comando anterior. Cierra las terminales y borra el archivo `C:\src\flutter\bin\cache\lockfile`. Luego vuelve a intentar. |
| La primera compilación tarda muchísimo | Es normal la primera vez: Gradle está descargando cosas. Puede tomar entre 5 y 15 minutos. No lo canceles. Las siguientes veces tarda segundos. |
| El antivirus bloquea o "se come" archivos | Agrega una exclusión para `C:\src\flutter` y para `C:\topicos`. En Windows: Seguridad de Windows → Protección antivirus → Administrar la configuración → Exclusiones. |
| El teléfono no aparece en `flutter devices` | Revisa en este orden: ¿el cable sirve para datos?, ¿activaste la depuración por USB?, ¿aceptaste el aviso de "Permitir depuración" en el teléfono?, ¿probaste con `adb devices`? |
| Sale un error con `JAVA_HOME` o de Java | Android Studio trae su propio Java. Abre Android Studio una vez y vuelve a intentar. Si sigue, revisa que `flutter doctor -v` muestre el "Java binary at". |
| `java.lang.UnsupportedClassVersionError: ... class file version 55.0` | Tienes un Java viejo instalado que estorba. Desinstala los JDK antiguos desde "Aplicaciones instaladas"; Flutter usa el Java que viene dentro de Android Studio. |
| `Invoke-Expression : You cannot call a method on a null-valued expression` | Falta la variable `SystemRoot` o la política de PowerShell bloquea el script. Abre PowerShell **como administrador** y corre `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser`. |
| `The Flutter SDK is installed in a protected folder` | Lo pusiste en `C:\Program Files` o similar. Muévelo a `C:\src\flutter` (sección 3). |
| Aviso de que hacen falta **enlaces simbólicos** o "symlink support" | Windows necesita el **Modo desarrollador** para eso. Abre `start ms-settings:developers` en PowerShell y actívalo. Después vuelve a correr `flutter doctor`. |
| `flutter emulators` sale vacío | No creaste ningún teléfono falso. Regresa a la sección 6 y crea uno en el Device Manager. |
| `Because every version of flutter_test ... requires SDK version ...` | El proyecto pide una versión de Dart más nueva que la que tienes. Actualiza Flutter con `flutter upgrade` y vuelve a correr `flutter pub get`. |
| Pusiste el proyecto en una ruta con espacios o acentos y nada compila | Mueve la carpeta a `C:\topicos` (sin espacios ni acentos) y vuelve a abrir la terminal ahí. |
| `flutter` funciona pero `pub get` falla por red | Revisa tu internet o el proxy de la escuela. Prueba otra red (por ejemplo, datos del teléfono) para descartar. |
| Chrome no abre con `-d chrome` | Chrome no está instalado o no está en la ruta normal. Instala Chrome, o usa el teléfono con `flutter run`. |

---

## 13. Cómo cerrar el día sin romper nada

No hay un "guardar" especial. El código ya está en el disco.

Para cerrar: presiona `q` en la terminal para detener la app, y cierra la terminal.

Para volver mañana, solo son dos líneas:

```powershell
cd C:\topicos\apps\cuenta_clara
flutter run -d chrome
```

Y si algún día te dice que falta algo, el chequeo es siempre el mismo:

```powershell
flutter doctor
```

---

## 14. Chuleta: los comandos que vas a usar siempre

| Comando | Para qué sirve, en palabras normales |
| --- | --- |
| `flutter --version` | Ver qué versión tienes instalada. |
| `dart --version` | Ver la versión del idioma Dart (viene dentro de Flutter). |
| `flutter doctor` | Revisar que todo el taller esté en orden. |
| `flutter devices` | Ver qué teléfonos o navegadores tengo disponibles. |
| `flutter emulators` | Ver los teléfonos falsos que tengo creados. |
| `cd C:\ruta\de\la\app` | Entrar a la carpeta de la app. |
| `git clone <url>` | Descargar el proyecto de GitHub. |
| `ren <carpeta> topicos` | Renombrar una carpeta. |
| `flutter pub get` | Descargar las piezas que la app necesita (una vez por proyecto). |
| `flutter run -d chrome` | Abrir la app en el navegador. |
| `flutter run` | Abrir la app en el teléfono conectado o en el emulador. |
| `flutter build web` | Crear la versión que se abre sin cable. |
| `flutter build apk --release` | Crear el instalador para Android. |
| `flutter upgrade` | Actualizar Flutter a la última versión. |

---

## 15. Lista de chequeo para el día de la exposición

- [ ] `flutter doctor` sin ninguna `[✗]` que afecte a Android o Chrome.
- [ ] `flutter emulators` y `flutter devices` muestran al menos un dispositivo Android o a Chrome.
- [ ] Las dos apps abren con `flutter run -d chrome`.
- [ ] El teléfono está conectado y autorizado (si vas a mostrar en físico).
- [ ] Ya corriste `flutter pub get` en las dos carpetas **antes** de exponer, para no
      esperar descargas frente al grupo.
- [ ] Tienes la versión `flutter build web` en una USB, por si falla el internet.
- [ ] `flutter build apk --release` ya generado, por si quieres dejar el instalador a mano.
- [ ] Sabes explicar en una frase qué es cada app: **Matik** enseña a operar con números
      jugando; **Asistec** ayuda a pasar lista en el salón.
