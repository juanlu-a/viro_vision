# ViroVision — Session Log

Chronological log of the work done on ViroVision, so the project's history lives with the code. Newest
entries at the bottom of each day. For the current-state snapshot see [`PROJECT-STATUS.md`](PROJECT-STATUS.md);
for the forward plan see [`ROADMAP.md`](ROADMAP.md).

---

## 2026-07-08 — Kickoff: understand the thesis, scaffold the project

- **Read the thesis advancement document** ("Documento principal · ViroVision") and distilled it into a
  persistent **knowledge skill** at `.claude/skills/virovision/` (`SKILL.md` + per-pillar references
  `app.md` / `hardware.md` / `ml.md`). Captures the project (assistive device + app for low/no-vision
  users; identify **bus lines** and **supermarket products** with real-time **audio** feedback), the
  three pillars, constraints, and the thesis's open `PENDIENTE` items.
- **Decided (with the user):** monorepo with all 3 pillars; **Expo + dev client** for the app.
- **Scaffolded the monorepo:** `app/` (React Native/Expo), `hardware/`, `ml/`, `docs/`, each with a
  README; root README + `.gitignore`.
- **Bootstrapped the app:** Expo **SDK 57** · RN **0.86** · React **19** · TypeScript · New Architecture
  · **Expo Router**. Reshaped the starter into a domain structure (`features/{recognition,device,audio}`,
  `services/{ble,audio,storage}`, `i18n` Spanish, `components` accessible primitives). Delivered one
  **accessible Home screen** with working **TTS** ("Probar audio"), plus Connect and Settings screens.
  BLE and audio-routing left as **honest typed stubs**.
- **ADRs:** **0001 — Offline-first** (essential recognition runs locally, never a cloud inference API;
  internet only for non-essential features). **0002 — Backend & auth** (Supabase as the online account
  layer, strictly separated from the offline core).
- **Convention:** no AI co-author trailers on commits/PRs.
- Committed in logical commits; opened the work as PRs.

## 2026-07-09 — CI/CD, EAS config, Supabase auth

- **CI/CD:** added `jest-expo` testing (first suite on the recognition formatter, 5 tests) and GitHub
  Actions: `ci.yml` (install → lint → typecheck → test → bundle for iOS+Android) plus **gated** EAS
  workflows `eas-update.yml` (OTA preview updates) and `eas-build-ios.yml` (manual iOS build), gated on
  a repo variable `EAS_ENABLED`. Committed `expo-env.d.ts` so `tsc` resolves Expo ambient types in CI.
- **EAS config:** `app/eas.json` with development / preview / production profiles bound to update
  channels (preview builds an iOS **simulator** app — no Apple account needed).
- **Supabase auth (initial):** wired a real `@supabase/supabase-js` client (env-gated: offline-safe stub
  with no config), first implemented as **Google OAuth (web redirect)**. Session persisted via
  AsyncStorage (stays signed in offline).
- Opened these as a **stack of PRs** (#1 scaffold → #2 CI → #3 EAS → #4 Supabase).

## 2026-07-10 — Consolidate `main`, fix CI

- User merged **#1**. Discovered the stacked PRs #2–#4 had merged into their **intermediate branches,
  not `main`** — so `main` had only the scaffold. Opened **PR #5** (`feat/supabase-auth` → `main`) to
  consolidate CI/CD + EAS + Supabase; merged it; deleted the stale branches. `main` now had everything.
- **CI fix:** the first CI runs failed on `tsc` (`TS2882` for `@/global.css`) because `expo-env.d.ts`
  was gitignored and absent in CI. Un-ignored + committed it. All PRs went green.
- **Handoff doc:** added `docs/PROJECT-STATUS.md` (current-state snapshot). PR #6 later tidied its
  "main is stale" note after consolidation.
- **Lesson recorded:** don't stack PRs unless each base is retargeted to `main`; branch each change
  from an up-to-date `main`.

## 2026-07-18 — Roadmap, macOS permission incident, auth → email/password

- **Roadmap planning:** agreed on **two parallel tracks** — Track A (app foundation: design system +
  accessibility + permissions + login gate) and Track B (ML/OCR + hardware groundwork). Chose an **own
  design system** (no component library) and to **defer recognition integration** in the app until a
  real model/device exists. Roadmap captured in `docs/ROADMAP.md`.
- **macOS permission incident:** the session resumed in a new process that had lost **Documents-folder
  access** (macOS TCC). All repo access (git + file tools) returned `Operation not permitted`. Fixed by
  granting the terminal Full Disk Access and **restarting** the session (TCC binds at process launch).
- **Auth decision changed:** login is now **Supabase email + password only — no Google/OAuth**
  (simpler setup, more screen-reader-friendly). Implemented in **PR #7** (`feat/auth-email-password`):
  `signInWithEmail`/`signUpWithEmail`, accessible email+password form in Settings, removed the OAuth flow
  and `expo-auth-session`; updated ADR 0002 (dated note), `docs/supabase.md`, PROJECT-STATUS, and the
  skill. tsc/lint/tests/bundle green.
- **iOS simulator:** attempted `expo run:ios` (Xcode 26.6). Prebuild + CocoaPods succeeded, but
  `xcodebuild` fails to find a simulator destination — the installed simulator runtime is **iOS 26.2**
  while Xcode expects **iOS 26.5**. **Blocked on installing the matching iOS simulator runtime** (Xcode
  → Settings → Components, or `xcodebuild -downloadPlatform iOS`). App bundles fine via `expo export`.
- **Docs:** added this `SESSION-LOG.md` and `docs/ROADMAP.md`.

## 2026-08-10 — Reunión con el tutor: integración del modelo y performance

- **Primera reunión registrada con el tutor** sobre *dónde* corre la inferencia. Se creó
  `docs/REUNIONES-TUTOR.md` como registro de reuniones con el director de tesis; los apuntes completos
  (Gemma 2B en celular, *model gateway* dinámico local↔nube, caminos A–D de stack, capacidades de Gemma
  y recolección de datos) viven ahí.
- **Postura acordada sobre offline-first:** la nube pasa a ser **acelerador opcional** y lo local queda
  como **fallback garantizado** — el requisito "funciona sin internet" se mantiene. Esto **desalinea
  ADR 0001** (que hoy dice "never a cloud API"); queda pendiente enmendarlo formalmente.
- **Descartado:** correr Gemma en la RPi Zero 2 W (~0.5 GB de RAM no alcanzan). En el dispositivo
  sobrevive YOLO + Coral TPU. Afecta a **B2**.
- **iOS vs. Android sube a decisión bloqueante:** Apple Vision + Core ML es iOS-only, React Native
  Vision Camera es cross-platform; no se elige stack sin cerrar antes el perfil de usuario.
- **Próximos pasos del tutor:** probar Gemma con Edge Gallery en el celular · mock de llamada a nube
  desde la app para medir latencia · documentar Apple Vision + RN Vision Camera como alternativa ·
  validar perfil de usuario iOS vs. Android.

## 2026-08-10 (cont.) — Dev build en iPhone + benchmark de latencia en la nube

- **Dev build iOS por el camino gratis.** Fijado `ios.bundleIdentifier` / `android.package` =
  `com.virovision.app` (cerraba el pendiente A2), regenerado el proyecto nativo con
  `expo prebuild --clean -p ios`, y documentado el procedimiento completo de firma con Apple ID
  personal en [`dev-build-ios.md`](dev-build-ios.md) — incluida la **caducidad a los 7 días** y el
  paso de confiar en el certificado desde Ajustes del teléfono. El bloqueo del simulador del 18/07
  ya no aplica: el runtime iOS 26.5 está instalado.
- **Paso 2 del tutor implementado:** `app/src/services/vision/` mide latencia contra un modelo de
  visión en la nube leyendo el cartel de un ómnibus real. Métricas: hasta headers, hasta primer
  byte, hasta primer evento, **hasta el primer token (TTFT)** y total. Una corrida de calentamiento
  se descarta (handshake TLS + compilación del JSON Schema), las corridas son secuenciales, y se
  reporta mediana y p90 — nunca promedio con pocas muestras.
- **Decisión técnica:** HTTP crudo con streaming SSE sobre `expo/fetch`, no `@anthropic-ai/sdk`. El
  SDK declara que **React Native no está soportado**, y además su decoder se interpondría entre la
  red y el timestamp, ocultando el momento de los headers y del primer byte. Para un benchmark el
  instrumento tiene que ser más delgado que lo medido.
- **Pantalla:** `dev/vision-bench` es una **ruta, no una pestaña**. El enlace desde Ajustes aparece
  con `__DEV__` **o con clave cargada**: así el benchmark también existe en un build de release
  local — necesario para medir en la calle sin la laptop — y desaparece solo en cualquier build que
  no lleve clave. Primera navegación programática del proyecto (`router.push`).
- **ADR 0001 enmendado** con nota fechada: la nube pasa a **acelerador opcional** con lo local como
  **fallback garantizado**; la nube como único camino sigue prohibida. Alinea el ADR con lo acordado
  con el tutor.
- **Riesgo documentado:** las claves `EXPO_PUBLIC_GEMINI_API_KEY` / `EXPO_PUBLIC_ANTHROPIC_API_KEY`
  se inlinean en el bundle JS. Es
  instrumentación de tesis, no puede viajar en un build distribuible; queda advertido en
  `.env.example`.
- **Modelo y respuesta, decididos priorizando velocidad:** el proveedor primario es **Gemini**
  (tier gratuito sin tarjeta y, sobre todo, de la misma familia que Gemma: comparar Gemma local
  contra Gemini en la nube cambia una sola variable). Por defecto **Gemini 3.6 Flash**; Anthropic
  queda como segundo proveedor opcional. El default real es *el primer modelo cuyo proveedor tiene
  clave cargada* (`defaultModel()`). La respuesta se reduce a **dos campos: `numero` y `nombre`** —
  menos salida es menos latencia, y son los dos datos que el anuncio de voz necesita. Se le pide
  explícitamente devolver `null` antes que adivinar: para un usuario ciego un número inventado es
  peor que un "no pude leerlo".
  Cambiar de modelo **no es cambiar un string**: la API responde 400 —no ignora— parámetros que el
  modelo no admite, y Haiku 4.5 rechaza `output_config.effort` y no soporta thinking adaptativo. De
  ahí el registro de perfiles en `config.ts` y el armado de request en `providers/anthropic.ts` y
  `providers/gemini.ts` (prompts compartidos en `providers/prompts.ts`), módulos puros y testeados.
  El motor de medición quedó aparte en `benchmark.ts`, agnóstico del proveedor.
- **Gemma local, restricción encontrada:** no se puede conectar a un modelo que corre dentro de otra
  app — iOS aísla cada app en su sandbox. Los caminos reales son (a) que la app de Gemma exponga un
  servidor HTTP local, y ahí el adapter es trivial porque `sse.ts` y las métricas son agnósticas del
  proveedor, o (b) embeberlo con **LiteRT-LM** dentro de ViroVision — no MediaPipe LLM Inference,
  que quedó en modo mantenimiento. Es el "Camino A" del tutor, formalizado en ADR 0004. Pendiente de averiguar cuál app/versión se está usando. Dato valioso: Gemma probado a mano
  en el iPhone **anda bien**, lo que valida el Camino A antes de invertir en él.
- tsc / lint / 52 tests / bundle iOS + Android en verde. Nada del código nuevo es iOS-only.
- **El incidente de TCC de macOS volvió a pasar** (ya había ocurrido el 18/07), esta vez a mitad de
  sesión: todo comando de npm dentro del repo moría con `EPERM: uv_cwd`, y `git` no podía leer el
  directorio. Los permisos Unix estaban intactos — era TCC bloqueando la carpeta Documentos. La
  lección nueva, que en julio faltaba: **abrir una pestaña o ventana nueva de Terminal no arregla
  nada**, porque son hijas del mismo proceso `Terminal.app` y TCC se evalúa al arrancar la app. Se
  resolvió con `tccutil reset SystemPolicyDocumentsFolder com.apple.Terminal` + ⌘Q. Xcode tiene su
  propio permiso, así que compilar con ⌘R sigue funcionando aunque la terminal esté bloqueada.
  Todo esto quedó en la sección "Problemas conocidos" de `dev-build-ios.md`.

## 2026-08-11 — Marca, temas, y el benchmark andando en el teléfono

- **Dev build en iPhone resuelto de punta a punta.** Se pelearon cuatro bloqueos encadenados, todos
  documentados en [`dev-build-ios.md`](dev-build-ios.md): provisioning gratuito (el perfil se emite
  atado a un dispositivo, así que "Try Again" no puede funcionar hasta que haya uno registrado),
  Modo de desarrollador del teléfono, TCC de macOS, y `ENABLE_USER_SCRIPT_SANDBOXING` bloqueando la
  escritura de `ip.txt`. La app corre hoy en un iPhone 15 Pro en Debug y en **Release** — o sea,
  sin laptop, que es lo que hace falta para medir en la calle.
- **Gemini como proveedor primario.** Anthropic y OpenAI exigen tarjeta; Gemini tiene tier gratuito
  sin ella. Y resultó mejor experimento: **misma familia que Gemma**, así que comparar local vs.
  nube cambia una sola variable. Probado contra la API real antes de compilar, lo que destapó que
  los eventos se discriminan por `event_type` y no por `type` — leerlo mal descartaba todos los
  eventos en silencio, con TTFT en `NaN` y sin ningún error visible.
- **Cuota del tier gratuito: 20 requests/minuto.** Reproducido con curl. La medición bajó de 7 a 5
  llamadas y el benchmark ahora espera lo que la API pide (`Please retry in 29.2s`) y reintenta esa
  corrida. Con menos muestras el p90 pasa a ser el máximo, así que la tabla lo rotula como tal:
  un percentil sobre 4 valores aparenta un rigor que no tiene.
- **Revisión con cuatro agentes en paralelo** (tres + Codex). 25 defectos reales. El más grave era
  de accesibilidad: **`accessibilityLiveRegion` es sólo Android**, así que en iPhone un usuario de
  VoiceOver no escuchaba ningún mensaje de estado — en una pantalla que es, entera, una máquina de
  estados. Tres eran de medición y producían números falsos sin fallar a la vista: tokens de salida
  de Anthropic siempre los iniciales, `doneAt` latcheando en el primer evento terminal (que difería
  entre proveedores), y `requestSentAt` marcado antes de serializar un cuerpo de varios MB.
- **Identidad de marca aplicada.** Ícono propio generado desde los SVG del manual, con dos
  desviaciones deliberadas por cómo renderiza cada sistema (iOS sin redondear, Android al 50 %).
  El manual se editó dos veces durante la sesión —el Azul Profundo pasó a `#061D3A` y se agregó una
  sección de modo claro/oscuro— y cada vez se regeneraron íconos y tokens.
- **Los tokens de color NO son los hex del manual**, y `theme.test.ts` lo verifica: tres colores del
  manual fallan WCAG como texto (Azul Sensor sobre Azul Profundo da 2.66:1). No es un error del
  manual —un logo no es texto— pero usarlos como color de interfaz habría degradado la accesibilidad
  por debajo del tema anterior. El test ya atajó dos regresiones invisibles a ojo: `borderStrong`
  cayendo bajo 3:1 al oscurecer el manual, y el acento cambiando de color entre temas.
- **Selector de tema** (sistema / claro / oscuro) persistido en AsyncStorage, no en Supabase: es una
  preferencia de accesibilidad y tiene que funcionar sin red ni cuenta. Va como `radiogroup` y el
  estado seleccionado cambia también el grosor del borde, no sólo el relleno.
- **Barra de pestañas nativa** (`NativeTabs`): Liquid Glass en iOS 26, Material en Android. Más allá
  de lo estético, hereda del sistema el manejo de foco, rotor de VoiceOver y tamaños de texto, que
  en una barra dibujada a mano habría que reimplementar y mantener.
- **Pantalla de dispositivo** con nombre, batería y firmware. La batería se comunica por texto y la
  barra es sólo refuerzo visual. Como BLE sigue siendo un stub, hay un dispositivo simulado detrás
  de `EXPO_PUBLIC_SIMULATE_DEVICE`, rotulado como tal: no finge que el Bluetooth funciona.
- **ADR 0004** escrito (Proposed): Gemma vía **LiteRT-LM**, no MediaPipe LLM Inference, que quedó en
  mantenimiento. Deja explícita la pregunta de alcance para el tutor: si Gemma multimodal lee el
  cartel directamente, ¿sigue haciendo falta el pipeline YOLO + OCR en el camino del teléfono?
- **Restricción encontrada:** el sandbox de iOS impide usar el Gemma que corre en otra app. Tenerlo
  andando en Edge Gallery prueba viabilidad sobre el hardware objetivo, pero no acerca el producto.
- 97 tests, tsc, lint y bundles iOS + Android en verde. PR #10 abierto.

## 2026-08-11 (cont.) — La cuota de Gemini

- **La cuota se respeta antes de pedir, no después de fallar.** El tier gratuito admite 20 requests
  por minuto **por modelo**, y la app las topaba todo el tiempo. Tres causas, no una: el
  calentamiento se repetía en cada medición aunque no hubiera cambiado nada (una llamada tirada por
  medición), no había ningún límite propio, y el único freno era reaccionar al 429. Ahora hay un
  limitador de ventana móvil por modelo (17 de 20, con margen para lo que el servidor ya contó y
  nosotros no) que espera con aviso en vez de fallar.
- **El limitador espera *antes* de arrancar el cronómetro.** Si esperara con la medición ya
  iniciada, la espera se contaría como latencia del modelo y el número no significaría nada.
- Dos defectos del limitador los encontraron sus propios tests: `remainingSlots` ignoraba el máximo
  inyectado, y una señal ya abortada dormía el minuto entero —el listener de `abort` se registraba
  después de que el evento hubiera pasado, así que nunca se disparaba.
- **`gemini-flash-lite-latest` pasa a ser el modelo por defecto.** Verificado contra la API real:
  responde con el payload completo (imagen + streaming + salida estructurada) y tiene **su propia
  cuota**, separada de la de Flash — contestó mientras Flash estaba agotado.

## 2026-08-11 (cont.) — El manual de marca v1.0

- **El manual cambió de postura y la app lo siguió.** En la v1.0, **Verde Lectura es el primario**
  (botones, foco, estado confirmado) y el Azul Sensor pasó a secundario. Lo que hasta ayer estaba
  anotado en la skill como desviación deliberada de la app es, desde esta versión, lo que el manual
  dice. El piso de contraste del acento también lo fija el manual: 4.5:1, no 7:1.
- **Relleno y texto no pueden ser el mismo verde en modo claro.** `#1FB57A` da 6.39:1 con el texto
  azul profundo encima —el botón que dibuja el manual— pero 2.44:1 como color de texto. De ahí que
  `primary` sea un color de relleno y `success` uno de texto; en oscuro coinciden, en claro no
  pueden. El test lo verifica en las dos direcciones.
- Un detalle que se pasa por alto: el relleno verde sobre el fondo claro queda **por debajo del 3:1
  que WCAG 1.4.11 le exige al *límite* de un control**. Se resolvió contorneando el botón
  (`primaryEdge`), no aclarando el fondo ni oscureciendo la marca.
- El mismo test, extendido a las superficies, destapó que `borderStrong` del tema oscuro daba 2.65:1
  sobre las tarjetas: pasa a `#4D9BFF`, que es el azul secundario que el manual ya definía.
- **Tipografía de marca embebida** (Space Grotesk Bold, IBM Plex Sans, IBM Plex Mono) con el plugin
  `expo-font`, no cargada en runtime: un cambio de fuente a mitad del arranque es un salto de layout.
  Los `fontWeight` sueltos se reemplazaron por familia — con un archivo por peso, pedir además un
  peso dispara negrita sintética en Android. Piso de texto a 17 px, como pide el manual.
- **El símbolo son dos archivos, no uno recoloreado**: pupila azul profundo en claro, blanca en
  oscuro. Con una sola imagen el ojo se veía hueco en uno de los dos temas.
- El símbolo terminó **sólo en Inicio**. Estuvo un rato en todas las pantallas y se veía mal por una
  razón que no era la obvia: mide 48 y la línea del título 46, así que en Inicio el texto quedaba
  centrado sobre una fila más alta y *la misma tipografía se leía distinta*. La fila del título pasó
  a tener alto fijo, lleve símbolo o no.
- 109 tests, tsc y lint en verde.

## 2026-08-12 — Spike de Gemma local, Tailwind, y el resto mergeado

- **Se mergeó todo lo pendiente en tres PRs separados** (#11 cuota de Gemini, #12 manual de marca
  v1.0, #13 documentación de convenciones y decisiones en la skill), en secuencia y no apilados,
  como pide la regla del repo. Verificado con `git diff origin/main <rama-vieja>` que no se perdiera
  nada: el único delta era el encabezado del log, partido a propósito en dos entradas.
- **La skill del proyecto tenía afirmaciones que contradecían ADRs vigentes** — `app.md` y `ml.md`
  seguían diciendo "never a cloud API" y proponiendo TFLite/ONNX/ExecuTorch. Un agente que las
  leyera tomaba decisiones contra lo ya decidido. Corregido, y agregados `convenciones.md` y
  `decisiones.md`.
- **Spike de inferencia local (ADR 0004): el riesgo grande quedó descartado.**
  `react-native-litert-lm` compila contra Expo 57 / RN 0.86 y **el Gemma 3 1B carga y genera** en el
  iPhone. Todo lo demás que falló resultó ser gestión de disco, no viabilidad.
- Tres causas distintas se disfrazaron del mismo síntoma, y ninguna se podía adivinar desde afuera:
  la caché compilada va en la carpeta del modelo (un archivo de otra app se lee pero no se escribe
  al lado); el disco lleno hace que XNNPack llame a `abort()` sin decir por qué, fallando incluso
  con un modelo chico que antes andaba; y el Gemma 4 de Edge Gallery **no trae codificador de
  visión**. Las tres salieron de leer el Swift de la librería y los logs nativos del teléfono, no
  de probar variantes.
- **El muro del entitlement sigue sin tocarse**: no llegamos a cargar el modelo grande porque nos
  frenó el espacio en disco. Queda como la pregunta abierta, y es de presupuesto, no técnica.
- **Tailwind en nativo, vía NativeWind**, que es lo que documenta Expo SDK 57. Dos decisiones para
  que no empeorara lo que veníamos de ordenar: la paleta se movió a un archivo plano que consumen
  TypeScript y Tailwind (una sola fuente, y `theme.test.ts` sigue verificando el hex que la app
  usa), y cada color apunta a una variable CSS para que se escriba `bg-surface` una sola vez en vez
  de `bg-surface dark:bg-dark-surface`. No queda un `StyleSheet` en la app.
- Además: el scroll saltaba porque el inset superior se contaba dos veces con el header nativo; los
  botones `ghost` no se leían como botones; y el selector de tema pasó a un desplegable compacto —
  ocupando media pantalla, la apariencia parecía el ajuste más importante de la app.

## 2026-08-13 — El spike de visión local cierra: era la librería, no el teléfono

- **La visión de LiteRT-LM no funciona en iOS.** Aislado con método: tres modelos multimodales
  (756 MB, 1,4 GB, 2,5 GB) fallan idéntico sólo con visión activa; memoria (veredicto "safe" y
  fallaba igual), disco, contexto (1024→256 sin cambio), precisión y decodificado restringido,
  descartados uno por uno. Tres hipótesis mías murieron contra la evidencia en el camino — la de
  RAM documentada incluida, cuando el modelo de 756 MB también falló.
- **La contraprueba: ExecuTorch (MLX) sí ve.** El mismo Gemma 4 E2B multimodal carga en ~4 s y lee
  el cartel bien. Dos errores de uso en el medio, los dos medidos y arreglados: `forward()` sin la
  plantilla de chat devuelve vacío (`sendMessage()` la aplica), y sin decodificado restringido la
  forma del JSON tiene que ir en el prompt — el modelo inventaba claves. También leía la matrícula
  en vez del cartel hasta que el prompt lo prohibió.
- **Pero 6,4 s totales es lento para un ómnibus acercándose.** El OCR local (CRAFT + CRNN en
  español, ~250 MB) lee en fracciones de segundo y devuelve posición — lo que habilita priorizar
  el más cercano. Recomendación para el tutor: detección + OCR preentrenados como camino primario,
  VLM como comparación. Es la arquitectura de la tesis sin pagar el entrenamiento.
- En el camino, dos incidentes con moraleja: la app llegó a ~10 GB porque cada elección de archivo
  copiaba el modelo sin borrar el anterior (ahora guarda uno solo y muestra diagnóstico antes de
  cargar), y declarar `expo-file-system` rompió el arranque con un símbolo faltante — el árbol de
  dependencias estaba atrasado respecto del SDK y hubo que realinearlo entero.
- Síntesis para el equipo en `docs/spike-vision-local.md`; ADR 0004 actualizado.

## 2026-08-18/19 — Reinstalación por caducidad del provisioning (los 7 días)

- **La app caducó a los 7 días y se reinstaló en el iPhone**, esta vez en **Release** (bundle
  embebido: funciona sin Metro ni Mac). Lección nueva para `dev-build-ios.md`, pendiente de anotar
  ahí: cuando el perfil ya venció, el `xcodebuild` que lanza `expo run:ios` **no lo regenera** —
  hay que compilar una vez con `xcodebuild -allowProvisioningUpdates` y recién después instalar.
- El incidente de TCC de macOS ocurrió **por tercera vez** (18/07, 10/08, 21/08), mismo síntoma y
  misma salida documentada.

## 2026-08-22 — Reunión de equipo: pipelines por caso de uso, botones, y cómo se mide

Las decisiones salieron de la reunión de equipo del 2026-08-21; hoy quedaron escritas.

- **Bondis → camino local** (la latencia manda): detección **preentrenada en la Coral TPU** del
  dispositivo → recorte del banner → OCR sobre el recorte. La TPU pasa de "correr los modelos
  completos" a **preprocesadora** — al celular llega el recorte, no el frame, y el OCR deja de
  distraerse con matrículas. **ADR 0006** (Proposed, a validar con tutor).
- **Supermercado → LLM con visión, elección pendiente** (la complejidad manda): Gemma 3 1B local
  (~700 MB) vs. Gemini Flash nube, con la restricción dura de que sea **gratuito para el usuario**
  — exigir credenciales propias rompe la accesibilidad. Lo destraba medir Gemma 3 1B con visión
  sobre productos reales. También en ADR 0006.
- **La precisión se mide con datasets de evaluación**: esperado vs. obtenido → recall, precision,
  accuracy, F1. Nada se entrena — los modelos vienen preentrenados, y la tarea B1 del roadmap
  cambió de "entrenar" a "evaluar".
- **Botones físicos y modos de operación** (**ADR 0007**, Proposed): 1 click = modo ómnibus,
  2 clicks = modo supermercado, click largo = esperando. Nunca audio no solicitado. Primer
  diagrama del repo (mermaid, canónico en `docs/architecture/README.md`).
- **Documentado de punta a punta**: `docs/pruebas-y-decisiones.md` nuevo — todo lo probado (nube,
  LiteRT-LM, ExecuTorch, OCR) con números, pros/contras y trazabilidad a ADRs; es el **borrador de
  la sección homónima del documento principal de la tesis**. ADR 0004 actualizado (el runtime se
  resuelve por caso de uso). La skill `virovision` realineada entera (ml, hardware, app,
  decisiones, SKILL.md) — era la memoria que un agente nuevo lee primero y contradecía lo decidido.

## 2026-08-23 — Los modos de operación llegan a la app

Lo decidido el 21/08 (ADRs 0006 y 0007), implementado en Inicio.

- **La máquina de estados de ADR 0007, en código** (`features/reader/modes.ts`): esperando /
  modo ómnibus / modo supermercado, con los gestos del botón físico (click, doble click, click
  largo) como transiciones. Sin salto directo entre modos — igual que el diagrama canónico, y con
  un test por cada celda de la tabla porque el firmware va a implementar la misma máquina.
- **Inicio deja los "caminos" del spike y pasa a modos**: dos botones que mutan entre activar y
  desactivar (uno que muta, no dos que se intercambian — VoiceOver no pierde el foco), el modo
  visible también como texto, y cada transición anunciada por voz (ADR 0007: el usuario no tiene
  otro indicador de estado).
- **Ómnibus corre siempre local** (OCR, sin red); **supermercado estrena su camino real**:
  `services/vision/reconocerProducto.ts` — el candidato nube de ADR 0006 (Gemini Flash, prompt y
  schema de producto compartidos con el candidato local para que la comparación mida el modelo).
  Con clave va a la nube; sin clave, o si la nube falla con el modelo local ya cargado, degrada a
  Gemma vía ExecuTorch avisando. La cuota agotada no degrada: se resuelve esperando y se dice
  cuánto.
- **Los errores tipados de visión se mudaron a `errors.ts`**: el camino de producto los necesita
  y no debía importar `benchmark.ts`, que la regla de frontera reserva a instrumentación.
- En el camino se **rescataron dos ramas huérfanas sin PR** (`feat/lector-en-inicio`, que los ADRs
  ya citaban como existente, quedó incluida acá; `docs/decisiones-equipo-2026-08` salió como PR
  #18) y quedó como regla de la skill + memoria: **todo trabajo nuevo arranca en su feature
  branch, antes del primer edit**.

## 2026-08-29 — Apple Developer Program y el camino a TestFlight

- **El Apple ID del proyecto entró al Apple Developer Program** (cuenta Individual: cubre
  ViroVision y cualquier otra app del mismo ID; el team `VPNXQ8K2P8` se conserva). Se termina la
  caducidad de 7 días y los reinstalados por cable: el canal pasa a ser **TestFlight** — builds de
  90 días, testers internos sin revisión (por invitación) y externos por link (el primer build de
  cada versión pasa por Beta App Review).
- **Sin EAS, a propósito.** Se había empezado a preparar EAS Build + Submit y se descartó al
  preguntarnos para qué: TestFlight es de Apple y Xcode hace todo (firma, certificado de
  distribución, subida). EAS agregaba otra cuenta, otro servicio y un cupo de builds a cambio de
  compilar sin Mac, que hoy no hace falta. Los perfiles quedan en `eas.json`, gateados, por si
  algún día sí.
- **`scripts/testflight.sh` (`npm run ios:testflight`)**: archive Release + export
  `app-store-connect` + subida con API key de App Store Connect si está en el entorno; sin key,
  deja el `.ipa` para el Organizer. Build number = fecha-hora, para no commitear un contador.
  `dev-build-ios.md` (sección TestFlight con la tabla internos vs. externos), `ci-cd.md`,
  `PROJECT-STATUS` y la skill actualizados.
- **Pendiente del lado de Apple** (web, una vez): crear la app en App Store Connect y la API key;
  después la primera subida y los testers.
- Del 23/08 quedó un dev build Release compilado pero sin instalar (el iPhone se bloqueaba a mitad
  del montaje de la imagen de desarrollo — `kAMDMobileImageMounterDeviceLocked`); con TestFlight
  deja de importar.

## 2026-08-29 (cont.) — Primer build en TestFlight y la pipeline

- **Primer build subido** con `scripts/testflight.sh` + API key de App Store Connect. Dos
  tropiezos con moraleja: la key tiene que ser rol **Administración** (con Gestor de apps la
  firma de distribución falla: `Cloud signing permission error`), y Expo escribe `CFBundleVersion`
  como literal, así que el build number se fija con PlistBuddy y no por build setting (la primera
  subida salió como "1"). `app.json` declara `ITSAppUsesNonExemptEncryption=false`.
- **Distribución sin agregar testers a mano**: grupos externos con **link público** — *Testers
  ViroVision* (oficial, `main`) y *Beta ViroVision* (features desde una rama). Precio: cada build
  pasa por Beta App Review (el primero de la 1.0 quedó `WAITING_FOR_REVIEW`; los siguientes se
  aprueban en minutos). Contacto, descripción beta y "qué probar" cargados por API.
- **Pipeline**: `.github/workflows/testflight.yml` en runner macOS (gratis, repo público): prebuild
  → archive → subida → `scripts/testflight-distribute.mjs` (espera el procesamiento, asigna al
  grupo, envía a revisión). `scripts/asc.mjs` es el cliente de la ASC API sin dependencias (JWT
  ES256 con `node:crypto`). Secrets y variables del repo espejan el `.env` local.
- Se descartó EAS para esto (PR #21 cerrado, PR #22 mergeado): TestFlight es de Apple y Xcode
  hace todo; EAS sumaba cuenta, servicio y cupo sin necesidad.

## 2026-08-30 — Dos ramas, dos apps: `staging` → ViroVision β, `main` → oficial

- **Decisión de release process**, después de darle vueltas a tres modelos (main→beta +
  promover; probar desde el PR; rama staging): el equipo quiere **la versión en prueba y la
  oficial instaladas a la vez** en el teléfono, y eso fija el diseño — iOS no instala dos builds
  del mismo bundle, así que la β es **otra app para Apple**: `com.virovision.app.beta`,
  "ViroVision β", ícono con franja BETA (`app.config.js` con `APP_VARIANT=beta`, todo lo demás
  heredado de `app.json`). Bundle ID registrado por API; la app β en App Store Connect la crea el
  usuario (Apple no lo permite por API).
- **Ramas**: `staging` pasa a ser la rama por defecto — todos los PRs van ahí y cada merge publica
  la β; `main` es producción y sólo recibe PRs `staging → main` (el release), que publican la
  oficial. Lo que no va a producción se revierte en `staging` con un PR de revert, no a mano.
- **Pipeline**: `testflight.yml` resuelve la variante por rama (o por input en manual), corre lint
  + typecheck + tests antes de compilar, y los scripts descubren el workspace y el bundle según la
  variante. CI acepta PRs a `staging` y a `main`. Convenciones, skill y memoria pasan de "desde
  `main` al día" a "desde `staging` al día".
- **Marcha atrás con la app aparte, a tiempo.** Al preguntarnos para qué era el bundle `.beta`
  quedó claro: sólo para tener β y oficial instaladas a la vez, y con tres devs alcanza con cambiar
  de build desde TestFlight. Queda **una sola app y dos grupos**: `staging` → grupo **interno**
  *Equipo ViroVision* (usuarios de App Store Connect, sin revisión, minutos); `main` → grupo
  externo *Testers ViroVision* con link público. `app.config.js` y el bundle `.beta` quedan
  reservados, documentados como descartados. "Promover a producción" = PR `staging → main`.
- **Beta App Review del build 1 (oficial)**: sigue `WAITING_FOR_REVIEW` desde el sábado; vigía
  activo.

## 2026-08-30 (cont.) — Android por Google Play, mismo patrón

- **Francisco tiene Android**, así que el camino de TestFlight se espeja: `staging` → *internal
  testing* (sin revisión, minutos), `main` → *closed testing* con link de opt-in. Google Play
  Console cuesta USD 25 una sola vez; la restricción de 12 testers × 14 días sólo aplica a
  producción.
- **Sin Java en el Mac**: la upload key se generó con `openssl` como PKCS12 (Gradle la acepta;
  válida hasta 2056) y el build corre sólo en el runner Linux. `scripts/play.sh` inyecta la firma
  por `android.injected.signing.*` (sin tocar build.gradle) y fija `versionCode` = minutos desde
  1970; `scripts/gplay.mjs` sube por la Google Play Developer API con service account (JWT RS256
  en `node:crypto`, sin dependencias). Workflow `android-play.yml` gateado con `PLAY_ENABLED`
  hasta que exista la cuenta.
- Quedó también un **prompt reutilizable** del flujo TestFlight (interno/externo, un build por
  grupo, trampas de permisos y del parser de GitHub) para replicarlo en otro proyecto.

## 2026-08-30 (cont.) — Cierre del spike: un solo runtime, supermercado en la nube

- **Decisión**: ómnibus = OCR local sobre el banner que YOLO recorta en la placa (nada más en el
  camino local); supermercado = **nube**, con selector de modelo en Inicio; sin internet o sin clave,
  supermercado **avisa** — excepción acotada a ADR 0001, escrita en ADR 0006 (actualización
  2026-08-30); el fallback local (Gemma 3 1B) queda pendiente de evaluar.
- **El laboratorio del spike se retiró de la app** (LiteRT-LM, Gemma multimodal por ExecuTorch,
  benchmark de nube, sonda de runtime): fuera `features/ondevice`, `features/benchmark`,
  `services/ondevice/{config,probe,runner,executorchLlm}`, `services/vision/{benchmark,stats}`,
  los prompts/schema de ómnibus en la capa de nube, las secciones i18n, el plugin y las dependencias
  `react-native-litert-lm`, `react-native-nitro-modules`, `expo-document-picker`. **Queda un solo
  runtime nativo**: ExecuTorch, sólo OCR. `expo-file-system` se conserva: lo importa el resource
  fetcher del OCR. Antes de borrar, el código quedó preservado en la rama
  `spike/laboratorio-vision-local`, el tag `spike-laboratorio-vision-local-2026-08-30` y el PR draft
  #33 "[NO MERGEAR]".
- **Capa de nube reorientada al producto**: `BuildRequestInput` recibe `prompts` y `schema` (el
  caso de uso los pasa; el proveedor sólo los coloca), `buildProductoRequest` delega en el proveedor
  del modelo, `reconocerProducto` acepta `model` y tira `VisionNetworkError` cuando la red falla; el
  lector anuncia por tipo de error. La regla de lint deja de restringir `services/ondevice` (OCR es
  camino de producto) y explica la frontera con ADR 0001 + 0006.
- Ramas alineadas: release `staging → main` (#32) con la pipeline de Android.

## 2026-08-30 (cont.) — Selector de modelo para supermercado

- **El modelo de nube se elige en Inicio**: `ModelSelector` (modal calcado del selector de tema:
  disparador `button` cuya etiqueta dice qué modelo rige, menú `radiogroup` con `checked`),
  controlado por props para que el hook se testee sin UI. La preferencia se guarda en el teléfono
  (`visionModelPreference`, AsyncStorage) y se **revalida** contra los modelos disponibles del
  build (`resolveProductoModel`): un id guardado de un proveedor sin clave cae al default
  (`gemini-3.6-flash` — Flash, no Lite) en vez de fallar en cada lectura. Sin ninguna clave, el
  selector no aparece y el modo avisa.
- `reconocerProducto` recibe el modelo elegido; mismo prompt y schema para todos los proveedores
  (test lo fija: si divergieran, el selector compararía prompts y no modelos). 131 tests en 11
  suites; primer test de la base sobre AsyncStorage, con el mock oficial.

## 2026-08-30 (cont.) — CLAUDE.md, y la saga de la firma en CI

- **`CLAUDE.md` en la raíz** (PR #37): toda sesión nueva de agente arranca leyendo el contexto
  mínimo y la orden de invocar la skill `virovision`. `convenciones.md` ganó la tabla "Cómo se
  libera" y corrigió el chequeo de squash (apuntaba a `main`; es `staging`).
- **Saga de la firma en CI**, destrabada en cinco pasos con moraleja:
  1. Los builds de `staging` morían a los 30 s con exit 65 **sin causa visible**: el script tiraba
     la salida de xcodebuild (`| tail -3`). Fix: log completo a `build/xcodebuild-*.log` y las
     últimas 80 líneas al fallar (PR #38). *Un pipe a tail no es un log.*
  2. Causa real: **cada runner efímero creaba un certificado de desarrollo nuevo** al archivar con
     firma automática, hasta el tope de la cuenta de Apple ("maximum number of certificates").
     Se revocaron por API los 16 "Created via API"; el del Mac ("Juan Abreu") quedó.
  3. Forzar `CODE_SIGN_IDENTITY="Apple Distribution"` en el archive **no** es la salida: Xcode lo
     rechaza como conflicto con la firma automática (PR #39, revertido en el paso 4).
  4. Camino estándar de CI: **archive sin firmar** (`CODE_SIGNING_ALLOWED=NO`, sólo con API key
     presente) y la firma completa la hace el export con la **distribución cloud** — una sola,
     reusable entre runners (PR #40). El build de validación falló — y destapó el paso 5.
  5. Un archive sin firmar **no registra equipo**, y `exportArchive` con firma automática lo
     deduce del archive: `error: exportArchive No Team Found in Archive`. Fix: el
     `ExportOptions.plist` declara `teamID`, leído del `pbxproj` que genera el prebuild
     (`plugins/withDevelopmentTeam.js`) para que el ID siga viviendo en un solo lugar (PR #42).
     Con eso, **primer run verde de `staging`** (33334223960): archive sin firmar, export firmado
     con la distribución cloud, build en el grupo interno *Equipo ViroVision*.
- Nota de infraestructura: a mitad de la continuación, macOS **revocó el acceso TCC de la sesión
  de agente a `~/Documents`** (EPERM en toda lectura, incluso para las herramientas de archivo).
  Este cierre se escribió vía la API de GitHub, y el monitor de Beta App Review pasó a correr
  desde un tmp con `asc.mjs` bajado del repo (es público y sin dependencias). Si vuelve a pasar:
  re-otorgar en Ajustes → Privacidad y seguridad → Archivos y carpetas.
- El build **oficial** del release (202608301933, post-limpieza del spike) subió bien y quedó en el
  grupo *Testers ViroVision*, a la espera de que Apple libere la Beta App Review del build 1.

## 2026-08-30 (cont. 2) — Tipo + marca, Flash Lite por defecto, y limpieza de UI

- **La lectura de supermercado devuelve `tipo`, `marca` y `detalle` en campos separados**, donde
  antes `producto` mezclaba qué es con de quién es. El motivo no es de modelado: para quien no ve,
  el tipo decide si el producto sirve y la marca sólo cuál de los que sirven, así que separados el
  anuncio puede decir uno aunque el otro no se lea, en vez de perder los dos por un campo que el
  modelo no pudo completar entero. La frase queda "arroz Saman, Blue Patna 1 kg" — lo que más
  discrimina, adelante. Prompt, schema, parser y `frasearProducto` actualizados en bloque.
- **Se midió la latencia real de los Gemini de visión** (foto de un paquete de arroz, contra la API
  real, no contra los docs): `gemini-3.5-flash-lite` **2-3 s**, `gemini-3.5-flash` **17-30 s**,
  `gemini-3.6-flash` —el default hasta hoy— **34-47 s**, `gemini-3.7-flash` timeout / alta demanda.
  Los tres acertaron tipo, marca y detalle, así que la latencia del grande no compraba nada. El
  default pasa a `gemini-3.5-flash-lite` y el selector ofrece **sólo los dos Flash Lite** (el fijado
  y el alias `-latest`): ofrecer un modelo de medio minuto sólo invita a elegirlo.
  **Reserva metodológica**: sostener pedidos satura el tier gratuito y a partir de la tercera lectura
  seguida cualquier modelo salta a 20-80 s — eso es la cuota, no el modelo. El orden relativo entre
  modelos se sostuvo en todas las tandas; las cifras de arriba son de las corridas espaciadas.
- **Bug encontrado y corregido: el proveedor de Gemini ignoraba el `thinking: 'off'` que recibía.**
  Probando contra la API: `thinking_config`, `thinking_budget`, `reasoning` y `effort` dan 400
  ("Unknown parameter"); el único que existe es `generation_config.thinking_level`, con
  `minimal | low | medium | high`. Ya se manda, junto con `max_output_tokens`. `minimal` lo aceptan
  los Flash Lite y lo **rechazan** los Flash grandes (exigen `low`) — anotado donde hace falta, por
  si alguno vuelve al registro.
- **UI, a pedido del usuario**: se fue el saludo "Hola, <nombre>" del subtítulo de Inicio (nadie lo
  había pedido) y, con él, el campo "Tu nombre" de Ajustes y `services/storage/userName.ts`, que
  existían sólo para alimentarlo. También se fueron el párrafo explicativo de la tarjeta de
  reconocimiento y la tarjeta "Acerca de" de Ajustes.
- **El selector de modelo ahora aparece sólo con el modo supermercado activo**, justo debajo del
  botón que lo habilita: es el único modo que va a la nube, y así el foco de VoiceOver lo encuentra
  en el elemento siguiente. Antes estaba siempre visible para que el orden de foco no cambiara con
  el modo; se cambió a conciencia.
- ADR 0006 lleva una actualización *bis* con la medición y el cambio de default; el índice de
  decisiones de la skill quedó alineado. 138 tests en 11 suites, lint y typecheck en verde.

## 2026-08-31 → 2026-09-01 — el link público quedó vivo (y el fantasma del build 1)

Sesión de operaciones sobre TestFlight, casi toda desde monitores en background:

- **El link público está VIVO.** El release del PR #44 (build 202608312029) pasó Beta App Review el
  2026-08-31: lo envió el propio workflow de `main`, como estaba diseñado. Cualquiera con
  <https://testflight.apple.com/join/jbE7GDqV> instala el release. Con esto el flujo quedó probado
  punta a punta: merge a `staging` → grupo interno en minutos; PR `staging → main` → revisión →
  link público.
- **El fantasma del build 1.** El build 1 (el primero, el del build number roto) fue expirado en
  App Store Connect con su Beta App Review pendiente. Eso canceló la revisión, pero el slot de "un
  build por versión en revisión" quedó ocupado por un fantasma durante horas: la API de lectura
  mostraba **cero** submissions en toda la app mientras `POST /v1/betaAppReviewSubmissions`
  respondía `ANOTHER_BUILD_IN_REVIEW`; dos reenvíos del release anterior (202608301933) llegaron a
  verse `WAITING_FOR_REVIEW` y se evaporaron. Moraleja doble, ahora en `dev-build-ios.md`: no
  expirar un build con revisión pendiente, y consultar el estado **por build**
  (`GET /v1/builds/{id}/betaAppReviewSubmission`) porque el listado con `include` miente mientras
  el backend de Apple converge.
- Quedó una submission `WAITING_FOR_REVIEW` huérfana sobre el build viejo 202608301933: la creó el
  monitor de reintento cuando el slot se liberó, antes de enterarse de que el release nuevo ya
  estaba aprobado. Es inocua; si molesta en ASC, se expira ese build (ya superado).
- **TCC, cuarta vez** (18/07, 10/08, 21/08 y ahora): macOS revocó el acceso a `~/Documents` a mitad
  de sesión. Mismo fix de siempre: Full Disk Access + reiniciar la sesión. Mientras tanto se
  trabajó igual: el cierre anterior se escribió vía la API de GitHub y los monitores corrieron
  desde un tmp con `asc.mjs` bajado del repo (es público y no tiene dependencias).
- **Ciclo de la knowledgebase, ahora explícito en `CLAUDE.md`** (pedido del usuario para no repetir
  contexto entre sesiones): al abrir, invocar la skill `virovision`; al cerrar cada sesión o
  ticket, actualizar SESSION-LOG (siempre), PROJECT-STATUS (si cambió el estado), la skill (si
  cambió cómo se trabaja) y ADRs (si hubo decisión). También quedó escrito que el grupo interno de
  TestFlight no tiene link compartible (convenciones + PROJECT-STATUS).

## 2026-09-01 — El modo supermercado, entero: cámara, cinco modelos y un proxy propio

Punto de partida: un diagrama dibujado por el equipo (`documents/logicas-casos-de-uso.pdf`) con
tres flujos — dos variantes del caso ómnibus según cuánto modelo corre en la Raspi, y el caso
supermercado contra un modelo en la nube. **El camino de ómnibus queda en stand by** por decisión
del equipo: elegir entre sus dos variantes exige tener el hardware para medirlas. La sesión fue
sobre supermercado, que era el que estaba a medio hacer.

Cinco PRs en secuencia, todos con CI verde: **#46** (docs), **#47** (cámara), **#48** (modelos),
**#49** (proxy), **#50** (audio + QA).

- **El diagrama se versiona dos veces, a propósito.** El PDF en `documents/` —carpeta nueva— es el
  registro de qué se acordó; la transcripción a mermaid en `docs/architecture/README.md` es la
  fuente canónica, porque se lee en un diff y GitHub la renderiza. El `documents/README.md` dice
  cuál manda si difieren, que es el costo de tener dos copias.

- **La app abría la fototeca, no la cámara.** Servía para probar pero no era el flujo: en el
  diagrama la foto la saca la placa del dispositivo. Sin hardware, la cámara del teléfono ocupa ese
  lugar y el resto del camino es idéntico. Se usa la cámara del sistema vía `expo-image-picker` y
  no una vista propia con `expo-camera`: la UI nativa ya está resuelta para VoiceOver, y la
  convención prefiere componente estándar bien anotado sobre UI dibujada a mano. La fototeca **no
  se fue**: baja a acción secundaria porque es lo que permite pasarle la MISMA foto a varios
  modelos —si no, la comparación mide fotos y no modelos— y es la salida cuando el permiso de
  cámara quedó denegado.

- **El permiso se pide explícitamente**, en vez de dejar que `launchCameraAsync` falle solo. Sin
  eso el botón no hacía nada visible y quien no ve la pantalla no tenía forma de saber por qué. El
  error tipado lleva `canAskAgain` porque **cambia el consejo**: decirle "aceptá el permiso" a
  quien iOS ya no le va a mostrar el diálogo lo deja esperando un cartel que no aparece.

- **La foto se subía entera.** ~4000 px y varios MB de base64 cruzando el puente JS, la red y los
  tokens de entrada — tres veces latencia para alguien parado frente a la góndola. Ahora se achica
  a 1024 px de lado mayor. El detalle que importa: se restringe el lado **mayor** y no el ancho,
  porque un envase en la góndola es vertical y fijar el ancho dejaba el alto en ~1365 px, que era
  justo lo que se quería evitar. Y el base64 se pide **después** del achique, no antes.

- **Cae la gratuidad como restricción del proyecto** (sigue vigente para el usuario final). El
  selector pasa a cinco modelos elegidos por latencia: `gemini-3.5-flash-lite` (default),
  `gpt-5.6-luna`, `claude-haiku-4-5`, `qwen/qwen3.8-27b` sobre Groq, y el modelo hosteado en
  Arnaldo Castro, **documentado y sin implementar** porque no hay endpoint.

- **Un módulo cubre dos proveedores.** OpenAI, Groq y cualquier vLLM hablan el mismo dialecto, así
  que `providers/openaiCompatible.ts` se parametriza por URL. Es también por qué sumar el endpoint
  de Arnaldo Castro va a ser configuración y no código.

- **El razonamiento, de nuevo.** `gpt-5.6-luna` razona en `medium` por defecto: sin
  `reasoning_effort: 'none'`, tres campos cortos se pagarían como decenas de segundos — la misma
  trampa que en Gemini con `thinking_level`. Quedó anotado que los valores **no** coinciden entre
  proveedores (OpenAI acepta `none|low|medium|high|xhigh|max`, Groq sólo `none|default`) para que
  nadie copie la línea a un modelo que la rechace.

- **De Groq va el Qwen 3.8 y no el 3.6, aun siendo el 3.6 más rápido** (500 contra 450 tok/s). El
  3.6 sólo admite `json_object`, que garantiza JSON sintáctico pero deja los nombres de campo a
  criterio del modelo: `parseProductoLeido` rebotaría una lectura correcta por venir como
  "producto" en vez de "tipo". El 3.8 admite `json_schema` con `strict`. Sobre ~50 tokens de
  respuesta, 50 tok/s son centésimas; la garantía de forma vale más.

- **Salen `gemini-flash-lite-latest` y `claude-opus-5` del selector.** Con los nuevos serían siete
  opciones en un radiogroup que se recorre con VoiceOver, y cada opción de más es un swipe más
  entre la persona y la lectura. Hay un test que **falla** si alguien vuelve a poner dos modelos
  del mismo proveedor: la decisión hay que rediscutirla, no ajustarla.

- **El limitador de cuota imponía el tier gratuito de Gemini a todos.** Pasa a ser por proveedor;
  en los pagos el número alto es deliberado, porque ahí deja de ser la pared del tier gratuito y
  pasa a ser un freno contra un bucle que queme crédito. De paso apareció un bug latente: el
  callback `onWait` existía desde el principio y **no lo llamaba nadie**, así que la app podía
  dormir hasta un minuto en silencio — para quien no ve la pantalla, indistinguible de estar
  colgada. Ahora se anuncia.

- **ADR 0008: un proxy propio, y por qué Supabase.** `EXPO_PUBLIC_*` no es una variable de entorno
  que el binario lea al arrancar: es una constante compilada dentro del `.ipa`, y un `strings` la
  devuelve. Con el tier gratuito era una molestia; con link público de TestFlight vivo y modelos
  pagos, es la tarjeta del proyecto. El ADR compara las cinco opciones evaluadas —Supabase Edge
  Function, Cloudflare Workers, AWS Lambda, VM self-hosted, seguir sin proxy— con el veredicto de
  cada una. Gana Supabase por encaje, no por ser la mejor herramienta: ya es el backend declarado
  (ADR 0002) y ya es dependencia, así que no suma una cuenta más que mantener; Cloudflare es
  técnicamente mejor proxy pero su ventaja (cold start de decenas de ms) es ruido frente a los 2-3
  s del modelo; Lambda es desproporcionado para reenviar un POST. **Cierra el pendiente (b) de ADR
  0006**, abierto desde el 30/08.

- **El proxy es tonto a propósito**, y eso es la decisión, no un atajo. Recibe el cuerpo que el
  módulo del cliente ya armó, le pone la clave y devuelve el body upstream sin tocarlo. Así la
  lógica de proveedor no se duplica del lado del servidor y agregar un modelo sigue siendo un
  cambio en la app. Y reenviar sin leer no es sólo simplicidad: leer para reemitir obligaría a
  duplicar el parseo de eventos de cada proveedor **y mataría el streaming**.

- **La guarda central es la allowlist por host.** Un proxy que reenvía a la URL que le pasen le
  entrega la clave al primero que pida un redirect a su propio servidor. Se valida por host y no
  por URL exacta para que el path lo siga eligiendo el módulo del cliente — y eso resultó tener un
  rédito que no estaba planeado: la síntesis de voz del PR #50 pasa por el mismo proxy **sin tocar
  el servidor**, porque `/v1/audio/speech` está en `api.openai.com`, que ya estaba en la tabla.

- **Queda escrito qué compra el proxy y qué no**, en el código y en el ADR, porque es fácil creer
  que resuelve más de lo que resuelve. No está autenticado: la app no tiene login y la anon key
  viajaría igual en el bundle, así que exigirla sería una indirección, no una defensa. El endpoint
  **es abusable**. Lo que cambia es el modo de falla: la clave se rota o se corta en segundos en
  vez de exigir publicar una versión y esperar revisión de tienda. Las defensas reales son la
  allowlist, el freno por IP —un badén y no una pared, porque cada isolate cuenta lo suyo— y el
  tope de gasto en cada proveedor.

- **El archivo de audio se construyó pero salió apagado**, y vale registrar la objeción porque es
  una decisión sobre la feature tal como estaba pedida: hoy nada lo consume —el hardware no
  existe— así que prenderlo es pagar una llamada al TTS por cada lectura para producir algo que
  nadie abre; y cuando el hardware exista puede que no haga falta, porque un MP3 de ~3 s son ~12
  KB, que por WiFi es nada pero por GATT es del orden de segundos, y quizá convenga que la Raspi
  haga su propio TTS y sólo reciba el JSON — que es exactamente lo que **ADR 0003** tiene
  reservado. Se prende con `EXPO_PUBLIC_AUDIO_FILE_ENABLED=1`.

- **Se descartaron dos TTS antes de elegir el tercero.** Google Cloud TTS: una clave de AI Studio
  no tiene esa API habilitada (son proyectos distintos), así que la clave que ya teníamos no
  servía. TTS nativo de Gemini: devuelve **PCM crudo**, no MP3, y habría que armar el header WAV a
  mano en React Native. Queda `gpt-4o-mini-tts`, que devuelve MP3 directo con la clave que el
  selector ya necesita.

- **El anuncio no puede depender de la red, y ahora el linter también lo dice.** La síntesis se
  llama **después** de `announce()`, sin `await` en el camino crítico, y traga sus errores: si
  falla, el usuario ya escuchó el producto. `features/audio/` pasa a tener prohibido importar
  `@/services/cloud` además de `@/services/vision`, por el mismo motivo de ADR 0001. El transporte
  se movió de `services/vision/` a `services/cloud/`: no es de visión, y hacer que
  `services/audio` dependiera de `services/vision` habría sido una dependencia inventada entre dos
  cosas que sólo comparten el transporte.

- **`docs/qa-modo-supermercado.md`**: 12 bloques partidos por qué necesita cada uno, porque buena
  parte se prueba hoy con la clave de Gemini y el resto depende de cosas que se hacen una vez. Los
  pasos 8 y 9 no son sólo QA: son la corrida que alimenta el **dataset de evaluación** de la tesis
  (la misma foto contra los cuatro modelos, desde la fototeca, anotando `tipo`/`marca`/`detalle`
  por separado).

- **Deuda consciente, anotada en el paso 8 del QA**: los proveedores de OpenAI y Groq están
  escritos **contra los docs, no contra la API real**, porque no hay claves todavía. Esta base
  tiene el estándar contrario a propósito — el de Gemini está verificado contra la API, y por eso
  encontró que el discriminador es `event_type` y no `type`, algo que los docs no dicen y que
  descarta todos los eventos en silencio. Hay cuatro cosas concretas por confirmar.

## 2026-09-02 — Medir cambió dos decisiones (y encontró tres bugs que no se veían)

Con las claves de OpenAI y Groq cargadas, se saldó la deuda del PR #48: los proveedores nuevos
estaban escritos **contra los docs**, que es lo contrario del estándar de esta base. Dos PRs:
**#52** (los arreglos) y **#53** (el selector nuevo y la documentación).

- **El arnés usa el código de la app, no una réplica.** Importa `buildProductoRequest`,
  `readEvent` y `parseProductoLeido` de `services/vision/` y sólo reemplaza el transporte
  (`node:https`, porque el `fetch` global de jest-expo está mockeado y devolvía respuestas vacías
  en 1 ms). Una réplica mide la réplica; lo único que detecta que un proveedor no se comporta como
  su documentación es ejercitar el código que va a correr.

- **Los tres proveedores andan y los tres aciertan**: 15/15 corridas con `tipo`, `marca` y
  `detalle` correctos. La precisión **no** separó a los modelos en esta tarea. Con la salvedad
  grande de que la imagen es sintética y de alto contraste — el mejor caso posible.

- **Lo que separa es la dispersión, no la mediana.** `qwen/qwen3.8-27b` 846 ms (rango 764-1087),
  `gpt-5.6-luna` 1668 ms (1410-2490), `gemini-3.5-flash-lite` 10 649 ms (**2820-32 586**). Once
  veces y media entre el mejor y el peor caso de Gemini, con la cuota fresca y las corridas
  espaciadas. En una app cuya interfaz es la voz la varianza pesa más que la media: el usuario no ve
  una barra de progreso y no puede distinguir "está pensando" de "se colgó". Gemini sale del
  selector.

- **La medición del 30/08 estaba mal reportada, y es la lección metodológica de la sesión.** Había
  dado 2-3 s para Gemini; los extremos de ahora contienen ese número, así que con pocas muestras
  cayó en el extremo bueno y se reportó como si fuera el comportamiento. Queda escrito en la skill
  porque aplica a todo lo que se mida en esta tesis: **cinco corridas y no una, y se reporta el
  rango, no el mejor número.**

- **El default es Luna y no Groq, aunque Groq gane por 800 ms.** La cuota gratuita de Groq limita
  por **tokens** por minuto (8000 TPM, ~1974 por foto a tarifa plana) = ~4 lecturas, y alguien
  recorriendo una góndola hace 2-4. Un default que choca el límite a la cuarta lectura es peor
  producto que uno 800 ms más lento. Groq queda de segunda opción, que es donde su perfil rinde.

- **La gratuidad de ADR 0006 se sigue cumpliendo, que es lo que importa**: es gratuito *para el
  usuario*. Paga el proyecto y mil lecturas cuestan menos de USD 0,50. Lo que ya no hay es un
  default con tier gratuito; el camino gratis existe y es Groq.

- **Tres bugs que sólo aparecen midiendo, ninguno con error visible.** (1) La cuota **no siempre
  llega como evento SSE**: Groq la devuelve como HTTP 429 antes de abrir el stream, y por ese
  camino la app lanzaba `VisionHttpError` — el usuario escuchaba "La nube no respondió" en vez de
  "Cuota agotada, reintentá en N s", con el dato de cuánto esperar llegando y nadie leyéndolo. Es
  el mismo bug que los errores tipados de esta base existen para evitar, repetido en otro camino.
  (2) El tope del limitador para Groq estaba en 25/min, el número de un límite por requests que ese
  proveedor **no tiene**: nunca frenaba, y la tercera lectura seguida daba 429 — pasó en vivo
  durante la campaña. (3) Apagar el razonamiento **no compra latencia fuera de Gemini**.

- **Una justificación mía era falsa, y quedó corregida en el código.** El comentario de
  `reasoning_effort` decía que sin apagar el razonamiento la lectura pasaría a decenas de segundos.
  Eso está medido y es cierto **en Gemini**; acá lo extrapolé. Sobre `gpt-5.6-luna` da igual `none`
  (1,5-2,1 s), `medium` (1,5 s) o no mandar nada (2,0 s), con los mismos 35 tokens de salida: no
  gasta razonamiento en tres campos cortos. Se sigue mandando `none` por intención y porque es
  gratis, pero el comentario ahora dice la razón verdadera.

- **La documentación de Groq tampoco lista sus valores reales**: documenta
  `reasoning_effort: none | default` y `low` respondió 200. Tercer caso que respalda la regla de
  verificar contra la API.

- **El techo de 1024 px es correcto, pero no por lo que estaba escrito.** Se midió con cuatro
  tamaños sobre Luna: los tokens de entrada escalan (346 → 577 → 1138 → 2290) pero las medianas de
  tiempo **no ordenan** — 640 px salió más lento que 1536 px. A esta escala la latencia la dominan
  el modelo y la red, y el ruido entre corridas (±800 ms) tapa la diferencia. El techo se mantiene
  porque baja el costo a la mitad y el tráfico, no porque compre segundos.

- **`docs/mediciones/`, carpeta nueva.** Los datos crudos y el método, un archivo por campaña, con
  una regla escrita: **una campaña no se edita después de corrida; si se vuelve a medir, es un
  archivo nuevo.** Los números viejos son el registro de qué se sabía cuándo, y borrarlos hace que
  las decisiones tomadas con ellos parezcan arbitrarias. El análisis y la decisión siguen en
  `pruebas-y-decisiones.md`, que es el borrador de la sección de la tesis, y linkean los datos en
  vez de duplicarlos.

- **Los modelos retirados no se borran**: viven en `PERFILES_RETIRADOS` con la medición que los
  descartó, y sus proveedores siguen implementados y testeados. Volver a ofrecer uno es mover una
  entrada de lista, y hay tests que fallan si alguien lo devuelve copiándolo en vez de moviéndolo o
  si se borra el módulo de un proveedor retirado.

## 2026-09-02 (cont.) — El proxy desplegado, y dos fallos que enseñaron dónde no mirábamos

Segunda mitad del día: PRs **#55** a **#57**. Termina con **el primer build de ViroVision que sale
sin ninguna clave adentro**, verificado funcionando en el teléfono.

- **Un build salió con el modo supermercado muerto y nadie se enteró.** Al sacar Gemini del
  selector (#53), el único secret de proveedor del repo dejó de corresponder a un modelo del
  registro: `availableModels()` quedó en vacío. La app degradó como debía —dijo "no configurado" y
  el modo ómnibus siguió leyendo— **y ahí está la trampa**: la degradación elegante es correcta en
  runtime y es un problema en el pipeline. Un build que no puede cumplir la mitad de su función no
  debería tardar media hora en decirlo, ni exigir que alguien lo abra para descubrirlo.

- **`verificar-claves.mjs` compara lo que efectivamente se desincronizó**: los proveedores que el
  *registro* ofrece contra las claves que el *entorno* trae. Chequear "¿hay alguna clave?" no habría
  detectado nada, porque la de Gemini estaba ahí — faltaba una clave de un proveedor *que siguiera
  en la lista*. Por eso lee `MODEL_PROFILES` y no `PERFILES_RETIRADOS`. Corre antes del build y
  falla en segundos. **Se verificó reproduciendo el fallo real**: el run del PR #55 falló en ese
  paso, con el mensaje que nombra el arreglo.

- **La regla que faltaba, escrita**: una clave **gratuita** sin tarjeta puede ir al bundle; una
  **paga**, no. No es un permiso a medias: el peor caso de que roben una gratuita es que quemen una
  cuota que se repone sola, y el de una paga es la tarjeta del proyecto. Tratarlas igual sólo
  lograría que no hubiera modo supermercado en ningún build distribuible hasta que el proxy
  existiera. Con el proxy activo la regla deja de importar, porque no viaja ninguna.

- **El proyecto de Supabase ya existía**, desde el 18/07, creado para la capa de cuenta de ADR 0002
  y nunca usado: **0 usuarios, 0 tablas, 0 buckets**. Estaba pausado por inactividad.
  `PROJECT-STATUS.md` lo daba por inexistente. No hubo nada que borrar; se despausó y se usó para
  el proxy.

- **El proxy quedó desplegado y verificado con la clave del cliente en vacío**, que es la prueba de
  que la pone el servidor. Las cuatro guardas responden (destino ajeno 400, proveedor inexistente
  400, método ≠ POST 405, `http://` sobre host válido 400). El costo es despreciable: Qwen pasa de
  846 a ~950-1070 ms y Luna se mantiene dentro de su varianza. **Era la apuesta de que fuera un
  pasamanos y no interpretara la respuesta, y se sostiene.**

- **Riesgo operativo nuevo: el tier gratuito pausa el proyecto** tras una semana sin actividad, y a
  éste ya le había pasado. Con el proxy en producción y sin claves en el bundle, una pausa deja sin
  modo supermercado a todos los builds a la vez. Y lo que el usuario escucharía es *"sin conexión a
  internet"*, que es engañoso: conexión hay, el que no está es el proxy. **Distinguir los dos casos
  quedó pendiente y ahora pesa más que antes.**

- **Un test mío medía el entorno, no el código.** `sintesis.test.ts` afirmaba "sin proxy sale
  directo a OpenAI" leyendo el proxy del entorno: pasaba en local —jest no carga `.env`— y falló en
  el job de publicación, donde la variable sí está. La causa de fondo vale más que el bug: **el CI
  de PRs corre los tests sin secrets y el workflow de publicación los corre con todos en el `env`
  del job**. Son dos entornos distintos ejecutando la misma suite, y lo único que evita que eso
  muerda es que los tests no dependan del ambiente. El proxy pasó a ser inyectable, mismo criterio
  que el reloj del limitador de cuota, y de paso el test cubre los dos caminos en vez de asumir uno
  — incluido el que importa: que con proxy **la clave no viaja**.

- **Nota operativa de un error propio**: `supabase projects api-keys` imprime la `service_role` en
  claro, que es la clave que saltea RLS. No correrlo en un log ni en una sesión compartida. Se
  resolvió rotando el JWT secret (barato: la app no usa ninguna de las dos claves y el proxy corre
  con `verify_jwt = false`) y apagando el signup por email, que no usamos y dejaba un endpoint
  abierto para crear usuarios — verificado desde afuera: `Signups not allowed for this instance`.

- **Verificado en el teléfono.** Build `202609021823`, `VALID` en el grupo interno. El modo
  supermercado funciona de punta a punta contra el proxy, sin ninguna clave en el binario.

## 2026-09-04 — El selector de modelo se muda a Ajustes

- **El selector del modelo de supermercado ahora vive en Ajustes**, no en Inicio. Elegir el modelo
  es un ajuste: se toca una vez y no en cada lectura, y en Inicio competía por atención con la
  acción principal. En Ajustes va **sin rótulo ni texto alrededor** (pedido explícito): el
  disparador ya se anuncia como *"Modelo seleccionado: <modelo>"* y el menú como *"Seleccionar
  modelo"*, así que un encabezado repetiría lo que el lector de pantalla ya dice.

- **El hook `useModeloSupermercado` pasó a ser `ModeloSupermercadoProvider`**, montado en el layout
  raíz. No es refactor de gusto: con el selector en Ajustes y la lectura en Inicio, dos instancias
  del hook habrían tenido cada una su `useState`, y elegir un modelo en Ajustes **se vería aplicado
  sin estarlo** hasta remontar Inicio. El storage y el resolver (`modeloSupermercado.ts`) no se
  tocaron, tal como anticipaba el comentario del propio hook.

- **En Inicio quedó el aviso de "sin clave configurada"**, sólo con el modo supermercado activo. Se
  dice antes de leer y no al sacar la foto, y sigue valiendo la regla de accesibilidad: el estado no
  se comunica por un control ausente. El aviso también aparece en Ajustes, donde ahora es el lugar
  donde el usuario va a buscar el control que no está.

- Verificado: `npm run lint`, `npm run typecheck`, `npm test` (178 tests). Actualizados
  `PROJECT-STATUS.md` y el recorrido de VoiceOver de `qa-modo-supermercado.md`, que apuntaba
  explícitamente a que el selector estaba en Inicio "y no en Ajustes".

## 2026-09-04 (cont.) — El enlace placa ↔ teléfono: BLE fijo, la foto se decide midiendo

- **El equipo decidió dónde corre cada cosa**: ómnibus **entero en la placa** (caso B del diagrama
  canónico: YOLO + OCR cuantizados sobre la Zero 2 W + Coral) y supermercado como placa → foto →
  teléfono → LLM en la nube → audio de vuelta al auricular de la placa. Restricciones: mínima
  cantidad de software en la placa, sin cifrar el payload, 3 a 4 s de disparo a audio.

- **Escrito el ADR 0003** (el número que estaba reservado para esto). Lo firme: Pi OS Lite + un
  servicio systemd (no hay bare-metal: libcamera, libedgetpu, BlueZ); **BLE siempre vivo como plano
  de control**, porque con el teléfono bloqueado en el bolsillo sólo una notificación BLE despierta
  a la app; **audio por DAC I2S cableado**, no A2DP (compartiría antena con BLE + WiFi); anuncios
  de ómnibus **pregrabados** en la SD. Lo abierto, con umbral: **si los 53 KB de la foto bajan por
  BLE en menos de 2 s no hay WiFi; si no, la placa levanta un AP** (plan B diseñado ya: NetworkManager,
  credenciales por BLE, HTTP plano, la app siempre tira).

- **La pregunta del día fue "¿vale la pena WiFi?"** La cuenta cambió al mirar lo medido el 02/09: la
  foto pesa **53 KB**, no 200. Sólo BLE ≈ 6 a 9 s con los 10-20 KB/s típicos del chip; BLE + WiFi ≈
  3 a 3,5 s. Y "¿si la imagen es más chica?": la transferencia es lineal en bytes pero **el LLM no se
  acelera** (las medianas del 02/09 no ordenan), y el acierto a 384 px fue sobre una imagen sintética.
  Conclusión: el número que decide es el throughput BLE real de esta placa, que nadie midió, y el
  tamaño mínimo de foto que aguanta la precisión con góndolas reales. Las dos variables van a
  `docs/mediciones/2026-09-04-ble-throughput.md`, con tablas vacías para completar.

- **Primer código del pilar de hardware: `hardware/raspi/`.** Un daemon Python (bluez-peripheral)
  que anuncia «ViroVision», expone el GATT (modo, control, evento, transferencia, estado) y manda un
  payload en chunks por notificaciones; cámara real con picamera2 a 1024 px / q70 (lo mismo que la
  app manda a la nube) o bytes sintéticos sin cámara; máquina de modos de ADR 0007; `setup.sh` +
  unidad systemd para instalar por SSH; tests puros con pytest. Caveat escrito: notifica por
  `PropertiesChanged` en D-Bus, así que si la v1 da < 15 KB/s hay que repetir con `AcquireNotify`.

- **La app dejó de tener el BLE en stub**: cliente real sobre `react-native-ble-plx` detrás del
  selector (stub sólo en Expo Go / web), UUIDs de 128 bits (los `0000fffX` eran del rango de 16 bits
  del SIG), y **«Medir transferencia»** en Dispositivo, que pide los 53 KB y dice en voz alta cuánto
  tardaron. Reensamblado, medición y base64 en un módulo puro con tests. `EXPO_PUBLIC_SIMULATE_DEVICE=1`
  apaga el cliente real: hay que vaciarlo para medir (documentado en `.env.example`).

- **La placa no se pudo alimentar en el viaje** (sin luz: cable USB-C o SD), así que **el daemon
  ganó un emulador para la Mac**: la lógica se separó en `nucleo.py` (comandos, modos,
  transferencias; independiente del transporte) y hay dos adaptadores, BlueZ para la placa y
  CoreBluetooth vía `bless` para la Mac (`python -m virovision.emulador`). Arranca y anuncia
  «ViroVision» con el UUID del servicio; permite probar la app de punta a punta sin hardware. Lección
  de CoreBluetooth: una característica con valor en caché tiene que ser de sólo lectura, así que todas
  van con valor dinámico. El throughput contra la Mac **no** es el de la placa y no decide el ADR.

- Verificado: `npm run lint`, `npm run typecheck`, `npm test` (189 tests); `pytest` en
  `hardware/raspi` (18); el emulador arranca y anuncia en esta Mac. **Nada probado todavía contra la
  placa ni desde el iPhone**: lo siguiente es el dev build y conectar contra el emulador.

## 2026-09-05 — La placa en la red y el primer número real del enlace: 11,8 KB/s

- **Configurar la placa sin teclado ni pantalla.** La imagen 2026-06-18 usa cloud-init: se editaron
  en la partición `bootfs` desde la Mac `network-config` (WiFi de casa sumado), `user-data` (clave
  SSH de la Mac) y el `instance-id` en `meta-data` y `cmdline.txt` para que reaplique la red. La SD
  llegó protegida contra escritura por el interruptor del adaptador; una vez destrabado, arrancó y
  apareció como `virovision.local`. Debian 13 (Trixie), Python 3.13, BlueZ 5.82.

- **Instalación remota del daemon**, con tres arreglos que sólo aparecen en hardware real: `sudo`
  sin contraseña para el usuario; `Adapter.get_first` de bluez-peripheral explota con BlueZ 5.82
  porque existe `/org/bluez/test` (se toma `hci0` por ruta); y **dbus-next pierde chunks** cuando se
  vuelcan sin pausa (175 de 298 llegaron, el `fin` nunca): pausa de 4 ms entre notificaciones,
  configurable, y `PYTHONUNBUFFERED=1` para ver los `print()` de la librería en el journal.

- **Primera medición real placa → iPhone (build de TestFlight): 53 KB en 4,49 s, 11,8 KB/s, 298
  chunks de 182 bytes, sin pérdidas.** La Mac como central da lo mismo (12,5). Es una notificación
  por intervalo de 15 ms: el controlador BCM43438 no tiene Data Length Extension (paquetes de radio
  de 27 bytes, 15 buffers ACL) y iOS no baja de 15 ms. Chunks más chicos dan menos, no más. Detalle
  en `docs/mediciones/2026-09-04-ble-throughput.md`. **Está más del doble por encima del umbral de
  2 s del ADR 0003**: salvo sorpresa en las cinco corridas, la foto va por WiFi (plan B).

- **La app decía «Conectado» con el enlace muerto** después de reiniciar el servicio de la placa, y
  «No se pudo medir» al instante sin motivo. Arreglado: escucha la desconexión, consulta al stack
  antes de escribir, y dice el motivo real del fallo por voz y en pantalla. Segundo build a TestFlight
  con eso. La cámara no la detecta la placa (`No camera number 0 found`): revisar el flex.

- Variable del repo `EXPO_PUBLIC_SIMULATE_DEVICE` pasó de `1` a `0`: los builds de TestFlight usan el
  BLE real. El emulador de la Mac se apagó al volver la placa (los dos anunciaban «ViroVision»).

- **Medición cerrada con el segundo build**: diez corridas en iPhone, cinco con el WiFi de la placa
  prendido (mediana 4,44 s) y cinco apagado (4,47 s; el WiFi se apagó con `systemd-run` y un
  temporizador para no perder el SSH). **53 KB en 4,5 s = 2,2× el umbral**: el ADR 0003 recibe su
  `## Actualización 2026-09-05` y **la foto va por WiFi (plan B)**; BLE sigue como plano de control.
  Referencia de WiFi con la misma radio: 46 ms por HTTP desde la Mac. Chunks de 95, 47 y 23 bytes
  rinden menos que 182; descartada esa palanca. `docs/mediciones/2026-09-04-ble-throughput.md` tiene
  las tablas y la decisión.

## 2026-09-05 (cont.) — Plan B construido y probado: el híbrido funciona en el caso real

- **PR #60 mergeado; PR #61 con el plan B.** Placa: servidor HTTP (`/salud`, `/medir/<n>`,
  `/fotos/ultima`, `POST /audio`), `estado` con `ip`/`puerto`/`ap`, punto de acceso `ViroVision`
  con NetworkManager encendido por BLE con tope de tiempo. App: `services/wifi/descargaHttp.ts`
  (puro, con tests), dirección de la placa en el resumen, **«Medir por WiFi»**, permisos de red
  local en HTTP plano. Dos builds a TestFlight.

- **La cámara**: era hot-plug; con un reinicio la placa la tomó. Y no es la Camera Module 3: es la
  **Raspberry Pi AI Camera (IMX500)**, compraron dos. Foto real por HTTP: 35 KB a 1024×766 en
  200-235 ms captura incluida. Cambia el pilar de ML (detección en el sensor); otro PR.

- **Medido desde el iPhone**: misma red, 53 KB en 0,04-0,05 s (la primera 2,24 s: permiso de red
  local). **Unido al AP de la placa**, 0,05-1,03 s, mediana 0,34. BLE en la misma sesión: ~4 s.

- **El hallazgo del día**: con el AP anunciándose como router (default de `ipv4.method shared`), el
  iPhone quedaba **sin internet** y el modo supermercado con él. Un drop-in de dnsmasq sin las
  opciones DHCP 3 y 6 hace la red sólo local: **Safari carga, la lectura de supermercado funciona y
  la foto baja en menos de medio segundo, con el iPhone unido a la placa**. Requisito duro cumplido;
  regla escrita en el ADR: la placa nunca se anuncia como salida a internet.

- **Respuesta a "¿un híbrido?"**: el híbrido es el diseño. BLE despierta la app y lleva control;
  WiFi lleva la foto y el audio a demanda; el AP vive con los modos. Presupuesto ≈ 3 s.

- Tres arreglos que sólo aparecen en hardware: el adaptador BlueZ no recibía `control_ap` (bucle de
  reinicios; test que construye el servicio), la IP se leía de la ruta por defecto (en modo AP no
  hay; ahora de la interfaz), y el reinicio de la placa con la cámara enchufada tardó más de lo que
  esperé y pareció muerta.

## 2026-09-05 (cont. 2) — El flujo completo sin configurar nada (PR #62)

- **Pregunta del usuario que ordenó el diseño**: "¿tengo que conectar el Bluetooth y además el WiFi a
  mano?" No: eso fue sólo la prueba. El diseño final es cero configuración, y este PR lo construye.
  El único permiso que ve el usuario es el de Bluetooth del sistema; el de la red WiFi lo muestra iOS
  una sola vez.

- **Placa**: característica `wifi` (credenciales del AP por BLE); **el AP sigue al modo** (arriba con
  ómnibus o supermercado, abajo en esperando, tope de 20 min; `nmcli` en un hilo para no frenar el
  BLE); `POST /audio` acepta base64 porque `fetch` de React Native no manda bytes.

- **App**: `DispositivoProvider` compartido por Inicio y Dispositivo. Conecta por BLE al arrancar y
  reconecta con espera creciente (3 s → 30 s); se une al WiFi de la placa con `react-native-wifi-reborn`
  (plugin de Expo, entitlements de HotspotConfiguration) cuando ella enciende el AP y sale cuando lo
  apaga; espera a que `/salud` responda antes de declarar "red lista"; sincroniza el modo por BLE en
  los dos sentidos. En Inicio, **«Leer con el dispositivo»** reemplaza al botón de la cámara cuando la
  placa está lista: la foto la saca la placa, viaja por HTTP y entra al mismo pipeline de nube; la
  cámara del teléfono queda como botón secundario. El MP3 de la lectura vuelve a la placa.

- **El disparador hoy es el botón de la app**, como con los modos: hace el papel del botón físico que
  la placa no tiene. Cuando exista, el click iniciará el mismo camino desde la placa.

- Lección del linter (React Compiler): nada de `setState` sincrónico dentro de efectos ni escribir
  refs durante el render. La sincronización de red se dispara desde los manejadores de eventos
  (conexión, `estado` nuevo) y la primera conexión sale del efecto de montaje en el siguiente tick.

- Secreto `EXPO_PUBLIC_AUDIO_FILE_ENABLED=1` en el repo: sin MP3 no hay audio de vuelta que probar.
  Cuesta una llamada al TTS por lectura.

- Verificado: lint, typecheck, 199 tests; pytest 34 en la placa; desplegado en la placa real
  (`/salud` con `ip`, `puerto`, `ap`; cámara detectada). **Falta la prueba de punta a punta desde el
  iPhone** con el build de TestFlight, en curso.

## 2026-09-06 — El flujo completo funciona en la calle; el resultado se vuelve legible

- **«Funciona bárbaro»**: con el tercer build del PR #62, sin WiFi de infraestructura (el usuario de
  viaje), la app se conectó sola por BLE, la placa levantó su AP al activar supermercado, el iPhone
  se unió solo (aviso de iOS una vez), y **«Leer con el dispositivo» sacó la foto con la AI Camera,
  la mandó a la nube y la app la anunció**. Dos vueltas antes: (1) un toque durante el cambio de red
  moría a los 20 s → el evento `ap` y la escritura del modo invalidan la dirección hasta que
  `/salud` responda; (2) la app no se unía al AP → **caché de GATT de iOS** sin la característica
  `wifi` nueva; remedio: Bluetooth off/on desde Ajustes, y ahora la app lo dice por voz.

- **Pedido**: el resultado en pantalla era el texto crudo del modelo. Ahora son filas
  (Producto · Marca · Detalle, o Línea · Destino), «sin leer» para un campo nulo, texto crudo sólo en
  ómnibus o sin lectura estructurada (`features/reader/resultado.ts`, con tests). La voz ya decía la
  frase; no cambia.

- **«Sin red WiFi» en reposo no es una falla**: sin infraestructura, la placa en esperando no tiene
  red a propósito (el AP sigue al modo). El texto pasó a «red apagada; se prende al activar un modo».

- **Robustez de red en la placa, pendiente de desplegar** (no hay red común con la Mac fuera de casa):
  al apagar el AP se pide a NetworkManager conectar wlan0 a la red conocida en vez de confiar en el
  autoconnect; un vigilante reconecta si pasa más de un minuto sin red fuera del modo AP; `estado`
  publica el nombre de la conexión activa (`red`). Motivo: un ciclo de AP dejó la placa sin ninguna
  red y nadie podía ver por qué.

- macOS revocó el acceso de la terminal a `Documents` en medio de la sesión (TCC): «Operation not
  permitted» hasta en `git status`. Se restauró desde Privacidad y seguridad.
## 2026-09-07 — Batería y alimentación: qué comprar

- **Pedido**: recomendación de batería para el dispositivo, con el espacio como restricción, y la
  lista de compra para el grupo. Se escribió en `hardware/README.md` (sección *Alimentación*).

- **La restricción cambió de lugar**: con la batería en una **unidad de bolsillo** (la carcasa que se
  modela aparte separa cámara + botón en la patilla del resto) el peso deja de mandar y gana la
  capacidad. **LiPo 103450 de 2000 mAh** (50 × 34 × 10, ~36 g) como celda principal: 3–4 h de uso
  continuo. La 803040 de 1000 mAh (40 × 30 × 8) queda como alternativa compacta si el reposo real
  anda cerca de 0,5 W. Siempre con protección y JST PH 2.0, verificando polaridad.

- **Los números**, todos de terceros hasta medir: la Zero 2 W pide ~0,6 W en reposo con OS Lite y
  ~75 mA apagando HDMI y GPU; la IA del IMX500 suma ~100 mW; en detección continua un usuario gastó
  60 % de 4400 mAh en 175 min (cota alta, 2–3 W). Sin el Coral el pico baja de ~1,5 A a ~0,6 A.

- **Carga + 5 V: Waveshare UPS HAT (C)** antes que el PowerBoost 1000C. Misma huella que la Zero,
  pogo pins, 1,8 A, carga con el equipo prendido, y **INA219**: es lo que permite anunciar la
  batería por voz (`estado.bateria` hoy es `null`, y el comentario de `estado.py` ya lo esperaba).
  Exige header GPIO soldado en la Pi.

- **Lo primero que se compra es el medidor USB**: la autonomía de arriba es estimación hasta que el
  daemon real pase por él.

- **Novedad del mismo día: el equipo ya compró la Waveshare UPS HAT (C)**, con la 803040 de 1000 mAh
  que trae. La propuesta pasa a decisión en `hardware/README.md`, la skill (`references/hardware.md`)
  y `PROJECT-STATUS.md`. La 103450 de 2000 mAh queda como upgrade por el mismo header JST si la
  autonomía medida no alcanza. Con el HAT en mano: leer el INA219 desde el daemon hacia
  `estado.bateria`, medir consumo, y medir la separación de los pogo pins para la carcasa.

## 2026-09-07 (cont.) — La placa vuelve a nacer, y el botón físico entra al daemon

- **Se rompió la microSD soldando el botón.** Al soldar el pulsador al header, la tarjeta original
  se partió. Reinstalación completa desde la Mac, sin teclado ni pantalla: misma imagen exacta que la
  primera vez (`2026-06-18-raspios-trixie-arm64-lite`, checksum SHA256 verificado), `dd` a la tarjeta,
  y cloud-init en `bootfs` (`user-data`, `network-config`, `meta-data`) con usuario `virovision`,
  clave SSH de la Mac, `sudo` sin contraseña, hostname `virovision.local` y el WiFi de casa.
  **Todo lo que había en la placa sale del repo**: no se perdió nada de trabajo, y esa es exactamente
  la propiedad que justifica tener el firmware versionado y un `setup.sh` idempotente.

- **Cómo saber si una placa arrancó sin poder entrar**: la partición ext4 pasó de los 2,4 GB de la
  imagen a 124,5 GB, y el `cmdline.txt` apareció reescrito con `cfg80211.ieee80211_regdom=UY` (que lo
  puso un `runcmd` propio). Las dos cosas las hace el propio Linux al bootear. Sirvió para descartar
  que la soldadura hubiera matado la placa, que era el miedo real.

- **El acceso quedó pendiente y el diagnóstico dio tres lecciones.** (1) La Zero 2 W es **sólo
  2,4 GHz**: un hotspot de iPhone no le sirve sin *Maximizar compatibilidad*. (2) `network-config` de
  cloud-init se lee **sólo en el primer arranque**; para reaplicarlo hay que cambiar el `instance_id`
  de `meta-data`. (3) El truco de **renombrar el hotspot con el SSID y la clave de casa** hace que la
  placa se conecte sin tocarle la configuración — un cliente WiFi sólo mira SSID + clave. Quedó
  además habilitado el **USB gadget** (`dtoverlay=dwc2` + `modules-load=dwc2,g_ether`, IP fija
  10.55.0.1 por un perfil de NetworkManager): acceso a la placa sin depender de ninguna red. Falta un
  cable micro-USB **de datos** — el que había era de sólo carga, y eso costó una hora.

- **Botón físico implementado** (ADR 0007, era el punto 1 de *qué falta* del README de la placa):
  `virovision/boton.py` con `DetectorDeClicks` —puro, sin GPIO ni reloj, con el temporizador
  inyectado— y `Boton`, que lo conecta a gpiozero. Los callbacks de gpiozero corren en su propio
  hilo, así que entran al loop con `call_soon_threadsafe`: sin eso dos gestos seguidos se pisan el
  contador de clicks. **Cableado: GPIO 5 (pin 29) y GND (pin 30)**, pull-up interno, y con un tact
  switch de 4 patas hay que tomar **dos en diagonal** (las de una misma cara vienen en corto).
  Decisiones que valen: un click largo **no** cuenta además como click al soltar (si no, salir de un
  modo metería al usuario en otro en el mismo gesto), y el largo se actúa **al cumplirse el umbral**,
  no al soltar, porque el anuncio de audio tiene que llegar cuando el gesto se cumple. El botón es
  **opcional**: sin gpiozero o sin permisos el daemon arranca igual y los modos siguen entrando por
  BLE. En `nucleo.py`, `desde_boton`/`boton_largo` reusan el mismo `_anunciar_modo` que el comando
  BLE, así que la app no distingue quién cambió el modo y los dos caminos no se desincronizan.

- Verificado: `pytest` en `hardware/raspi` (46, 7 nuevos de botón, 1 skip). **Sin probar contra la
  placa todavía**: los tres tiempos (`REBOTE_S` 50 ms, `UMBRAL_LARGO_S` 0,8 s,
  `VENTANA_DOBLE_CLICK_S` 0,4 s) son una primera estimación y hay que calibrarlos con el usuario, con
  los ojos cerrados, que es como se usa.

## 2026-09-07 — El camino de ómnibus sale del stand by: el repo de Magui anda, y el detector va al sensor

- **Contexto.** Magalí tenía el pipeline de ómnibus en su repo
  ([bus-banner-recognizer](https://github.com/MagaliDellapiazza02/bus-banner-recognizer): YOLO11n COCO
  para `bus` + YOLO11n fine-tuneado con 140 fotos de Roboflow para `bus_sign` + PaddleOCR) y reportaba
  que "tardaba" por procesar el video entero. Arnaldo Castro presta un servidor con **Tesla V100**.
  Decisión de la sesión: **prescindir del Coral**. La cámara real es la AI Camera (IMX500): el detector
  corre en el sensor y la Pi Zero 2 W sólo recorta y lee. Clonado en `repositorios/bus-banner-recognizer`,
  rama `feat/bus-banner-pipeline`, **con push y sin PR** hasta que Magalí lo revise.

- **Diagnóstico**: el repo no "andaba lento", no andaba. Cargaba los 1338 frames en RAM (2,4 GB) y
  corría dos YOLO por frame; `results.names` sobre una lista (`AttributeError`); filtraba la clase
  `destination_sign` cuando el modelo se llama `bus_sign` (nunca matcheaba); `NameError` en el dibujo;
  **el OCR nunca se llamaba**; la API key de Roboflow quedó hardcodeada en el notebook (22 MB de outputs)
  → **hay que rotarla**, ya está en la historia.

- **Lo construido** (paquete `bus_banner`, pipeline de **foto**, no de video): detector → ómnibus más
  grande → banner = cartel ancho más alto de su mitad superior → recorte con 12 % de margen → **OCR sólo
  sobre el recorte** (RapidOCR, PP-OCRv4 mobile en onnxruntime, sin detección de texto; reintento con
  detección si el parseo sale incompleto) → `{numero, destino, crudo, confianza}` con el mismo criterio
  que `adivinarLectura` de la app, corregido contra un **catálogo de 503 pares línea/destino** de los datos
  abiertos de STM + destinos observados. `Resultado.a_evento()` da el JSON ≤ 180 bytes de la
  característica `evento` (`{t:'resultado', numero, nombre, ms}`). 29 tests (geometría, parseo, evento,
  smoke con pesos). CLI `bus-banner foto|frame|video|evaluar`. Scripts para la V100: pseudo-etiquetar
  `bus` con YOLO11x (dataset de **dos clases**, porque en el IMX500 corre una sola red), entrenar
  (`fliplr=0`, `hsv_h=0.01`, yolo11n a 640) y exportar `format="imx"` (Linux x86, Python ≤ 3.11, Java 17).

- **Medido** (Mac M4 Pro, CPU; 117 imágenes: un frame cada 30 de los tres videos + 14 de test de Roboflow,
  `datos/eval/gt.csv`): RapidOCR **numero 0,875**, destino 0,732, OCR p50 81 ms; PaddleOCR 0,896 / 0,768,
  p50 118 ms pero sin wheel para la Pi. CLAHE empeora; detección de texto siempre no mejora. El OCR solo
  (lo que corre en la placa): 140 MB de RSS y ~5-150 ms en la Mac. Modo video en streaming: 90 frames en
  8 s. **Ojo**: los videos son tres ómnibus y las fotos de Roboflow son fotos web; el set que vale son fotos
  del dispositivo.

- **Qué cambia en las decisiones** (enmienda a ADR 0006, y toca 0003 y las referencias): el detector del
  banner **sí se fine-tunea** ("nada se entrena" queda para el OCR, que se evalúa y sólo se entrena si las
  métricas lo exigen); el acelerador del camino de ómnibus es el **IMX500**, no el Coral; con eso el USB de
  la Zero 2 W queda libre y el Spike 4 (libedgetpu en Bookworm) deja de existir.

- **Corrección de Juan Lucas, y es la definición del modo: el modo ómnibus vigila, no saca una foto.**
  El usuario no ve venir el ómnibus; al activar el modo la cámara queda abierta y el detector corre en
  cada frame (en el sensor, gratis para la Pi). Se agregó la capa `tracking.py`: identidad de ómnibus
  por solapamiento entre frames, confirmación (0,3 s), "se acerca" por crecimiento de la caja, lectura
  sólo del ómnibus principal cuando el banner tiene ≥ 22 px, voto entre lecturas, **un anuncio de
  presencia y uno de línea por ómnibus** (una pista perdida un instante no se re-anuncia). Simulado sobre
  los videos con `bus-banner watch`: la línea llega 0,1-0,3 s después del aviso de presencia de día y
  cerca; de noche insiste 10 lecturas. `scripts/watch_imx500.py` es la prueba de campo en la Pi
  (picamera2 + IMX500 + `Watcher`, anuncios `.wav` pregrabados, guarda el frame de cada lectura para
  armar el dataset real). Fork en `juanlu-a/bus-banner-recognizer` para instalar en la placa con `pip
  install git+…`. Esto no contradice el "nunca siempre prendido" de ADR 0007: el reconocimiento sigue
  atado a un modo explícito; dentro del modo ómnibus, vigilar **es** la función.

## 2026-09-08 — La app deja de ser su propia consola

Cuatro pedidos, un mismo hilo: la app llevaba encima el andamio con el que se construyó, y con la
placa andando y los logs en Supabase el andamio ya no sostiene nada.

- **Fuera la información técnica de las pantallas.** Era el pendiente que quedó anotado el 2026-09-07
  al desplegar la tabla `eventos` y la función `telemetria`. De Inicio se van el texto crudo del OCR,
  el modelo que respondió, el tiempo y la ruta del `.mp3`, y también la **vista previa de la foto de
  la placa** con sus bytes y milisegundos. De Dispositivo se va el volcado de telemetría ("lo que
  informa el dispositivo": modo, AP, wifi, ip, cámara, temp) y, de la tarjeta del dispositivo, la
  dirección en la red y la versión de firmware. Queda lo que el usuario usa o necesita saber: estado
  de la conexión, nombre, batería, estado de la red y los avisos cuando algo falla. Un
  `192.168.4.1:8080` no le dice nada a quien no ve la pantalla, y era una pantalla de diagnóstico
  incrustada en la interfaz. **Ojo: la app todavía no escribe en `eventos`** — eso sigue pendiente,
  así que por unos días el diagnóstico no está ni en la pantalla ni en la nube.
- **Una sola fuente de imagen: la placa.** Se van los botones de la cámara del teléfono y de la
  fototeca, `capturarFoto`, `prepararParaLaNube`, `calcularRedimension` y sus tests, y del binario
  `expo-image-picker` con `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription` y
  `android.permission.CAMERA`. El reescalado a 1024 px no se reemplazó: la placa ya entrega el JPEG a
  1024 px y calidad 70, y el techo real lo fija ella (`camara.py`), no el teléfono. Sin dispositivo
  con red, **Leer con el dispositivo** queda deshabilitado y el hint dice qué falta — un control
  apagado sin explicación es exactamente el defecto que la accesibilidad de esta base no tolera.
- **Fuera los botones de medición.** «Medir transferencia» y «Medir por WiFi» eran el spike del
  ADR 0003, que ya está decidido y con el número guardado en `docs/mediciones/`. Con ellos se van
  `features/device/medicion.ts`, `services/ble/transferencia.ts` (reensamblado por chunks) y
  `medirDescargaHttp`. Del módulo viejo sobrevive el **base64**, que lo usa cada característica del
  GATT: se mudó a `services/ble/base64.ts` con su test. `useDeviceConnection` quedó siendo un alias
  del provider y se borró; Dispositivo consume `useDispositivo()` directo.
- **Sin barra de desplazamiento vertical.** `showsVerticalScrollIndicator={false}` en `Screen`:
  aparecía sobre el borde de las tarjetas y en un teléfono la posición ya la da el gesto.

**Lo que esto cuesta, dicho de frente.** La fototeca era el insumo del **dataset de evaluación** —la
misma foto contra varios modelos, para que la comparación midiera modelos y no fotos (pasos 8-9 de
`qa-modo-supermercado.md`). Esa corrida ya no se puede hacer desde la app; queda anotado en el ADR
0006, en la QA y acá abajo. La alternativa cuando toque medir precisión es correrla fuera de la app
contra el proxy, o reponer una entrada de prueba detrás de una bandera como
`EXPO_PUBLIC_SIMULATE_DEVICE` — nunca un segundo botón para el usuario.

**Lo que NO se tocó**: la placa sigue publicando la característica `transferencia` y el comando
`medir`; sacarlos del firmware es un PR del pilar de hardware. `features/device/gatt.ts` los deja
documentados con una nota que dice que la app ya no los usa, para que nadie los vuelva a cablear
creyendo que son el camino de la foto.

Verificación: lint (una advertencia preexistente en `DispositivoProvider`), typecheck, **181 tests
en 19 suites** y `expo export` de iOS, todo verde.

## 2026-09-09 — La app empieza a contar qué le pasa

La otra mitad del PR anterior. El 08/09 la información técnica salió de las pantallas y quedó un
hueco: el diagnóstico no estaba ni en la pantalla ni en la nube. Esto lo cierra.

**Primero hubo que averiguar el contrato, y eso fue la lección.** La función `telemetria` estaba
desplegada desde el 07/09 pero **escrita en el dashboard y no versionada**: sondeándola por HTTP se
sabía que aceptaba `{telefono, sesion, eventos}`, pero cualquier evento contestaba `{"guardados":0}`
sin decir por qué. Hubo que actualizar el CLI de Supabase y bajarla con Docker
(`supabase functions download telemetria`) para descubrir que **cada evento necesita `tipo` y
`momento`**, y que sin ellos se descarta con status 200. Una app que arma mal el cuerpo se ve
idéntica a una que anda. La función quedó versionada en `supabase/functions/telemetria/` con los
tipos puestos y la lógica intacta; **falta hacer lo mismo con el `create table` de `eventos`**, que
sigue viviendo sólo en el dashboard.

**El cliente**: `app/src/services/telemetria/`. Tres reglas que no son estilo sino requisito de
ADR 0001 — `registrar()` es sincrónico y no devuelve promesa, nada de ahí lanza jamás, y el envío es
best-effort. La tercera importa más de lo que parece: unido al AP de la placa hay WiFi **sin
internet** (ADR 0003), así que durante una sesión de uso real los envíos fallan y los lotes se
acumulan. La cola tiene tope de 500 y **tira lo más viejo**, porque cuando alguien reporta una falla
lo que se mira son los últimos segundos, no el arranque; lo descartado se cuenta y viaja después como
`app.error` con `eventosPerdidos`, para que un hueco no se lea como "eso no pasó".

**Qué se registra**: arranque y paso a segundo plano, el enlace BLE entero (búsqueda con su tiempo,
conexión con el estado en que apareció la placa, fallos POR TIPO de error, pérdidas, reintentos), la
red con la placa (cuánto tarda en responder — el 06/09 no llegaba nunca a "lista" y no había forma de
saber dónde se colgaba), lo que la placa informa de sí misma, los cambios de modo con su origen
(app o botón físico), y la lectura de punta a punta: `foto.ok` con bytes y ms **separados** del total,
que es lo que distingue "la red está lenta" de "el modelo está lento"; el crudo del OCR, que
distingue "el cartel no se leyó" de "se leyó y `adivinarLectura` eligió mal"; y el modelo **pedido**
junto al que **respondió**, que si no coinciden significa que el selector no está mandando.

**Y el manejador global de errores de React Native**, que es el evento más útil que esta tabla puede
tener y justo el que ningún `try` de la app registra. Se encadena al anterior para no robarle la
pantalla roja a nadie en desarrollo.

**La frontera de ADR 0001 se extendió al linter**: `@/services/telemetria` queda prohibido desde
`features/audio/` y `features/recognition/`, como ya lo estaban `services/vision` y `services/cloud`.
La telemetría es red, y el anuncio tiene que sonar sin internet. Se verificó que el linter lo frena
de verdad, no que la regla esté escrita.

Verificación: lint (la advertencia preexistente de `DispositivoProvider` sigue ahí), typecheck,
**197 tests en 21 suites** y `expo export` de iOS.

**Nota operativa**: quedó una fila de sonda (`tipo = 'sonda.contrato'`, `telefono = 'sonda-claude'`)
en `eventos`, de cuando se verificó el contrato. Borrable.

## 2026-09-09 (cont.) — El esquema versionado, y una rama huérfana que ya lo tenía todo

Con la contraseña de la base se pudo cerrar el pendiente del esquema. Y al abrir la tabla apareció
algo que conviene dejar escrito, porque es la segunda vez que muerde.

**Ya existía `feat/telemetria-supabase`** (commit 028c045, 2026-09-07): una rama **sin PR y sin
mergear** que ya hacía las dos cosas de los PRs #68 y #69 — sacaba lo técnico de las pantallas y
mandaba eventos a `eventos`— y que además traía la migración de la tabla. Se le hizo un build manual
a TestFlight el 07/09 (por eso la tabla tenía 28 filas antes de que nada de esto se mergeara) y ahí
quedó. Es exactamente la falla que las convenciones ya documentaban con `feat/lector-en-inicio` y
`docs/decisiones-equipo-2026-08`, y el chequeo que la habría evitado es de una línea:
**`git branch -r` antes de empezar, no sólo `git branch --show-current`**. Buscar en `staging` no
alcanza: lo que está en una rama sin mergear no aparece.

Qué se hizo con eso: la **migración se tomó de esa rama**, con su fecha original
(`20260907190000_eventos.sql`), y se verificó contra la base real con `supabase db dump` — coincide
campo por campo e índice por índice. El cliente que queda es el de `staging`, que es un superconjunto
(manejador global de errores, más eventos de BLE y red, deduplicación de `placa.estado`, reintentos
con tope, 17 tests). Dos cosas de la rama vieja que valían y **se rescataron** en el mismo PR:

- **La URL de telemetría se deriva de la del proxy** cuando no hay variable propia. No es comodidad:
  sin eso, un build con el proxy configurado pero sin el secret nuevo sale sin ninguna telemetría y
  nadie se entera hasta que hace falta diagnosticar algo. Al testear la función rescatada apareció un
  borde suyo: `https://vision` también «termina en /vision» por la doble barra del esquema, y
  derivaba `https:/telemetria`. Se saca el esquema antes de comparar.
- **Un evento por cada llamada al TTS de nube** (`audio.sintesis`), separado del envío al parlante
  (`audio.envio`): fallan y tardan por motivos distintos, y juntos se ven como un solo «tardó».

**Había dos vocabularios de `tipo` en la tabla**: las 28 filas del build viejo en `snake_case`
(`app_abierta`, `ble_conectado`, `wifi_lista`) y las nuevas con puntos (`app.inicio`, `ble.conectado`,
`wifi.listo`). Una consulta que filtrara por `tipo` sin contemplar las dos formas habría mostrado de
menos **sin avisar**, así que se decidió tabla limpia: las 28 filas viejas se borraron y la tabla
quedó en cero. La rama `feat/telemetria-supabase` se borró del remoto el mismo día, una vez
confirmado con `git diff origin/staging` que no le quedaba nada propio — lo único que tenía y
`staging` no era el estado viejo de la app, que el PR #68 sacó a propósito.

**Un defecto propio, encontrado al mirar el esquema**: el cliente devolvía a la cola cualquier lote
fallido **sin tope**. Como siempre se sube lo más viejo primero, un lote que el servidor no puede
aceptar habría tapado toda la telemetría posterior hasta que el tope de la cola lo desalojara — un
solo evento malo apagando el diagnóstico entero. Ahora se reintenta tres veces y se da por perdido,
contado. Tiene test.

Lo que **no** resultó ser un defecto: el `check` de la tabla mide bytes del jsonb comprimido (≤ 8192)
y el corte de la función mide caracteres de JSON (≤ 8000). Parecían un desajuste explotable; se probó
con 7900 caracteres incompresibles y entró sin problema. Queda anotado en `docs/supabase.md` como
margen, no como riesgo.

Limpieza: se borraron las filas de sonda (`sonda-claude`, `sonda-limite`, `prueba`) de `eventos`.

## 2026-09-09 (cont. 2) — El código entero pasa a inglés, fronteras incluidas (ADR 0009)

La regla vieja era mixta —identificadores en inglés, comentarios y cadenas en español— y **la
frontera nunca quedó donde decía**. Había empezado en los identificadores y para hoy estaba en los
nombres de archivo (`reconocerProducto.ts`, `nucleo.py`), en los métodos (`escribirModo`), en los
campos (`direccion.puerto`), en los tipos de evento (`lectura.fallo`) y en los flags del daemon
(`--sin-camara`). No había una línea: había una pendiente, y ya se había deslizado dos veces.

Se decidió y se ejecutó el pase completo (**[ADR 0009](architecture/adr/0009-idioma-del-codigo.md)**),
con el criterio que sí se puede sostener: **¿lo lee una persona o lo lee una máquina?** Lo que lee
una persona sigue en español —los *valores* de `i18n/es.ts` (las claves son inglesas), el prompt de
supermercado porque su respuesta se lee en voz alta, las etiquetas del selector, y **toda la
documentación**, ADRs y skill incluidos—. Todo el resto, inglés.

**Las fronteras también**, que era la decisión cara y la que se tomó a conciencia:

- **Protocolo BLE**: `{"cmd":"measure"|"photo"|"mode"|"status"|"ap"}`, eventos
  `{"t":"start"|"end"|"mode"|"ap"|"error"}`, `device_ms` en vez de `ms_placa`; el payload de `status`
  con `battery`/`camera`/`port`/`network` y las credenciales con `password`.
- **HTTP de la placa**: `/salud` → `/health`, `/medir/<n>` → `/measure/<n>`, `/fotos/ultima` →
  `/photos/latest`.
- **Flags del daemon**: `--sin-camara`/`--sin-ap`/`--sin-boton`/`--nombre`/`--puerto`/`--gpio-boton`
  → `--no-camera`/`--no-ap`/`--no-button`/`--name`/`--port`/`--button-gpio`.
- **Supabase**: tabla `eventos` → `events`, columnas `creado_en`/`momento`/`telefono`/`sesion`/
  `tipo`/`detalle` → `created_at`/`occurred_at`/`phone`/`session`/`type`/`detail`, función
  `telemetria` → `telemetry`, y el vocabulario de eventos (`app.inicio` → `app.start`, y los otros 24).

Por eso fue **un solo PR y no tres**: las dos puntas del protocolo tienen que moverse juntas, y una
migración por partes deja ventanas donde la app y la placa hablan distinto. Lo mismo con el esquema.

**La migración renombra, no recrea** (`20260909120000_rename_eventos_to_events.sql`): las filas de
las primeras sesiones de campo se quedan donde están — son la única evidencia que hay de esas
salidas, y perderlas por prolijidad habría sido pagar caro. La migración original (`20260907190000`)
**no se toca**: ya está aplicada, y un log de migraciones se agrega, no se edita. Los `type`
históricos se traducen en la misma migración: la unión es cerrada y el mapeo es uno a uno, así que
una consulta no queda arrastrando `type in ('reading.ok','lectura.ok')` para siempre.

Lo que **no** se tocó, a propósito: los 71 commits anteriores (reescribir la historia por cosmética
no vale la pena) y las entradas viejas de este log, que cuentan lo que pasó cuando pasó — los nombres
que citan eran los nombres de entonces, y esta entrada es la que los conecta con los de ahora.

Verificación: `npm run lint`, `npm run typecheck` y **205 tests** del lado de la app; **46 tests**
de la placa (1 skip, el de BlueZ que sólo corre ahí). El linter de la regla de frontera de ADR 0001
se actualizó para seguir al módulo renombrado — sin eso habría pasado a aprobar en silencio lo que
existe para prohibir, que es la peor forma de tener un linter.

**Dos cosas que hay que hacer a mano al mergear**, y en este orden:

1. **La base y las funciones antes que el build.** Aplicar la migración, desplegar `telemetry` y
   `vision`, y recién después dejar salir el build. Una app con el vocabulario nuevo contra la
   función vieja no guarda nada y contesta `200` — el modo de falla que este contrato siempre tuvo.
2. **La microSD.** El flag renombrado la deja en una trampa. *(Hecho el 2026-09-10 — ver la entrada
   de ese día; además apareció un segundo `--sin-ap` en `instalar-daemon.sh` que esta nota no
   contemplaba. Corregido el mismo día: la primera
   versión de esta nota decía "editar el drop-in `10-sin-ap.conf`", y ese archivo **no existe** en la
   tarjeta — se lo escribe y se lo borra un script de arranque, así que un `sed` contra él no habría
   hecho nada y habría dado la falsa sensación de estar arreglado.)*

   El mecanismo real, que hasta hoy no estaba escrito en ningún lado: en la partición FAT de arranque
   hay un `virovision-modo-red.service` que corre `/boot/firmware/modo-red.sh` antes que el daemon.
   Ese script **mira si existe `/boot/firmware/SIN-AP`**: si existe, escribe el drop-in
   `10-sin-ap.conf` con el flag de desarrollo; si no existe, lo borra y la placa levanta su AP. Hoy
   la tarjeta está **sin** `SIN-AP`, o sea en modo producto y sin drop-in.

   El problema es que `modo-red.sh` tiene `--sin-ap` **hardcodeado**. En cuanto alguien cree el
   archivo `SIN-AP` con el daemon nuevo instalado, systemd falla con `unrecognized arguments`. Como
   está en FAT, se arregla desde cualquier computadora con la tarjeta puesta, sin entrar a la placa:

       sed -i 's/--sin-ap/--no-ap/' /Volumes/bootfs/modo-red.sh

## 2026-09-09 (cont.) — El botón probado en la mano: un gesto nombra un modo, no un paso

- **La máquina de ADR 0007 no se sostuvo en la primera prueba real.** Con el botón soldado y
  funcionando, los clicks sólo valían desde *esperando*: dentro de un modo el click corto quedaba
  reservado "para disparar una lectura" y cambiar de ómnibus a supermercado exigía un click largo en
  el medio. En la mano eso no se lee como "falta un gesto", se lee como **el botón está roto**.
  Ahora **1 click es siempre ómnibus y 2 clicks siempre supermercado**, desde cualquier estado;
  entrar a un modo desactiva el anterior. El click largo sigue siendo la salida.

- **La decisión viajó con el código, no detrás.** El test de la app dice explícitamente que ante
  desacuerdo manda el diagrama canónico, así que el mismo PR mueve las cinco superficies:
  `docs/architecture/README.md` (el diagrama), ADR 0007 (sección de actualización), `modes.py`,
  `modes.ts` y los dos tests. El test de la app que afirmaba lo contrario —*"does not allow jumping
  from one mode to the other"*— quedó **invertido y no borrado**, porque la tentación ahora corre
  al revés: quien reponga la guarda va a traer de vuelta en silencio el botón que se sentía roto.

- **Los dos modos son de naturaleza distinta y ahora está escrito.** Ómnibus es **continuo**: deja
  la cámara en vigilancia y anuncia cada ómnibus que aparece. Supermercado es **puntual**: al
  activarse saca una foto y la procesa, porque el usuario está parado frente a la góndola apuntando
  a un producto. Por eso el disparo automático de lectura al entrar existe **sólo** en supermercado,
  y en `useReader` se dispara mirando el modo y no el gesto: así vale igual si el modo vino del
  botón físico o de la app, que es todo el punto de tener una sola máquina.

- **Se fue el bloque "Red con el dispositivo"** de la pantalla de conexión: era consola del
  dispositivo, y la app dejó de ser su propia consola (PR #68). Lo que **queda** es el motivo cuando
  algo falla (`wifiDetail` y `lastNotice`, unificados) — para quien no ve la pantalla, ése es el
  único texto que explica por qué el botón no hizo nada. Cinco cadenas quedaron huérfanas en
  `es.ts` y se borraron.

- **Queda abierto** cómo pedir una **segunda** lectura de supermercado sin salir del modo: hoy son
  dos gestos (click largo y otra vez dos clicks). Que repetir los dos clicks saque otra foto exige
  que el dispositivo avise cada *gesto* y no sólo cada *cambio de modo* —porque el modo no cambia—,
  o sea superficie nueva en el protocolo BLE. Se decide con el usuario antes de agregarla.

- Verificado: `pytest` en `hardware/raspi` (48, 1 skip) y `npm run lint && typecheck && test` en
  `app/` (206). **Sin probar contra la placa**: el daemon instalado sigue siendo el pre-ADR-0009 y
  habla el protocolo viejo.

## 2026-09-10 — El daemon nuevo en la placa: tres trampas y un desfasaje que se cerró

Con ADR 0009 mergeado, la app de TestFlight hablaba el protocolo nuevo contra una placa que corría el
daemon viejo en español: el BLE conectaba y la foto no llegaba nunca. Este es el día en que las dos
puntas volvieron a hablar el mismo idioma, y el flujo completo quedó andando.

**Cómo se llegó a la placa, después de dos intentos malos.** No por el AP. Unir el Mac a
`ViroVision` lo deja sin internet —el AP no anuncia gateway ni DNS a propósito, ADR 0003— y con una
sola interfaz de red eso **corta la sesión del agente a la mitad**; encima macOS se vuelve solo a la
red conocida cuando detecta que la nueva no tiene salida, así que la conexión ni siquiera se sostiene.
Lo que funcionó fue **pasar la placa a modo desarrollo desde la tarjeta**: crear
`/Volumes/bootfs/SIN-AP` desde el Mac, arrancar, y la placa se une sola a la WiFi de casa. Quedó en
`192.168.1.14`, alcanzable por SSH sin tocarle el WiFi a nadie.

Detalle de orden que evitó un problema: **no se corrigió el flag `--sin-ap` en ese momento**. El
daemon instalado todavía era el viejo, que sólo entiende ese nombre; arreglarlo antes de instalar el
nuevo habría dejado a systemd sin poder arrancar nada en el arranque siguiente.

**Cómo se instaló.** Bajando `staging` **directo desde GitHub en la propia placa**
(`codeload.github.com/juanlu-a/viro_vision/tar.gz/refs/heads/staging`) en lugar de copiar la working
copy del Mac. Empezó como necesidad —el sandbox del agente había dejado de leer el repo— y resultó
mejor de todos modos: lo instalado es exactamente lo mergeado, no lo que hubiera quedado dando vueltas
en un directorio local. Respaldo del anterior en `~/virovision/virovision.old-20260910-141514`. No
hizo falta `setup.sh` ni `apt`: el refactor no agregó dependencias (`requirements.txt` sigue siendo
sólo `bluez-peripheral==0.1.7`), así que alcanzó con reemplazar el paquete Python sobre el `.venv` ya
armado — y de paso se esquivó la trampa del reloj sin RTC, que hace fallar `apt` con *"not live
until"* cuando NTP todavía no sincronizó.

**Trampa 1: el flag viejo estaba en DOS archivos, no en uno.** Además de `modo-red.sh`,
**`instalar-daemon.sh` también escribe el drop-in** con `--sin-ap` hardcodeado. Se descubrió sólo
porque el primer arranque del daemon nuevo falló con `unrecognized arguments: --sin-ap` y hubo que ir
a buscar quién lo había escrito. La lección: cuando se renombra un flag, buscarlo en **todo** `bootfs`
(`grep -ro -- '--[a-z-]*' /Volumes/bootfs/*.sh`), no en el archivo obvio. Queda una mención en
`firstrun.sh`, pero es un comentario que narra lo que pasaba antes, y ese script ya está desenganchado
del `cmdline.txt`.

**Trampa 2: el `.tgz` de `bootfs` tiene que llevar `raspi/` entero.** `instalar-daemon.sh` hace
`tar xzf` y después `mv /home/virovision/raspi /home/virovision/virovision`, así que necesita
`raspi/setup.sh`, `raspi/requirements.txt`, `raspi/virovision.service` y `raspi/virovision/`. El
primer intento se armó sólo con el paquete Python y quedó **incompleto** (21 KB contra 37 KB); se
detectó verificando los cuatro archivos uno por uno antes de darlo por bueno. Sin ese chequeo, un
reflasheo futuro habría instalado un daemon a medias y el síntoma habría aparecido meses después, sin
nada que lo conectara con este día.

**Trampa 3: la sentinela está en ext4.** `instalar-daemon.sh` corre detrás de
`ConditionPathExists=!/var/lib/virovision-instalado`, y ese archivo **no se puede borrar desde macOS
con la tarjeta puesta**: `bootfs` es FAT, el resto no. O sea que "meto la tarjeta en la Mac y
reinstalo" no es un camino. Reemplazar el `.tgz` tampoco alcanza por sí solo.

**Verificación, con la placa todavía en la red de casa y antes de devolverla a modo producto:**

| chequeo | resultado |
|---|---|
| `GET /health` | payload nuevo: `battery`, `camera`, `port`, `network` |
| `GET /salud` | 404 — el endpoint viejo ya no existe |
| `GET /photos/latest` | 200 · 40 544 bytes · 0,14 s · JPEG 1024x766 del IMX500 |
| log de arranque | cámara lista, HTTP en 8080, botón en GPIO 5, anunciando por BLE |

Después se borró `SIN-AP`, se reinició, y la placa volvió a modo producto con su AP arriba.

**El cierre, que costó más que el despliegue.** Con todo desplegado, la app seguía diciendo
«conectado por Bluetooth, red apagada». La placa se descartó **con evidencia, no por descarte**: desde
el celular unido al AP, `/health` devolvía `"ip":"10.42.0.1","port":8080,"ap":true` y
`/photos/latest` devolvía la foto. O sea que publicaba bien su dirección y el HTTP andaba; lo que
fallaba era que la app no llegaba a usarla. Por el código, «red apagada» sale sólo si el estado
interno del wifi quedó en `off`, y a eso se llega por dos caminos: que `syncNetwork` haya recibido
`target === null`, o que nunca haya corrido y el estado se haya quedado en su valor inicial. Como el
`status` de la placa era correcto, el segundo era el sospechoso.

Se destrabó del lado del teléfono, haciendo **tres cosas juntas**: forzar el cierre de la app,
**olvidar la red WiFi `ViroVision`** y **olvidar el dispositivo en Ajustes → Bluetooth**. Después de
eso, el flujo completo funcionó.

**No quedó aislado cuál de las tres fue**, y se anota así a propósito: decir cuál sin haberlo medido
sería inventar justo la parte que alguien va a usar dentro de seis meses. Lo que sí se puede afirmar:
el conjunto incluye **el remedio que esta base ya tenía documentado** para el caso —olvidar el
dispositivo en Bluetooth, que es lo que fuerza a iOS a soltar la caché de GATT— y el escenario era el
exacto que lo dispara: se había reemplazado el daemon entero y reiniciado el servicio con la app
conectada.

**Lo que este episodio deja como deuda de la app, y es lo que de verdad hay que arreglar:** el
usuario tuvo que hacer un ritual de tres pasos que la app nunca le pidió. La pantalla decía
«conectado por Bluetooth, red apagada» y **no ofrecía ninguna salida**: ni un reintento, ni una
explicación, ni el mensaje que la propia base ya tiene escrito para este caso
(`strings.connect.wifiNoCredentials`, que dice textualmente que hay que apagar y prender el Bluetooth
y volver a conectar). Ese mensaje hoy sólo se usa cuando faltan las credenciales del WiFi, no cuando
la lectura de `status` falla o llega vacía — que es el camino por el que se llega a `off`. Para una
app cuya interfaz es la voz, un estado sin salida es peor que un error: el usuario no tiene forma de
saber que el remedio existe.

**Y una lección de herramientas que costó una hora y no es del proyecto:** a mitad de sesión macOS
revocó por TCC el acceso a `~/Documents` a la terminal. El síntoma engaña — `ls -ld` del repo
funciona, `ls` de su contenido da `Operation not permitted`, y `git` dice *"Unable to read current
working directory"*, que parece un problema de git o de permisos de archivo. No lo es; lo delata que
`~/Desktop` siga funcionando. Bloqueó a las **dos** sesiones a la vez y de paso al CLI de Supabase,
cuyas credenciales viven dentro del repo, así que ni siquiera se pudo consultar la telemetría para
diagnosticar. Se resuelve en Ajustes del Sistema → Privacidad y seguridad → Archivos y carpetas.

## 2026-09-10 (cont.) — Dos clicks significan «leé esto», y la foto se ve en la pantalla

Probando el botón soldado apareció lo que la actualización anterior de ADR 0007 había dejado
explícitamente abierto: **el segundo doble click no hacía nada**. El modo ya era supermercado, no
había transición, y la captura se disparaba con la transición. Para leer el producto siguiente había
que salir con un click largo y volver a entrar — dos gestos para repetir uno, con el mismo síntoma
que ya habíamos arreglado un nivel más arriba: el botón se siente muerto.

**El arreglo de fondo no es un caso especial, es un cambio de modelo**: el pedido de lectura deja de
deducirse de la transición de modo y pasa a ser una **señal explícita**. Es lo que el propio ADR 0007
anticipaba que costaría (*«exige que el dispositivo avise cada gesto y no sólo cada cambio de
modo»*), así que el protocolo creció un evento: `{"t":"read","mode":N}` en la característica `event`.

Las dos alternativas más baratas se descartaron, y por qué:

- **Re-anunciar el modo.** La app ignora un `mode` que nombra el modo en el que ya está —como debe, o
  cada latido de 15 s hablaría— así que se perdería en silencio. Y si no se perdiera, diría «Modo
  supermercado activado» de nuevo: ruido para quien está leyendo tres productos seguidos, que pidió
  una foto y no un parte de estado.
- **Que la placa saque la foto sola.** Rompe ADR 0003: la app tira, la placa nunca empuja. Lo que
  viaja es la intención, no la imagen.

**Un click sigue sin pedir lectura, y es deliberado.** Ómnibus es vigilancia: ya está mirando y
anuncia lo que aparece. Si repetir el click pidiera una lectura, cada toque costaría una foto y una
llamada a la nube. Por eso la pregunta se hace **separada** de la transición en los dos lados
(`requestsReading` en la app, `ModeMachine.requests_reading` en la placa): las dos respuestas
difieren — un gesto puede nombrar un modo sin pedir lectura, y puede pedir lectura sin cambiar el
modo. Si alguna vez se colapsan en una sola, el doble click repetido vuelve a no hacer nada; hay un
test en cada lado que lo dice.

**Del lado de la app**, los dos orígenes del pedido —el botón físico y la pantalla— son contadores
que se sirven en un solo lugar, y lo que dispara es que el total **cambie**, nunca su valor: dos
pedidos idénticos seguidos tienen que ser distinguibles, porque eso es exactamente leer dos productos
seguidos. De paso desaparece una fragilidad que el código anterior tenía anotada: el efecto dependía
de `read`, cuya identidad cambia al cambiar de modelo, y llevaba una guarda para no dispararse por un
motivo ajeno al usuario. **Un pedido que llega con una lectura en curso se ignora y se registra**, no
se encola: para cuando terminara, esa foto sería de una escena que el usuario ya dejó atrás.

**Dos cosas más que entraron en el mismo PR porque estaban rotas en el mismo lugar:**

- **La pantalla contradecía a la máquina que espeja.** Los botones de modo se deshabilitaban entre sí
  y un hint decía que había que apagar el modo actual primero — pero desde el 2026-09-09 un gesto
  nombra un modo desde donde sea, y el firmware lo respetaba. La app era **más estricta que el
  dispositivo**: exactamente la divergencia que `modes.test.ts` existe para atrapar, y se coló porque
  la guarda vivía en una pantalla y no en la máquina. Es la lección que vale guardar: un invariante
  que se sostiene en una pantalla no está sostenido.
- **La lectura muestra la foto que sacó la placa**, debajo de los campos. No es diagnóstico —de eso
  se encarga la telemetría desde el 2026-09-07— sino contenido del producto: con algo de visión es lo
  único que distingue «el modelo se equivocó» de «la foto era del techo». Va *después* de los campos
  a propósito: la voz ya dijo el resultado y el lector de pantalla llega primero a lo que se puede
  leer, con `aspect-ratio` fijo para que la tarjeta no salte al cargar.

**El despliegue, esta vez sin tropiezos**, siguiendo el procedimiento que había quedado escrito:
`SIN-AP` desde la tarjeta → la placa arranca en la red de casa → instalar → verificar → borrar
`SIN-AP` y reiniciar a modo producto. Dos mejoras sobre la vez anterior: el `.tgz` de `bootfs` se
refrescó **antes** con `git archive` desde HEAD (verificando los cuatro archivos que el instalador
necesita y que no hubiera `._` de macOS), y el despliegue se hizo **desde ese `.tgz`**, así el
paquete que queda en la tarjeta quedó probado y no sólo escrito. Se verificó la lógica nueva en el
intérprete de la placa antes de arrancar el servicio (`requests_reading(2) = True`, `(1) = False`), y
después `/health` y `/photos/latest` desde el Mac. **En ningún momento hubo que unirse al AP**, que
era lo que cortaba la sesión las veces anteriores.

## 2026-09-10 (cont. 2) — El teléfono bloqueado: el arreglo, y una premisa que llevaba días siendo falsa

El usuario probó **lo que el producto realmente es**: teléfono bloqueado, doble click en el botón de
la placa. **No pasaba nada.** Al desbloquear, ni lectura ni error en Inicio. Es la premisa entera del
diseño (ADR 0003 §2: «el usuario lleva el teléfono bloqueado en el bolsillo»), así que se abrió el
spike 1 que estaba anotado desde el 2026-09-04.

**Lo primero que apareció no fue el defecto, fue un error nuestro.** El ADR y este mismo log decían
que el modo de fondo estaba apagado «hasta el spike 1», porque el plugin de ble-plx tenía
`isBackgroundEnabled: false`. Leyendo la fuente del plugin resultó que ese flag **no gatea iOS**:
`withBLE.js` aplica `withBLEBackgroundModes(modes)` de forma incondicional, y `isBackgroundEnabled`
sólo agrega un `<uses-feature bluetooth_le required>` en Android. Lo que escribe `bluetooth-central`
es `modes: ["central"]`, que estaba desde el principio; `audio` lo agrega `expo-audio` por su
default. Confirmado corriendo el prebuild y mirando el `Info.plist`, no de memoria:
`UIBackgroundModes => [audio, bluetooth-central]`. **Durante casi una semana creímos tener apagado
algo que estaba prendido**, y ese riesgo mal anotado es lo que cerró la búsqueda antes de empezarla.
Las dos frases quedaron tachadas y corregidas en el ADR.

**Qué faltaba de verdad**, tres cosas y ninguna es una clave del plist:

1. **Ninguna sesión de audio.** `expo-audio` estaba instalado, estaba como plugin, y **no lo
   importaba ni un archivo**. Sin `setAudioModeAsync` iOS deja la app en la categoría por defecto,
   que no tiene permitido sonar con la pantalla bloqueada.
2. **El botón de la placa viajaba por estado de React y lo servía una pantalla.** `onReadRequest` →
   `setReadRequest(n+1)` → contexto → `useEffect` de `useReader`, que sólo monta Inicio. Una
   interrupción de hardware no puede depender de qué pestaña está en pantalla; con la pantalla
   apagada no hay ninguna.
3. **No había forma de saber dónde moría la cadena.** Bloqueado no hay consola, y las filas de
   `events` no decían en qué estado de la app se escribieron ni se subían hasta que algo vaciaba la
   cola.

**Lo que se hizo.** Una sesión de audio explícita (`services/audio/session.ts`, con la política
aparte en `audioMode.ts` para poder afirmarla en un test sin dispositivo) con
`interruptionMode: 'mixWithOthers'`, apartándose a propósito del ejemplo de la documentación de Expo
que usa `doNotMix`: **VoiceOver es la interfaz de este usuario** y `doNotMix` y `duckOthers` lo
pisan. Un tono inaudible de −50 dBFS sostenido mientras dura la lectura, porque audio realmente
sonando es lo que mantiene vivo el proceso bajo el modo `audio` y el presupuesto de iOS al despertar
por BLE es de unos pocos segundos. Un **chirp de 120 ms al empezar**, que es feedback que no existía
—hoy el botón no suena nada durante el segundo y medio de la nube— y de paso el mejor diagnóstico
desplegable que tenemos: bloqueado, o se escucha (despertó, la sesión anda, lo que falle es el
pipeline) o no se escucha (nunca despertó). El pipeline entero salió de la pantalla a
`features/reader/readingService.ts`, un módulo sin React que `ReaderBridge` suscribe **directo al
cliente BLE**; `useReader` quedó como un `useSyncExternalStore` con la misma firma, así que Inicio no
cambió una línea. `announce()` ahora se puede esperar (`speak()` resuelve en `onDone`) — sin eso,
soltar la sesión en la línea siguiente cortaba el anuncio por la mitad. Y un tope de 12 s por lectura
con `AbortController`, con la foto bajando en 4 s en vez de 20: una lectura que se pasa del punto
donde iOS mata el proceso es una que el usuario nunca escucha **y** de la que nunca se entera.

**La instrumentación es la mitad del PR, y a propósito.** Cada fila de `events` lleva ahora
`detail.app` con el `AppState` del momento —sin eso una corrida bloqueada y una en pantalla son la
misma línea de tiempo—; hay `ble.event` con el `t` crudo apenas la radio entrega la trama, incluso
cuando el JSON no parsea, que antes se descartaba **en silencio**; y la cola se vacía también **al
volver a primer plano** y al terminar una lectura que empezó en segundo plano, porque hasta ahora eso
dependía de que un `setTimeout` de 15 s sobreviviera a la suspensión. El bloque E nuevo de
`qa-modo-supermercado.md` dice cómo leer la tabla, y el discriminador que decide si hace falta
`restoreStateIdentifier` es el `session`: si cambió entre antes y después de desbloquear, iOS no
suspendió la app, **la mató**.

Se aprovechó para sacar dos permisos que el producto no usa y que entraban por el default de
`expo-audio`: `NSMicrophoneUsageDescription` (con texto en inglés, además) y `RECORD_AUDIO` en
Android. Mismo criterio que el 2026-09-08 con la cámara y la fototeca.

**Lo que este PR NO cierra**: el spike 1 sigue abierto hasta que el bloque E pase **en el teléfono**.
Lo que se entrega es el arreglo más lo que lo hace verificable. Y queda el riesgo honesto de que
`AVSpeechSynthesizer` no respete nuestra sesión: si el chirp se escucha y la voz no, la escalera de
arreglos está escrita en el ADR y el último escalón es el `.mp3` que `services/audio/synthesis.ts` ya
sabe producir.

## 2026-09-11 — Anduvo: el spike 1 cerrado en el teléfono

Build **`202609110048`** al grupo interno de TestFlight, publicado desde la propia rama con
*Actions → TestFlight → Run workflow* (no hizo falta mergear para probar). Contra la placa real,
**el bloque E pasa**: con la pantalla bloqueada el doble click dispara la lectura y se escucha sin
tocar el teléfono; varias seguidas sin desbloquear salen todas; con VoiceOver prendido el anuncio
suena y VoiceOver no se corta; y después de un rato largo bloqueado sigue andando.

Las cuatro cosas valen por separado y conviene dejar escrito por qué:

- **Varias seguidas** descarta que iOS nos regale un único despertar y después nos suspenda para
  siempre. Era el modo de fallo más plausible después del primero.
- **VoiceOver vivo valida `mixWithOthers`**, que era la decisión más discutible del PR: la
  documentación de Expo recomienda `doNotMix` para audio en segundo plano, y nos apartamos a
  propósito porque para este usuario el lector de pantalla **es** la interfaz. De haber estado mal, el
  arreglo habría roto la app justo para quien la necesita.
- **El rato largo bloqueado responde lo de `restoreStateIdentifier`**: si iOS hubiera terminado la
  app en esa ventana, sin preservación de estado CoreBluetooth no la habría relanzado nunca y el
  botón no habría hecho nada. Anduvo ⇒ la app seguía suspendida y viva, y la preservación de estado
  **no hace falta para el caso de uso probado**. No que no haga falta: queda como el PR siguiente,
  porque el síntoma de la terminación es el peor que existe (el botón deja de responder y nada lo
  explica). El criterio de detección ya está escrito: el `session` de la telemetría cambia entre antes
  y después de desbloquear.
- Y el riesgo de `AVSpeechSynthesizer` **no se materializó**: respeta la sesión de `expo-audio`. La
  escalera de fallbacks del ADR queda escrita por si alguna vez cambia, sin código muerto en el repo.

Con esto **ADR 0003 queda demostrado de punta a punta**: BLE como plano de control es efectivamente
lo que despierta la app con el teléfono en el bolsillo, que era la hipótesis sobre la que está
construido todo el diseño del enlace y hasta hoy nadie había verificado.

## 2026-09-11 (cont.) — La placa habla: el lazo de supermercado cerrado, y dónde se escucha se elige

Dos piezas, una en cada pilar, más una tarde de hardware.

### La placa recibía el audio y nunca lo reproducía

`POST /audio` aceptaba el MP3, lo escribía en `/tmp/virovision-audio/` y llamaba a un `play` que
**`__main__.py` nunca le pasaba**. Cada lectura de supermercado llegaba al dispositivo y moría ahí,
en silencio, **con un 202 que decía que había salido bien** — la app creía haber entregado el audio y
la placa creía haberlo guardado. Es la peor forma que puede tener un bug: todas las capas reportan
éxito. Cerrado con `virovision/audio.py` (PR #82).

Tres decisiones del reproductor que conviene no deshacer: **no espera** a que termine el audio
(`Popen`, no `run`) porque quien llama es el handler HTTP que le contesta al teléfono; **una lectura
nueva interrumpe la que suena**, porque frente a la góndola se pide el producto siguiente antes de
que termine la frase y dos voces a la vez no son información para quien no ve la pantalla; y
**degrada a un log, nunca a una excepción**.

### Cómo se saca audio de una Zero 2 W: resuelto, en la placa

La Zero 2 W no tiene jack, y eso era una incógnita abierta. Resultó ser un `config.txt` de dos líneas:

```
dtoverlay=audremap,pins_12_13    # GPIO 12 = pin 32, GPIO 13 = pin 33
audio_pwm_mode=1
```

**Sin `enable_jack`, el overlay APAGA el jack.** Eso es lo que hace que la prueba valga: la Pi 3 B+
prestada *sí* tiene jack, y con el overlay queda comportándose como una Zero 2 W — mismo SoC, mismo
header, mismos pines. No es una simulación.

**Lo que se probó, en orden:** `aplay -l` lista la tarjeta → tonos de 440 Hz y 1 kHz **audibles** en
un auricular entre los pines 32 y 34 → `mpg123` instalado (el reloj estaba sincronizado, así que el
apt que fallaba por no tener RTC no molestó) → daemon nuevo desplegado → **voz real por `POST /audio`
con `{"played": true}`**, y el journal encadenando todo: audio recibido, reproducción lanzada 5 ms
después, 202 devuelto a los 6 ms. El teléfono no espera a que termine la frase.

**Dos errores propios que vale registrar.** Se probó primero con **440 Hz sobre un piezo**, que es la
peor frecuencia posible: un piezo es un capacitor y a 440 Hz presenta ~18 kΩ, así que casi no pasa
corriente y casi no suena. La pista la dio el usuario: conectado a 3,3 V fijos hacía un clic y no un
pitido — firma exacta de un piezo *pasivo*, que confirma que el elemento y los contactos andan. Y se
configuró `pins_18_19` por seguridad (por si un botón había caído en el pin 33, que el overlay
convierte en **salida**: un botón a masa ahí sería un cortocircuito contra el pad) sin avisar que eso
requería mover el cable; la tarjeta se fue a la placa con el overlay en un par de pines y el buzzer
en el otro. Se arregló por SSH, sin sacar la tarjeta.

**Lo que quedó sabido sobre el transductor:** un piezo verifica el camino pero **no sirve para voz**
—la inteligibilidad vive entre 300 Hz y 3,4 kHz y un piezo resuena arriba de los 2 kHz—; un auricular
de 16-32 Ω **sí** reproduce voz, y hoy va **sin resistencia en serie**, pidiéndole ~100 mA a un pin de
16 mA. Anda, pero hay que poner 100-330 Ω. El destino sigue siendo el **DAC I2S**.

### El ajuste «dónde se escucha»

El dispositivo final no existe, así que comparar los dos caminos exige recorrerlos los dos desde la
app. Ajustes suma un selector: la lectura de supermercado suena **en el teléfono** o **en el parlante
del dispositivo**. Razonamiento completo en la actualización del
[ADR 0003](architecture/adr/0003-enlace-placa-telefono.md); lo que importa acá son las dos cosas que
no eran evidentes.

**El envío pasó a estar DENTRO de la sesión de audio, y eso es lo que lo hace funcionar bloqueado.**
Antes era `void saveReadingAudio(...)` **después** del anuncio: una copia best-effort para hardware
que no existía. Ahora puede ser la única salida, y con la pantalla bloqueada iOS sólo deja correr a la
app mientras el keep-alive suena — un envío fuera de esa ventana lo haría un proceso ya suspendido.
El test no mira el resultado sino **el orden**: `['begin', 'earcon', 'send', 'end']`.

**El teléfono es siempre el respaldo.** Todos los caminos por los que la placa no puede sonar
terminan con el teléfono hablando, y el motivo se **registra** (`audio.fallback`) en vez de
anunciarse: decir «no pude usar la placa» antes de cada frase sería ruido, y el usuario igual recibe
lo que pidió. Las condiciones se chequean **antes** de sintetizar, porque la síntesis es una llamada
paga.

**El modo ómnibus queda afuera a propósito**: mandarlo al dispositivo exigiría TTS en la nube y
ómnibus tiene que funcionar sin internet (ADR 0001). ADR 0003 ya tenía la respuesta —anuncios
pregrabados en la SD— y no existen todavía. El ajuste lo dice en la misma pantalla donde se elige.

### Casi se duplicó trabajo, y la regla del repo lo evitó

Antes de escribir el ajuste se buscaron ramas sin mergear, como manda `convenciones.md`. Apareció
`fix/ios-background-reading`, con la sesión de audio, el keep-alive y el refactor de `useReader` a
`readingService` — justo el código que el ajuste toca. El historial la mostraba con dos commits fuera
de `staging` y parecía sin mergear; el PR #80 **estaba mergeado**, y `staging` mergea con *squash*,
así que la rama queda divergente aunque el contenido esté. El chequeo que vale es el que dice el
repo: la comparación de contenido contra `staging` (sin tres puntos) vacía = está. De paso: la rama
de audio salió de `staging` **antes** de ese merge, así que el PR #82 está uno atrás.

## 2026-09-11 (cont. 2) — Funcionó, y las dos cosas que estaban mal

Probado de punta a punta por el usuario: **el flujo de supermercado se escucha en la placa**. Con eso
aparecieron dos defectos que sólo se podían ver oyéndolo.

### Leía en inglés

La placa decía «Macarrones Adria» con acento inglés. La causa: la petición al TTS de la nube mandaba
`model`, `voice: alloy`, `input` y `response_format`, **y ninguna indicación de idioma**. `alloy`
arranca en inglés, y el modelo infiere el idioma del texto — pero el nombre de un producto con marcas
adentro no le alcanza para cambiar.

**Por qué nadie lo había notado**: en el teléfono el problema no existe, porque a `expo-speech` se le
pasa `es-UY` explícitamente (`tts.ts`). El camino de la nube no tenía equivalente, y hasta hoy nadie
había escuchado su salida — el archivo se generaba y no lo consumía nadie. Es un defecto que estuvo
ahí desde que existe `synthesis.ts` y que **sólo podía aparecer el día que el parlante de la placa
funcionara**.

Arreglado con el parámetro `instructions` de `gpt-4o-mini-tts` (acento, tono y ritmo; `tts-1` lo
ignora), en español como el prompt de supermercado (ADR 0009): lo que gobierna es **lo que una
persona escucha**. La instrucción pide español rioplatense, ritmo pausado y dicción nítida, sin
entonación publicitaria. Queda anotado que el control de acento por `instructions` se reporta
inconsistente: si el inglés vuelve, la palanca siguiente es la voz, no una instrucción más larga.

### Sonaba muy bajo

El nivel de la placa era **lo que hubiera quedado del último `amixer` a mano** — durante la sesión se
movió entre 40 % y 85 % probando, y ahí quedó. Un nivel que depende de quién corrió qué no es un
nivel.

Ahora el daemon lo fija al arrancar (`set_output_volume` en `audio.py`, flag `--volume`). **90 % y no
100 %**: el audio PWM recorta arriba, y una frase distorsionada es más difícil de entender que una
suave — que es exactamente lo contrario del objetivo. Con `amixer -M`, que mapea a volumen
*percibido*; sin `-M` el porcentaje es una posición en la escala de dB y el 40 % es casi inaudible.

## 2026-09-11 (cont. 3) — El alcance se abre a alimentos, y la placa deja de decir «null»

Dos cosas que salieron de la misma prueba con el usuario.

### El modelo es mejor de lo que suponía el alcance

**Identifica cualquier alimento, no sólo los rubros de la canasta básica** — yerba suelta incluida.
La canasta era el alcance *mientras la precisión era una incógnita*, una forma de acotar el problema
a algo medible; con el modelo andando, restringirlo en el prompt es pedirle menos de lo que hace.

**La canasta no desaparece: cambia de rol.** Sigue siendo el **dataset de evaluación** —lo que se
mide— y deja de ser el límite de lo que se contesta. Son dos cosas distintas y vale no volver a
confundirlas: un dataset acotado y reproducible es lo que hace comparables a los modelos; el alcance
del modo es lo que el usuario puede pedirle. Por eso `ml/README.md` **no** se tocó: ahí la canasta es
el dataset y sigue siendo correcta.

Actualizados el prompt, la app, `SKILL.md`, `references/ml.md`, los dos README, `PROJECT-STATUS` y el
ADR 0006 (con una actualización, no un rename). **Los documentos históricos quedaron intactos** a
propósito —`REUNIONES-TUTOR.md`, el SESSION-LOG, las entradas viejas de `pruebas-y-decisiones.md`—
porque registran lo que se dijo entonces, y reescribirlos sería falsear el registro.

### La placa decía «null»

Apuntada a algo que no es un alimento, decía «null» en voz alta. La cadena completa, que vale escribir
porque ninguno de los dos extremos era obviamente culpable:

1. el modelo contestaba el **literal `null`** (no un objeto);
2. `parseJsonRecord` lo rechazaba, correctamente — un `null` de JSON no es un registro;
3. `product` quedaba en `null`, así que `phraseProduct` caía a su **fallback de texto crudo**;
4. ese fallback existe por una buena razón (si el modelo contesta en prosa en vez de JSON, decirlo es
   mejor que callarse) pero **no distinguía prosa de basura**, y habló el `"null"`.

Arreglado por los dos lados, porque cada uno solo dejaba el agujero abierto: el prompt pide devolver
**siempre el objeto** con los tres campos en null y nunca un `null` solo; y el fallback distingue con
una regla que además cubre casos que no habíamos visto — **la prosa no parsea como JSON**. `null`,
`{}`, `[]` y un objeto sobrante parsean, y ninguno es una lectura. Eso tapa de paso el JSON válido con
forma inesperada (`{"producto": "arroz"}`), que antes se leía con nombres de campo y todo.

El mensaje pasa a **«Elemento no reconocible. Probá con una foto más de cerca.»** — «producto» quedó
angosto con el alcance nuevo, y se conserva el qué hacer porque quien no ve la pantalla no tiene otra
forma de saber que hay un remedio.

### Para probar

Bloque **G** nuevo en `qa-modo-supermercado.md`: alcance nuevo, lo no reconocible, el idioma en los
dos caminos y el volumen de la placa.

## 2026-09-13 — El botón y el enlace, medidos contra un dedo y un teléfono reales

Dos quejas de uso seguido, ninguna de ellas donde parecía. Vale la pena el detalle porque las dos
tenían una causa **determinista** y aun así se leían como «a veces anda».

### «El primer doble click siempre prende ómnibus»

No era la máquina de modos (`modes.py` estaba bien y tenía tests): era el **antirrebote**.

`bounce_time` de gpiozero no significa «ignorá el rebote después de apretar». Significa *ignorá todo
flanco que llegue dentro de esa ventana del flanco anterior aceptado*, **incluido el de soltar**. O
sea que es una **cota superior de lo corto que puede ser un click**: si el click dura menos que el
antirrebote se pierde su flanco de soltar, la pulsación siguiente ya no parece un cambio de estado, y
el doble click **colapsa en uno solo** — que es exactamente «prendió ómnibus». Los 50 ms se habían
elegido «con margen sobre los ~10 ms de rebote mecánico», leyendo el parámetro al revés.

Quedó en **15 ms**, y la ventana de doble click pasó de 0,4 s a **0,6 s**: 0,4 s es la cifra de un
mouse, y esto es un botón en la sien, sin pantalla, apretado por alguien que no lo ve. Lo paga el
click **simple**, que es el barato — cae en ómnibus, que después vigila solo.

**Las tres pasan a ser banderas** (`--debounce-ms`, `--double-click-ms`, `--long-press-ms`). No es
comodidad: «calibrar los tiempos del botón» estuvo tres días en los pendientes porque probar un valor
significaba editar `button.py` por SSH y reiniciar. Y **cada gesto se registra** — los flancos en
`debug`, la cuenta resuelta en `info`. Sin ese log, «hice doble click y prendió ómnibus» no tiene
forma de distinguirse de «el gesto se leyó bien y el modo está mal mapeado», y se arreglan en
archivos distintos.

Los tests que quedaron no prueban gpiozero (no está en la Mac): fijan los **invariantes** de los tres
números, con el porqué escrito, al estilo de `theme.test.ts`. Si alguno empieza a fallar, la pregunta
es qué cambió del botón, no qué número mover.

### «Prende supermercado pero no saca la foto; recién el tercer doble click lee»

Ésta era de la app, y **no era una carrera: era determinista**. Un doble click hace que la placa mande
dos señales —el modo por la característica `mode` y el evento `read`— y desde el PR #80 las dos llegan
por caminos de velocidad incomparable:

- `read` → `ReaderBridge` → `requestReading()`, **sincrónico**, dentro del callback de BLE;
- el modo → `onMode` → estado del provider → render → efecto → `setModeFromDevice`.

React no commitea adentro de un callback nativo, así que **la lectura ganaba siempre** y se juzgaba
contra el modo *anterior* al click. Desde *esperando* eso caía en la guarda `mode === 'idle'` de
`requestReading` y **se descartaba sin decir nada**: se anunciaba el modo, no se sacaba la foto, y
recién el doble click siguiente —con el modo ya commiteado— leía.

Lo irónico es que el arreglo ya estaba en el protocolo: el evento **siempre fue `{"t":"read","mode":N}`**
y la app tiraba el campo `mode` a la basura. Ahora lo usa: `readFromDevice(mode)` aplica el modo de la
placa **antes** de servir la lectura, en el mismo tick, en vez de correrle la carrera al commit. La
lógica salió del `.tsx` a `readingService.ts` para poder testearla — y los dos tests nuevos fallan si
se saca la línea, que es la única forma de saber que pinchan el bug y no otra cosa.

**La lección que vale para el próximo**: cuando el PR #80 sacó el pipeline de React para que el botón
funcionara con la pantalla bloqueada, creó **dos caminos con latencias de distinto orden** para
señales que describen un mismo gesto. Eso es una clase de bug, no un caso: si dos señales del mismo
evento viajan por caminos distintos, la que llega primero no puede depender del estado que trae la
otra.

### El enlace: «lleva varios intentos de pedido de enlace»

Acá había tres cosas, y la primera es la que más molesta y menos hacía falta.

**1. El emparejamiento no servía para nada.** Ninguna característica pide autenticación —ADR 0003
decidió **no cifrar** la carga—, así que la app nunca necesitó un vínculo. Pero la placa era
`Pairable` por defecto, así que se creaba uno igual; y un vínculo del que el teléfono y la placa
tienen copias que dejan de coincidir es justo la falla reportada: **cada reconexión termina en la
alerta del sistema**, a veces varias veces. Ahora arranca con `Pairable = false` (`--pairable` lo
devuelve). Costo, una sola vez por teléfono ya emparejado: *Olvidar este dispositivo*.

**2. Escanear era la peor forma de encontrar una placa conocida.** La app escaneaba **siempre**, y un
escaneo sólo ve a quien está anunciando. Hay dos situaciones cotidianas en las que la placa no lo
está, y desde el teléfono se ven idénticas: (a) el periférico **ya está conectado al sistema** —iOS lo
sostiene entre reinicios de la app, y `startDeviceScan` **nunca** reporta uno conectado, así que la
app escaneaba 15 s contra una pared y reintentaba—, y (b) la placa cree que el enlace anterior sigue
vivo y BlueZ no anuncia hasta el *supervision timeout*. El orden pasó a ser: lo que ya está conectado
al sistema → el identificador recordado (conexión directa, con timeout, sin radio de por medio) →
escanear. Y toda conexión fallida se cancela explícitamente: en iOS un pedido pendiente bloquea el
siguiente, que es cómo **un** intento malo se volvía «varios intentos».

**3. La placa no contaba nada del enlace.** Anunciaba, y todo lo demás sólo se veía desde el teléfono
— la mitad equivocada para quedarse ciego. `virovision/link.py` registra ahora qué central se conecta
y se va, qué vínculos hay guardados, y cuántas instancias de anuncio tiene BlueZ arriba. Si alguna vez
aparece `NOT advertising and no central connected`, la falla es de la placa y no hay que deducirlo. La
condición lleva el «sin nadie conectado» a propósito: BlueZ deja de anunciar **legítimamente**
mientras hay una central conectada, y un log que grita lobo en cada sesión normal es un log que nadie
lee — justo la señal que esto existe para dar.

### Un tercer bug, encontrado mientras buscábamos la forma de entrar a la placa

Para desplegar hay que sacar la placa de su AP, y el repo ya nombraba el camino: apagarlo por BLE
desde la Mac. Se hizo (un script de veinte líneas con `bleak`, que de paso confirmó que **conectarse
no pide ningún emparejamiento**: leyó `status` y escribió en `control` sin vínculo). La placa contestó
`ap: false`… y su propio `status`, en el mismo JSON, decía `network: "virovision-ap"`.

`nmcli con down` había devuelto 0 sin hacer nada, y `AccessPoint.turn_off()` ponía `self.on = False`
**sin verificar**: era una creencia, no una observación. Así, la placa le informa a la app que el AP
está apagado mientras lo sigue sirviendo — el estado del que la app no puede recuperarse sola, porque
deja de buscar al dispositivo justo donde está.

Lo irónico, otra vez: `active_connection()` existe desde el 2026-09-06 y se agregó para contestar
exactamente esta pregunta. Nadie la hacía. Ahora `turn_off` la consulta, `self.on` sale de la
interfaz, y un AP que no bajó se registra como `ERROR`. `turn_on` se deja como está a propósito:
`con up` bloquea hasta activar, y `__main__` ya lo verifica contra la dirección real de la interfaz.
La dirección sin chequeo era ésta.

### Verificación en hardware, el mismo día

`lint`, `typecheck` y los 243 tests de la app en verde; 64 de la placa. Y la placa apareció, así que
la mitad del hardware **quedó medida en vez de supuesta**.

Entrar costó más que arreglar. La placa arrancó en modo producto, o sea fuera de la red de casa. El
Mac tenía `virovision.local → 192.168.1.14` en caché —ARP y mDNS contestaban— y no había nadie: ni
ping, ni 22, ni 8080. Es una forma muy convincente de perder media hora, y la lección es corta:
**verificá con un servicio, no con que el nombre resuelva.** El barrido bueno es
`curl http://192.168.1.X:8080/health`, no un `ping`.

El segundo intento fue apagarle el AP por BLE, que es donde apareció el tercer bug (arriba). El que
funcionó fue la microSD: `touch /Volumes/bootfs/SIN-AP` y arrancar.

De paso, dos cosas que la tarjeta confirmó antes de tocar nada: el `.tgz` del 09-11 **sí tiene**
`requests_reading`, y el daemon que estaba corriendo también — o sea que el evento `read` salía bien
de la placa y el bug de «no saca la foto» era **enteramente de la app**. Dejó de ser una deducción.

**El botón, con un dedo real, con el daemon nuevo:**

| Gesto | Repeticiones | Resultado |
|---|---|---|
| doble click | 11 | `2 click(s)` — 11/11 |
| click simple | 10 | `1 click(s)` — 10/10 |
| click largo | 9 | `long press` → IDLE, sin click residual — 9/9 |

Cero errores en 30 gestos. El **primer** doble click de la sesión —el que siempre caía en ómnibus—
entró directo a supermercado y además pidió lectura.

Los clicks simples no son ceremonia: bajar el antirrebote de 50 a 15 ms tiene el riesgo **opuesto**
al que arregla —que el rebote mecánico cuele un click de más y parta un click simple en dos— y los
dobles no lo detectan. Por eso se midieron los tres gestos y no sólo el que fallaba.

Y el arranque encontró lo que sospechábamos del emparejamiento: **`1 device(s) still bonded`, un
iPhone** (`Paired: yes, Bonded: yes`). Ese vínculo viejo es la causa de la alerta repetida. Se borró
de la placa (`bluetoothctl remove`); la mitad del teléfono la tiene que borrar el usuario. Contraprueba
gratis del mismo rato: el script de `bleak` leyó `status` y escribió en `control` **sin emparejarse**,
que es justo lo que el ADR sostiene.

**Y la mitad de la app, con el build de la rama puesto**, cerró el mismo día. La secuencia entera son
164 ms:

```
18:44:25,720  button: 2 click(s)
18:44:25,721  mode → SUPERMARKET
18:44:25,722  button: reading requested in SUPERMARKET
18:44:25,884  photo of 49019 bytes captured in 91 ms
18:44:25,885  192.168.1.13 "GET /photos/latest" 200
```

Es **el primer doble click desde *esperando***: cambió de modo y sacó la foto en el mismo gesto. Eso
es exactamente lo que antes se descartaba en silencio. Y **ninguna alerta de emparejamiento**: la
central que se conectó es una dirección aleatoria de iOS, sin vínculo.

### Un hallazgo que no estábamos buscando: el gesto ignorado es mudo

De siete dobles clicks repetidos, **cinco bajaron foto y dos no**. No es un bug: los dos que no caen
2 a 4 segundos después del anterior, o sea con una lectura todavía en vuelo, y ADR 0007 decidió a
propósito **no encolar** (para cuando terminara, la foto sería de una escena que el usuario ya dejó
atrás). El comportamiento es correcto.

Lo que no está bien es **cómo se siente**. En `requestReading` el *earcon* suena **después** de la
guarda:

```ts
if (reading) { record(...); return; }   // <- sale acá
reading = true;
const audio = await beginReadingAudio();
playStartEarcon();                       // <- nunca llega
```

Así que un gesto ignorado no produce **ningún** sonido. Para alguien que no ve la pantalla eso es
indistinguible de un botón que no anduvo — y «el botón se siente muerto» es literalmente la queja que
originó las dos actualizaciones anteriores de ADR 0007. Hace falta un sonido corto de «ahora no»
antes del `return`, distinto del de inicio. Queda anotado abajo; no se metió en esta rama porque es
una decisión de producto (qué suena, y si además conviene reemplazar la lectura en curso en vez de
ignorar la nueva), no un arreglo.

## 2026-09-13 — El repo de Magalí pasa a inglés, un archivo por etapa

- Magalí leyó la rama y marcó dos cosas: el repo es en inglés y el nuestro estaba en español, y "el
  bondi y el cartel están todo mezclado" (un solo `detector.py`). Las dos tenían razón, y ADR 0009 ya
  pide todo el código en inglés. Refactor sin cambio de lógica (mismos 43 tests, mismas métricas:
  numero 0,875 / destino 0,732): `bus_banner/detection/bus.py` y `detection/sign.py` separados, con el
  wrapper de ultralytics compartido y `combined.py` como único lugar que los encadena; `crop.py`,
  `ocr.py`, `reading.py`, `catalog.py`, `pipeline.py`, `tracking.py`; `data/` y `models/`; scripts
  `train.py`, `export_imx.py`, `pseudo_label_bus.py`, `build_catalog.py`, `watch_imx500.py`. Rama
  renombrada a `feat/bus-banner-pipeline` (el PR #1 de su repo la sigue). README y PR reescritos en
  inglés llano: el pipeline en cinco pasos, un archivo por paso, y el modo ómnibus como cámara en vivo.
- Lo único que queda en español en ese código es el JSON del evento BLE (`t`, `numero`, `nombre`): es el
  contrato vigente de la app y cambiarlo es una decisión del lado de la app.

## 2026-09-14 — Entrar a la placa: tres hipótesis mías, las tres equivocadas

Sesión corta y con una sola moraleja, que es metodológica. El bug era chico; lo caro fue que lo
diagnostiqué mal tres veces seguidas, y cada vez con un argumento que sonaba bien.

El síntoma: pedirle a la placa que apague su AP por BLE no hacía nada. El comando llegaba, la placa
contestaba, y wlan0 seguía en `virovision-ap`.

**Hipótesis 1: NetworkManager vuelve a elegir el AP.** La descarté mirando los perfiles —
`Jack_2.4` tiene `autoconnect yes` y el AP `no`, así que `device connect` debería elegir la casa.
**Era la correcta**, y el motivo por el que la descarté era falso: `autoconnect` gobierna la
activación *automática*, no un `device connect` explícito.

**Hipótesis 2: el `nmcli` está mal.** Corrí la secuencia a mano y funcionó perfecto, así que la
descarté. Lo que no vi es que había puesto un `sleep 2` entre `con down` y `device connect` sin
pensarlo — y en esos dos segundos el autoconnect de NM ya había levantado la casa, así que
`device connect` no tuvo nada que elegir. **Mi propio experimento contenía el arreglo y no me di
cuenta.**

**Hipótesis 3: es polkit, el daemon no corre como root.** El servicio tiene `User=root`.

Lo que cerró el caso fue dejar de razonar y **reproducirlo instrumentado**: levantar el AP a mano,
dejar una ventana de 150 s, mandar el comando por BLE desde la Mac, y tener el journal escribiéndose
a un archivo que sobreviviera a la caída del SSH. Cinco líneas y no quedó nada que interpretar:

```
control ← {'cmd': 'ap', 'value': False}
AP down (ok)
reconnection to the known network: ok
ERROR the AP did NOT come down: wlan0 is still on virovision-ap
```

Los dos comandos devuelven éxito. `nmcli device connect wlan0` **no** significa «reconectá a la red
que conocés»: significa *activá la mejor conexión **disponible***, y un segundo después de bajar el
AP la red de casa no está disponible —nadie re-escaneó— mientras que un perfil en modo AP siempre lo
está, porque no necesita ver nada.

El arreglo invierte el orden: primero se le da la chance al autoconnect de NM, que es el mecanismo
que se porta bien (2 s medidos, y elige lo que la placa está configurada para preferir); sólo si eso
no pasa se levanta un perfil **por nombre**, nunca «el mejor disponible», y el AP propio queda
excluido por construcción. Verificado en la placa: `AP down (ok)` → `back on Jack_2.4 (after 2 s)`,
cinco segundos de punta a punta.

**Las dos lecciones, que valen más que el bug:**

1. **Un experimento a mano que «funciona» puede estar probando otra cosa.** El `sleep` que agregué
   por comodidad cambiaba la condición que estaba midiendo.
2. **Reproducir instrumentado le gana a razonar**, y en esta placa eso significa escribir el log a un
   archivo: el SSH se cae justo cuando empieza lo interesante, porque lo interesante es la radio.

### La reconexión, verificada

Con el segundo build de la rama y la placa en modo producto: **la reconexión al reabrir la app bajó**
de los 10-15 s reportados. El arreglo era el presupuesto, no el orden — el intento directo se rendía
a los 5 s y la placa se libera a los ~6, así que expiraba justo antes de lo que estaba esperando.

Queda una asimetría que vale escribir, porque es el tipo de cosa que se olvida: **el número de arriba
no es la latencia de la radio**, es cuánto tarda la placa en darse cuenta de que el teléfono se fue.
Si alguna vez hace falta bajarlo más, lo que hay que tocar es el *supervision timeout* del enlace —
que lo propone el central (iOS), no la placa—, no el código de la app.

### Y dos cosas anotadas sin arreglar

- **El journal no sobrevive bien a los reinicios.** `/var/log/journal` existe (o sea, es persistente)
  y aun así `journalctl --list-boots` muestra **un solo arranque**. La placa no tiene RTC: arranca
  creyendo que es la hora del último apagado y NTP la corrige a mitad de camino, así que las marcas
  de tiempo saltan y los arranques anteriores desaparecen de la vista. Se perdió así el log de la
  única prueba en modo producto. Para un dispositivo cuyo único diagnóstico es el log, hay que
  resolverlo antes de la primera salida a la calle.
- **Durante el arranque, el teléfono se conectó y desconectó cinco veces en 30 s**, cada conexión de
  menos de 1,5 s, y después se calmó solo. El daemon tarda ~45 s en inicializar la cámara y registra
  el servicio GATT **antes** del anuncio, así que un connect directo encolado por iOS puede entrar
  cuando la placa todavía no está lista. Es una sospecha, no un diagnóstico: el `btmon` llegó tarde y
  no capturó el motivo de desconexión. Si vuelve a pasar, `sudo btmon | grep -i reason` durante el
  arranque lo cierra.

## 2026-09-14 — Menos pantalla: un tema, una línea de estado, el modo a secas

Rama `fix/home-and-settings-declutter`, PR a `staging`. Pedido del usuario, cuatro arreglos que en
el fondo son uno: la app le hablaba a quien la mira, y la usa quien la escucha. Quedó en el
**ADR 0010**.

- **Inicio pierde el título «RECONOCIMIENTO», la línea del dispositivo y el rótulo «Modo actual».**
  Muestra sólo el nombre del modo, en tamaño de cuerpo y no de titular. El lector de pantalla sigue
  oyendo «Modo: Esperando», porque «Esperando» solo no dice qué espera. La pista del botón «Leer con
  el dispositivo» manda a la pestaña Dispositivo en vez de «arriba». Con eso `useReader` perdió
  `deviceState` y `deviceConnecting`, y `es.ts` siete cadenas que sólo esa línea usaba.
- **La pestaña Dispositivo pasa a ser la única línea de estado, y «Conectado» significa «listo».**
  Verde sólo con BLE y WiFi; si el enlace está y la red no, **«Conectado (falta el WiFi)» en ámbar**,
  sin más texto: la razón y el remedio siguen en el aviso de abajo. El caso «falta el Bluetooth» no
  existe como parcial —sin BLE no hay credenciales ni dirección—, así que queda el «Sin conectar» de
  siempre. La lógica está en `features/device/connectionLabel.ts` con test, fuera del componente.
  Token nuevo `warning` (`#FFC857` / `#6E4400`), AAA, con su aserción en `theme.test.ts`.
- **Se retira el selector de tema: la app es sólo oscura.** Se borran `features/theme/`,
  `services/storage/themePreference.ts` y los `use-color-scheme`. `useTheme()` devuelve
  `Colors.dark`; el generador pone la paleta oscura en `:root` y se va `darkMode: 'class'` de
  Tailwind, así ningún frame puede pintar claro y nadie tiene que empujar el esquema a NativeWind;
  el splash ya no espera a leer una preferencia; `app.json` fija `userInterfaceStyle: "dark"`; el
  header usa sólo `symbol-dark.png`. La paleta clara **se queda** en `colors.js`, verificada: es la
  del manual y la usa la tesis.
- **«Qué reconoce» dice «Identifica alimentos y productos de supermercado»**, sin «almacén». El
  prompt del modelo no se tocó: sigue diciendo «almacén» porque ahí describe qué contestar, no qué
  leer en pantalla.
- Verificación: `typecheck`, `lint` y **250 tests** en verde (uno nuevo, `connectionLabel.test.ts`).
  Documentación: ADR 0010, `decisiones.md`, `app.md`, la skill de marca, `PROJECT-STATUS.md` y la
  QA de supermercado (el orden de VoiceOver en Inicio y el texto de «Qué reconoce»).

## 2026-09-14 (cont. 2) — El modo ómnibus corre en la placa: el sensor ve el bondi, la placa habla, el OCR lee

- **Pedido**: llevar lo que anda en la rama de Magalí a la Pi con la AI Camera y probar el flujo entero.
  Con Magalí se decidió: **el detector es el COCO YOLO11n que trae la cámara** (en el sensor) y **el OCR
  es el de ella (PaddleOCR)**; el modelo de dos clases y el reentrenamiento del OCR vienen después.

- **Lo que anduvo**: `imx500_network_yolo11n_pp.rpk` (del model zoo de Raspberry Pi) corriendo en el
  sensor a 15 fps, ómnibus con confianza 0,9 en el video de prueba proyectado en la pantalla de la Mac;
  el seguidor lo confirma y la placa dice **"se acerca un ómnibus"** por el parlante (386 `.wav`
  pregrabados con la voz de macOS desde el catálogo STM: `bus.wav`, uno por línea, uno por destino).
  El OCR sobre el frame guardado lee **`115 / LUIS BRAILLE`** en la Pi. Enfoque manual ajustado con un
  medidor de nitidez en vivo (`scripts/focus_helper.py`, varianza del Laplaciano).

- **Lo que no anduvo, y por qué**: (1) sin caja de cartel (el modelo COCO no tiene esa clase) el
  vigilante nunca llamaba al OCR — ahora lee la franja superior del ómnibus; (2) el OCR tarda **~10 s**
  en la Pi 3 B+ y bloqueaba el loop de cámara: libcamera declara muerto el sensor tras ~1 s sin
  dequeue ("Camera frontend has timed out"). No era el cable. El OCR pasó a un hilo aparte
  (`Watcher(async_reads=True)` + `submit_reading`). Cajas duplicadas del mismo ómnibus se deduplican.

- **PaddleOCR en la placa**: paddlepaddle no tiene wheel para Linux ARM64 con Python 3.13 (sólo 3.10-3.12).
  Se corren **los mismos modelos PP-OCRv5 mobile exportados a ONNX** (`rapidocr` 3.x,
  `Det.limit_side_len=320 max`: el default de 736 agranda el recorte y fragmenta el texto). Evaluado en la
  Mac sobre 117 imágenes: numero 0,896 (idéntico a PaddleOCR), destino 0,786 (0,768), 7 ms vs 118 ms.

- **La red se llevó dos horas** y quedó documentada en la memoria del agente: la placa por cable con la
  Mac como router (alias 10.10.0.2, `pf` NAT, DNS 8.8.8.8 porque 1.1.1.1:53 está bloqueado en esa red;
  apt en HTTPS porque la red manipula el HTTP plano). Instalados en la placa: `imx500-all`,
  `imx500-tools`, `python3-opencv`; el daemon `virovision` quedó **parado** para liberar la cámara.

- **Pendiente inmediato**: corrida en vivo con la línea anunciada (la placa quedó sin cable al final),
  latencia del OCR nuevo en la Pi, y una parada real con `--save-frames`.

## 2026-09-15 — El modo ómnibus entero en la placa: 1,27 s del botón a la línea dicha

Dos ramas: `feat/bus-banner-pipeline` en el repo de Magalí Dellapiazza (`bus-banner-recognizer`) y
`feat/omnibus-en-el-daemon` acá. Es el día en que el camino de ómnibus dejó de ser un pipeline que
corre a mano por SSH y pasó a ser **un modo del producto**: se aprieta el botón, la placa vigila, y
cuando pasa un ómnibus lo dice. Sin teléfono y sin internet, que es lo que el ADR 0001 venía pidiendo
desde julio.

Los números están en [`mediciones/2026-09-15-omnibus-en-placa.md`](mediciones/2026-09-15-omnibus-en-placa.md).
El resumen: **1,27 s** desde el click hasta «ómnibus 115, Luis Braille», de los cuales ~1 s es el OCR;
47 s desde el reinicio en frío hasta que el modo está listo, de los cuales 40 son la carga del OCR.

### El modelo de Magalí, adentro del sensor

Lo que corre en la cámara **es su modelo, sin un solo paso de entrenamiento**: YOLO11n fine-tuneado
sobre el dataset Roboflow `find-bus-sign` v6 (140 fotos: 98 train, 28 valid, 14 test; una clase
`bus_sign`, 40 epochs). Verificado leyendo el export, no supuesto: usa la cuantización posterior
**sin gradientes**, que es la que ultralytics deja por defecto. Los pesos son los de ella redondeados
a int8, con las escalas elegidas calibrando sobre las **28 fotos de valid**; unas pocas activaciones
quedan en 16 bits. La **NMS va horneada** con `conf=0,25` / `iou=0,7`, que es la única diferencia que
cambia el comportamiento y no sólo el formato: en el `.rpk` la confianza ya no se puede bajar en
caliente. Y pesa 2,64 MB en vez de 5,2. Ocupa el **90 % de los 8 MB** del chip, así
que un modelo de dos clases entra pero uno más grande no.

Que corra **dentro del sensor** es lo que hace que la cuenta cierre: el detector no consume CPU ni RAM
de la Pi, y no aparece en el presupuesto de tiempo. La Pi sólo recorta y lee.

El export costó tres intentos de Docker (falta de `openjdk-17-jre-headless` en `python:3.11-slim`, un
`ImportError` de protobuf, y otro de `MulticlassNMSOBB`) y se cerró fijando el juego exacto de
versiones que usa ultralytics. **Nada se entrenó en la Mac del usuario**, por pedido explícito.

### El pipeline, partido en dos como pidió Magalí

Su devolución sobre el primer PR fue precisa: el repo es **sólo en inglés** y «¿dónde queda dividido
lo del bondi y lo del cartel? está todo mezclado». Quedó `detection/bus.py` (COCO yolo11n, sólo la
clase `bus`) separado de `detection/sign.py` (sus pesos, clase `bus_sign`), y todo el repo en inglés.

Del lado de la lectura, tres cosas que sólo aparecen con carteles reales:

- **El número de línea se perdía con el recorte justo**: el OCR leía `15` donde decía `115` porque el
  primer dígito se funde con el ícono de silla de ruedas. Tres remedios, los tres puestos: margen
  izquierdo de recorte **tres veces** el derecho (el número va a la izquierda en los carteles de
  Montevideo), medio voto para líneas que no están en el catálogo, y reparación contra el catálogo de
  la STM. El journal muestra `15 LUIS BRALLE` entrando y `115, LUIS BRAILLE` saliendo.
- **El OCR no puede correr en el hilo de la cámara**: libcamera da el sensor por muerto tras ~1 s sin
  consumir frames y el OCR tarda ~1 s. Va en un hilo aparte; es lo que hizo desaparecer los
  «Camera frontend has timed out».
- **`aplay a.wav b.wav` falla en el segundo archivo** («Unable to install hw params»). Un `aplay` por
  archivo, en cola. Sin eso el destino no se escuchaba nunca.

**El OCR es PaddleOCR, el que ella eligió**, por pedido del usuario, pero conviene decir en qué se
parece y en qué no:

- **En su repo el OCR nunca llegó a correr.** `DestinationSignDetector` construye el `PaddleOCR` y no
  lo llama nunca, y `BusDetector.recognize_text` usa un `self.ocr` que esa clase no define: revienta
  al primer uso. Por eso el repo detectaba y no leía.
- **Corre por ONNX** (`rapidocr` con PP-OCRv5 mobile), no por paddlepaddle, que **no tiene wheel** para
  Linux ARM64 con Python 3.13. Es el mismo modelo, otro motor.
- **El reconocedor no era el suyo, y eso resultó ser el defecto más caro del día.** Ella pide
  `lang='es'`, que en PaddleOCR baja el modelo latino. `RapidOcr` nunca seteaba `Rec.lang_type`, así
  que rapidocr usaba su default: `ch`, el reconocedor de chino más inglés, 18.000 clases y **sin Ñ**.
  Estábamos leyendo carteles de Montevideo con un modelo entrenado para otro alfabeto. Ver abajo.

### El modo, en el daemon

`virovision/bus.py`, y la cámara que hasta ayer sólo sacaba fotos fijas ahora abre **una sola
configuración de preview** que sirve para las dos cosas: el modo supermercado sigue sacando su foto
(`/photos/latest` devuelve el mismo JPEG de 1024×766, verificado) y el modo ómnibus consume frames.

Dos decisiones que se tomaron con el usuario y que cambian reglas escritas:

- **En modo ómnibus la voz respeta el ajuste de la app.** Hasta hoy ómnibus sonaba siempre en el
  teléfono, y la razón real era que **los anuncios pregrabados no existían**. Ahora existen: 386
  `.wav` en la SD. Quedó como actualización del [ADR 0003 §5](architecture/adr/0003-enlace-placa-telefono.md).
- **El click corto dentro del modo ómnibus repite el último anuncio.** Antes no hacía nada.

### Lo que apareció en la primera prueba real

El anuncio salió **dos veces en un segundo**. Era un solo ómnibus: se movió la cámara mientras estaba
en cuadro, se perdió el track y volvió como uno nuevo. Cualquier cosa que corte el track —una mano, un
poste, alguien que pasa— haría lo mismo, y **quien no ve no puede distinguir «lo repitió» de «llegó
otro»**. Una línea recién anunciada queda 10 s en silencio.

Probando después con varios videos distintos aparecieron dos cosas más, las dos del mismo tipo: la
detección anda, lo que fallaba era **qué se dice y cuándo**.

- **«Se acerca un ómnibus» se repetía muchas veces seguidas.** El silencio anterior cubría la línea y
  no la presencia, y la presencia se anunciaba **una vez por track**: con videos cortados, cada corte
  rompía el seguimiento y fabricaba un track nuevo. La frase no distingue un ómnibus de otro, así que
  repetirla no agrega información aunque el segundo ómnibus sea real. Ventana de 15 s, y el anuncio
  de una línea también la arma: decir «se acerca un ómnibus» después de «ómnibus 115, Luis Braille»
  es contar algo que el usuario ya sabe.
- **A veces decía sólo el número, a veces sólo el destino.** El anuncio salía apenas el número juntaba
  votos, sin esperar la otra mitad. Los dos campos salen del mismo recorte, así que la mitad que falta
  suele llegar en la lectura siguiente: ahora espera unos intentos. La paciencia **se termina cuando
  se termina el ómnibus**: un track que se pierde con una lectura incompleta anuncia lo que tiene al
  salir, porque ya no va a haber otro intento y media respuesta es mejor que ninguna.

De paso salió un error latente: `time.monotonic()` cuenta desde el arranque del **proceso** en macOS y
desde el arranque de la **máquina** en Linux, así que inicializar la última marca de tiempo en cero
silenciaba el primer aviso en una plataforma y no en la otra. Ahora el «todavía no habló» es `None`.

### El OCR leía en chino

Lo encontró y lo midió la sesión paralela que estaba con el detector de dos clases, y explica de
verdad el síntoma que Juan Lucas venía reportando desde el día anterior —la línea sin el destino, o
el destino sin la línea—: buena parte de esas mitades faltantes eran mitades mal leídas.

El reconocedor `latin` de PP-OCRv5 tiene 503 clases, tiene los acentos y la Ñ, y pesa la mitad
(7,5 MB). Sobre las 117 imágenes de `data/eval/gt.csv`, con el mismo pipeline y **la misma latencia**:

| reconocedor | número | destino | lectura completa |
|---|---|---|---|
| `ch` (el default) | 79,2 % | 71,4 % | 79,2 % |
| `latin` | **91,7 %** | **75,0 %** | **87,5 %** |

Está corriendo en la placa desde la noche del 15, y commiteado en el repo de Magalí (`ab34088`).
Conviene leerlo como advertencia general: la librería eligió por nosotros un default razonable para
su autor y equivocado para este proyecto, y nadie lo notó durante dos días de pruebas porque el
síntoma parecía un problema de recorte.

### Dos sesiones sobre la misma placa

Trabajando en paralelo, la otra sesión paró el servicio para usar la cámara mientras esta desplegaba.
No se perdió nada, pero **el servicio `virovision` y la cámara son exclusivos**: antes de tocarlos hay
que mirar `pgrep -af watch_imx500` y los `sudo` recientes del journal. Quedó anotado en la skill.

### Operación: lo que ya no hay que volver a preguntar

Tres reglas que costaron horas y ahora viven en la skill
(`references/placa-acceso.md`, PR #87): **nunca unir la Mac al AP de la placa** (una sola radio: se
queda sin internet a mitad de una copia), **la microSD es el panel de control** (el archivo `SIN-AP`
de `bootfs` decide desarrollo o producto, y un `.nmconnection` ahí agrega una red WiFi sin SSH), y
**la placa guarda varias redes** —hoy casa y oficina— así que mudarse ya no obliga a reescribir nada.

### Verificación

63 tests en `bus-banner-recognizer` y **77 + 2 skipped** en `hardware/raspi`, todos en verde. En la
placa: reinicio, click, anuncio, repetición por click corto, vuelta a *esperando* y la foto de
supermercado intacta.

Medido a medias, y anotado: el **costo en precisión del int8**. El float32 da mAP50 **0,781** en el
split de test; la mitad cuantizada no se pudo correr porque el ONNX del export no carga fuera del
contenedor (los operadores propios de Sony se pisan entre sí). Queda correr esa validación dentro del
Docker del export.

## 2026-09-16 — Los avisos también se mudan de parlante: una sola elección para todo lo que suena

Reportado con los anteojos puestos: «los anuncios del modo supermercado y bondi los puedo configurar
para que salgan por la raspi o por el celular, pero los sonidos de conectado, red lista o modo activo
sólo se escuchan por el celular».

Lo que estaba pasando, dicho sin vueltas: el ajuste no era una regla, era **dos llamadas que se
acordaron de consultarlo**. `decideDelivery()` gobernaba las dos lecturas y nada más; todo el resto
—la conexión, la red, el cambio de modo, el chirp del botón y hasta la confirmación del propio
ajuste— llamaba directo a `announce()`, que es `expo-speech` y por lo tanto siempre el teléfono. Con
la salida en la placa el usuario escuchaba el producto en los anteojos y todo el resto en el
bolsillo, que no es media función: es la app pareciendo rota.

### El aviso de sistema como concepto

La pieza nueva es un **conjunto cerrado de avisos**, con su archivo `.wav` en la SD de la placa y su
frase en español para el teléfono (`app/src/features/audio/notices.ts` ↔
`hardware/raspi/virovision/notices.py`). No es free text y no puede serlo: los avisos que más
importan son los de red, y una frase que necesita la nube para decirse se queda muda justo cuando
hace falta. «No se pudo usar la red del dispositivo» no puede viajar por la red. Es ADR 0001 aplicado
al aviso y no sólo al reconocimiento.

Once clips, ~950 KB, generados con `hardware/raspi/tools/make_system_announcements.py` —en **este**
repo, no junto a los de ómnibus: éstos salen de las cadenas de la app y cambian cuando cambia la app,
no cuando cambia el catálogo de la STM. Se disparan con `{"cmd":"say","clip":…}` por el canal
`control` de BLE, que es el enlace que está vivo siempre que hay dispositivo.

**Dos reglas de decisión, no una.** `decideDelivery` (lectura) exige nube y WiFi con la placa
respondiendo; `decideNoticeDelivery` (aviso) sólo exige el enlace. Juzgar un aviso con la regla de la
lectura lo mandaría al teléfono cada vez que no hay síntesis o no hay AP — o sea, el mismo bug una
capa más arriba. Está escrito como test: si alguien funde las dos funciones, falla.

### Lo que apareció al hacerlo

- **«Conectado» no se anunciaba por voz en ningún lado.** No era que sonara en el lugar equivocado:
  no existía. Estaba sólo como texto en la pestaña Dispositivo, así que la única forma de saber que
  el enlace subió era mirar la pantalla — lo único que este usuario no puede hacer. Lo que el usuario
  escuchaba era **VoiceOver leyendo la pantalla**, que sale por donde el sistema operativo decide y
  la app no puede redirigir. Ahora es un aviso propio, con su contrario («se perdió la conexión»).
- **El `audio_target` vivía sólo en el `BusWatcher`.** Una placa con modo ómnibus no disponible —sin
  `.rpk` en el sensor, o sin `bus_banner` instalado— tiraba la elección del usuario a la basura y
  nadie de este lado la recordaba. Ahora la dueña es el core y el watcher la hereda al engancharse.
- **El chirp del botón también se muda.** Se pierde el valor de diagnóstico que tenía en el teléfono
  (se escuchó = la app despertó y su sesión de audio anda), y va igual: un usuario que puso todo en
  los anteojos y recibe un solo chirp del bolsillo no tiene forma de leer eso como otra cosa que un
  defecto.

### Lo que se pierde, dicho en voz alta

Tres avisos llevan un detalle variable (qué paso de la red falló, de qué se queja la placa, por qué
falló la escritura del modo). El teléfono lo agrega; la placa dice una frase fija y completa, porque
nadie puede grabar un `.wav` por mensaje de error. El detalle queda en pantalla y en telemetría, que
es donde vive una cadena técnica. Fue una decisión tomada con el usuario, no un descuido.

La otra excepción: si el build no puede sintetizar, elegir «en el dispositivo» se confirma **por el
teléfono**, porque la frase que hay que decir es justamente que la lectura de supermercado no va a
poder llegar a la placa, y de eso no hay clip.

### Verificación

`npm run lint`, `npm run typecheck` y `npm test` en verde: **272 tests, 29 suites** (16 nuevos). Del
lado de la placa, **31 tests** entre `test_notices.py` (nuevo), `test_core.py` y `test_bus.py`.

Dos verificaciones que valen más que el conteo:

- El generador se corrió de verdad: 11 `.wav`, 954 KB, con la misma voz y el mismo formato que los
  clips de ómnibus (Mónica, 22 kHz mono 16 bit) para que dos anuncios seguidos no suenen como dos
  dispositivos.
- El test del espejo entre los dos catálogos se probó **al revés**: renombrando `mode_bus.wav` en el
  lado de la placa, los dos asserts fallan. Sin esa comprobación el test no valdría nada, porque un
  nombre que no existe no rompe nada — simplemente no suena, y eso no aparece en ningún log que el
  usuario alcance.

**Falta la placa.** Todo esto está verificado en la Mac. En la placa hay que copiar
`announcements/system/` a la SD y escuchar los once avisos; hasta entonces el camino del dispositivo
está escrito y no probado.

## 2026-09-16 (cont.) — El primer uso real: un lazo de realimentación y la mitad que nunca se desplegó

Reportado apenas llegó el build: «no se escucha por la placa los cambios de modo ni las cosas que
pedí, sólo dentro de los modos». O sea: las lecturas salen por la placa, los avisos no.

Son **dos causas distintas**, y sólo una es un bug.

### 1. El lazo de realimentación (bug propio, introducido esta misma mañana)

`deviceWarning` tenía clip, así que con la salida en la placa el aviso «el dispositivo avisa: …» se
mandaba **a la placa**. La placa todavía corría el daemon viejo, que no conoce `say`, así que
contestaba `{"t":"error","msg":"unknown command: say"}`. La app convierte **todo** error de la placa
en `deviceWarning`, que volvía a viajar a la placa como otro `say`, que volvía a ser desconocido…

Un intercambio de escrituras BLE que no termina y donde **nunca se dice nada**. Desde afuera es
indistinguible de «la función no anda», que es exactamente como se reportó.

**La regla que lo reemplaza vale más que el arreglo: la placa no reporta sus propias fallas.** Lo que
esté roto puede ser justamente lo que tendría que decir la frase, y cuando lo roto es el canal de
avisos, las dos mitades se alimentan entre sí. Es la misma forma que ya tenía `connectionLost`, que
no puede anunciar su propia ausencia. `deviceWarning` pasa a ser sólo del teléfono, y quedan **10
clips** en vez de 11.

### 2. La mitad de la placa nunca se desplegó (no es un bug: es que faltó el paso)

El build de TestFlight lleva **sólo la app**. En la placa siguen el daemon viejo —sin `cmd: 'say'`— y
un `announcements/` sin la subcarpeta `system/`. Con eso, aunque no existiera el lazo, no habría
sonado nada. Es la parte que ayer quedó anotada como pendiente y hoy se leyó como defecto, que es
justo lo que pasa cuando se entrega media función.

### Lo que se arregló para que esto no vuelva a ser mudo

`aplay` escribe su queja a un `/dev/null` que elegimos a propósito, así que **un clip que falta en la
SD sonaba igual que un parlante sin cablear**: nada, y sin manera de distinguirlos desde el teléfono.
Ahora el `say` de `__main__` comprueba que el archivo esté antes de reproducir y devuelve si estaba;
el core emite `missing notice: <archivo>` cuando no. Se escucha por el teléfono —por la regla de
arriba— y dice exactamente qué falta.

### Verificación

274 tests en la app (2 nuevos: el que fija que una queja de la placa nunca vuelve a la placa, y el
que exige que todo aviso sobre una falla del dispositivo sea del teléfono) y 86 en la placa (uno
nuevo: el clip que falta se reporta en vez de callarse). El generador se corrió de nuevo: 10 `.wav`,
824 KB.

**Sigue faltando la placa.** Nada de esto está escuchado en hardware todavía, y ésa es la lección del
día: la mitad del dispositivo necesita `python3 tools/make_system_announcements.py`, el `scp` de
`announcements/system/` y **el daemon actualizado**.

## 2026-09-16 (cont. 2): el cuerpo formal de la tesis, escrito desde lo que el repo ya tenía medido

El pedido fue arrancar la redacción formal a partir de dos tesis de referencia que están en el Drive
del proyecto: la de **Altamirano y Mira** para el esqueleto del cuerpo (Metodología, Planificación,
Desarrollo, Despliegue) y la de **Juan Cruz Carrau** para el marco teórico.

Primer dato que conviene no olvidar: **la tesis de Juan Cruz no menciona OCR ni YOLO ni una sola
vez**. Lo que aporta es la escalera IA → ML → redes → CNN y la definición formal de accuracy,
precision, recall y F1. Todo lo de OCR, YOLO, hardware embebido, comunicación inalámbrica y app
móvil hubo que escribirlo de cero.

### Qué se escribió

`docs/tesis/`, un archivo por capítulo:

| Archivo | Qué es |
|---|---|
| `03-estado-del-arte-ampliaciones.md` | Los cuatro apartados que estaban vacíos: OCR para ómnibus, productos en góndola, detección en el borde y protocolos |
| `04-marco-teorico-ampliaciones.md` | Métricas (IoU, mAP), YOLO y una etapa, OCR en dos etapas, Edge AI y cuantización, BLE/GATT y WiFi, TTS y sesión de audio, WCAG |
| `05-metodologia.md` | Enfoque, organización, **documentación como método** (ADRs, mediciones, skills), Trello, ramas |
| `06-planificacion.md` | Cinco etapas derivadas de este mismo log, más la tabla de riesgos |
| `07-desarrollo.md` | El capítulo central: arquitectura, 8 decisiones con su número, dispositivo, pipeline de ómnibus, supermercado, app, accesibilidad, verificación |
| `08-despliegue.md` | Ramas y canales, CI, firma de iOS, backend, instalación en la placa |
| `11-bibliografia.md` | Las referencias de los capítulos 3 y 4 |
| `12-anexo-ampliaciones.md` | GATT completo, hiperparámetros, barrido de márgenes, datos crudos de las tres campañas |

### Dónde quedó

En el Drive compartido, carpeta **Documentos**, como **`ViroVision PFC v2 (completo)`**: el documento
entero, con lo que ya estaba en el oficial reordenado a la numeración de Altamirano y Mira, más los
capítulos nuevos. El oficial no se tocó.

### La receta para meter un documento largo en un Google Doc

**El conector de Drive no puede editar un Google Doc que ya existe** (crea, copia, renombra y mueve,
nada más). Y 183 KB de texto no entran en una llamada. La receta que funciona, con las tres trampas
que hay que esquivar:

1. **Copiar el doc oficial con `copy_file`**, no crear uno vacío. La carátula (con el logo de la UM,
   que es una imagen), el índice y los estilos vienen con la copia. Armar la portada desde markdown
   la destruye.
2. Armar el markdown del **cuerpo solo**, desde el primer capítulo, y pasarlo a HTML con
   `pandoc -f gfm -t html` (sin `--standalone`: agrega un `<h1>` con el título que después hay que
   borrar a mano).
3. Ponerlo en el portapapeles de macOS con el flavor HTML: `osascript` con
   `set the clipboard to «data HTML<hex>»`. Verificar con `osascript -e 'clipboard info'`.
4. En el navegador, **borrar primero el cuerpo viejo y pegar después**, en dos pasos. Si se pega
   encima de la selección, el texto hereda el formato del punto de inserción: las 78 páginas
   quedaron en **rojo cursiva**. Con el cursor ya en el hueco, aplicar `cmd+alt+0` (texto normal) y
   `cmd+\` (borrar formato) antes de `cmd+v`.
5. El pegado entra en Arial sin justificar: seleccionar el cuerpo (`cmd+shift+down` desde el primer
   capítulo) y ponerle **Times New Roman** y `cmd+shift+j` para que coincida con el resto.
6. Actualizar el índice: clic en él y el botón de refrescar que aparece al costado.

**Y la trampa que más caro salió:** en Google Docs, **lo que se tipea cuando un diálogo no tomó el
foco cae en el cuerpo del documento**. Pasó dos veces, con el diálogo de Buscar y reemplazar y con
`cmd+f`, y las dos veces el texto quedó incrustado en la carátula. La regla, entonces:

- **No tipear nunca dentro de Docs.** Ni buscar. Para moverse se usa el panel de esquema, que es un
  clic; para llegar al índice, recargar la página, que abre arriba.
- **Y si igual pasa, no deshacer a ciegas.** Seis `cmd+z` seguidos se comieron la carátula y el
  índice enteros, porque el borrado del cuerpo viejo y el pegado son operaciones separadas y el
  undo atraviesa las dos. Salió más barato tirar el documento y rehacerlo desde una copia nueva del
  oficial que intentar recomponerlo con redo.

### Dos cosas que la redacción dejó al descubierto

1. **Nunca se entrenó en la V100.** El README y los ADRs venían diciendo «entrenado en la V100 de
   Arnaldo Castro» como si fuera un hecho. Los dos fine-tunes que existen corrieron **en CPU, 40
   epochs, batch 16**; los 120 epochs que documenta `scripts/train.py` no se ejecutaron nunca. El
   acceso SSH al servidor ya está, pero sin usar. El capítulo 7.4.2 lo dice con todas las letras y
   avisa que las métricas reportadas son un piso.
2. **Documentación desactualizada que no hay que citar.** `app/README.md` sigue diciendo que BLE es
   un stub y el audio un TODO; `hardware/README.md` todavía lista Coral TPU y Camera Module 3;
   `PROJECT-STATUS.md` dice «ML: not started». El capítulo cita los docblocks de los módulos y los
   ADRs enmendados, que sí están al día. La skill se corrigió en este mismo PR (el proxy está
   desplegado desde el 2026-09-02, y `ml/` es un stub).

### Convenciones de redacción que quedaron fijadas

Tercera persona siempre («el equipo», «se optó por»), **sin raya larga** (comas, dos puntos o
paréntesis), coma decimal, y una regla de fondo: **toda cifra remite a un ADR, a una campaña de
`docs/mediciones/` o a un `summary.json` del repo de ómnibus**, y lo que no está hecho o no está
medido se dice, no se omite. Están escritas en `docs/tesis/README.md`.

### Lo que falta del documento

- Las **figuras**: van marcadas como `[FIGURA N: ...]` con la descripción de qué tiene que mostrar.
- Las **columnas reales del Trello** (el tablero es privado y Chrome no tiene sesión de Trello).
- El **registro de reuniones con el tutor**: `docs/REUNIONES-TUTOR.md` sólo tiene la del 2026-08-10.
- **Verificar la bibliografía** contra las fuentes antes de entregar.
- Conclusiones y trabajo futuro, que quedaron fuera de alcance a propósito.

## 2026-09-17 — Los avisos, verificados en la placa: los diez suenan, y las dos ramas de error también

El día anterior cerró con la app entregada y la placa sin tocar. Hoy se cerró la otra mitad, y el
primer hallazgo fue que la causa no era ninguna de las dos que habíamos supuesto.

### La placa no estaba en modo desarrollo, aunque todo indicaba que sí

`SIN-AP` **no existía** en la tarjeta. Lo único que quedaba era `._SIN-AP`, el archivo de recursos
que macOS crea al lado de cada archivo que se copia a una FAT: se borró el real y sobrevivió el
compañero, que es justo el rastro que hace creer que el archivo está. Con eso la placa arranca en
modo producto, levanta su AP y deja cualquier otra red — sin SSH, invisible en la WiFi. El celular
la seguía viendo porque **BLE anda igual en los dos modos**, y de ahí la confusión.

Vale como regla: `ls SIN-AP` no alcanza en una tarjeta que pasó por una Mac. Hay que mirar que no
sea el `._`.

### Lo que se hizo desde la microSD

Creado `SIN-AP`, reconstruido `virovision-daemon.tgz` desde el repo —el de la tarjeta era del 13 de
septiembre, sin `cmd: 'say'` y **ni siquiera con `bus.py`**, o sea que tampoco era lo que corría— y
copiados los diez `.wav`. Y `modo-red.sh` pasó a instalar los avisos en cada arranque, para que una
placa en modo producto, sin SSH, también se pueda actualizar: que es exactamente la situación en la
que se descubrió que faltaban.

De paso, una trampa que ya estaba: el bucle `for f in /boot/firmware/*.nmconnection` también agarraba
`._wye-guest.nmconnection` y lo instalaba como perfil de NetworkManager. Ahora los filtra.

### Verificado en hardware, no en la Mac

- Los **diez avisos por BLE**, con `tools/say.py` (nueva, hermana de `ap.py`): en el journal, cada
  `control ← {'cmd': 'say', …}` seguido de su `audio: playing … (pid N)`. La cadena entera —ajuste,
  escritura BLE, catálogo, `aplay`— corre.
- **El rechazo**: `../../etc/passwd` y `mode_train.wav` vuelven como `unknown notice`. La lista
  blanca hace lo suyo con algo que llegó por el aire.
- **El clip que falta**: escondiendo `mode_idle.wav` a propósito, la placa contesta
  `missing notice: mode_idle.wav`. Es la rama escrita ayer para que el fallo mudo dejara de serlo, y
  es la que habría ahorrado la sesión entera.

### Dos cosas que aparecieron mirando

- **`modo-red.sh` e `instalar-daemon.sh` vivían sólo en la microSD.** Un script de arranque del que
  existe una única copia, en un medio que se corrompe y se presta. Van al repo en `hardware/raspi/boot/`.
- **Las fechas de archivo en la placa mienten.** `modo-red.sh` corre antes de que NTP sincronice y la
  Pi no tiene RTC, así que todo lo que instala queda fechado en el apagado anterior. Hoy eso hizo
  pensar por un rato que los clips eran de un despliegue viejo cuando se acababan de copiar. Para
  saber cuándo se instaló algo: `/var/log/virovision-firstrun.log`, no `ls -la`.

### Lo que falta

La prueba con el celular: Ajustes → «Dónde se escucha» → **En el dispositivo**, y escuchar que la
confirmación misma salga por la placa. Todo lo de arriba prueba que la placa hace su parte cuando se
le pide; falta ver a la app pidiéndoselo.

## 2026-09-17 (cont.) — El reparto, corregido en uso: qué dice la placa y qué dice el teléfono

Probando en modo producto: con la salida en «dispositivo» la app **no se podía unir al WiFi de la
placa**; poniéndola en «teléfono», el mismo build andaba. Ese A/B identificó la causa sin ambigüedad.

### El bug

«Dispositivo conectado» se anuncia en el instante en que sube el enlace. Con la salida en la placa,
eso es una escritura GATT en `control`, disparada **sin `await` una línea antes** de que la app lea la
característica `wifi` para saber a qué red unirse. Dos operaciones de característica a la vez sobre un
periférico recién conectado: la lectura volvía vacía, `readWifi()` contesta `null` ante cualquier
falla, y sin credenciales no hay nada a lo que unirse.

Lo que lo hacía difícil de ver: el síntoma —«no se pudo conectar al WiFi»— apunta a la red, tres capas
más allá de la escritura BLE que lo causaba. La placa estaba impecable: `ap True`, `ip 10.42.0.1:8080`,
credenciales correctas viajando por BLE. Leerla con `ap.py --status` descartó esa mitad en un minuto.

### La decisión, que es más importante que el arreglo

Anunciar «conectado» **por el dispositivo** es circular: cuando se anuncia, el dispositivo acaba de
existir para la app, y el usuario está con el teléfono en la mano emparejando, no con los anteojos
puestos. El reparto no es «todo lo que suena» sino **por quién está escuchando y dónde**:

- **el teléfono**: el enlace y la red — conectado, perdido, red lista, red falló, los avisos de la
  placa, el modo que no se pudo escribir;
- **la placa** (según el ajuste): los modos, el chirp de la lectura, y las lecturas de cada modo como
  ya venían. Más la confirmación del ajuste y «probar audio», que verifican la salida misma y por eso
  tienen que salir por ella.

Quedan 6 clips en la SD, no 10.

### El arreglo de fondo

Achicar el catálogo saca la carrera del camino de conexión, pero no la clase de bug: `applyGesture`
anuncia el modo y lo escribe al dispositivo en la sentencia siguiente, también sin `await`. Así que
las operaciones de característica pasan por una cola (`services/ble/serialize.ts`): **el orden en que
se piden es el orden en que ocurren**. Un aviso es lo menos importante que lleva el enlace y estaba
compitiendo en silencio con lo que el producto necesita.

### Verificación

282 tests en la app (5 del serializador, 2 que fijan el reparto nuevo) y 86 en la placa. Los clips
regenerados: 6, 503 KB. **Falta llevarlos a la SD y volver a probar con el celular** — el catálogo
cambió, así que la placa tiene 4 `.wav` que ya nadie pide y le faltan cero.

## 2026-09-17 (cont. 2): la placa entra a la tesis por donde se la usa, no por donde se la programa

Pregunta del equipo sobre el borrador: ¿estaba escrito todo lo que hubo que tener en cuenta para la
Raspberry, el modo producto, el acceso remoto? **No.** Estaban el interruptor de red en una línea y
poco más. Faltaba justamente lo que costó tiempo.

### Lo que se agregó

**§7.3.4, los dos modos de operación**, como decisión de diseño y no como detalle: un producto
terminado son unos lentes con un botón, y durante el desarrollo el mismo hardware tiene que ser
alcanzable. Sobre una sola radio las dos cosas no conviven. El interruptor vive en la partición FAT
porque **un dispositivo sin pantalla tiene que ser gobernable sin entrar en él**, la configuración se
regenera en cada arranque, y el enlace BLE anda igual en los dos modos, que es deliberado y tiene un
costo de diagnóstico: desde el teléfono los dos modos se ven iguales.

**§8.7, reescrito entero**, con siete subsecciones: la tarjeta como panel de control, las tres vías
de acceso y la regla de no desplegar desde una máquina con una sola interfaz de red, el
procedimiento de cinco pasos con sus tres restricciones (el instalador no se reejecuta, el paquete
tiene que llevar el árbol completo, una bandera puede estar repetida en dos archivos), el
diagnóstico y su límite (el journal no sobrevive a los reinicios por la falta de RTC, y así se
perdió el log de la única prueba en modo producto), el punto de acceso sin gateway ni DNS, el
pipeline de visión como dependencia, y una tabla de deuda operativa declarada.

Las credenciales no se transcriben al documento: se nombra la deuda (rotar lo que se compartió por
chat y la clave que quedó en el historial de git) sin publicar ningún valor.

## 2026-09-18 — Alinear la placa: dos trampas de despliegue, las dos mudas

El objetivo era chico —dejar la placa con los 6 clips del catálogo nuevo y correr el bloque 4 del
QA— y salieron dos formas de romper una placa sin que nada lo diga. Las dos valen más que la tarea.

### 1. El `tar` de macOS deja los `.py` en 0 bytes

Empaquetar el daemon con el `tar` de macOS y extraerlo con GNU tar en la Pi dejó **todos los archivos
del paquete en cero bytes**: nombres correctos, fechas correctas, contenido vacío. El daemon
arrancaba, importaba módulos vacíos, **salía con código 0** y systemd lo reiniciaba en bucle. En el
journal no había ni una excepción: sólo «Started» y «Deactivated successfully», cuatro veces.

Lo que lo hizo visible fue `python -m virovision --help` contestando **nada** con exit 0. Un help
vacío no es un síntoma que uno busque.

Lo que funciona: `scp virovision/*.py placa:…/virovision/`, sin empaquetar. Y la comprobación no es
que los archivos estén, es **que los bytes coincidan de los dos lados** — 128.804 en este caso.

### 2. La tarjeta le gana a la placa en cada arranque

Tras restaurar, la alineación se deshizo sola: volvieron los 10 clips viejos. La causa es el diseño
que se agregó el 17: `modo-red.sh` reinstala los avisos desde `/boot/firmware/announcements-system/`
en **cada** arranque. La placa había reiniciado durante el bucle de fallos, y la tarjeta —que seguía
vieja, porque el lector de la Mac nunca funcionó— ganó.

O sea que **alinear la placa por SSH no sirve**: hay que actualizar `/boot/firmware/`. Y la buena
noticia es que **eso se hace por SSH, sin sacar la tarjeta ni necesitar el lector**: `scp` a `/tmp` y
`sudo install` a `/boot/firmware/…`. Dos días peleando con un lector de tarjetas para algo que no lo
necesitaba.

### Verificado

Tras reiniciar —que es la única prueba que vale, porque el arranque es donde la tarjeta manda—:

- los **6** clips del catálogo suenan sin error;
- los **4** retirados se rechazan con `unknown notice`, que es lo que prueba que el daemon también
  quedó al día y no sólo los archivos;
- la placa volvió sola a modo producto: `ap=True`, `10.42.0.1:8080`, cámara lista.

Del bloque 4 quedó sin repetir **el clip que falta** (`missing notice`): se verificó el 17 contra el
mismo código —`_play_notice` no cambió en este despliegue, sólo se achicó el diccionario— y
repetirlo costaba otro ciclo de bajar y subir el AP sobre una placa que ya estaba en el estado que el
usuario quería.

## 2026-09-18 (cont.) — Una voz por vez: las dos salidas hablando encimadas

Reportado probando en la placa, y es de los hallazgos que sólo aparecen usando: con la salida en
«dispositivo», «Probar audio» arranca por el parlante; cambiando el ajuste a «teléfono» a mitad de la
frase y tocando el botón de nuevo, el celular empieza la misma frase **sin cortar la de la placa**.

**Cada salida sabía interrumpirse a sí misma y ninguna a la otra.** El teléfono llama a
`Speech.stop()` antes de hablar, la placa corta su `aplay` anterior antes de reproducir. Las dos
reglas correctas, y juntas insuficientes. El principio ya estaba escrito en `audio.py` desde el
primer día —«dos voces a la vez es peor que cualquiera de las dos»— implementado dentro de cada
salida y no entre las dos.

La placa gana un comando `hush`, y la regla se aplica en los dos puntos de entrega que ya existían
—`notify` y `deliverReading`— y no en cada llamador: un punto de decisión, no varios que se olvidan
de a uno. Es la misma lección del 16, cuando el ajuste era «dos call sites que se acordaban de
consultarlo».

### Lo que salió mal en el camino, que también enseña

Al desplegar, el daemon no arrancaba: `TypeError: ViroVisionService.__init__() got an unexpected
keyword argument 'hush'`. Había agregado el parámetro al `Core` y a la llamada de `__main__`, y me
olvidé de pasarlo por `gatt.py`, que está en el medio. **Falló ruidosamente, con traceback** — que es
exactamente lo contrario del despliegue de la mañana, donde el `tar` de macOS dejó los `.py` en cero
y el daemon moría en silencio con exit 0. La diferencia entre las dos mañanas es la diferencia entre
un minuto y una hora.

Y el test de «nunca rechaza» atrapó un bug de la propia implementación antes de que llegara a la
placa: el chequeo del enlace para el `hush` había quedado **fuera** del `try`, así que un `isLinked`
que explota tiraba el aviso entero. Se consulta una sola vez y se guarda.

### Verificación

284 tests en la app (3 nuevos: el silenciado en las dos direcciones, y que no se le hable a un enlace
que no existe) y 88 en la placa (2 nuevos: el comando corta, y una placa sin parlante lo ignora sin
error). En el hardware: el comando se acepta, no genera errores y la placa sigue reproduciendo
después del corte. **Que el sonido efectivamente se corte lo tiene que confirmar un oído**, como todo
lo de audio en este proyecto.

## 2026-09-19 — «No se pudo conectar» era mentira, y la placa volvió a ser la Zero

Sesión arrancada a las corridas —había una demo— y terminada con dos defectos entendidos, uno
arreglado y una placa distinta sobre la mesa.

### La placa estaba en modo producto y parecía rota

Primer síntoma: «me conecto por Bluetooth pero no por WiFi». Leerla con `tools/ap.py --status` lo
cerró en un minuto: `ap True`, `ip 10.42.0.1:8080`, credenciales correctas viajando por BLE. Estaba
en modo producto, que es exactamente *no* tener SSH por WiFi. **BLE anda igual en los dos modos**, y
por eso el modo de red es lo último que uno sospecha. Es la misma confusión del 2026-09-17 entrando
por otra puerta: aquella vez la creíamos en desarrollo, ésta la creíamos rota.

### El prompt de WiFi que nunca aparecía, y el que aparecía y mentía

Con el build viejo la app **nunca pedía unirse a la red de la placa**: el arreglo del #94 (la
escritura GATT del aviso pisando la lectura de la característica `wifi`) ya estaba en TestFlight
desde el día anterior, pero el teléfono tenía un build anterior. Actualizando, el cartel apareció.

Y ahí salió el defecto nuevo, que es más interesante: **el cartel aparece, se acepta, el teléfono se
une… y diez segundos después la app dice «no se pudo conectar»**. Quince segundos más tarde vuelve a
preguntar y «a la segunda anduvo» — había estado unido todo el tiempo.

La causa está en la librería: `react-native-wifi-reborn` confirma el join **leyendo el SSID de
vuelta**, sondeándolo 20 veces cada 0,5 s (`RNWifi.m`, `connectToProtectedSSIDOnce`). Leer el SSID en
iOS necesita permiso de ubicación — el mismo que hace que `getCurrentWifiSSID` se cuelgue desde el
2026-09-07 — así que en un teléfono sin ese permiso el sondeo **no puede** tener éxito: espera sus
diez segundos y llama fallida a una conexión que funcionó. El segundo prompt no era un reintento
inteligente: era el latido de `status` de la placa, 15 s después, corriendo `syncNetwork` de nuevo.

Arreglo en **PR #98**: `joinWifi()` devuelve `'joined'` o `'unconfirmed'`, y un join sin confirmar no
se anuncia como fallo — decide `waitForDevice()`, o sea la placa contestando en su IP. Es mejor
evidencia que la cadena del SSID, que iOS ni siquiera entrega. Cuando contesta, la red queda marcada
como unida para que el latido siguiente no vuelva a preguntar. El sondeo previo de SSID baja de 3 s a
1,2 s: sólo evita un prompt redundante y la propia librería repite esa comprobación adentro.
**Quedan ~10 s** (la promesa recién se resuelve cuando la librería termina su sondeo) y eso no se
tocó: pasa de ~25-30 s con dos prompts a ~10 s con uno.

### No había un solo log que mirar

Diagnosticar esto llevó más de lo que debía porque **la telemetría está muda desde el 2026-09-10**:
la tabla `events` tiene 230 filas y la última es de ese día, build `1.0.0+202609091836`. Del 11 en
adelante no llegó ni un `app.start`. Los secrets del repo están puestos (`EXPO_PUBLIC_TELEMETRY_URL`
y el proxy existen, y `EXPO_PUBLIC_SIMULATE_DEVICE` es `0`), así que **por qué dejó de mandar sigue
sin explicación**. Desde el 2026-09-08 la información técnica no está en las pantallas: esa tabla es
el único diagnóstico que queda, y estuvo ocho días apagada sin que nadie se enterara — que es
exactamente el escenario contra el que avisa `app/.env.example`.

### El destino del ómnibus: mecanismo encontrado, causa no

Reportado: la placa dice «Ómnibus 115» y no dice «Luis Braille»; lo mismo con 110 Manga y 526 Malvín.
No es el diccionario de audio: los tres `.wav` están en la placa (147 números + 239 destinos) y se
reprodujeron por SSH para comprobarlo. El mecanismo es `files_to_play()`
(`bus_banner/announcements.py`), que arma `dest/<slug>.wav` con el texto leído y **filtra en silencio
los archivos que no existen**: un destino con una errata no suena y no deja rastro en ningún log.
Reproducido en la Mac sobre `video1.MP4`: una lectura salió `number "102"`, `destination "GIN T
LOUERLES"`, y no existe `dest/gin_t_louerles.wav`.

Lo que convierte esa basura en un nombre válido es el catálogo (`fix_destination`, cutoff 0.65), que
**está** en la placa. Y sobre el frame de humo la Mac lee crudo `'109 P. INDEPENDENCIA'` y anuncia
«109 / Plaza Independencia», o sea que la cadena entera funciona con el paquete al día. La placa
tiene `bus_banner 0.2.0` con `rel_y=0.12`, el margen vertical de antes del 2026-09-16 (hoy 0.06, más
dos commits de crop posteriores). Eso castiga al renglón chico —el destino— pero el barrido medido
dice 0.819 contra 0.812: **un punto, no un apagón**, así que explica una parte y no todo. Quedó sin
cerrar por decisión del usuario, que tenía una demo.

### La placa volvió a ser la Zero 2 W

Al final de la sesión volvió la **Raspberry Pi Zero 2 W** y se fue la 3 B+ prestada, que cubrió los
diez días del CSI roto (2026-09-09 → 2026-09-18). Es otra unidad —otra dirección BLE— y **su cámara
responde**, así que este CSI está sano. Verificado por BLE y por SSH: tiene el daemon del repo
**byte a byte** (129 508 bytes en los 17 `.py`, con el `hush` del #97 incluido), los avisos completos
y el catálogo.

Lo que cambia para siempre, y por eso se tocó la documentación: **la Zero no tiene puerto Ethernet**.
El camino que `placa-acceso.md` recomendaba primero —cable directo Mac ↔ Pi, que funciona con el AP
arriba— deja de existir mientras la placa sea ésta. El orden nuevo es: `tools/ap.py` por BLE (5 s, no
persiste), `SIN-AP` en la microSD (persistente), o entrar al AP desde una máquina con dos interfaces.
Queda anotado como candidato **sin probar** el gadget Ethernet por USB (`dtoverlay=dwc2` +
`modules-load=dwc2,g_ether`), que sería el reemplazo natural del RJ45 y se configura desde la tarjeta.

Y una consecuencia que va para arriba: **vuelven a valer las mediciones BLE del ADR 0003**, que son de
esta radio (BCM43438, BT 4.2, sin Data Length Extension) y que la 3 B+ no podía reproducir. El aviso
del ADR que decía «no se pueden repetir en la placa que está en uso hoy» quedó enmendado en vez de
borrado: la 3 B+ puede volver.

## 2026-09-20 — Conectarse era lento y pedía permiso: tres causas, ninguna en el radio

Sesión abierta con un reporte de uso, no con un bug: «la conexión con la placa viene siendo tediosa».
BLE tarda en conectar; una vez conectado, el WiFi tarda mucho más, suele fallar al primer intento y
vuelve a pedir permiso para unirse a la red de la placa. Lo que se quiere: una primera conexión
fluida y, después de ésa, que cerrar y abrir la app conecte solo, sin ningún cartel. Con la Zero 2 W
de vuelta desde ayer. La rama `fix/wifi-join-retry` (PR #98, cerrado «para rehacerlo de cero») ya
tenía la mitad del diagnóstico; esta sesión es ese rehacer.

### 1. La placa anunciaba cada 1,28 s

Lo primero fue leer la placa en vez de suponer. `tools/ap.py --status` la mostró en modo producto,
sana; se le bajó el AP por BLE para entrar por SSH y leer `debugfs`:
`adv_min_interval` = `adv_max_interval` = **2048**, o sea 1,28 s — el valor por defecto del kernel,
que nadie había tocado (la unidad fijaba el intervalo de *conexión* y no el de *anuncio*). Un
teléfono sólo encuentra la placa cuando atrapa un anuncio, y la conexión directa al identificador
recordado del 2026-09-13 también espera uno: ese intervalo era un piso debajo de todas las conexiones.

Medido desde la Mac (mismo CoreBluetooth que el iPhone), seis búsquedas por intervalo, con el AP
arriba porque así se usa: con 1,28 s, **11,5 s · 3,1 s · 10,8 s · no apareció en 20 s · 1,6 s · no
apareció en 20 s**; con 100–152,5 ms, doce búsquedas entre **1,9 y 10,3 s, ninguna fallida**. Los
valores de la Mac son altos en sí y no bajaron tanto como esperaba; se descartó que fuera la
coexistencia WiFi/BT de la Zero midiendo con el AP apagado (mismo rango: 1,3–10,6 s), así que es el
escáner de macOS, que entrega periféricos con pereza. Lo que la Mac mide bien es la cola, y dos de
seis búsquedas que fallan es exactamente «falla al primer intento». El número del iPhone lo dará
`ble.connected.ms`. La unidad fija ahora 160–244 (100–152,5 ms; 152,5 está
en la lista de intervalos para los que Apple afina su escáner) en el mismo `ExecStartPre` de
`debugfs`. **Desplegado en la placa** por SSH y verificado con `btmon`: el controlador recibe
`Min advertising interval: 100.000 msec / Max: 152.500 msec`.

De paso, un desvío del repo: la unidad instalada en la placa tenía `EnvironmentFile=-/etc/default/virovision`
y `$VIROVISION_ARGS` (donde viven `--bus-model` y `--bus-labels`) y la del repo no. Un despliegue
de la unidad del repo habría borrado el detector en silencio. Ya están iguales.

### 2. Preguntar el SSID era pagar 3 s por una respuesta que nunca llegaba

La app, antes de pedirle al sistema unirse, leía el SSID actual «para no volver a pedir el cartel».
En iOS leer el SSID exige permiso de ubicación, que la app no pide a propósito: sin él la librería
no contesta y la app pagaba **3 s de timeout en cada conexión**, para después llamar al join igual.
Y el join, del lado de la librería, se confirma leyendo el SSID veinte veces cada 0,5 s: mismo
permiso, así que **no podía confirmar nunca** y a los diez segundos llamaba fallido a un join que
anduvo (el hallazgo del 2026-09-18). Ésas eran las dos mitades de «tarda mucho y falla al primer
intento».

La decisión (ADR 0003, act. 2026-09-20): **la única prueba de red que la app acepta es que la placa
conteste `/health` en su IP**. No necesita permiso, tarda ~50 ms y prueba lo que importa.
`reachDeviceNetwork` (`services/wifi/join.ts`, puro, con reloj y sondeo inyectables) sondea primero:
si la placa contesta, la red está lista y al sistema no se le pide nada — el «sin cartel la segunda
vez». Si no, pide el join **y sigue sondeando en paralelo**: la red se declara lista en cuanto la
placa contesta, no cuando la librería termina sus diez segundos; de la promesa del join sólo se
escucha un rechazo real (cancelar, contraseña inválida), que corta la espera al instante. Ocho tests
fijan la política. `currentSsid` y `waitForDevice` se fueron.

### 3. La app olvidaba la red

`disconnectFromSSID` en la librería es `removeConfigurationForSSID`: al desconectar a mano o al bajar
el AP, la app **borraba** la red guardada, y la siguiente conexión partía de cero con su cartel. iOS
muestra ese cartel cada vez que se llama `applyConfiguration` fuera de la red (que la configuración
exista no lo evita, visto el 2026-09-19), así que la única forma de no verlo es no llamar — y para
eso la red tiene que seguir guardada. **La red no se olvida nunca**; `leaveWifi` se fue.

### Lo que no se cambió, y por qué

- **No se pide permiso de ubicación.** Habría hecho que la librería confirme en menos de un segundo,
  pero es un permiso más que explicarle a una persona ciega por un string que ya no necesitamos.
- **El intervalo de conexión** ya estaba en 7,5–15 ms (la unidad lo fijaba), y la Mac coalesce
  anuncios, así que el número «real» de descubrimiento desde un iPhone sigue sin medirse: lo dirá
  `ble.connected.ms` en la tabla cuando la telemetría vuelva.
- En `DeviceProvider`, los dos disparadores de la comprobación de red (la conexión y cada `status`)
  pasan por un solo `ensureNetwork`: una comprobación en vuelo no se reinicia ni por el latido ni
  por la conexión, porque reiniciarla era pedirle al sistema un segundo cartel encima del primero.

**Sin probar en el teléfono.** La prueba está escrita en `docs/PROJECT-STATUS.md` (traspaso): un
solo cartel la primera vez, ninguno al reabrir, y `wifi.ready` con `via: 'already'` en la tabla.

## 2026-09-22 — Por qué el modo ómnibus no leía: la caja del ómnibus vetaba el cartel

Sesión abierta con un reporte de uso, no con un bug: «no me está gustando mucho cómo funciona, y no
sé si es por cómo está entrenado o por cómo lo corremos». Tres síntomas, ninguno igual al otro: a
veces lee sólo el número o sólo el destino, a veces tarda mucho en detectar el ómnibus, y a veces
—con el video del 115— lo dice entero de entrada. Termina con la respuesta medida: **era cómo lo
corremos**, y quedó leyendo «115, Luis Braille» **1,6 s** después de que el sensor ve el ómnibus, en
la Zero 2 W.

Dos ramas: `fix/read-the-sign-without-a-bus` en el repo de Magalí Dellapiazza ([PR #4](https://github.com/MagaliDellapiazza02/bus-banner-recognizer/pull/4),
en cascada sobre el #3 y el #2) y `feat/bus-mode-timeline` acá.

### Primero, poder ver

El journal dejaba tres clases de línea —«hay un ómnibus», «read in N ms», la línea— y ninguna forma de
decir dónde se fueron los segundos entre que el ómnibus entra al cuadro y la línea se dice. Con eso,
un detector lento y un lector lento se ven iguales. Ahora cada track deja una línea de nacimiento con
la altura del ómnibus y la del cartel, una por segundo mientras no se leyó, una por intento de lectura
con el tamaño del recorte, y una de cierre que dice si llegó a anunciarse; todo fechado desde que el
sensor vio ese ómnibus por primera vez.

**Sin eso no se resolvía nada de lo que sigue**: las tres corridas del mismo video daban tres
resultados distintos y el log era el mismo silencio.

### El hallazgo: una caja mala de ómnibus veta un cartel bueno

Con el modelo de dos clases en el sensor, la línea no se leía nunca. El log dijo por qué:

- el sensor reportaba **el cartel del 115 en casi todos los cuadros** (56 a 80 px de alto, confianza
  hasta 0,80, aspecto 3 a 4,5): perfectamente legible;
- las únicas cajas `bus` eran **la pantalla entera** donde se reproducía el video (759x1007 px de
  766x1024, confianza 0,35), parpadeando en cinco tracks para un solo ómnibus;
- `pick_banner` exige el cartel en la mitad superior de la caja del ómnibus. Con esa caja la mitad
  superior terminaba en y=383 y el cartel estaba en y≈490, así que **lo descartaba** y mandaba a leer
  la franja superior del ómnibus —el techo de la pantalla—: vacía, 1 a 2,6 s por lectura en la única
  cola de OCR, adelante del único recorte bueno.
- En la tercera corrida no llegó **ninguna** caja `bus`, y como los tracks nacen sólo de cajas `bus`,
  no se intentó nada en 23 s.

El diseño asumía que la caja del ómnibus era la mitad confiable (COCO, confianza 0,9) y el cartel la
frágil. **Con este modelo es al revés**, así que ahora el cartel puede sostenerse solo: una caja que
cubre más del 80 % del cuadro se descarta; un cartel ancho que ninguna caja reclama se lleva una caja
propia construida a su alrededor; si el ómnibus más grande no muestra cartel se lee el más grande que
sí lo muestre; y con clase de cartel en el sensor la franja superior no se lee nunca.

Simulado en la Mac con los pesos de dos clases: video2 lee **115, LUIS BRAILLE a 0,1 s**, video1 lee
**102, GTA DE LOURDES a 0,6 s**, video3 sigue sin leer (20 s de ómnibus sin cartel utilizable).

### Lo que rompí y hubo que deshacer

Para detectar una cámara muda le puse un plazo al `capture_request` (2 s, tres strikes, reiniciar).
Fue peor que el problema, y lo midió la propia placa:

- **picamera2 convierte cada llamada en un job de una cola, y un plazo vencido no lo cancela**: queda
  ahí y se come el frame siguiente. Cada timeout dejaba un huérfano más.
- **El primer frame después de arrancar la cámara tarda 3,7 s** (medido: el firmware del `.rpk` sube
  al sensor), así que el plazo de 2 s saltaba en cada arranque.

Resultado: la cámara trabada para todo, **incluida la foto de supermercado** — que es el error que el
usuario reportó desde la app («the device did not answer in 4 s»). Ahora la captura vuelve a esperar
sin plazo y un **vigilante en su propio hilo** reabre la cámara tras 12 s sin un frame; tiene que ser
otro hilo porque el de frames, cuando la cámara calla, está bloqueado adentro de `capture_request` y
no puede notar nada — cerrar el sensor desde afuera es lo que lo destraba.

De paso se midió lo que faltaba saber de la cámara: **quieta no se duerme**. Sesenta segundos sin que
nadie pida un frame y el siguiente llega en 1 ms.

### Un diagnóstico que inventaba un problema

La línea por cuadro informaba **el cartel más alto de todo el cuadro** contra la caja de cada track,
así que un cartel de otro ómnibus —que su propio track estaba leyendo perfectamente— aparecía como
rechazado. Informa sólo el cartel cuyo centro cae dentro de ese ómnibus, y dice cuál de las dos reglas
lo rechazó, si alguna. Quedó como test: un diagnóstico que inventa un problema es peor que ninguno.

### Medido en la placa (Zero 2 W, video del 115)

| Qué | Cuándo |
|---|---|
| El sensor ve el ómnibus | 0 |
| Primera lectura (932 ms de OCR) | 1,0 s — cruda: `E s LUS TALLE` |
| Segunda lectura (583 ms) | 1,6 s — cruda: `5 LUS TALLE` |
| «Ómnibus 115, Luis Braille» | **1,6 s** |

Y el latido: **75 frames cada 5 s, con detecciones en el 95 %**.

**Lo que esto deja a la vista es que el techo está en el reconocedor.** Ninguna de las dos lecturas
crudas era buena: lo que dijo «115, Luis Braille» fue la reparación contra el catálogo de la STM.
Funciona porque las líneas son un conjunto finito, pero con una línea que no esté en el catálogo no
hay red.

### Los repos no se atan al orden de merge

`signs_expected` sólo existe en `bus_banner` desde el PR #4, y el daemon instala ese paquete como
wheel **sin versión fijada**: una placa con el paquete publicado se habría encontrado con un keyword
inesperado y el modo ómnibus no habría arrancado. El daemon mira la firma: con el paquete nuevo el
cartel se sostiene solo, con el viejo el modo funciona como antes y lo dice en el journal.

### Operación

- **El journal sigue sin sobrevivir al reinicio** y hoy costó caro: el log del error de supermercado
  se perdió porque la placa se apagó antes de leerlo. Es el pendiente del 2026-09-14, y ya mordió.
- Desplegar por hotspot de teléfono necesita más de 8 s para abrir SSH (la placa contesta pings en
  20 ms igual): `deploy_pi.sh` acepta `SSH_TIMEOUT`.

### Verificación

94 tests + 2 skipped en `hardware/raspi` y 70 en `bus-banner-recognizer`, todos en verde. En la placa:
click, vigilancia, línea dicha a 1,6 s, latido con frames, y la foto de supermercado en 35 ms.

### Apretar el botón recién prendida ya no es silencio

Cierre del día, a pedido del usuario. El modo ómnibus tarda decenas de segundos en estar listo después
de prender la placa —es lo que demora en cargar el OCR— y el botón contestaba esa ventana con **nada**.
Para alguien que no ve la pantalla, un dispositivo que no dice nada es indistinguible de un dispositivo
muerto, y es lo primero que pasa al encenderlo.

Ahora dice «Modo ómnibus. Preparando la lectura, esperá unos segundos», **antes** de ponerse a
construir: dicho después llegaría junto con la respuesta que venía a anticipar. Las dos mitades, como
cada lectura: el clip cuando la salida es el dispositivo, y el evento siempre, para que un teléfono
que esté escuchando lo diga él. Va con los modos y no con las fallas que reporta el teléfono: no es la
placa en problemas, es la placa que todavía no está lista, y nada del canal de avisos está roto
mientras suena. Una placa desplegada antes de que el clip existiera se queda callada en vez de negarse
a entrar al modo.

**Una trampa nueva de operación, que costó la primera verificación**: la tarjeta es la fuente de verdad
de los avisos (`modo-red.sh` instala desde `bootfs` y **borra del home lo que la tarjeta no trae**), y
la partición es FAT. Copiar el `.wav` a `/boot/firmware/announcements-system/` y que la placa se apague
sin cierre limpio deja la escritura sin bajar al medio: al arrancar, la tarjeta no lo tiene, y el
sincronizador se lleva puesta también la copia buena del home. El síntoma fue `missing notice:
bus_warming_up.wav` por BLE. **Después de copiar a la tarjeta, `sync`** — y mejor, reiniciar con
`sudo reboot` en vez de cortar la corriente.

Verificado en la Zero 2 W manejando el `BusWatcher` del propio daemon: `ready=False`, el clip suena
desde `announcements/system/`, el evento sale, y recién entonces empieza la construcción.

### El destino se leía y se tiraba: dos fallas en el camino placa → teléfono

Prueba real del usuario al final del día: «detecta el número perfecto pero no dice el destino nunca, y
nunca dice "se acerca un ómnibus"». El journal contestó las dos en una línea cada una, y **ninguna era
el OCR**: las lecturas estaban completas (`Bus 306, CASABO` a 2,9 s; `Bus 115, LUIS BRAILLE` a 1,2 s).
Un minuto antes de la prueba la app había mandado `audio → phone`, así que todo lo que el usuario
escuchó lo dijo el teléfono — y ahí estaban las dos fallas.

- **El destino llegaba al teléfono y se descartaba.** La placa manda `detail: "LUIS BRAILLE"` en el
  evento BLE desde que el evento se diseñó; el tipo `Detection` de la app **no tenía ese campo** y el
  formateador decía `Línea ${label}`. Se perdía la mitad que distingue dos ómnibus de la misma línea.
- **«Se acerca un ómnibus» era imposible de escuchar en el teléfono.** Era el único anuncio que la
  placa reproducía **sin emitirlo**: con la salida en teléfono `_speak` se calla por elección del
  usuario y la app no tenía nada que decir. El evento existía en el log (19:02:49) y no salía al cable.

Las dos eran invisibles en el journal porque la placa hacía su mitad bien. Es el mismo patrón que ya
mordió con los avisos de sistema: **un camino de varios eslabones donde el eslabón que se corta no
deja rastro**. Lo que lo destrabó fue mirar `audio → phone` en el log y preguntarse quién estaba
hablando.

Aclaración que quedó del reporte: **que a veces no diga «se acerca un ómnibus» está bien**. Si la
línea se decide antes de que el track se confirme —pasó, 1,2 s— la frase se omite a propósito: decirla
después de «115, Luis Braille» es contar algo que el usuario ya sabe.

## 2026-09-23 — La cámara trabada dejaba muda a la placa, el journal vivía en RAM y la telemetría llevaba dos semanas apagada

Reporte de uso: el modo supermercado daba «el dispositivo no pudo mandar la foto en menos de 4 s» y el
modo ómnibus no andaba. Rama `fix/camera-hang-and-telemetry`.

### Primero: la placa no contestaba ni con error

Con la placa en modo producto, sin SSH, se la probó por BLE desde la Mac (un script con los comandos
`photo` y `mode`, sin el teléfono): el `photo` se aceptaba y **no volvía nada** en 15 s —ni bytes ni
error— y en modo ómnibus pasaban 45 s sin un solo evento. `capture_jpeg` tiene un plazo de 8 s, así
que un silencio total sólo podía salir de un `_restart` colgado: cerraba la cámara **con el lock de
captura tomado**, y un sensor trabado se queda en `picam.stop()` para siempre. Cada foto posterior
esperaba ese lock, en silencio.

Arreglo (`camera.py`): el cierre corre en su propio hilo con plazo de 10 s, y si no vuelve **el proceso
termina** para que systemd levante uno limpio (`Restart=always`): mientras el handle viejo vive,
libcamera no deja reabrir el sensor, y un proceso que muere es lo único que lo libera. Y la foto toma
el lock con plazo: detrás de un reinicio falla diciendo por qué en vez de esperar.

**Quedó confirmado en la prueba real, sin buscarlo**: el usuario desenchufó el cable de la cámara sin
querer, libcamera reportó `Camera frontend has timed out!`, el vigilante del modo ómnibus intentó
reabrirla a los 13 s, el cierre se colgó —exactamente la hipótesis— y a los 10 s el daemon se
reinició solo. Antes de esto, la placa habría quedado muda hasta que alguien la desenchufara. Lo que
dispara la traba original sigue sin saberse: recién arrancada no se reprodujo en 10 minutos de fotos y
modo ómnibus, con y sin AP.

### El journal vivía en RAM

La nota vieja lo atribuía al salto de reloj de una placa sin RTC. No: Raspberry Pi OS trae
`/usr/lib/systemd/journald.conf.d/40-rpi-volatile-storage.conf` con `Storage=volatile`, y
`/var/log/journal/` existía vacío. Un drop-in en `/etc` (`Storage=persistent`, tope 64 MB) lo gana;
está en `setup.sh` y aplicado en la placa. Ya rindió en la misma sesión: la prueba del usuario se leyó
entera **después** de reiniciar, con tres arranques en `journalctl --list-boots`.

### La telemetría no registraba nada desde el 2026-09-10

La tabla `events` tenía su último evento a las 01:54 UTC del 2026-09-10; la función `telemetry` se
desplegó a las 01:58, cuando se renombró desde `telemetria`. La URL configurada —el secret
`EXPO_PUBLIC_TELEMETRY_URL` y el `app/.env` local— seguía apuntando a `/telemetria`, que ahora da
404. La cola reintenta tres veces y descarta, así que fallaba en silencio. Se corrigió el secret y el
`.env`; **vuelve con el próximo build de TestFlight**. Es la misma trampa que ya advierte la derivación
en `config.ts`: una URL armada a mano que se desincroniza del nombre real.

### «Línea… (silencio)… Ciudad Vieja»

Del log de la prueba: algunas lecturas se decidieron **sin número** (`Bus CIUDAD VIEJA`, `Bus
CIUDADELA`). La placa manda `label: ""` y el formateador de la app decía `Línea ${label}, ${detail}`:
la pausa donde el usuario espera un número que no llega. Ahora dice sólo el destino, igual que
`phraseBusReading`. El parlante de la placa ya lo resolvía (tiene un clip propio para «sin número»).

### Lo que el log dice del modo ómnibus, sin tocar

- 115 a 1,2 s y 1,7 s, bien. **El techo es la cola única de OCR**: en una escena con varias cajas se
  llenó de lecturas de carteles basura (`P`, `T`, `.`, vacías) de 0,7 a 1,5 s cada una, y el cartel
  bueno esperó atrás; el track 12 tardó 16,8 s. No se ajustó el umbral: ni la confianza ni el aspecto
  del cartel separan buenos de basura en este log (uno de 0,84 salió vacío, uno de 0,62 se leyó bien),
  y fijarlo con una corrida sobre un video es ajustar al set.
- **Una línea equivocada**: `12 NEPENDENC` se decidió como `Bus 2, NEPENDENC`. Decir una línea
  incorrecta es peor que no decir nada; es de la reparación contra el catálogo en `bus-banner-recognizer`.

### Operación

- **El conector CSI no es hot-plug**: tras desenchufar y volver a enchufar la cámara, el daemon
  arranca diciendo `camera ready` pero cada buffer da `Input/output error`, y el estado BLE dice
  `camera: true`. Sólo un reinicio de la placa la recupera.
- Recordatorio que costó una vuelta: **modo desarrollo = `SIN-AP` = sin AP** (la placa en la WiFi de
  casa, con SSH); **modo producto = AP** (el teléfono se une a «ViroVision»). Para probar con el
  teléfono como se usa, modo producto; el journal persistente permite leer la prueba después.

### Verificación

101 tests + 2 skipped en `hardware/raspi`; en `app`, lint, typecheck y 298 tests. En la placa: fotos
y modo ómnibus con y sin AP, el reinicio automático ante la cámara desconectada, y la foto de nuevo
después de reiniciar.

## 2026-10-05 — «No la encuentra ni por BT ni por WiFi»: el Bluetooth estaba bloqueado por rfkill

Reporte: placa prendida hace rato, la app no la encuentra. Sesión abierta para repasar toda la
conexión; terminó primero en una caída total.

### Diagnóstico

La Mac veía 123 dispositivos BLE y ninguno era la placa: no anunciaba. Sin BLE no hay `tools/ap.py`,
así que se entró por la microSD: `SIN-AP` y el perfil `Iphone de Juanlu` que ya estaba en `bootfs`,
con la Mac en el mismo hotspot. La placa apareció en `172.20.10.3`.

El journal (persistente desde el 2026-09-23, y rindió) mostró al daemon en bucle: cada ~5 s
`adapter.set_powered(True)` → `DBusError: Failed`, `Restart=always`, otra vez. `bluetoothctl show`:
`PowerState: off-blocked`. **El Bluetooth tenía un bloqueo rfkill por software** y `systemd-rfkill`
lo reponía en cada arranque desde `/var/lib/systemd/rfkill/platform-soc-amba-3f201000.serial:bluetooth`
(un `1`). Quién lo bloqueó primero no se sabe; lo que importa es que una vez guardado sobrevive a todo.
`setup.sh` tenía `rfkill unblock bluetooth || true`, que nunca hizo nada: el binario `rfkill` no
está instalado en Raspberry Pi OS Lite, y el `|| true` se tragaba el error.

### Arreglo

- `virovision.service`: un `ExecStartPre` que pone en 0 el `soft` de cada rfkill de tipo bluetooth
  por sysfs, en cada arranque del servicio.
- `setup.sh`: lo mismo por sysfs en vez del binario que no existe.
- `__main__.py`: si `set_powered` igual falla, el daemon sale con un mensaje que nombra rfkill en
  vez de un traceback con `Failed`.

Desplegado en la placa (bytes verificados) y probado a propósito: se bloqueó el Bluetooth
(`off-blocked`), se reinició el servicio y volvió solo a `on`, anunciando; `tools/ap.py --status`
la encuentra desde la Mac.

### Lo que quedó

- **La cámara no se detecta**: `rpicam-hello --list-cameras` → «No cameras available!», y el kernel
  ni la sondea. Es físico (cinta o conector): apagar y reasentar.
- **La placa volvió a modo producto** al final: `SIN-AP` se borró por SSH desde `/boot/firmware`
  (sin sacar la tarjeta) y, tras reiniciar, `tools/ap.py --status` la mostró con `ap True` en
  `10.42.0.1`. Alineada con `staging` salvo `camera.py`, que es el del #105 (más nuevo).
- El reloj de la placa estaba congelado en el 2026-09-23 (sin RTC, sin NTP mientras no tuvo red):
  las fechas de `journalctl --list-boots` de esos días no son reales.
- **La tarjeta ya tiene Ethernet por USB configurado** (`dtoverlay=dwc2` + `modules-load=dwc2,g_ether`)
  y sigue sin probarse: sería la entrada que no depende de ninguna WiFi.
- Del repaso de la conexión, sin tocar todavía: (1) **la placa anuncia recién al final del arranque**,
  después de la cámara y del AP con sus reintentos: cualquier traba ahí la deja invisible (el mismo
  efecto que hoy, por otra puerta). Anunciar primero. (2) La app reintenta con espera creciente
  hasta 30 s, sumando hasta medio minuto después de que la placa ya está; en iOS un `connect` sin
  timeout al identificador recordado se cumple solo al primer anuncio. (3) La telemetría sigue muerta
  hasta el próximo build de TestFlight (el último es del 2026-09-22; la URL se corrigió el 23).

## 2026-10-06 — Visible primero, lento después: la placa anuncia antes de la cámara y del AP

Continuación del 2026-10-05: del repaso de la conexión quedaban dos demoras sin tocar.

### La placa anunciaba al final del arranque

`__main__` abría la cámara —con el IMX500, cargar el detector tarda alrededor de un minuto después
de un arranque, según el propio `camera.start`— y levantaba el AP —con reintentos de 0+5+10+20+30 s—
**antes** de registrar el anuncio. Todo ese tiempo la placa estaba prendida, con el GATT listo, e
invisible para cualquier teléfono. Y cualquier traba en esos pasos la dejaba invisible para siempre:
el mismo efecto que el rfkill del día anterior, por otra puerta.

Ahora anuncia en cuanto el servicio está registrado. La cámara arranca en segundo plano
(`_bring_camera_up`) y el AP después. Mientras la cámara arranca:
- una foto por HTTP contesta **503** (`CameraNotReady`), no un 500 que parece un crash;
- un toque al modo ómnibus dice «preparando la lectura» y el modo empieza solo cuando la cámara
  está (`Core.camera_ready`). `starting` se mira **antes** que `available`, porque el handle del
  sensor existe a mitad del arranque, cuando todavía no hay frames;
- `status` se empuja apenas sube el AP y apenas está la cámara, no en el próximo latido de 15 s.

Medido en la placa (sin cámara conectada): del `Started virovision.service` al anuncio, **7,4 s →
1,7 s**. Con la cámara conectada la diferencia suma el minuto de carga del detector, que ya no
precede al anuncio. Falta medir eso con la cámara puesta.

### La app esperaba a ciegas entre intentos

Las pausas entre intentos de conexión crecían a 20 y 30 s; cada intento ya escucha hasta 30 s
(conexión directa al identificador recordado + escaneo), así que la pausa es tiempo en que nadie
busca. Una placa que terminaba de arrancar durante una pausa esperaba al próximo intento. Tope en
5 s (`RETRIES_MS = [1, 2, 3, 5] s`).

### Pendientes

- Medir el arranque con la cámara conectada y ver el `ble.connected.ms` real en la telemetría, que
  vuelve con el build del #105.
- La idea de dejar un `connect` sin timeout al identificador recordado (iOS lo cumple solo al primer
  anuncio) quedó sin hacer: con un identificador viejo nunca escanearía. Con pausas de 5 s rinde
  menos de lo que costaría.

## 2026-10-06 (cont.) — Los 15 s entre el «OK» del cartel y la red lista, desarmados

Reporte: Bluetooth lento y, tras aceptar el cartel de la WiFi, ~15 s hasta conectar; reabrir la app
después conectó rápido. **La telemetría volvió** (build `202610052158`, el del #105) y es lo que
permitió desarmarlo. Para leerla: un token personal de la cuenta de ViroVision en
`~/.config/virovision/supabase-token` y `SUPABASE_ACCESS_TOKEN=$(cat …) supabase db query --linked`
(la CLI de la Mac está logueada en otra organización).

- **El Bluetooth no fue lento**: `ble.connected` 1,6 s, 0,4 s, 1,5 s y 1,7 s en las cuatro sesiones.
- Las reaperturas: `wifi.ready` en 0,14–0,45 s, `via: already`, sin cartel. Eso ya anda.
- **La WiFi de la primera: 15,8 s**, `via: joined`. Cruzado con el journal de la placa (que atrasaba
  140,4 s: en modo AP no hay NTP; se alineó con el instante de la conexión BLE):

| tramo | duración |
|---|---|
| `wifi.joining` → cartel aceptado | 3,6 s (la persona) |
| OK → `AP-STA-CONNECTED` + 4-way | 3,3 s (iOS) |
| asociado → primer `DHCPDISCOVER` | **5,2 s** |
| DISCOVER → `DHCPACK` | 1,1 s |
| `DHCPACK` → primer `/health` que contesta | **2,5 s** |

El último tramo es de la app: cada sondeo durante el join tenía tope de 3 s, y uno mandado antes de
tener IP sólo termina al vencer. Baja a 1 s (`joinProbeTimeoutMs`).

El de 5,2 s **era de la placa, pero no de la radio**. Se repitió la unión desde cero (olvidar la red
en el iPhone) con `tcpdump` en `wlan0` y los relojes ya alineados: el `DHCPDISCOVER` llegó a la
interfaz **90 ms** después de asociarse el iPhone, y la oferta salió **3,0 s** después. Es el *ping
check* de dnsmasq: antes de ofrecer una dirección le hace ping y espera hasta 3 s (se ven las tres
consultas ARP por la dirección candidata). dnsmasq anota el DISCOVER recién al decidir, por eso la
primera vez aparecieron «dos en el mismo milisegundo». Se descartó primero el ahorro de energía (ya
en `wifi.powersave = 2`) y después la coexistencia BT/WiFi, que era la sospecha anterior.

Arreglo: `no-ping` en `dnsmasq-shared.d` (en `setup.sh`, que de paso reemplaza el archivo con el
nombre viejo en español que la placa todavía tenía). Repetida la prueba: **oferta en 5 ms**.

| tramo | antes | con `no-ping` |
|---|---|---|
| OK → asociado (iOS) | 5,6 s | 5,8 s (con un `AP-STA-POSSIBLE-PSK-MISMATCH` primero) |
| asociado → DISCOVER (iOS) | 0,09 s | 1,1 s |
| DISCOVER → OFFER (placa) | **3,0 s** | **0,005 s** |
| OFFER → ACK (iOS) | 1,05 s | 1,02 s |
| ACK → `/health` (sondeo ARP de iOS, RFC 5227) | 1,85 s | 1,9 s |
| **OK → red lista** | **11,7 s** | **10,4 s** |

Lo que queda (~10 s) es todo de iOS, y pasa **una vez por teléfono**: las reaperturas dan
`via: already` en menos de medio segundo. El `PSK-MISMATCH` del primer intento queda anotado sin
explicar.

De paso: **la cámara volvió** y, con el arranque nuevo, el anuncio salió 1,8 s después del
`Started` y la cámara con el detector quedó lista 4 s después — no el minuto que temíamos.

## 2026-10-06 (cont. 2) — «Se perdió la conexión» al prender la placa: el daemon congelado por OpenCV

Prueba del flujo entero (apagar, prender, conectar) en dos escenarios. **B** (abrir la app con la
placa ya arrancada): BLE en 1,3 s. **A** (la app abierta esperando mientras la placa arranca): el
teléfono la encontró a los 6 s del anuncio, la conexión quedó colgada 31 s, se cortó y el reintento
conectó en 1,5 s. La telemetría lo mostró como `ble.connected` con 46,8 s y `firmware: null` en el
mismo milisegundo que `ble.lost`.

### Diagnóstico

Reproducido desde la Mac reiniciando la placa en frío y leyendo `status` cada segundo con bleak
(macOS se rinde a los 5 s; iOS, a los 30 del timeout ATT). El journal mostraba al daemon **sin una
línea durante 13–17 s** después de `camera ready`, y luego varios `central connected/disconnected`
en el mismo instante: el event loop, que es el que le contesta a BlueZ, estaba congelado.

**Lo agravó el #107**: antes la placa cargaba el modo ómnibus antes de anunciar y en esa ventana era
invisible; ahora anuncia primero y el teléfono llegaba justo al congelamiento. La «rotación de
conexiones BLE durante el arranque» del 2026-09-14 era esto mismo, más chico.

Lo que se descartó en el camino, midiendo cada vez:
- el chequeo `bus_watcher.available` (importa `bus_banner` y `rapidocr`): 0,3 s, inocente; igual pasó
  a un executor;
- precalentar la caché de disco desde otro proceso: corrió el congelamiento de lugar, no lo sacó —
  con la caché caliente seguía;
- el OCR en un executor: no sirve, armar las sesiones de onnxruntime retiene el GIL.

Las dos causas reales, medidas con `python -X importtime` en la placa:
1. **`import cv2` tarda 13 s**, con caché fría o caliente: es el `python3-opencv` de Debian, que
   enlaza 380 librerías (VTK, OpenGL…). Lo importa `bus_banner.crop`.
2. **Las tres sesiones de onnxruntime** del OCR, 10–20 s más con el GIL tomado.

### Arreglo

- **OpenCV headless** (`opencv-python-headless>=4.10,<5` en `requirements-bus.txt`, con `--no-deps`
  para no tocar el numpy de apt que usa picamera2): **0,7 s**.
- **El OCR en su propio proceso** (`virovision/ocr_worker.py`, `OcrProcess`): misma interfaz `read`
  que `bus_banner.ocr`, así que el repo de Magalí no cambia; `spawn` y no `fork` (el daemon tiene
  hilos); timeout de 10 s por lectura y un proceso nuevo si el anterior murió o se colgó; si no
  arranca, el OCR vuelve a armarse en el daemon como antes.

Medido en arranque en frío: **ninguna lectura fallida** (peor, 1,6 s), contra dos cortes de 5 s de
macOS / uno de 30 s de iOS antes. En la placa: foto por HTTP (19,5 KB en 146 ms), modo ómnibus a 15
fps sin errores, y el OCR real a través del proceso leyendo «115 LUIS BRAILLE» (0,97) en ~1,1 s.

### Revisión (tackle-review, 4 rondas, opus + sonnet)

Dos majors compartidos y dos más que ya existían antes de este cambio, todos arreglados con tests
(los de concurrencia, verificados quitando el arreglo: fallan sin él):
- `warm_up` y un botón durante el arranque armaban **dos procesos de OCR** a la vez → lock en `_build`.
- Un hijo que se colgaba o moría armando el motor caía al fallback **dentro del daemon** — el
  congelamiento que esto evita, y en 512 MB el que muere suele ser por memoria → `OcrEngineFailed`.
- Dos `start()` superpuestos (ómnibus, otro modo, ómnibus, dentro de un armado en frío) lanzaban
  **dos juegos de hilos** sobre la cámara → `start()` entero bajo el lock (RLock).
- Salir de ómnibus durante un armado en frío **no lo cancelaba** → `_wanted`, que `stop()` baja sin
  esperar el lock; el core llama a `stop` siempre que se sale de ómnibus.

Más: el proceso se registra antes de arrancar (el apagado lo puede cortar), espera tras dos caídas
en 60 s, `is_available` sólo localiza paquetes (`find_spec`). Codex no corrió (modelo no habilitado
para la cuenta) y haiku cortó por el límite de gasto. **Queda sin aplicar** una propuesta: que un
segundo `start` no espere el lock — lo toma también `warm_up`, y sin esperar nadie arrancaría el modo.

Repetido el arranque en frío con el código revisado: **ninguna lectura lenta** (140–200 ms todas),
OCR listo a los 44 s del arranque, modo ómnibus a 15 fps.

### Pendientes

- Repetir el escenario A con el teléfono.
- **`Camera frontend has timed out!` unos 5 s después de bajar el AP**, dos veces hoy (11:09 y
  19:43). En uso real el AP no se baja y el arreglo del 2026-09-23 recupera la cámara, pero apunta a
  algo (¿caída de tensión al cambiar el modo de la WiFi?).
- `CentralWatcher` no registra la **primera** conexión de una dirección nueva: llega como
  `InterfacesAdded`, no como `PropertiesChanged`. Diagnóstico, no funcionalidad.
- El cartel de la WiFi volvió en A y B: con la placa apagada el iPhone vuelve a la red de casa y no
  regresa solo a «ViroVision». En la calle debería; sin verificar (probar desactivando la conexión
  automática a `Jack_2.4`).
- El mensaje «la placa no informó una dirección de red» es técnico; durante una transición de red
  debería decir que espere unos segundos.

## 2026-10-06 (cont. 3) — 11 s menos de arranque: la placa anuncia a los 16 s y no a los 27

Escenario A repetido con el teléfono tras el #109: **sin «se perdió la conexión»**, y el teléfono
conectó 0,3 s después de que la placa empezó a anunciar. Lo que se sentía lento era antes y después:
~25 s de Linux antes de que corriera el daemon, y el cartel de la WiFi (pendiente aparte). Reabrir la
app: BLE en 1,4 s y red en 0,26 s (`via: already`), sin cartel — el objetivo.

`systemd-analyze critical-chain virovision.service` mostró el arranque esperando cosas que el daemon
ya no necesita desde que anuncia primero (#107):

| eslabón | costo | qué se hizo |
|---|---|---|
| `cloud-init` (main + local + network), en cada arranque | 6,1 s | `/etc/cloud/cloud-init.disabled` en `setup.sh`: sólo sirve en el primer arranque de una tarjeta grabada; el `user-data` no tiene nada por arranque |
| `NetworkManager` + `NetworkManager-wait-online` | 6,6 s | la unidad depende sólo de `bluetooth.target` |
| `virovision-modo-red.service` | 3,5 s | sólo hace `daemon-reload` si cambió el drop-in de `SIN-AP` (2,4 s) e instala perfiles/avisos sólo si difieren (`cmp`): 0,27 s sin cambios, ~2,2 s al cambiar de modo; probado en los dos sentidos |

Sin esperar a NM, el primer intento del AP fallaba con «NetworkManager is not running» y el
reintento de 5 s fijos lo atrasaba 2,3 s: `AccessPoint.wait_for_network_manager` sondea cada 0,5 s.

Medido en la placa, desde el kernel: **anuncio 27,0 → 16,2 s; AP ~29 → 21,7 s; cámara 31,4 → 21,3 s;
OCR 44,0 → 33,6 s**. Arranque total (`systemd-analyze`) 27,0 → ~21 s.

## Open threads / next

Ordenado por lo que destraba cada cosa. Lo de arriba es lo que más rinde tomar primero.

### Lo más valioso que falta
- **Por qué la telemetría dejó de mandar el 2026-09-10** (ver la entrada del 2026-09-19). Los secrets
  están, el código deriva la URL del proxy, y aun así no llega ni un `app.start` desde entonces. Sin
  esto, cualquier defecto en el teléfono se diagnostica a mano y de a una sesión por vez; con esto, el
  del WiFi se habría visto en `wifi.failed` con su `reason` en diez segundos.
- **El cartel de WiFi en casa** (probado el 2026-09-21 con el build `202609202230` de
  `fix/device-connect-fast-quiet`: BLE y WiFi rápidos, un solo cartel, sin falso «no se pudo
  conectar» — pero al reabrir la app a la mañana en casa el cartel volvió). Causa: el teléfono estaba
  en la WiFi de casa, con internet, e iOS la prefiere sobre la de la placa, que es local; la placa no
  contesta `/health` y la app tiene que pedir el join, que siempre muestra el cartel. Dos cosas: probar
  en la calle, sin red conocida (iOS debería unirse solo; en casa se simula con *Conexión automática
  OFF* en la red propia), y decidir si **la placa se une a la WiFi de casa cuando la ve y levanta el AP
  sólo sin red conocida** — cero carteles en casa, SSH sin bajar el AP, y la app ya sabe seguir un
  cambio de red (`ap` event). El permiso de ubicación sigue descartado: no evita el cartel.
- ~~**Actualizar `bus_banner` en la placa**~~ — hecho el 2026-09-22 (la placa corre la rama del PR #4,
  márgenes del 16 incluidos). Sigue abierto lo que importaba más: **un destino que no matchea se
  descarta sin un solo log** (`files_to_play` filtra por `p.exists()`), así que el fallo es invisible
  en el journal. Que deje un `log.info` con el crudo y el slug buscado.
- **Medir el arranque en frío del modo ómnibus en la Zero 2 W** (2026-09-22). Los 47 s que figuran en
  `mediciones/2026-09-15-omnibus-en-placa.md` son de la **3 B+ prestada**, que ya no está; de esta
  placa sólo tenemos ~24 s de un reinicio del *servicio*, con los modelos en caché de página. Un
  arranque desde apagado suma el booteo y una caché fría, y la Zero tiene 415 MB de RAM. Se cierra
  leyendo `journalctl -b -o short-monotonic` después de un arranque en frío: los tiempos monotónicos
  valen aunque la placa no tenga reloj. Mientras tanto el aviso de «preparando la lectura» hace que el
  número importe menos.
- **El reconocedor es el techo del camino de ómnibus** (2026-09-22, medido en la placa). Con el
  detector arreglado, las dos lecturas crudas del 115 fueron `E s LUS TALLE` y `5 LUS TALLE`: lo que
  dijo la línea fue el catálogo de la STM, no el OCR. Dos caminos, y hay que elegir uno: **fine-tune
  del reconocedor PP-OCRv5** con recortes de carteles LED (los 117 de eval más sintéticos en matriz de
  puntos generados desde los 239 destinos del catálogo), o medir otro reconocedor. Mientras tanto, lo
  barato: cuando hay número y el destino no matchea ninguna salida de esa línea, decir el número solo
  en vez de esperar los cuatro intentos de paciencia.
- **La clase `bus` del modelo de dos clases dibuja cajas malas** (2026-09-22): la pantalla entera con
  confianza 0,35, parpadeando. La clase `bus_sign` está bien. Es el dato que faltaba para el
  reentrenamiento en la V100: más fotos, y **desde la perspectiva del dispositivo** (altura de cabeza,
  en la vereda, el ómnibus llegando de lejos), no frontales y de cerca como las 140 de Roboflow.
- **Probar el gadget Ethernet por USB en la Zero 2 W** (`dtoverlay=dwc2` + `modules-load=dwc2,g_ether`
  desde `bootfs`). Sería el reemplazo del RJ45 que se perdió al volver a esta placa: cable directo,
  con el AP arriba y sin tocarle el WiFi a nadie.
- **Terminar `docs/qa-avisos-de-sistema.md`: del bloque 4 falta sólo el clip que falta** con el
  despliegue actual, y las dos comprobaciones que necesitan el teléfono (que apagar la placa diga
  «se perdió la conexión», y que ningún aviso pise a VoiceOver). El resto del bloque 4 se corrió el
  2026-09-18.
  El camino crítico se verificó en la placa el 2026-09-17 —con la salida en «dispositivo» el teléfono
  se une al WiFi, los modos y el chirp salen por el parlante, la conexión la dice el teléfono— y con
  eso cierran los cuatro PRs del 16 y 17 (#90, #91, #93, #94). Lo que no se probó es el comportamiento
  ante fallas, que es justamente donde este subsistema falló tres veces en silencio.
- **Dataset de evaluación con fotos reales de góndola.** Todo lo medido el 2026-09-02 usa una imagen
  sintética de alto contraste: es el piso de dificultad, y **los aciertos de ahí no son la precisión
  del sistema**. Protocolo escrito en los pasos 8 y 9 de `qa-modo-supermercado.md`.
- **Validar ADR 0006, 0007 y 0008 con el tutor** — 0006 y 0007 siguen en Proposed.

### Deuda técnica conocida
- ~~**Desplegar la mitad de la placa**~~ (hecho el 2026-09-17: daemon con `cmd: 'say'` y los diez
  clips, verificados por BLE en hardware). Queda la parte que no tiene automatismo: **el workflow de
  TestFlight publica la app y nada más**, así que cada cambio en el daemon o en los avisos sigue
  necesitando tarjeta o SSH. Si el daemon y la app se desincronizan otra vez, el síntoma vuelve a ser
  silencio.
- **Sin teléfono conectado, un cambio de modo no se anuncia** (2026-09-16). Con el botón físico el
  aviso viaja placa → app → placa: la placa notifica el modo, la app decide dónde se escucha y le
  manda el clip de vuelta. Funciona (BLE despierta la app) y mantiene **un solo punto de decisión**,
  pero ata a la placa al teléfono para algo que podría decir sola, como ya hace con las lecturas de
  ómnibus. Moverlo es un cambio aparte porque hay que evitar que lo diga dos veces cuando el teléfono
  sí está: la app tendría que callarse para las transiciones cuyo `source` es `'device'`.
- **Los clips de sistema se generan en la Mac y se copian a mano** (2026-09-16). `say` y `afconvert`
  son de macOS, igual que los de ómnibus. Mientras sea así, un aviso nuevo en `notices.py` no llega a
  la placa hasta que alguien corre el script y hace `scp`; el test del espejo protege los nombres,
  no la existencia del archivo en la SD.
- **`restoreStateIdentifier` en el cliente BLE** (2026-09-11). `bleClientPlx.ts` hace
  `new BleManager()` sin opciones: si iOS **termina** la app (presión de memoria, muchas horas, el
  usuario matándola de la bandeja), CoreBluetooth no la vuelve a levantar y **el botón deja de
  responder sin que nada lo explique**. El bloque E mostró que no hace falta para el caso probado, no
  que no haga falta. Cómo detectarlo: el `session` de la telemetría cambia entre antes y después de
  desbloquear. Hacerlo a medias es peor que no hacerlo — iOS relanzaría la app sin monitores.
- **La cola de telemetría vive en memoria** (2026-09-11): si iOS mata el proceso en segundo plano, lo
  que no se subió se pierde, y eso se ve igual que "no pasó nada". Es justamente el caso que haría
  falta diagnosticar para lo de arriba. Persistirla en `AsyncStorage`.
- **`sse.ts` no tiene timeout propio** (2026-09-11): un stream colgado sólo lo corta el
  `AbortController` de los 12 s de la lectura.
- **El dataset de evaluación quedó sin forma de correrse** (2026-09-08): la fototeca era lo que
  permitía pasarle la misma foto a varios modelos, y se fue con la cámara del teléfono. Decidir si
  se corre fuera de la app contra el proxy o se repone una entrada detrás de una bandera.
- **La placa sigue con la transferencia por chunks en el firmware** (característica `transferencia`,
  comando `medir`), sin ningún cliente desde el 2026-09-08. PR del pilar de hardware.
- **El error de proxy caído dice "sin conexión a internet"**, que es mentira: conexión hay, el que
  no está es el proxy. Pesa más desde que el proxy es punto único de falla del modo supermercado.
  Arreglo chico.
- **`claude-haiku-4-5` sin verificar** contra su API: requiere tarjeta.
- **Fallback local de supermercado**: evaluar Gemma 3 1B con visión sobre productos reales, para
  cerrar la excepción a ADR 0001.

### Operación
- **El proyecto de Supabase se pausa solo** tras una semana sin actividad, y con el proxy en
  producción eso deja sin modo supermercado a todos los builds. Usarlo seguido, o **Pro antes de la
  defensa**.
- **Sumar a Magalí a TestFlight** (grupo interno) cuando pase su email; Francisco espera el canal
  Android.
- **Google Play**: cuenta creada y pagada, **verificación de identidad pendiente**; después: crear
  la app (`com.virovision.app`), service account (`PLAY_SERVICE_ACCOUNT_JSON`), `PLAY_ENABLED=true`
  y primera subida manual del `.aab`. Repo listo (`docs/android-play.md`).

### Hardware (la placa ya está; 2026-09-04)
- **Medir el consumo real del daemon** con el medidor USB (reposo, modo ómnibus, modo supermercado
  con AP) y confirmar la batería propuesta el 2026-09-07 (`hardware/README.md`, *Alimentación*); con
  la UPS HAT en mano, leer el INA219 y llenar `estado.bateria`.
- **Logs a Supabase — hecho (2026-09-09)**, esquema y limpieza de la tabla incluidos. Lo que queda es
  **mirar la tabla después de una salida real** y ver si lo que se registró alcanza para explicar una
  falla; si falta un evento, agregarlo es una línea en `tipos.ts`.
- Después: **parlante en la
  placa** (DAC I2S) para el audio que ya llega a `/tmp`; Android: API de
  WiFi silenciosa (`WifiNetworkSuggestion`). Deuda: el AP por `systemd-run` no arrancó una vez sin
  registro; con el AP siempre encendido la placa no está en la red de casa: para desplegar, apagar el
  AP por BLE desde la Mac con la app cerrada.
- **«Red apagada» sin salida: la app tiene que decir qué hacer** (del 2026-09-10). Cuando el estado
  del wifi queda en `off` con el dispositivo conectado, la pantalla no ofrece nada: ni reintento, ni
  explicación. El usuario tuvo que adivinar un ritual de tres pasos (cerrar la app, olvidar la red,
  olvidar el dispositivo BT). El arreglo tiene dos mitades, las dos en `DeviceProvider`:
  1. **Reintentar la lectura de `status` antes de rendirse.** Hoy `readStatus` traga cualquier error
     y devuelve `null` una sola vez; con eso `address` queda en null y el estado se planta en `off`
     hasta el próximo latido, que puede no llegar si la suscripción también quedó vieja.
  2. **Si igual no hay `status`, decirlo con el mensaje que ya existe.** `strings.connect.wifiNoCredentials`
     explica exactamente el remedio (apagar y prender el Bluetooth, reconectar) pero sólo se usa
     cuando faltan las credenciales del WiFi. Ese mismo texto sirve para este camino.

  Es accesibilidad, no pulido: en una app cuya interfaz es la voz, un estado sin salida deja al
  usuario sin forma de saber que el remedio existe.
- ~~**AI Camera (IMX500)**: evaluar el camino de ómnibus corriendo la detección en el sensor~~ —
  **cerrado el 2026-09-15**: corre, y el camino entero tarda 1,27 s desde el botón. Con eso caen
  también la corrida en vivo con la línea anunciada, la latencia del OCR en la Pi y el código de
  ómnibus en el daemon, que figuraban acá. **Sigue abierto** de esa lista: la parada real con
  `--save-frames`, y el modelo de dos clases, que ya existe y está en la placa pero todavía no se
  eligió frente al de una clase.
- **El transductor de audio** (del 2026-09-11, con el camino ya resuelto): el piezo verifica pero no
  sirve para voz; el auricular sí, y hoy va **sin resistencia en serie** pidiéndole ~100 mA a un pin
  de 16 mA — conseguir 100-330 Ω. Después: `audio_pwm_mode=2` (el default, menos ruido) y un filtro
  RC. Destino: **DAC I2S MAX98357A**, que necesita GPIO 18/19/21 — y **hay un botón cableado en el
  21**, así que hay que mudarlo antes.
- ~~**Anuncios pregrabados en la SD** para el modo ómnibus (ADR 0003 §5)~~ — **cerrado el
  2026-09-15**: 386 `.wav` en la placa, y ómnibus pasa a respetar el ajuste de dónde se escucha.
- **En qué GPIO está cada botón, de verdad.** El daemon escucha en **GPIO 5** (log del arranque) y el
  cable estaría en el 21. Lo resuelve `/boot/firmware/check-pines.sh`, que mira siete pines mientras
  se aprieta cada botón. Diez segundos, y hasta entonces los defaults del código son una conjetura.
- **Tabla B** (precisión por tamaño de foto con góndolas reales) queda como optimización, ya no
  decide transporte. **Android**: una tanda de cinco por BLE cuando haya un teléfono, por completitud.
- **Cámara**: resuelto (era hot-plug; y es la AI Camera). Ajustar el enfoque manual: las primeras fotos salieron desenfocadas.
- ~~**Spike 1**: segundo plano en iOS~~ — **cerrado el 2026-09-11** (build `202609110048`, bloque E).
  La frase que estaba acá («recién ahí `isBackgroundEnabled: true`») era falsa: ese flag nunca gateó
  iOS. Lo que queda es `restoreStateIdentifier`, abajo.
- **Spike 2 (sólo si hay WiFi)**: iOS unido a un WiFi sin internet enruta el HTTPS del proxy por datos.
- **Spike 3**: coexistencia BLE/WiFi en el BCM43438. (El Spike 4, libedgetpu en Bookworm, cayó con el Coral el 2026-09-07.)
- **El gesto ignorado tiene que sonar** (del 2026-09-13, ADR 0007). Cuando llega un doble click con
  una lectura en vuelo, `requestReading` sale por la guarda `if (reading)` **antes** de
  `playStartEarcon()`, así que no suena nada. Ignorar es la decisión correcta —no encolar una foto de
  una escena que el usuario ya dejó atrás— pero el silencio la vuelve indistinguible de un botón
  roto para quien no ve la pantalla, que es la queja que originó las dos actualizaciones anteriores
  del ADR. Falta decidir **qué** suena (un tono corto de «ahora no», distinto del de inicio) y, de
  paso, si conviene que el gesto nuevo *reemplace* la lectura en curso en vez de perderse.
- **Reconexión BLE tras cerrar la app del todo**: no se llegó a probar el 2026-09-13 (el caso en que
  iOS retiene el periférico y ningún escaneo lo ve). Es el camino `via: 'connected'` de la telemetría:
  si aparece en la tabla, el atajo está trabajando.
- Mirar si aparece `NOT advertising` tras una desconexión: es la única hipótesis del lado de la placa
  que sigue sin descartarse.
- ~~**El journal tiene que sobrevivir a un reinicio**~~ — **cerrado el 2026-09-23**: era
  `Storage=volatile` de Raspberry Pi OS, no el reloj. Drop-in persistente en `setup.sh`.
- **Qué traba la cámara** (del 2026-09-23). La placa ya se recupera sola (reinicia el daemon), pero
  el disparador no se reprodujo. Con el journal persistente, la próxima vez queda el rastro:
  buscar `frontend has timed out` y `did not close`.
- **La cola única de OCR se llena de carteles basura** (del 2026-09-23): 16,8 s para decidir un
  track. Hace falta un criterio medido sobre el set de evaluación, no sobre una corrida.
- **`Bus 2, NEPENDENC`**: la reparación contra el catálogo dijo una línea equivocada. En
  `bus-banner-recognizer`.
- **Verificar la telemetría con el próximo build de TestFlight**: que aparezcan filas nuevas en
  `events`.
- **La rotación de conexiones BLE durante el arranque** (del 2026-09-14): cinco conexiones de menos
  de 1,5 s en 30 s, y se calma sola. Sospecha: el GATT se registra ~45 s antes del anuncio, mientras
  la cámara inicializa, y iOS entra con un connect encolado. Cerrarlo con `btmon` durante un arranque.
- Placa: DAC I2S. El detector ya no se elige: corre **dentro del sensor IMX500** y el caso B está
  medido (2026-09-15). Falta el **costo en precisión del int8**, que necesita correr `yolo val` sobre
  el modelo cuantizado **dentro de la imagen Docker del export** (fuera de ahí el ONNX no carga).
- **Un modelo de dos clases** (ómnibus y cartel en el mismo `.rpk`) ya entra en el chip y está
  entrenado, pero **en CPU y con 40 epochs**. El acceso SSH a la V100 de Arnaldo Castro ya está;
  falta correr ahí el entrenamiento completo (120 epochs). Con las fotos ya
  pseudo-etiquetadas para Roboflow, Magalí no tiene que volver a etiquetar a mano.
- **Rotar la clave de Roboflow** (quedó en el historial de git de `bus-banner-recognizer`) y la
  contraseña de sudo de la placa, que se compartió por chat.
- **La calle.** Todo lo medido es contra un video en una pantalla. Falta un ómnibus real, de día, en
  movimiento, y con eso la lista de fallos que sólo aparecen afuera.

### Suelto
- Reportar el **bug de visión de `react-native-litert-lm`** con el caso reproducible del spike.

## 2026-10-06 — La batería de la placa llega a la app

- **Pedido**: con la UPS HAT (C) y su LiPo conectadas, ver el porcentaje de batería en la pestaña
  Dispositivo.
- **La app ya estaba lista** (`DeviceSummary` muestra `status.battery` como texto y barra, y anuncia
  «batería baja» por debajo de 20 %); el hueco era el daemon, que publicaba `battery: null` a propósito.
- **I2C estaba apagado**: `dtparam=i2c_arm=on` venía comentado en `config.txt` y no había `/dev/i2c-1`.
  Se habilitó en la placa (más `i2c-dev` en `modules-load.d`) y quedó en `setup.sh`. Escaneando el bus
  aparece **un solo dispositivo, 0x43**: el INA219 en la dirección que dice Waveshare.
- **`battery.py`**: sólo **lee** el registro de tensión (nunca escribe la calibración, así una placa sin
  HAT o el emulador no quedan mal configurados). El porcentaje sale de la **curva de descarga de una
  LiPo**, no del `(V − 3) / 1,2` lineal de Waveshare, que en la meseta de 3,75–3,85 V decía 60 % donde
  hay ~35 %. Suavizado exponencial (0,3 por lectura de 15 s) para que el pico de consumo de la cámara no
  haga saltar el número. Sin HAT o sin `smbus2` → `null` («todavía sin informar»), nunca 0.
- **Medido en la placa**: 4,16 V → **96 %**, con +56 mA por el shunt (probablemente cargando por USB).
- **Pendientes**: confirmar el signo de la corriente (desenchufar el USB y ver que se vuelve negativa) y,
  con eso, publicar `charging` para que la app no diga «96 %» de una celda que sólo marca alto porque
  está cargando; calibrar la curva contra una descarga real con el medidor USB; anunciar la batería por
  voz al conectar.


## 2026-10-06 (cont. 4) — Revisión del codebase entero, y los errores sólo a la telemetría (ADR 0011)

- **Pedido**: revisar todo el código (app y placa) con el loop de revisión multi-modelo, optimizar y
  ordenar, todo en un PR; y que **la app no muestre errores**: cualquier error o log va a Supabase,
  y el usuario no se entera.
- **Cómo**: rama `chore/codebase-review-silent-telemetry` en un worktree aparte (hay sesiones
  paralelas sobre el checkout). Revisores en paralelo — Opus sobre la app, Opus sobre la placa y
  Supabase, Sonnet transversal, Haiku (sin hallazgos) — y después dos rondas más sobre el diff hasta
  que no quedó ningún crítico ni mayor. Codex no corrió: la cuenta de ChatGPT no soporta el modelo
  que pide.
- **La decisión (ADR 0011)**: el texto de un error no llega nunca a la pantalla ni a la voz. Se
  cortaron `La nube no respondió (VISION_HTTP_500)`, la foto fallida que leía en voz alta `the
  device did not answer in 4 s`, la IP y el error del sistema al unirse a la red, y los avisos de la
  placa dichos tal cual (`unknown command: say`). Lo que queda es una frase fija de `es.ts` que dice
  qué hacer — **callar del todo no es opción**: el silencio después del botón es un dispositivo roto
  para quien no ve. Los avisos internos (placa, escritura de modo) sí se callan del todo, y la
  pestaña Dispositivo perdió el panel de «último aviso».
- **Lo que antes no llegaba a ningún lado y ahora llega a `events`**: `console.*` (`app.log`, con
  presupuesto), promesas rechazadas sin manejar (tracker de Hermes, sólo en release), errores de
  dibujo (`ErrorBoundary` raíz con pantalla neutra → `app.renderError`), los `catch` silenciosos del
  cliente BLE (`ble.monitorError`, `ble.readFailed`) y **los logs de la placa**: `log_relay.py` manda
  las líneas WARNING+ como `{t:'log'}` por BLE (10/min, las últimas 20 guardadas mientras no hay
  teléfono, con `ago` al reenviarlas) y la app las guarda como `device.log`. La telemetría arranca a
  nivel de módulo: desde el efecto del layout se encendía después de que montaban los providers.
- **Bugs reales encontrados y arreglados en la app**:
  - `withTimeout` de `join.ts` lanzaba dentro del timer: **el tope de 25 s de la unión al WiFi nunca
    cortaba nada** y la red podía quedar «uniéndose» para siempre.
  - Refrescar la pestaña Dispositivo estando conectado **apilaba otra tanda de monitores BLE**: todo
    evento, modo y estado llegaba dos veces. Además ble-plx no cancela el monitor nativo al
    `remove()`, así que los callbacks llevan ahora una generación de enlace.
  - Una espera de cuota de 45 s se anunciaba («Sigo en 45 s») dentro de un plazo de 12 s y el plazo
    la cortaba con «Tardó demasiado». Ahora, si no entra (con 5 s de reserva para la llamada), falla
    al instante como cuota agotada.
  - La entrega de la lectura al parlante de la placa no tenía tope: un POST colgado dejaba la
    lectura «en curso» y cada botón se ignoraba. Tope de 8 s; si vence, habla el teléfono.
  - El caché de fotos y de MP3 crecía sin límite; ahora queda el último.
  - Bluetooth apagado decía «no encontré el dispositivo»; ahora tiene su error y su frase.
  - Desconectar mientras conectaba anunciaba igual la conexión.
- **Bugs reales en la placa**: el **modo ómnibus moría para siempre después de un reinicio de la
  cámara** (el loop de frames quedaba con el handle viejo y el watchdog reiniciaba en bucle,
  recargando el `.rpk`); un nombre de red largo pasaba el `status` de 180 bytes y **el daemon
  entraba en crash-loop**; `measure` por BLE aceptaba cualquier tamaño (OOM); `/audio` llenaba
  `/tmp` (tmpfs = RAM); `ip`/`nmcli` corrían sobre el loop que atiende BLE; carreras en la cola de
  audio y en el arranque/parada del modo ómnibus. La función de telemetría valida evento por evento y
  reintenta fila por fila: un evento malo ya no tira un lote de 100.
- **Ordenado**: comentarios en español traducidos (ADR 0009), docblocks que contradecían el código,
  código muerto (`storage/settings.ts`, `text-field.tsx`, el `reset-project` de la plantilla de Expo,
  cadenas sin uso).

- **Probado en la placa (Zero 2 W, 21:17)**: daemon de la rama desplegado (respaldo en
  `~/virovision/virovision.old-20261006-211301`). Nuevo comando BLE `restart_camera` +
  `tools/restart_camera.py` para forzar el reinicio, que hasta ahora sólo pasaba si la cámara fallaba.
  En modo ómnibus: 76 frames cada 5 s → `restart_camera` → **frames otra vez a los 1,5 s**, 75-77 cada
  5 s durante el minuto siguiente, **sin recargar el `.rpk`** (no aparece `detector loaded into the
  sensor`). Y el relay de logs anduvo de punta a punta: los dos avisos del reinicio llegaron por BLE
  como `{t:'log', lvl:'error'|'warning', src:'bus'}`.

- **Funciones desplegadas desde la rama, antes del merge** (`telemetry` y `vision`, `--use-api`).
  `telemetry` probada con un lote de tres eventos, uno con `at` inválido: `{"stored":2,"dropped":1}`
  (antes el malo tiraba el lote entero); JSON roto → 400. Las filas de prueba (`phone =
  'deploy-check'`) se borraron. `vision` responde 405/400 como antes.

### Pendientes de esta sesión
- **La cabecera de IP de `vision`** sigue sin verificar (`cf-connecting-ip` / `x-real-ip`): hace
  falta loguearlas un momento y pegarle desde el teléfono y con un `curl` que las falsifique.
- **Detecciones después del reinicio**: en la prueba no había nada delante de la cámara (0
  detecciones antes y después), así que falta confirmar que el detector del sensor sigue detectando
  con el handle del IMX500 reutilizado: repetir con un cartel o un ómnibus en pantalla delante de la
  cámara. Si vuelven frames sin detecciones, el fallback es `self._imx500 = None` en `_restart`.
- Reiniciar el daemon con el teléfono conectado y ver `device.log` en la tabla; `systemctl stop` con
  NetworkManager lento.
- **Sin tocar, a decidir**: `features/auth` y `services/supabase` no se montan en ningún lado
  (login planeado); dependencias que nadie importa (`@expo/ui`, `expo-device`, `expo-web-browser`,
  `expo-glass-effect`) — sacarlas cambia el build nativo; el botón de leer en modo ómnibus corre OCR
  en el teléfono y descarga ~250 MB la primera vez; anunciar la batería baja por voz; selector de
  modelo y de salida duplicados (`RadioSheet`); la AP con contraseña fija en el repo.

## 2026-10-06 (cont. 5) — El ómnibus se detecta bien; la línea y el destino, no: sólo se dice lo que el catálogo conoce

- **Prueba de campo** (fotos de ómnibus en el celular delante de la cámara): la detección del
  ómnibus anduvo siempre, pero la línea y el destino salían mal o **deletreados**. Sólo la foto
  nítida de la 330 Mendoza se leyó bien.
- **El journal lo explica, y no es la cámara**: los carteles llegan al OCR con unos 30 px de alto de
  texto y con moiré de pantalla, así que muchas lecturas son basura (`1M12 MITEUE`, `U2 NOEVR`). Lo
  que fallaba era la decisión: (1) un número que no existe se votaba a medio voto y cuatro lecturas
  de `1M12` sumaban «Bus 1»; (2) un destino que el catálogo no reconocía se anunciaba **tal cual**, y
  el TTS no puede hacer otra cosa con `U2 NOEVR` que deletrearlo; (3) la regla del ícono pegado
  recortaba dígitos hasta encontrar una línea (`92` → línea 2).
- **Arreglo en `bus-banner-recognizer`, PR #5** (apilado sobre el #4): sólo se dice lo que el
  catálogo conoce. Destino sin coincidencia → no se dice (queda en `raw`); línea inexistente → no se
  dice; la regla del ícono saca un solo dígito. La coincidencia aproximada mejoró (dígitos por letras
  en palabras, sin espacios: `MEMID0ZAE` y `ME MDOZA E` son MENDOZA) con resguardos contra elegir un
  destino real pero equivocado (mínimo 4 letras, margen de 0,05 sobre el mejor lugar *distinto*, las
  variantes ortográficas del mismo lugar no compiten). `FUERA DE SERVICIO` se sumó al catálogo.
- **Medido** (`bus-banner evaluate`, 117 imágenes): destino **76,8 % → 89,3 %**, lectura completa
  87,5 % → 89,6 %, número igual (89,6 %). Revisión multi-modelo en tres rondas hasta no dejar críticos
  ni mayores; dos de las rondas encontraron fallas reales de la primera versión (las variantes del
  mismo lugar se anulaban entre sí: 41 de 257 destinos dejaban de reconocerse).
- **Desplegado en la placa** (`b08a8c4`), con el catálogo nuevo en `~/models/catalog_stm.csv`
  (respaldo `.bak-20261006`).

### Pendientes
- **Volver a probar** con las mismas fotos: lo esperable es menos anuncios con destino, pero ninguno
  inventado ni deletreado.
- El techo real es la **resolución del cartel**: ~30 px de alto en un cuadro de 1024 px. Probar un
  stream principal más grande o un recorte del cartel a resolución completa del sensor, midiendo el
  costo en la Zero 2 W.
- Probar con un ómnibus de verdad: el moiré de una pantalla fotografiada no es el de un LED.

## 2026-10-07 — El catálogo completa la mitad del cartel que el OCR no leyó

- **Pedido**: usar el catálogo de líneas como pares (línea, destino) de respaldo. Si el OCR capta
  sólo la línea o sólo el destino, el catálogo completa la otra mitad, siempre que la confianza del
  OCR sea **menor a 0,8**.
- **Arreglo en `bus-banner-recognizer`, PR #6** (apilado sobre el #5):
  - Se completa sólo lo que no es ambiguo:
    - Un destino que sirve **una sola línea** da esa línea. Contando las variantes ortográficas como
      un solo lugar, eso cubre 116 de los 257 destinos.
    - Una línea que va a **un solo lugar** da ese destino (`270` → PORTONES).
    - Casi todas las líneas tienen dos terminales, así que «sólo la línea» rara vez se completa.
  - Lo inferido queda marcado en `Reading.inferred`.
- **Resguardos**, que salieron de la revisión multi-modelo (tres rondas, dos con fallas reales):
  - Nunca se infiere una línea encima de dígitos que el OCR sí leyó (`999` o `1` + LUIS BRAILLE).
  - Lo inferido **no vota**: la misma lectura dudosa vuelve cuadro a cuadro y se daría la razón a sí
    misma. Sólo llena una mitad que los votos dejaron vacía:
    - La línea deducida del destino se dice después de la misma paciencia que antes esperaba el
      destino solo.
    - El terminal único de una línea leída se dice sin esperar.
  - Un número leído no se anuncia con el destino de otra línea («330, Luis Braille»).
- **Medido**: `bus-banner evaluate` no cambia (89,6 / 89,3 / 89,6 %), porque el set tiene casi todo
  confianza alta. Las lecturas basura de la prueba del 2026-10-06, repetidas a confianza 0,6, no
  completan nada.
- **Desplegado en la placa** (`8d9b33f`). El despliegue corta el SSH al reiniciar el daemon; se bajó
  el AP con `tools/ap.py`, se verificó y se volvió a prender.

### Pendientes
- Probar en la placa con fotos donde sólo se vea una mitad del cartel.
- Límite conocido: el Watcher no tiene catálogo. Un número y un destino de varias líneas, leídos en
  cuadros distintos, se emparejan sin verificar que el par exista. Pasa desde antes; está documentado
  en `_decide_reading`.
- Los PRs #4 → #5 → #6 de Magui siguen apilados sin mergear.

## 2026-10-07 (cont.) — El botón «se congelaba»: la app quedaba en un enlace a un daemon que ya no existía

- **Reporte**: después de prender la placa, el botón puso el modo ómnibus y después la app dejó de
  responder a la placa. Cerrar y abrir la app reconectó, pero el botón seguía sin hacer nada, aunque
  los modos andaban desde el celular. Un rato después el botón volvió a funcionar.
- **Lo que dicen el journal y la telemetría** (el reloj de la placa iba 2:28 atrás del teléfono):
  1. A los 33 s del arranque, libcamera dio `Camera frontend has timed out!`: la cámara se trabó al
     arrancar. Sin baja tensión (`get_throttled=0x0`).
  2. El botón puso el modo ómnibus, no llegó ningún cuadro, y el watchdog reinició el daemon para
     liberar la cámara. Esa recuperación anduvo, unos 25 s.
  3. **El teléfono siguió conectado al daemon viejo**: BlueZ conserva el enlace, pero el proceso
     nuevo registra otra aplicación GATT y las suscripciones del teléfono ya no llevan a ningún
     lado. Durante un minuto y medio el botón cambió modos (ocioso, supermercado con lectura,
     ómnibus) y la app no se enteró de nada.
  4. Al reabrir la app, la placa estaba en ómnibus, donde **un clic quiere decir «repetir»**. Sin
     nada para repetir, se queda en silencio (`bus: nothing to repeat yet`, cuatro veces). Para quien
     lo usa, eso es «el botón no anda».
- **Arreglo** (en el PR #112, que ya tocaba ese código): al arrancar, el daemon **corta los enlaces
  que venían de antes** (`CentralWatcher.drop_links_from_before`, `Device1.Disconnect`). La app
  reconecta sola, como después de cualquier corte, y se suscribe al proceso que está corriendo.
  - Se hace después de empezar a anunciarse y sin esperarlo: cada corte tarda ~2 s y la primera
    versión retrasaba el anuncio 4,5 s con dos enlaces viejos.
  - **Probado en la placa**: con la Mac conectada por BLE, reinicio del daemon → «dropped the link
    from before this process» a los 3 s; la placa se anuncia sin demora.

### Pendientes
- El clic en modo ómnibus sin nada para repetir no dice nada. Falta decidir qué tiene que decir,
  por ejemplo el modo actual.
- La cámara trabándose al arrancar (`frontend timed out`) ya pasó más de una vez. La recuperación
  funciona, pero cuesta ~25 s. Habría que mirar si arrancar la cámara después de que el IMX500
  termine de cargar su firmware (≈22 s del arranque) lo evita.

## 2026-10-12 — El pipeline de ómnibus pasa a un solo PR (bus-banner-recognizer #7)

- **Por qué**: los PRs del repo de Magalí eran cinco apilados (#2 → #6), cada uno sobre la rama del
  anterior, con 32 commits que iban y venían (nombres en español que después se pasaron a inglés,
  reglas del catálogo ajustadas en tres rondas de revisión) y varios ya obsoletos. Magalí se estaba
  confundiendo al revisarlos: leerlos en orden era leer código que ya no existe.
- **Qué se hizo**: rama `feat/bus-line-reader` desde `main`, con **el mismo código que corre la placa**
  (la punta del #6), reorganizado en **11 commits, uno por pieza** y en el orden en que corre el
  pipeline: estructura del paquete, detección, recorte, OCR, lectura + catálogo, pipeline, seguimiento,
  CLI + evaluación, placa, modelo de dos clases y README. Cada mensaje de commit explica qué hace la
  pieza, por qué es así y la medición detrás de cada decisión. **Cada commit pasa lint y tests por
  separado** (95 tests al final). PR #7 abierto; #2 a #6 cerrados con un comentario que apunta al #7.
  Las ramas viejas quedan.
- **Diferencias con la punta del #6** (`git diff` lo confirma, nada más cambia):
  - El smoke test se salteaba siempre: buscaba `rapidocr_onnxruntime`, el paquete viejo de PP-OCRv4.
    Ahora importa `rapidocr` y pasa con los modelos reales.
  - El tiempo de `parse` se medía con dos lecturas de reloj seguidas después de parsear: daba siempre
    ~0 ms y el parseo se contaba como OCR. Se fue también un `Pipeline._complete` que nadie llamaba.
  - `data/data_bus_sign.yaml` tiene `path:` explícito: al moverlo a `data/`, ultralytics buscaba las
    imágenes en `data/train/images`.
  - `resultados/` no entra: eran salidas de una versión vieja de `evaluate`, anterior al reconocedor
    `latin` y al catálogo.
  - Versión 0.3.0 en `pyproject.toml`, comentarios en inglés, `uv.lock` regenerado e instrucciones de
    instalación que apuntan a `scripts/deploy_pi.sh`. El README se reescribió: seguía describiendo la
    Pi 3 B+, un evento BLE viejo y 43 tests.
- **Medido hoy sobre las 117 imágenes** (Mac): dos modelos → número 91,7 % / destino 89,3 % / lectura
  completa 91,7 %; modelo de dos clases (el del sensor) → 91,7 % / 85,7 % / 87,5 %. La punta del #6 en el
  venv viejo da 89,6 % en número: la diferencia es **una sola imagen**, el 109 de noche, que lee `109` o
  `10` según la versión de onnxruntime/OpenCV. No es un cambio de código.

### Pendientes
- Que Magalí revise el #7 commit por commit y lo mergee.
- Rotar la API key de Roboflow, que sigue en la historia del repo de Magalí.
- El modelo de dos clases lee peor el destino (85,7 % contra 89,3 %): la palanca siguiente es reentrenar
  el reconocedor, no el recorte.

## 2026-10-12 — El modo ómnibus guarda lo que vio, y la foto llega a la telemetría unida a su log

- **Pedido**: saber qué ve efectivamente la placa cuando reconoce un ómnibus y cuando el OCR devuelve
  una línea, con **el log conectado a la foto correspondiente** para analizarlo después. El log decía
  «115 LUIS BRAILLE» y nada de la imagen: un cartel chico, un recorte que corta medio destino, un
  reflejo o un error del OCR se veían igual.
- **Placa** (`hardware/raspi/virovision/evidence.py`, enganchado en `bus.py`): cada corrida del modo
  deja una carpeta en la microSD con el cuadro del aviso «se acerca un ómnibus» (aunque la frase se
  silencie), el recorte exacto de cada lectura, el cuadro entero cuando el OCR leyó algo, y un JSON
  por registro (textos y scores del OCR, ms, decisión). Las líneas del journal llevan
  `(evidence <corrida>/t003-…)`.
  - Hilo propio con cola de 4 y descarte: el hilo de cámara no puede esperar un JPEG.
  - Tope de 500 MB y piso de 1 GB libre: la microSD es de la que arranca la placa.
- **A la app, como el modo supermercado** (pedido explícito: nada de una galería web en la placa).
  Un primer intento servía una galería HTML en `/evidence/`; se descartó. Ahora la placa avisa por
  BLE `{t:"evidence", ref}` y la app baja ese registro y sus fotos por WiFi (`services/evidence/`).
- **A Supabase, junto a la telemetría** (elegido entre «sólo en el teléfono», «Supabase» y «las
  dos»): la app graba en el momento una fila `bus.evidence` con lo que leyó el OCR y la ruta de
  cada foto en Storage, y sube las fotos después a esa misma ruta (función `evidence`, bucket privado
  `evidence`). Rutas deterministas: la fila es correcta aunque la foto suba una hora más tarde —con
  el celular en el AP de la placa no hay internet—, y la cola en el teléfono tiene tope.
- **Es temporal**: decisión del equipo de sacarlo para la versión final. La lista de qué sacar
  está en `docs/ROADMAP.md` («Antes de la versión final»), y cada archivo lo dice en su cabecera.
- **Verificado**: tests nuevos en la placa (`tests/test_evidence.py`, 174 en verde) y en la app
  (`services/evidence/*.test.ts`, 328 en verde); lint y typecheck limpios.
- **Desplegado en Supabase**: migración del bucket aplicada con `supabase db push` (bucket `evidence`
  privado, sólo JPEG, 2 MB) y función `evidence` desplegada. Probada con `curl`: rechaza una ref
  inválida y un archivo que no es JPEG, y guarda uno válido en `<phone>/<corrida>/<archivo>`; la
  prueba se borró y el bucket quedó vacío. **No verificado todavía** en la placa ni en el teléfono.

### Pendientes
- Desplegar en la placa, build de la app, y una corrida en la parada: mirar los recortes de las
  lecturas fallidas.
- Antes de la versión final: sacar la evidencia entera (lista en el ROADMAP).

## 2026-10-13 — Release a producción (#115) y la evidencia desplegada en la placa

- **Release `staging → main` (#115)**: 66 commits desde el release del 2026-08-31, evidencia del
  modo ómnibus incluida. Se mandó al link público porque es la forma de tenerlo en el celular: el
  grupo interno de TestFlight no tiene link para compartir. Que la evidencia esté en producción
  es, a sabiendas, temporal (lista para sacarla en `docs/ROADMAP.md`).
- **Daemon de `staging` desplegado en la placa** (Zero 2 W): se le bajó el AP por BLE
  (`tools/ap.py`), apareció en `Jack_2.4` como 192.168.1.45, y se copiaron los `.py` por `scp`
  (228 706 bytes de los dos lados), con copia del anterior en `virovision.old-<fecha>`. El unit
  instalado y el OpenCV headless ya estaban al día. Arrancó con el modo ómnibus listo; al reiniciar
  el daemon levanta el AP otra vez y la placa sale de la WiFi de casa, como se espera.
- **Paquete de ómnibus actualizado** a la rama única de Magalí, `feat/bus-line-reader becd2f0`
  (0.3.0; antes `feat/complete-reading-from-catalog 8d9b33f`, del 2026-10-07), con
  `FIELD=1 scripts/deploy_pi.sh`: sin `FIELD=1` el script reinicia el daemon, el AP sube y la espera
  por SSH se corta. Antes de arrancar se verificó en la placa que todo lo que el daemon importa de
  `bus_banner` existe con las mismas firmas; el journal dice `bus mode ready` sin advertencias.

### Pendientes
- Instalar el build de TestFlight (el primero de la versión pasa por Beta App Review) y hacer una
  corrida en la parada; mirar en Storage los recortes de las lecturas fallidas.

## 2026-10-13 — Las fotos del modo ómnibus, también en la pantalla del teléfono

- **Qué faltaba**: el pedido era que fuera «igual que el modo supermercado», y supermercado
  muestra en Inicio la foto detrás de la lectura. La evidencia del 2026-10-12 copió sólo el
  transporte (aviso por BLE, la app baja por WiFi) y mandaba las fotos directo a Supabase, sin
  mostrarlas. Error de lectura del pedido, corregido acá.
- **Qué se ve ahora**: en modo ómnibus, Inicio lista los últimos 10 ómnibus detectados, el más nuevo
  arriba. Por cada uno: la hora de la placa, qué se decidió (dicho, o callado por repetido), la foto
  en la que se detectó con las cajas dibujadas, y cada recorte del cartel que leyó el OCR con el
  texto que devolvió («no devolvió texto» si nada).
  - `services/evidence/gallery.ts` (puro, con tests): agrupa los registros por ómnibus
    (`<corrida>/t003`). Un ómnibus que ya está en pantalla no salta arriba cuando le llegan lecturas.
  - `service.ts` escribe las fotos en `cache/evidence-shown/`, aparte de la cola de subida, borra
    las del ómnibus que sale de la lista y vacía la carpeta al arrancar.
  - `features/device/BusShots.tsx`: el texto antes que cada imagen, como en Inicio, y cada imagen
    con su etiqueta para el lector de pantalla.
- **Temporal**, como el resto de la evidencia: agregado a la lista del ROADMAP.
- Verificado: lint, typecheck y 332 tests en verde. **Falta un build** para verlo en el teléfono.

## 2026-10-14 — Carcasa VIA Clara v0.9: dos mitades a presión, sobre el conjunto real de placas

- **Punto de partida**: la especificación final de la carcasa (pegada en la sesión) sobre el modelo
  **VIA Clara v0.8** (OpenSCAD, llegó por mail; estaba en `~/Downloads`). Se versionó tal cual en
  `hardware/case-via-clara/via_clara_v0_8.scad`, y la v0.9 se escribió al lado.
- **Correcciones del usuario sobre la primera v0.9**: un solo botón (modos); huecos para la microSD, la
  llave de la batería y la carga; las almohadillas para termofundir; y, sobre todo, **usar las medidas
  reales**: la HAT ya viene unida a su batería y la Pi tiene el header soldado.
- **Lo que mostraron las fuentes** (plano de la Zero 2 W, product brief de la AI Camera, fotos de
  Waveshare): la batería va **del lado de los pogo pins, entre la HAT y la Pi**, y los pogo pins tocan
  las colas de los pines 1–6 del header. Eso pone la llave de la HAT adelante, contra la cámara, y la
  microSD y el micro USB de carga atrás. El conjunto mide ≈ 23 mm (27 con las almohadillas y la
  luz), contra los 16,5 que suponía la v0.8, y el cuerpo pasó a 31,2 de ancho. El lente está a 14,4 del borde (la v0.8 usaba 12,5).
- **Revisión multi-modelo** (`tackle-review`: Opus, Sonnet y Haiku; Codex no corrió porque la cuenta
  de ChatGPT no habilita ningún modelo en la CLI). Cambios de la primera vuelta:
  - las trabas pasaron a ser **vigas en el plano de la cama** con gancho y 0,4 de enganche real (antes
    flexionaban a través de las capas y enganchaban 0,15);
  - la cámara quedó con **topes en sus cuatro bordes** (antes la ubicaba el barril del lente);
  - la nariz creció 6 mm y quedó **reservado el volumen del flex**, que antes no tenía por dónde pasar;
  - el **cajón del pulsador** ya no bloquea la entrada;
  - la **corredera** es un solo sólido, recorre la palanca entera e imprime acostada;
  - las **colas del header** quedaron modeladas sobre la batería.
  Segunda vuelta: la corredera se monta **antes** de la HAT (la palanca cae en la horquilla); las vigas
  se imprimen atadas por un puente de 0,4 que se corta después; la traba delantera de abajo se sacó
  (ahí apoya el flex); la tecla y el pulsador entran por un canal y se verifica el camino de armado.
  Tercera vuelta (con Codex, que volvió a andar: la CLI que trae la app era vieja, 0.142.5; con
  `npx @openai/codex@0.162.1` funciona con la cuenta de ChatGPT): conectores de la Pi modelados con su
  voladizo; nervios de aplastamiento sólo arriba y abajo; el puente de las vigas cruza la ranura del
  extremo, para que se pueda cortar; el cuerpo pasa a 37,6 de alto (≥ 1,1 de piel sobre las vigas, las ranuras y los labios); un
  punto en relieve marca el ON de la corredera; `export.sh` ya no da por buena una verificación que
  falla con un error de OpenSCAD.
- **Después de la revisión**, con una foto del conjunto: el usuario confirmó que los separadores de
  bronce asoman bajo la HAT, y que la microSD es sólo para el equipo. Las almohadillas pasaron a recibir
  esos separadores (el conjunto entra entero, sin desarmar, y el collar queda 0,7 por debajo de la
  placa) y la microSD quedó adentro, sin agujero. Se evaluó dar vuelta el conjunto para que la llave
  quede atrás, accesible directo, pero la carga (diaria) quedaría mirando a la cámara: se mantuvo la
  cámara del lado del CSI y la corredera para la llave.
- **Verificación**: `export.sh` comprueba que cada pieza sea un solo sólido y corre 14 verificaciones
  de interferencia, incluidas la corredera en ON y en OFF, el volumen del flex y los caminos de armado. Todas pasan, pero
  **contra maquetas**: hay que medir con calibre lo marcado `MEASURE` antes de imprimir. Es lo que hizo
  fallar la v1.
- **Guía con flechas** (`via_clara_v0_9_guide.scad` → `img/guide/`): cinco vistas que dicen para qué es
  cada ranura, agujero y pieza; la regenera `export.sh`.
- **Los STL salen del repo**: van al Drive, en `Tesis: ViroVision / modelo_3d`, una carpeta por versión
  (la de v0.9 ya está creada). El repo guarda el `.scad` y `export.sh`, que los regeneran.
- Rama `feat/case-v0-9-snap-fit`.

**Pendiente**: medir (`BOARD_GAP`, la palanca de la llave, los separadores que asoman bajo la HAT,
el voladizo de los conectores de la Pi, el pulsador, el transductor); imprimir primero la parte trasera y la nariz
como prueba; confirmar que la perilla de la llave se alcanza con los lentes puestos; decidir si la rama
vieja `feat/carcasa-modelo-3d` (v1) se archiva.

## 2026-10-17 — Carcasa v0.10: lo que mostró la primera impresión de la v0.9

La v0.9 se imprimió (todo menos el brazo del auricular) y "funcionó casi perfecto". Las correcciones
del usuario y cómo quedaron en `hardware/case-via-clara/via_clara_v0_10.scad`:

- **Separadores del lado de la Pi.** Los separadores hexagonales quedaron sobre la Pi, junto al header,
  y bajo la HAT sólo hay cabezas de tornillos Phillips (así toda la altura queda de un lado). El
  conjunto ahora se termofija a la **mitad derecha**: las almohadillas pasaron ahí y reciben esos
  separadores. Del lado de la HAT alcanza con 2,1 mm de luz.
- **microSD.** Hubo que cortar el extremo trasero con una Dremel. Ahora hay lugar para 3,5 mm de tarjeta
  afuera del borde de la Pi + 1,0 de luz (`SD_CARD_OUT`, a medir).
- **Paredes.** Pasaron de 2,2 a 1,6 en los costados y de 2,7 a 2,4 arriba y abajo. El cuerpo quedó en
  92,9 × 28,7 × 36,6 (antes 91,9 × 31,4 × 37,6).
- **Cámara girada 90°.** La imagen salía girada respecto de la vista del usuario. El conector queda ahora
  en el costado que mira a la Pi, y el flex va derecho al CSI sin retorcerse. Si sale cabeza abajo, se
  corrige con una rotación de 180° por software.
- **Soporte cuadrado del lente.** Es más grande que en el plano y no entraba: hubo que poner la cámara
  detrás de los nervios. Ahora tiene lugar (`AI_CAM_HOLDER`, a medir).
- Como el flex ya no apoya en el piso de la nariz, la traba delantera recupera su par de abajo (6 trabas)
  y la perilla de la corredera crece a 9,1 mm de ancho.
- **Botón.** El pulsador real es un 6 × 6 de 4 patas, de ~5 mm de alto, y no pasaba (el cajón estaba
  pensado para un SMD de 2,5 que entraba deslizando desde abajo). Ahora va en un bolsillo abierto hacia
  adentro: la tecla, con brida rectangular, y el pulsador entran derecho, y una gota de pegamento lo
  fija. Las patas se recortan a 1,5 mm. La cara de la Pi se modela más baja en el centro (`PI_PARTS_LOW`).
- Nueva verificación `stack_insert` (el conjunto bajando a las almohadillas). Las 15 verificaciones y
  las de cada pieza pasan.

**Pendiente**: medir los separadores sobre la Pi (`HEX_H`, `HEX_AF`), las cabezas bajo la HAT, cuánto
sobresale la microSD y el soporte del lente, y con eso imprimir primero la nariz. Subir los STL a la
carpeta `modelo_3d` del Drive de ViroVision: quedó pendiente porque el Chrome conectado no tenía esa
cuenta.

## 2026-10-19 — Zoom digital sobre el cartel en modo ómnibus

- **Prueba de campo del modo ómnibus** (el usuario): con buena toma el cartel se detecta y el catálogo
  corrige bien, y el supermercado anda perfecto. El problema es la distancia. El ómnibus se detecta de
  lejos, pero el cartel o no aparece o sale borroso, y sólo se lee con el ómnibus prácticamente encima.
  Eso es tarde si no para en la parada. Las mejores lecturas fueron con el ómnibus quieto en un semáforo.
- **Diagnóstico en el código**: el stream de donde sale el recorte es de 1024 px sobre un sensor de
  4056; el OCR recibe un cartel de pocos píxeles que `bus_banner.crop` sólo reescala. En el fuente de
  picamera2 se confirmó que la zona de entrada del detector del IMX500 es un control propio
  (`set_inference_roi_abs`, fijado al sensor entero), separado del `ScalerCrop` del ISP, y que
  `convert_inference_coords` usa el `ScalerCrop` de cada frame.
- **Decisión** (ADR 0006, actualización 2026-10-19): zoom digital **dinámico** con `ScalerCrop`,
  centrado en el cartel de mayor área entre los alargados (`widest_sign`), hasta que el cartel mide ~64 px de alto y nunca más de la mitad del
  ancho del frame; se sostiene 1,5 s si el detector pierde el cartel y después vuelve a 1x. El usuario
  aceptó perder campo de visión ("si se mira hacia donde viene el ómnibus el campo ya es muy amplio")
  mientras no agregue una latencia palpable.
- **Implementación** (rama `feat/bus-dynamic-zoom`, sólo en ViroVision; el repo de Magalí no se toca):
  `virovision/zoom.py` (geometría pura y controlador), `Camera.zoom_bounds`/`set_zoom` y la opción
  `--bus-full-res`. En `bus.py` el tracker recibe las cajas en el **campo completo** y el `Watcher`
  recibe un `ZoomedFrame`. El lector traduce la caja al frame con zoom; si el zoom cortó el cartel, no
  lee y no descuenta el intento. El umbral de altura del cartel se ajusta al zoom de cada frame.
  `--no-bus-zoom` apaga el zoom para comparar. Tests: `test_zoom.py`, más casos en `test_bus.py` y
  `test_camera.py` (192 pasan).
- Detalle que destapó un test: el frame real es de 1024×**766**, no 768. La geometría usa escalas
  separadas en x e y, así que no la afecta.

**Pendiente**: probar en la placa. Verificar que `ScalerCrop` no altere la inferencia y medir cuántos
frames tarda en aplicarse el recorte. Verificar `ScalerCropMaximum` en el modo agrupado. Medir la
memoria y los cuadros por segundo con `--bus-full-res`. En la calle, comparar con y sin zoom la
distancia a la que se anuncia la línea. Si el cuello resulta ser el detector, que no ve el cartel de
lejos, encarar la fase 2: mover también la zona de entrada del detector.

## 2026-10-21 — El cartel se lee con el box del YOLO, sin márgenes

- **Pregunta de los compañeros**: el recorte que muestra la app ¿es el box del YOLO tal cual? No lo era.
  El daemon armaba el `Pipeline` sin `margins`, así que se aplicaban los valores por defecto de
  `bus_banner.crop.expand_banner`: 18 % a la izquierda, 6 % a la derecha y 6 % arriba y abajo. La
  imagen que muestra la app es ese recorte expandido, el mismo que leyó el OCR.
- **Decisión del equipo** (el usuario): con el detector reentrenado en la V100 (unas 500 fotos, no las
  ~140 del primer fine-tune que cita el ADR 0006) el box se usa tal cual, sin colchón en el código.
  Ahora `bus.py` le pasa `margins=SIGN_MARGINS = (0, 0, 0)` al `Pipeline`. Los márgenes dependen del
  modelo que dibujó el box (lo dice el propio `Pipeline`), y el modelo se elige en ViroVision
  (`--bus-model`), así que el valor vive acá: el repo de Magalí no cambia. Si la wheel instalada no
  acepta `margins`, el daemon arranca igual con los márgenes de fábrica y lo avisa en el journal.
- Commit en la misma rama `feat/bus-dynamic-zoom`.

**Pendiente**: el riesgo conocido de quitar el margen izquierdo es perder el primer dígito (pasó con el
primer modelo, 2026-09-15: "15" por "115"). Revisarlo en la próxima prueba de campo y, si hace falta,
con `bus-banner evaluate` sobre las 117 imágenes con margen cero. Seguir con la prueba del zoom contra
un video, que quedó a medias el 2026-10-19 porque se perdió la placa.

## 2026-10-21 — Carcasa v0.11: lo que mostró la impresión de la v0.10

La v0.10 impresa salió mal ("espantoso"). Lo que falló y cómo quedó en `via_clara_v0_11.scad`:

- **Ventana de la llave demasiado larga.** El usuario quería que calzara justo con el switch: ahora mide
  4,2 × 7,4, frente a la palanca, y la perilla de la corredera 3,8 × 3.
- **Las guías de la cámara no se podían imprimir** (nervios de 0,65 y de aplastamiento de 0,6, aun con
  la calidad al máximo). Ahora son nervios de 1,2 con 0,3 de luz, sin nervios de aplastamiento.
- **El botón chocaba con el disipador** de la Pi (medido: 12 × 12 × 4; el usuario lo quiere mantener).
  El botón pasó a x −14, y el disipador entró al modelo y a las verificaciones.
- **La microSD estaba en espejo** (el slot no está centrado en el borde de la Pi). Se corrigió de lado, y
  el espacio ahora se abre por el extremo trasero para sacar y poner la tarjeta.
- **El brazo del auricular no entraba**: su tubo arrancaba 0,6 adentro del zócalo y los topes de la
  ficha trababan. Se corrió el tubo, se sacaron los topes y la ficha tiene 0,35 de luz por lado.
- **Seguía grande y con relleno en los extremos.** La cámara se acercó a la Pi (quedan 3,2 mm para que
  el flex baje al CSI), la nariz quedó más baja (32,2) y el extremo trasero es una cáscara. El cuerpo
  quedó en 83,4 × 28,5 × 37,2.
- **Los pernos traseros se rompían.** Ahora hay un par de trabas atrás, en x 30, como las de los costados.
- Error mío del proceso: mandé a imprimir la v0.10 con medidas supuestas sin confirmar. Las verificaciones
  pasaban contra maquetas, pero las maquetas no tenían el disipador ni el pulsador real.

Con las medidas reales que pasó el usuario (disipador 12 × 12 × 4; hexágonos de 2,2 entre caras que
asoman 1,2 sobre la Pi; soporte del lente 11 × 11 × 3 y lente de Ø 8 × 1; pulsador SMD de 4 × 4 × 1, con
una tecla impresa pegada encima y una tapita detrás, la pieza 06):

- **Sin termofundir por ahora**: los zócalos de los hexágonos tienen 0,2 de luz por lado para que la placa
  entre y salga sin presión, y la pared de la mitad izquierda apoya en las cabezas de los tornillos del HAT.
- **Dos versiones** (`VARIANT` en el `.scad`; `export.sh` arma y verifica las dos): `integrated`, con la
  cámara en una ranura de las dos mitades, y `cap`, un cuerpo de tres piezas en el que la cámara va
  pegada sobre 4 postes de una tapa aparte (pieza 07, `*_tapa.stl`). La tapa queda atrapada por un reborde
  en una ranura de las dos mitades. Como su par de trabas delantero caería en la tapa, en esa versión el
  par de x −12 se da vuelta y engancha en x −22. La corredera, el brazo, la tecla y la tapita son las
  mismas en las dos.

Revisión multi-modelo (`/tackle-review`, Opus + Sonnet + Haiku + Codex, tres rondas). Lo que encontró:

- Los postes que tenían que sujetar el conjunto no lo tocaban: ahora lo sujeta la pared, apoyada en los tornillos.
- El lente de Ø 8 no pasaba por el plano de la junta: el agujero ahora es de 9,4, con una verificación
  nueva, `cam_insert`.
- La tapita del botón no tenía lugar para los cables: ahora tiene 1,0 de luz, un taco y muescas.
- Las trabas eran más finas que las de la v0.9: volvieron a sus valores, con paredes de 2,7.
- La corredera de la versión con tapa quedaba 0,6 corta de ON. Ahora es una sola corredera para las dos
  versiones.
- En la versión con tapa no había ninguna traba adelante.
- El README tenía números viejos.

**Pendiente**: imprimir primero la nariz de prueba; medir lo que el README marca `MEASURE`, sobre todo el
rigidizador del flex de la cámara (tiene 1,4 mm para doblar) y lo que asoma de la microSD (la punta
queda ~2 mm adentro: hace falta pinza). Subir los STL al Drive de ViroVision (`modelo_3d`).

## 2026-10-22 — Zoom del modo ómnibus probado en la placa

- **Desplegados en la placa** (Zero 2 W) el zoom y el box sin márgenes, por SSH sobre `Jack_2.4`. El AP
  se baja por BLE con `tools/ap.py`. Ojo: cada reinicio del daemon lo vuelve a levantar, y hay que
  bajarlo de nuevo. El modo ómnibus se pone por BLE con `{"cmd": "mode", "value": 1}` en `control`.
- **Prueba contra `video2.MP4`** (el 115 del repo de Magalí) en la pantalla de la laptop: zoom 2.0x
  con el cartel en cuadro, detecciones en 68 a 76 frames de cada 75 a 15 fps, y vuelta a 1x al perderlo.
  Un cartel de ~10 px de alto, que sin zoom no se habría leído nunca (el mínimo es 22 px), se anunció a
  los 7,6 s, después de tres lecturas ilegibles. Uno más cercano se anunció a 1,0 s. En las imágenes de
  evidencia el recorte se ajusta al LED sin margen, y el "1" de 115 entró completo.
- **`--bus-full-res` (4x) no sirve en la Zero 2 W**: 10 fps, 65 MB libres, y la cámara se trabó con el
  primer ómnibus (`Camera frontend has timed out`), lo que terminó en un reinicio del daemon. Se sacó de
  `/etc/default/virovision`; la opción queda en el código para otra placa, con la advertencia en la
  ayuda, en el README y en el ADR 0006.
- De paso: se borraron los worktrees `viro_vision-zoom` y `viro_vision-review`, y se volvió a crear el
  del zoom para estos documentos. `viro_vision-case` se dejó porque tiene trabajo sin commitear de otra
  sesión.

**Pendiente**: la prueba en la calle, con y sin zoom (`--no-bus-zoom`). Medir a qué distancia se anuncia
la línea. Si el cuello resulta ser el detector, que de lejos no encuentra el cartel, encarar la fase 2:
mover también su zona de entrada. Abrir el PR a `staging`.

## 2026-10-22 (cont.): vuelven los márgenes del cartel para el OCR

- **Pedido del usuario**: el "1" del número de línea sigue siendo un problema leyendo el box del YOLO tal
  cual (decisión del 2026-10-21). Vuelve la holgura, la mayor a la izquierda y "un poquito al resto, como
  antes": `SIGN_MARGINS = (0.18, 0.06, 0.06)`. Son los valores por defecto de `expand_banner`, medidos
  sobre las 117 imágenes de evaluación, pero ahora se pasan explícitamente desde ViroVision.
- **Interacción con el zoom**: el lector descartaba una lectura sólo si el zoom cortaba el box crudo.
  Ahora mira el box con márgenes (`_with_margins`): si el margen izquierdo cae fuera del recorte de la
  Pi, el pipeline lo cortaría en silencio y se volvería a perder el primer dígito. Test nuevo en
  `test_bus.py` (195 pasan).
- La app sigue mostrando exactamente el recorte del OCR, con el margen incluido.
- Rama `fix/bus-sign-margins`.

## 2026-10-22 (cont. 2): la documentación de los tres pilares, al día con el código

- **Pedido del usuario**: actualizar toda la documentación (app, ML, hardware y carcasa) con lo
  trabajado en septiembre y octubre. Pidió tono formal, en tercera persona y sin raya larga, y usar
  `tackle-ticket` para encontrar lo que faltara mencionar. Rama `docs/october-knowledgebase`.
- **Método**: tres auditorías en paralelo, una por pilar, que contrastaron cada documento con el
  código. Encontraron unas ochenta discrepancias, cada una con su fuente. Lo más repetido:
  - el Coral TPU, la Camera Module 3 y el DAC I2S seguían en READMEs, ADRs y la skill;
  - la Pi 3 B+ figuraba como placa vigente;
  - la batería figuraba en nulo y la carcasa como "pendiente";
  - `PROJECT-STATUS.md` decía "última actualización 2026-09-16" y "todo está en `main`";
  - faltaban el catálogo, la evidencia, el zoom, los márgenes, el reentrenamiento en la V100, la
    batería, el arranque en 16 s y la carcasa v0.10 a v0.12.
- **Decisiones del usuario**:
  - la carcasa se documenta hasta la v0.12, leyendo el worktree `viro_vision-case` sin tocarlo,
    porque esa rama es de otra sesión;
  - el reentrenamiento en la V100 con ~500 fotos es un hecho. Sus épocas, métricas y pesos no
    constan en ningún repositorio y quedan como `PENDIENTE`.
- **El "1" y los márgenes, explicados**: el usuario reportó que a veces el "1" se perdía, y la
  sospecha era que se confundía con una arista del box por los keypoints. No es así:
  - el detector es un YOLO11n de **cajas** (dos clases, `bus` y `bus_sign`), no un modelo de pose;
  - el box se ajusta a los LEDs, el número de línea está a la izquierda del cartel y el "1" es un
    trazo vertical fino;
  - si el borde izquierdo del recorte cae sobre él, el detector de texto del OCR lo pierde o lo toma
    por el borde ("15" por 115, ya visto el 2026-09-15).
  Por eso el margen izquierdo es el triple del derecho. Quedó escrito en el ADR 0006, la tesis
  (§7.4.6 y anexo 12.8), `ml.md` y `hardware/raspi/README.md`.
- **Fecha corregida**: los márgenes volvieron el 2026-10-22 (#122), no el 10-23 como decía la entrada
  anterior de esta bitácora. Se corrigió el encabezado y el docstring de `SIGN_MARGINS` en `bus.py`.
- **Qué se tocó**:
  - reescritos: `PROJECT-STATUS.md`, `ROADMAP.md`, `docs/README.md`, los READMEs de `app/`,
    `hardware/`, `hardware/raspi/` y `ml/`, y la skill (SKILL.md y sus referencias, en español);
  - notas de actualización fechadas en los ADRs 0001, 0002, 0003, 0004, 0006 y 0007;
  - campaña nueva `docs/mediciones/2026-10-22-zoom-omnibus.md`;
  - en la tesis: el capítulo 3 sin el Coral, la línea de tiempo y el flujo de revisión multi-modelo
    en el 5, la etapa 4 del 6, el 7 (placa vigente, batería, §7.3.5 nueva sobre la carcasa, V100,
    cifras del 2026-10-12, márgenes, §7.4.10 nueva sobre el zoom, catálogo, app y conteos), el 8
    (`.apk`, la función `evidence`, journal persistente, `tools/ap.py`) y el anexo (perfil GATT
    completo, V100, márgenes, resultados vigentes).
- **Conteos corridos**: app, 332 tests en 36 suites; daemon, 195 pasan y 2 se omiten; pipeline de
  ómnibus, 96.

**Pendiente**:
- Métricas del detector reentrenado en la V100.
- Prueba en la calle con y sin zoom.
- Leer `/etc/default/virovision` de la placa para dejar en el README el nombre exacto del `.rpk` (la
  placa estaba en modo AP).
- Pushear la rama de la carcasa y pasar su README a la v0.12.
- Reemplazar las rayas largas que quedan en las secciones viejas de los documentos que no se
  reescribieron.

## 2026-10-22 (cont. 3): sin rayas largas en la documentación, y la tesis al Doc

- **Pedido del usuario**: completar lo pendiente de la entrada anterior y dejar la tesis en el Google
  Doc, como siempre.
- **Rayas largas**: se reemplazaron unas 380 en los ADRs (179), la skill y los documentos generales
  (unas 135) y los de operación (66), por comas, dos puntos o paréntesis según el caso. Quedan
  adentro de los bloques de código (comentarios de shell) y en lo que no se edita por regla: la
  bitácora, las campañas de `docs/mediciones/` y el README de la carcasa, que es de su rama.
- **README raíz y `CLAUDE.md`**: seguían diciendo "Coral TPU + Camera Module 3"; el README pasó a
  español y al estado vigente.
- **La placa**: no apareció por BLE (`tools/ap.py`: "No apareció"), así que el contenido de
  `/etc/default/virovision` sigue pendiente.
- **Ediciones hechas directo en el Google Doc, traídas al repo** (regla de `docs/tesis/README.md`:
  leer el Doc antes de publicar). Las encontró una comparación del Doc contra `63dae5e`, el commit del
  que se publicó:
  - en el capítulo 2, el alcance ("captura una imagen del entorno", "se integra") y dos objetivos
    reescritos, uno eliminado (OCR de etiquetas) y la "Nota de edición" borrada;
  - en el 3.1, el texto del equipo sobre la AI Camera (precio y por qué se compró), en tercera persona;
  - en el capítulo 6 y el 12.1, la referencia al anexo y el enlace publicado del Gantt;
  - en el anexo, la línea cortada "L: Po" de la entrevista;
  - las referencias internas pasan de "§" a "sec.", como las había dejado el equipo.
  No se trajo la fórmula de exactitud del Doc (`VP/Total`, le falta VN) ni los conteos viejos del
  capítulo 7. Quedan dos comentarios abiertos de Francisco en el Doc: la nota de edición y el
  entregable 12 (el manual, quizá un audio en la app).
- **La tesis, publicada en el Google Doc por la API** (conector de Google Docs, aprobado por el admin
  de WyeWorks). No se pegó el cuerpo entero, porque el Doc tiene imágenes que el equipo agregó ahí (el
  Gantt del capítulo 6 y su anexo) y se habrían perdido: `docs/tesis/sync_doc.py` compara cada sección
  del Doc con el repo y reemplaza sólo las que difieren, de abajo hacia arriba, con el `revisionId`
  como guarda. Fueron unas 50 secciones en 23 tandas, incluidas las nuevas 7.3.5, 7.4.10 y 8.6.3 y los
  renumerados 7.4.11, 7.4.12 y 8.6.4. Dos errores del script aparecieron en el camino y se corrigieron
  (un título que perdía su estilo cuando la sección empieza con una tabla, y un renumerado que usaba
  una posición ya corrida); el título roto de la 8.6 se reparó a mano. Verificado al final: ninguna
  sección difiere, las tres imágenes siguen y los títulos están en orden.
- **Quedaron sin tocar, a propósito**: la 2.3 (en el repo la tabla tiene asteriscos de negrita mal
  formados, y ahí está anclado un comentario de Francisco) y la 12.2.3 (en el repo hay emojis con la
  codificación rota y faltan las comillas; además, un integrante del equipo estaba editando esa sección
  en el Doc durante la sesión). Hay que traer esas dos al repo desde el Doc.
- Pendiente en el Doc: actualizar el índice (la API no lo refresca).
- **La 2.3 y la 12.2.3, traídas del Doc al repo.** La 2.3 vuelve a ser una lista numerada con el
  título de cada entregable en negrita (el repo tenía asteriscos sueltos de una conversión vieja). En
  la 12.2.3 el repo tenía la pregunta 17 duplicada y los emojis rotos; quedó una sola vez, con la
  versión que el equipo había revisado en el Doc (comillas y erratas corregidas), por decisión del
  usuario. En el Doc sigue la copia literal de esa tabla que alguien agregó el 2026-10-22, con dos
  títulos vacíos: la resuelve quien la agregó. Un emoji de la 12.2.2 («algún comercio ð️») viene roto
  desde la exportación de la encuesta, en el Doc y en el repo; no se adivinó cuál era.

## 2026-10-22 — Carcasa v0.12: lo que mostró la impresión de la v0.11

Se imprimieron las dos versiones de la v0.11. La de tapa de cámara necesitaba muchos más ajustes, así que
**se descarta** (`export.sh` ya no la genera; el código queda para limpiar). La integrada pasa a
`via_clara_v0_12.scad`:

- **Cámara:** las guías calzan bien con la placa, pero el lente no entraba. Del centro de la guía delantera
  a la pared del frente ahora hay 5,0 mm (`CAM_GUIDE_TO_FRONT`; antes 2,65): la nariz crece 2,35 mm.
- **Trabas delanteras:** estaban encima de las guías de la cámara, pegadas a ellas, y no podían flexionar:
  costaba cerrarlas y se partieron. El gancho pasó detrás de las guías (x −33) y la viga tiene 0,6 mm libres
  debajo (`SNAP_UNDER_GAP`).
- **Zócalos de los hexágonos:** salieron llenos (hexágonos de 2,6 entre caras y 1,2 de profundidad, los
  cerraban los perímetros). Ahora son agujeros redondos de Ø 3,4 × 1,5.
- **Ventana de la corredera:** 1 mm más ancha (5,2).
- **Botón y brazo del auricular:** perfectos, sin cambios.
- **Flex de la cámara tapando el switch:** probablemente la cámara estaba montada al revés; a confirmar.

Piezas de prueba en `export.sh`:

- `test_nose_left/right`: la nariz cortada en x −28.
- `test_nose_*_slot_plus02`: la misma nariz con la ranura de la cámara 0,2 más ancha (`RIB_GAP` 0,25), para
  comparar.
- `test_pads`: la pared con los 4 postes.

**Pendiente:** el resultado de esas pruebas; elegir el `RIB_GAP`; sacar el código de la versión con tapa;
actualizar el README a la v0.12.

### Pruebas de la v0.12 → v0.13 (`via_clara_v0_13.scad`)

- **Ranura de la cámara:** la de 0,2 más ancha calzó mejor; queda `RIB_GAP` 0,25.
- **Flex:** se forzaba. La cámara se corrió 1 mm hacia adelante (`CAM_BACK_X` −37,5): del conector al borde
  de la Pi hay 4,2 mm.
- **Componente en la esquina:** un componente chico del lado del lente, en la esquina del borde del
  conector y el borde de arriba, chocaba con la guía delantera. Esa esquina de la guía queda abierta
  (`CAM_CORNER_FREE` 7 × 3,5).
- **Zócalos:** los agujeros redondos de Ø 3,4 siguen chicos, así que el hexágono real es mayor que 2,2
  (¿se midió la rosca?). `test_hex_sizes` trae zócalos de 3,0 a 5,5 entre caras para encontrarlo; `test_pads`
  espera esa medida.

**Pendiente:** el tamaño del hexágono, la nariz v0.13 probada, sacar el código de la versión con tapa y
actualizar el README.

### Pruebas de la v0.13 → v0.14, carcasa completa (`via_clara_v0_14.scad`)

- **Cámara:** quedó perfecta (ranura de 1,62, 4,2 mm para el flex, esquina abierta).
- **Hexágonos:** entran en el zócalo de 5,0 entre caras (`test_hex_sizes`; el 2,2 del principio era el
  agujero de arriba). Pero un zócalo así pide un poste de ~8 mm, que caería sobre el header, los puertos y
  los componentes de fuera del anillo libre de Ø 6. Por eso cada poste mide Ø 5,4, termina 0,1 por encima del
  hexágono y tiene un perno de Ø 1,8 × 1 que entra en su agujero. Imprime hacia arriba, sin soportes.
- **Tapita del botón (pieza 06):** eliminada; el botón queda sujeto en su bolsillo.
- **Auricular:** es redondo, de Ø 14 × 5. La copa ahora es redonda, de Ø 15 × 6, y lleva una **rejilla a click**
  (pieza 07): un disco con ranuras y seis dedos con reborde que entran en una ranura de la copa, sin dedos
  del lado del tubo del brazo.

**Pendiente:** imprimir la v0.14 completa y probarla; actualizar el README (todavía describe la v0.11); sacar
el código de la versión con tapa; commitear.

### v0.15 (`via_clara_v0_15.scad`), revisión del usuario sobre la v0.14

- **Hexágonos:** el usuario prefiere zócalos hexagonales huecos (5,0 entre caras, como el número 5 de
  `test_hex_sizes`) en vez del perno. El poste resultante (Ø 8,2) se recorta a 0,3 del header y de los puertos
  (`pi_tall_parts`), donde queda 0,8 de pared en una cara plana. La maqueta de componentes bajos ahora supone
  que no hay nada dentro de su huella: hay que verificarlo en la placa real.
- **Tapa del auricular:** sólida, con una ranura de 1,6 × 8 hacia el oído (+X, supuesto), y el mismo click.
- **Corredera:** perilla 1 mm más saliente (2,5); agarra la palanca con un hueco rectangular a medida (0,1 de
  luz por lado) en vez de la herradura, con paredes 1 mm más largas; la carrera sigue exactamente a la palanca
  y la ventana no cambió de tamaño.
- **Botón:** cilindro liso de Ø 5 que se pega al pulsador, 2 mm más largo.
- La carpeta del escritorio de la v0.14 quedó sin imprimir; la v0.15 va en `~/Desktop/VIA_CLARA_v0_15/`.

### v0.16 (`via_clara_v0_16.scad`), impresión de la v0.15

La v0.15 impresa quedó casi perfecta. Lo único: los zócalos hexagonales levantaban la placa y las mitades no
cerraban. Los zócalos pasan a 3,5 de profundidad (2 mm más; `SOCKET_DEPTH`). Sólo cambia la mitad derecha
(`~/Desktop/VIA_CLARA_v0_16/`). Si el conjunto real es más grueso que la maqueta, el header queda más cerca de
la pared que los 0,6 previstos: revisarlo al cerrar.

### v0.17 (`via_clara_v0_17.scad`)

El auricular de Ø 14 no entró en la copa de Ø 15. Para probar, la copa pasa a Ø 17 (`CUP_D`); la tapa a click
crece con ella. Falta saber si el problema era la contracción del agujero o algo que sobresale del auricular.

### v0.18 (en curso): switch deslizante en la pared

El usuario compró un switch deslizante con brida de dos tornillos (separación medida 13,5, brida de 4 de
ancho). Va cableado al HAT y pegado del lado de adentro de la cara cabeza, con la perilla por la ventana: reemplaza
la llave del HAT y la corredera impresa (pieza 05). La ventana pasa a 4,2 de ancho (1 mm menos). Antes de tocar
la mitad izquierda, `test_panel_switch` prueba 5 separaciones de pernos (13,0 a 14,0) para la brida.

### v0.19 (en curso): segunda prueba del switch

De la prueba de la v0.18, la separación de 14,0 fue la más cercana pero le faltaba 0,5; los pernos de Ø 1,5
quedaron flacos y cortos. `test_panel_switch` pasa a una sola ventana con pernos a 14,5, de Ø 3 y 2 mm de alto.
Si calza, va a la mitad izquierda.

Tras dos pruebas más (pernos de Ø 2,9 y luego de Ø 2,7 a 14,7), el usuario fijó la medida: pernos de Ø 2,3 a 14,8.

### v0.20 (`via_clara_v0_20.scad`): la versión para imprimir completa

El switch de panel queda integrado en la mitad izquierda. La ventana mide 4,2 × 7,4 y tiene dos pernos de Ø 2,3,
a 14,8 entre centros y 2 mm de alto, para los agujeros de la pestaña; se fija con gotita. La ventana bajó 2 mm
respecto de la de la corredera: probé una pestaña de 20 mm centrada en el lugar viejo y chocaba con la esquina
redondeada de arriba de la cámara. El largo real de la pestaña no está medido. Se eliminan la corredera (pieza 05)
y sus verificaciones; en su lugar está `panel_switch`, que comprueba que los pernos no toquen la mitad derecha, el
hardware ni el paso del flex. Las curvas pasan a 128 segmentos. `export.sh`: 36 ok. Copia en
`~/Desktop/VIA_CLARA_v0_20/`.

**Resultado (2026-10-30):** el usuario la imprimió y la armó completa con todo el hardware; quedó perfecta.

Pendientes: README y PROJECT-STATUS siguen describiendo la v0.11; sacar el código de la variante `cap`; commit y
PR a staging.

## 2026-10-31 — Carcasa v0.20 al repo, con todas las versiones

La v0.20 se imprimió y se armó completa (2026-10-30): quedó perfecta. A pedido del usuario, los STL de todas
las versiones (v0.9 a v0.20, con las piezas de prueba y los LEEME) pasan al repo, en
`hardware/case-via-clara/versions/`, en vez de quedar sólo en el escritorio o ir al Drive. El README de la
carcasa y el PROJECT-STATUS se pusieron al día con la v0.20; la rama se integró con `staging`.

**Pendiente**: sacar del `.scad` el código de la variante con tapa (ya no se exporta); los postes 1 mm más
bajos, si el usuario lo retoma.

## 2026-11-02 — Modo producto y modo desarrollo en la app

**Pedido**: que la app quede limpia para quien la usa y que lo de desarrollo (fotos, campos de la
lectura, selector de modelo) se vea sólo a pedido. La telemetría a Supabase no cambia: el ajuste es
sólo de interfaz.

- Ajustes suma "Modo de la app", con dos opciones: **Modo producto** (por defecto) y **Modo
  desarrollo**. Es un `radiogroup` y no un interruptor, por la misma razón que "Dónde se escucha", y
  la elección se dice en voz alta. Se guarda en el teléfono (`services/storage/appModePreference.ts`);
  cualquier valor raro o una falla de lectura cae en modo producto.
- En **modo producto**, Inicio muestra el modo, sus dos botones y el de leer. No muestra los campos
  de la lectura (producto, marca, detalle, línea, destino), la foto del dispositivo, los ómnibus
  detectados, el aviso de "no disponible en esta versión" ni las líneas de estado o error. Queda una
  sola línea, "El dispositivo no pudo sacar la foto", porque es la única falla que se resuelve ahí
  mismo. El selector de modelo de Ajustes también queda sólo en desarrollo.
- La decisión vive en una función pura (`features/reader/homeView.ts`) con sus tests.
- No cambia nada de lo que se registra: el pipeline, la telemetría y la subida de evidencia no leen
  el modo.

- Revisión multi-modelo (Opus, Sonnet y Haiku; Codex no corrió: la CLI pide `gpt-5.5`, que no está
  disponible con la cuenta de ChatGPT). Sin hallazgos críticos ni mayores. Se aplicaron: la falla de
  captura pasa a un campo tipado (`failure`) en vez de comparar el texto en español; esa línea va sin
  el rótulo "Última lectura"; una elección de modo hecha antes de que cargue la guardada ya no se pisa;
  sin modelo de nube, el aviso pasa a la pista de VoiceOver del botón de leer en modo producto.
- A pedido del usuario, en modo producto: Inicio deja la última lectura escrita en una sola línea (la
  frase que se dijo, campo `resultPhrase`), para que VoiceOver pueda volver a ella; y la pestaña
  Dispositivo esconde su línea de estado (la conexión se dice por voz y la cuenta el botón).

**Pendientes**: `services/evidence` sigue guardando las fotos en `cache/evidence-shown/` aunque no se
muestren; no hay test del provider (el repo no tiene `@testing-library/react-native`); verificar en
el iPhone que el título "Modo de la app" no se diga dos veces con VoiceOver.

## 2026-11-02 — Revisión de toda la base (app, placa, Supabase)

**Pedido**: revisar la base entera con el flujo `tackle-review` y corregir errores, optimizaciones y
fallas. Rama `fix/codebase-review`, desde `staging`. Cinco revisores en paralelo (Opus sobre
`app/src/services` y `features`, Opus sobre `hardware/raspi`, Sonnet sobre la interfaz y Supabase,
Sonnet sobre los contratos entre los tres pilares, Haiku sobre tests y CI) y cuatro rondas de
re-revisión sobre lo corregido. Codex no corrió (la CLI pide `gpt-5.5`, que la cuenta de ChatGPT no
tiene).

Lo corregido, por pilar:

- **App.** El envío de audio a la placa no recibía la señal de corte, así que el límite de 8 s nunca
  llegaba al POST. La copia de la lectura de ómnibus a la placa salía con la salida en el teléfono
  (dos voces) y sin red con la placa (síntesis pagada para nadie): ahora sólo con salida
  "dispositivo" y la placa alcanzable. Al conectar se lee una vez la característica `mode`, porque
  la placa no la notifica al suscribirse y un daemon reiniciado volvía en reposo mientras la app
  seguía en ómnibus; al perder el enlace se olvida el modo. La telemetría sin red descartaba un lote
  entero a los tres `record()`: un fallo de red ya no cuenta como intento (un timeout o una
  respuesta de error sí) y, sin red, se deja de disparar un envío por evento. Una elección de salida
  o de modelo hecha antes de que cargue la guardada ya no se pisa. Se registran las fallas de
  `readWifi` y el estado de `BleRadioOffError`; `Speech.stop()` quedó dentro del `try`.
- **Placa.** Un botón durante la carga del OCR al arrancar (20 a 120 s) no decía «preparando»
  porque esperaba el lock de la carga; ahora lo dice antes de esperar, una sola vez aunque haya dos
  pulsaciones. El zoom del cartel se deshace antes de esperar a los hilos (la foto de supermercado
  del mismo doble clic salía recortada) y al empezar cada corrida. La evidencia en el hilo de OCR
  quedó protegida (una excepción ahí mataba la lectura con el modo "activo"), la línea de tiempo se
  reinicia por corrida y `setup.sh` reinicia el servicio en un redeploy.
- **Supabase.** El proxy de visión valida también la ruta por proveedor (antes cualquier endpoint
  del host recibía la clave), limita el cuerpo contando bytes, no sigue redirecciones, corta la
  llamada si el teléfono se va (con un límite de 60 s hasta los headers), no devuelve el nombre del
  secreto ni el error interno y pasa `retry-after`. La función de evidencia tiene un freno por IP.
  **Hay que redesplegar las dos funciones** para que valga.
- **Contratos.** Las referencias de evidencia aceptan más de tres dígitos de track (placa, app y
  función), porque pasado el track 999 todo daba 404.
- **CI.** Un job nuevo corre los tests de Python de la placa (verificado en un venv limpio); un test
  de avisos dejó de depender de un `sleep` fijo.

**Pendientes** (encontrados, no corregidos):

- **Decisión del equipo: la clave del AP es fija y pública** (`virovision2026`, en el repo) y el
  servidor HTTP de la placa no pide autenticación: cualquiera que se una al AP puede bajar las fotos
  del entorno del usuario o reproducir audio por el parlante. Lo propone una clave por unidad
  publicada por la característica `wifi` y un token por sesión en los endpoints. Contradice lo
  aceptado en el ADR 0003, así que va con ADR.
- Verificar en la función desplegada qué header de IP sobrescribe el edge (el freno por IP puede ser
  esquivable).
- Telemetría sin clave de idempotencia (un lote reintentado se inserta dos veces).
- Menores de accesibilidad: el botón de leer en `loading` muestra sólo el spinner, sin el texto; la
  línea de estado de Conectar usa `accessibilityLiveRegion` sin anuncio en iOS; la imagen de Inicio
  sin `accessible`.
- Código muerto: `features/auth` y sus claves de `es.ts`; `settings.intro` y `connection.connecting`;
  en la placa, los comandos `measure`/`photo` y la característica `transfer`.
- Placa: carrera de `camera.start()` contra `restart_camera`; `play_sequence` puede pisar un `play`;
  el apagado espera al executor; `instalar-daemon.sh` borra la instalación antes de que `setup.sh`
  termine bien.

## 2026-11-03 — La clave fija del AP, riesgo aceptado

Del pendiente de la revisión de ayer: el equipo eligió **dejar la clave fija del AP y el HTTP sin
autenticación como riesgo aceptado** para el prototipo, porque hay una sola placa y no hay un
adversario plausible en el alcance de la tesis. Quedó escrito como actualización del ADR 0003, como
fila en la tabla de riesgos de la tesis (sec. 6.7) y en el comentario de `ap.py`. Para una versión
distribuible: clave por unidad y luego token por sesión (trabajo futuro).

**Desplegadas** `vision` y `evidence` con los cambios de #126 (token nuevo en
`~/.config/virovision/supabase-token`; el anterior daba 401). Verificado: una ruta fuera de la lista
(`/v1/files`) se rechaza y `evidence` contesta 405 a un GET. Falta una lectura de supermercado real
desde la app para confirmar el camino completo.

## 2026-11-07 — Placa nueva y el modo de la app como desplegable

**Placa nueva, misma microSD.** La Zero 2 W se rompió de nuevo y se compró otra; la tarjeta es la
misma, así que arrancó con todo lo que tenía. Se le sumó la red del laboratorio (`TIC.nmconnection`
en `bootfs`, 2,4 GHz, WPA2/WPA3), pero la red rechazó la clave (`need-auth → no-secrets` en el log de
NetworkManager): queda por confirmar. En TIC, además, `virovision.local` no resolvía. El despliegue
se hizo por el hotspot del iPhone: cámara verificada con `rpicam-still`, y el daemon de `staging`
(PR #126; sólo cambiaban `bus.py` y `evidence.py`) instalado sobre el `.venv`, con el `.tgz` de
`bootfs` y el `instalar-daemon.sh` puestos al día. Con la placa de vuelta en modo producto, el
usuario reportó que todo funciona desde la app (lectura de supermercado incluida, lo que cierra el
pendiente del despliegue del proxy del 2026-11-03) salvo el auricular.

**Audio de la placa nueva: se oye muy bajo, pendiente.** El software quedó descartado: el overlay
está cargado, el GPIO 12 es PWM0 y `speaker-test`/`aplay` reproducen sin errores en los dos canales;
sólo se escuchó un pitido muy bajo. Quedó cambiado en la tarjeta `audio_pwm_mode=2` (copia en
`config.txt.antes-pwm2`), sin veredicto, y el PCM al 100 %. Se retoma en otra sesión.

**El modo de la app es un desplegable** (pedido del usuario: dos botones ocupaban mucho para algo
que sólo usa el equipo). Se extrajo `components/dropdown-select.tsx` del selector de modelo, y los
dos selectores lo usan. La revisión multi-modelo encontró dos cosas que se corrigieron: el
«Modo producto.» hablado espera 600 ms a que el menú se cierre, porque si no se pisaba con
VoiceOver leyendo el botón al que vuelve el foco (una primera versión demoraba el cambio entero, y la
segunda vuelta mostró que así VoiceOver leía el valor viejo); y volver a elegir el modelo vigente
sigue guardándolo.
La tarjeta del modo perdió su encabezado, que se decía dos veces.

El reporte «en modo producto no se oculta el modelo» no se reprodujo en el código: la tarjeta del
modelo está detrás de `isDevelopment` desde el PR #125. Se sospecha un build anterior; a confirmar
con el build instalado.

### Pendientes

- Audio de la placa nueva (ver arriba).
- Confirmar la clave de la red TIC.
- Confirmar qué build mostraba el modelo en modo producto.

## 2026-11-09 — Carcasa v0.21 a v0.26: la cámara girada

Esta entrada resume las sesiones de la carcasa del 2026-10-31 al 2026-11-09, que no se habían commiteado.

**El problema.** Con la v0.20 armada y puesta en la patilla derecha, la foto salía girada 90°. El detector
de ómnibus corre dentro del sensor IMX500, así que el giro no se arregla por software: hay que girar la
cámara en la carcasa.

**Dos alternativas, impresas las dos.**

- **v0.21**: la v0.20 girada entera, con la cara de la HAT arriba. El elástico y el brazo pasan a la cara que
  apoya en la patilla, sobre la junta. Antes hubo un intento con el corte en Z = 0, que se descartó: el
  usuario quería rotar todo tal cual.
- **v0.22**: la v0.20 con **sólo la cámara girada** un cuarto de vuelta en su plano, con sus guías. El
  conector queda hacia abajo, y el flex baja, va por el piso y sube frente a la Pi. El usuario resuelve el
  recorrido del flex.

Las dos pasaron una revisión multi-modelo (Sonnet, Haiku y Codex; Opus no corrió por el límite de gasto de
la organización). Se corrigió, entre otras cosas, que el componente de la esquina de la cámara entraba
primero al deslizar la placa y rozaba la guía. **El usuario eligió la v0.22.**

**Lo que pidió después**, cada cambio entregado en una versión nueva:

- **v0.23**: la cámara 2 mm más lejos de las placas, porque ahí va enrollado el flex. La tapa del auricular,
  1,5 mm más alta (`GRILLE_RAISE`), porque no hacía click; con tapas de prueba de 1 y 2 mm.
- **v0.24**: la ranura de la microSD 1 mm hacia la junta. La guía delantera de la cámara, abierta en toda
  la franja de abajo, en las dos mitades. **Se imprimió y armó: "está bien de bien".**
- **v0.25**, con lo que mostró la v0.24:
  - el botón, centrado en la cara externa;
  - el mini HDMI y el micro USB de la Pi sobresalen 2 mm del borde, no 0,8, y el conjunto entraba a la
    fuerza. El hueco interior crece 1,2 mm de cada lado y la carcasa pasa a 39,8 mm de alto. Se descartaron
    las guías en la pared porque caían sobre las trabas de la cara de abajo;
  - los zócalos hexagonales, 2 mm más profundos (5,5);
  - la patilla del lente pasaba justo por encima del brazo del auricular: los puentes del elástico suben y
    el zócalo del brazo baja (`ELASTIC_Z`, `ARM_Z`). El transductor sigue a la patilla, para no moverse
    respecto de la oreja;
  - ganchos de las trabas más anchos (7 y 5 mm) y diente de 0,5.
- **v0.26**: la patilla todavía tocaba el brazo. Ahora quedan 11 mm entre sus ejes (5,5 arriba y 5,5 abajo
  del centro), lo máximo que entra en la parte plana de la cara.

**Impresión** (FLSUN T1 Max, PLA, fuzzy skin). La 02 va boca arriba. La 01 boca abajo da un exterior muy
prolijo, pero el borde de la junta pierde definición y las trabas no enganchan bien. Se recomendó apagar el
fuzzy skin en los primeros 3 mm y compensar la pata de elefante (0,2).

**En el repo.** La rama `feat/case-v0-26` sale de `staging` y reemplaza el modelo vigente (v0.20 → v0.26).
`versions/` suma de la v0.21 a la v0.26, con sus STL, su LEEME y su `.scad`. `export.sh`: 36 ok. El trabajo
viejo de la rama `fix/case-v0-21` quedó en un `git stash` del worktree.

### Pendientes

- Imprimir y armar la v0.26: probar la patilla con el brazo, los conectores de la Pi, los zócalos de 5,5 y
  las trabas nuevas.
- Probar la 01 boca abajo sin fuzzy skin en el borde; si sigue sin enganchar, un chaflán de 0,4 en la junta.

## 2026-11-09 — La tesis, revisada con los comentarios del equipo

**Pedido**: el equipo comentó y corrigió el Doc, sobre todo las partes escritas con IA (negritas,
tono). Iterar sobre eso, con foco en el desarrollo propio (OCR, YOLO, app, carcasa), benchmarks al
día, problemas con su solución y alternativas, y el cambio de alcance de supermercado.

- **El Doc estaba adelante del repo.** Desde el 22 de octubre el equipo reescribió en el Doc el marco
  teórico (que pasó a ser el capítulo 3, antes que el estado del arte), sacó negritas y frases de
  remate, agregó citas numeradas y la sec. 7.2.9. Se importó el Doc entero al repo antes de tocar
  nada (commit propio; `03-marco-teorico.md` y `04-estado-del-arte.md` cambiaron de número). El
  conversor (en el scratchpad, no versionado) arma el Markdown desde `read_doc`; quedó verificado con
  `sync_doc.py --report` en `ops=0`. Se perdió y se repuso la fila del riesgo de la clave fija del AP
  (#127), que nunca había llegado al Doc.
- **Capítulo 7 reescrito**: prosa llana, sin negritas en el cuerpo ni etiquetas tipo «Problema.»; en
  cada componente, problema, alternativas y solución. Nuevo: 7.3.6 (fallas de hardware: conector de
  cámara, sensor suelto al cerrar la carcasa, placa reemplazada el 7 de noviembre, audio bajo), 7.6.7
  (modo producto y desarrollo), 7.8.2 (la revisión de toda la base, #126), la tabla de la carcasa
  hasta la v0.25, y 7.5.4 con el alcance en tres pasos (canasta básica, alimentos, todo producto
  alimenticio; la canasta queda como conjunto de evaluación). Cifras al 9 de noviembre: 345 pruebas
  en la app, 197 en la placa, 122 PRs. Trece títulos renombrados en el Doc con `replaceAllText` antes
  del sync, para que no quedaran secciones duplicadas.
- **Comentarios atendidos**: tamaños de YOLO11 (3.4), Gemma para el respaldo (3.6), 3.9 escrita, 4.1
  en tercera persona, 4.3.1 coherente con el enlace real, 4.4 con Tesseract, PaddleOCR y RapidOCR,
  ADR 0005 (5.3), cifras de 5.4, «hoy no cuantificado» (6.6). En 2.1 se menciona el cambio de alcance.
- **Sin dato, quedó PENDIENTE**: las métricas del reentrenamiento en la V100 (no están en ningún repo
  ni en el Drive) y el resultado de Tesseract sobre las 117 imágenes.

### Pendientes

- Métricas del reentrenamiento en la V100 (7.4.3, 12.7): las tiene quien corrió el entrenamiento.
- Comentarios que son decisión del equipo: objetivos opcionales a trabajo futuro (2.2.3, 10), rehacer
  los diagramas de 7.1.3, el manual de usuario como audio en la app, el registro de reuniones (5.6).
- Agregar a la bibliografía la documentación de YOLO11 de Ultralytics y RapidOCR (se citan en 3.4 y 4.4).
- Actualizar el índice del Doc a mano (la API no lo refresca).

## 2026-11-10 — Carcasa v0.27: la copa del auricular, aparte

Pedidos del usuario para el brazo del auricular, para que el cable pase más fácil:

- **La copa, separada del brazo.** Es una pieza nueva (08) que se encastra en la punta del brazo igual
  que el brazo en la carcasa: un enchufe de 5,6 × 5,6 × 4,4 en el brazo, un zócalo con 0,35 de luz por
  lado en un saliente de la copa, y gotita si queda flojo. La copa se imprime con el piso abajo, sin
  soportes, porque el saliente ocupa todo su largo.
- **El canal ya no dobla a 90°.** Dentro del enchufe de la carcasa el cable bajaba recto y doblaba en
  esquina hacia el tubo; ahora dobla con 3 mm de radio. El paso por la pared de la carcasa pasa a Ø 3,8 y se
  abre en embudo hacia adentro. Se interpretó así «el encastre a la placa por dentro»; a confirmar con el
  usuario.
- **Pared del tubo más fina**: canal de Ø 3,4 (era 2,6), pared de 1 mm.

Al principio, el brazo salió en dos sólidos: el enchufe nuevo sólo tocaba la punta del tubo. Además, el
redondeo del zócalo estrechaba la boca y el enchufe chocaba al entrar. Se corrigieron las dos cosas, y se
sumaron dos verificaciones: `cup`, la copa contra la carcasa y el transductor, y `cup_insert`, la copa
deslizándose sobre el enchufe. `export.sh`: 40 ok. Cambian la 01 (el paso del cable), la 03 y la 08 nueva;
la 02 es igual a la de la v0.26. Rama `feat/case-v0-27`, sin commitear; STL en
`~/Desktop/Modelos 3D/VIA_CLARA_v0_27/` y en `versions/v0_27/`.

### 2026-11-11: v0.28, el brazo con más luz en la copa

El usuario imprimió la v0.27: todo salió bien salvo el brazo, que no calzaba en la copa, sobre todo el
enchufe rectangular. En el modelo el encastre estaba centrado y con 0,35 de luz por lado (se verificó con un
corte). La causa es la impresión: el zócalo de la copa queda acostado y su techo sale en puente, así que el
hueco se achica. Como el usuario sólo reimprime el brazo, la copa queda igual y el enchufe del brazo pasa a
5,1 × 5,1 (`CUP_PLUG_FIT`, 0,6 de luz por lado). Se confirmó que la copa, las mitades, el botón y la tapa
dan la misma geometría que en la v0.27: mismos triángulos y mismo volumen. `export.sh`: 40 ok. STL en
`~/Desktop/Modelos 3D/VIA_CLARA_v0_28/` y `versions/v0_28/`.

### 2026-11-12: v0.29, el encastre de la copa al revés

El usuario avisó que la parte del brazo que entra en la copa es demasiado chica. La v0.28 se había hecho
sobre un supuesto equivocado: que en la v0.27 el brazo no entraba. En realidad quedaba flojo, y achicar el
enchufe a 5,1 lo empeoró. La v0.29 lo agranda a 6,0 × 6,0, con esquinas de 0,8 (la luz queda en 0,15 por
lado en el zócalo de 6,3 de la copa ya impresa). Suma tres puntas de prueba (5,8, 6,0 y 6,2), sólo el
enchufe impreso acostado como el brazo, para probar en la copa antes de imprimir el brazo entero.
`export.sh`: 40 ok. Lección: ante «no calza bien», preguntar si entra justo o queda flojo antes de cambiar
la medida.

### Pendientes

- ~~Probar las puntas `test_cup_plug_*` de la v0.29 en la copa~~: el enchufe de 6,0 calzó perfecto (confirmado por el usuario el 2026-11-12). La v0.29 es la carcasa final, impresa.
- Commit y PR de la v0.27 a la v0.29 (rama `feat/case-v0-27`).
- ~~Lo pendiente de la v0.26~~: el usuario confirmó el 2026-11-12 que no queda nada por probar; la carcasa
  está impresa y es la versión final.

## 2026-11-12 — Tesis: alcance, periferia, carcasa hasta la v0.29 y trabajo futuro

**Pedido**: reescribir el alcance del modo supermercado como una ampliación de la canasta básica (se
cumplía con margen y sin costo de latencia), contar que el modo ómnibus sin conexión importa sobre todo
en la periferia y el interior, donde las líneas llevan letras, y volcar lo nuevo: carcasa, impresoras,
interruptor, cámara girada, modo producto, audio, limitaciones y trabajo futuro.

- **El equipo seguía editando el capítulo 3 en el Doc** (YOLO y OCR pasaron a 3.3.2 y 3.3.3, más
  ajustes en 2.4.2, 4.1.1 y 4.1.2). Se trajeron al repo antes de publicar y en esta pasada no se tocaron
  los capítulos 3 y 4. Se comparó el Doc contra el estado publicado el 2026-11-09 (`git archive` de ese
  commit) para separar lo del equipo de lo propio.
- **7.5.4** pasa a «Ampliación del alcance»: la canasta básica se cumplió, el modelo daba para más
  (yerba suelta), la latencia y el costo no cambiaron, y la canasta queda como conjunto de evaluación. Se
  dice además que el texto de la app («productos de supermercado») es más amplio que el prompt (sólo
  alimentos). En 2.1, la canasta básica queda como alcance original.
- **Periferia**: 7.2.4 da el motivo del modo sin conexión; 7.4.8 describe los prefijos que acepta el
  intérprete (CE, BT, D, E, G, L; 55 de 147 códigos del catálogo); la nueva 7.4.13 cuenta qué está
  soportado, qué casi no está medido (en las 117 imágenes hay sólo una línea con letras, la G) y qué no
  se anuncia (las líneas fuera del STM).
- **Carcasa** hasta la v0.29, con el cambio de la Ender 3 V3 a la FLSUN T1 Max, el interruptor de panel
  pegado y la cámara girada (el YOLO corre en el sensor). **Audio**: el auricular de 4 Ω, 260 Ω + 47 µF
  y los pines 12/14 (#130).
- **Nuevas**: 7.9 (limitaciones del prototipo) y el capítulo 10 (trabajo futuro): placa dedicada,
  batería mayor, amplificador, prueba en la calle, líneas periféricas e interior, respaldo local de
  supermercado, objetivos opcionales, seguridad y Google Play.

### Pendientes

- Las métricas de la V100 siguen sin dato.
- La bibliografía todavía no tiene la documentación de Ultralytics (YOLO11) ni la de RapidOCR.
- Actualizar el índice del Doc a mano.
- PR de `docs/thesis-team-review` a `staging`.

## 2026-11-12: el audio PWM pasa al pin 12, del lado de la microSD

**Qué.** El auricular resultó ser de **4 Ω**, no de 16 a 32 Ω. Con los 100 Ω en serie le llegaba un 4 % de
la tensión, lo que alcanza para explicar el volumen casi nulo de la placa nueva, y el pico de corriente
(3,3 V / 104 Ω, unos 32 mA) superaba los 16 mA que admite un GPIO. Se definió una resistencia de 260 Ω
(unos 12,5 mA de pico) más un capacitor de acople de 47 a 100 µF en serie, que corta la continua de 1,65 V
del PWM en silencio. Para que esos dos componentes entren en la carcasa, la salida se mudó de
`pins_12_13` (señal en el pin 32, masa en el 34) a **`pins_18_19`: señal en el pin 12, masa en el 14**. Es
el único otro par con PWM en el header y el más cercano a la microSD; el pin 6 se descartó como masa porque
cae en la zona que tocan los pogo pins.

**En el repo.** `setup.sh` escribe ahora el `dtoverlay=audremap,pins_18_19` (antes se ponía a mano) y borra
cualquier línea `audremap` anterior. Se actualizaron el README de `raspi/` y el de `hardware/`, la guía de QA
de supermercado y la skill.

### Pendientes

- La tarjeta de la placa ya tiene `pins_18_19` (cambiado desde la Mac, copia en `config.txt.antes-pins18`;
  `audio_pwm_mode=2` sigue sin veredicto). Falta soldar el auricular en los pines 12 y 14 con la
  resistencia y el capacitor, y probar.
- El pin 35 (GPIO 19) pasa a ser salida: tiene que quedar libre.

**Después, en la misma sesión.** Soldado en los pines 12 y 14, el audio funcionó pero muy bajo. Se
evaluaron alternativas de amplificación: la placa original de los auriculares (descartada: el
amplificador está dentro de un chip JieLi con Bluetooth, cargador y lector de microSD, y por USB no se
enumeró en la Mac), un seguidor de dos transistores, LM386 (electronica.uy), PAM8403 mini
(MercadoLibre), PAM8302 y MAX98357A, con el espacio libre en la carcasa v0.29 calculado desde el modelo
(~26 × 24 × 7 mm junto al header). **Con el tutor se decidió dejar el prototipo sin amplificador** y
documentarlo como trabajo futuro. Un hallazgo para el informe: la salida directa es la que **menos**
consume (~10 mW al sonar, menos del 1 % de la placa), no la que más. También quedó documentada la
prueba del circuito RC (260 Ω + 47 µF: funciona, volumen muy bajo) y por qué el volumen la vuelve
inviable para la calle: desde un GPIO de 16 mA, ningún circuito pasivo entrega más de ~1 mW en 4 Ω
(el RC da ~0,16 mW; un clase D a 5 V, hasta 3 W).

Quedó en el [ADR 0012](architecture/adr/0012-audio-del-prototipo-sin-amplificador.md), en la tesis
(sec. 7.3.1, 7.3.3 y la nueva sec. 10.1), en `REUNIONES-TUTOR.md`, en `PROJECT-STATUS.md`, en los README
de hardware y en la skill.

### Pendientes (actualizado)

- Medir con un multímetro en serie la corriente del transductor durante una lectura, y verificar si
  el PWM se detiene en silencio.
- Amplificación (trabajo futuro): MAX98357A en los mismos pines.

## 2026-11-12 (cont.): el audio sin amplificador, el camino del modelo de nube y el audio de la app, en la tesis

- **PR #130 integrado con `staging`** (merge de `staging` en la rama, no rebase, para no reescribir una
  rama que otra sesión tiene en su checkout). Los conflictos venían de que el PR editaba la tesis y los
  README de antes del #132. En los README, la skill y PROJECT-STATUS se tomó la versión del PR (ADR 0012:
  el transductor de 4 Ω sale del pin 12 con 260 Ω y 47 µF, sin amplificador, decidido con el tutor) y se
  quitaron las menciones del #132 que lo daban por «propuesta abierta».
- **Corrección de fondo**: lo que tiene 4 Ω es el propio transductor de conducción ósea, sacado de unos
  auriculares comerciales; la tesis hablaba de «un auricular de 4 ohmios» aparte.
- **Tesis**: 7.3.1 (fila y párrafo del audio), 7.3.3 (consumo del audio, ~10 mW), 7.3.6 (las dos
  pruebas, 7 y 12 de noviembre), 7.9 y una nueva **10.2 «Amplificación del audio del dispositivo»** con
  el techo de ~1 mW de un GPIO y la tabla de alternativas (MAX98357A recomendado); las 10.2 a 10.5
  pasan a 10.3 a 10.6.
- **7.2.2** cuenta ahora las tres etapas: Gemma en el teléfono (ago-12/13), la nube con la restricción
  de gratuidad para el usuario (ADR 0006, 30/8) y el paso de Flash a Flash Lite, y la medición del 2/9
  que dejó luna por defecto y qwen como alternativa.
- **Nueva 7.6.8 «Retroalimentación auditiva continua»**: el catálogo de avisos de la app, quién dice
  cada uno y por qué.

## 2026-11-17: marco teórico completo (seguimiento, mAP, cuantización, VLM, BLE y WiFi)

- **Importado del Doc** lo que el equipo editó desde el 12/11: 4.1 y 4.2 (la conclusión de 4.1.3 pasó
  a 7.3.1; los productos de 4.2 con su nombre como subtítulo) y una sección nueva **7.3.6 «Desglose de
  costos»** (borrador del equipo, con la impresión de la carcasa sin costo todavía). «Fallas de
  hardware» pasa a 7.3.7 y se actualizaron sus referencias (7.3.1, 7.2.1, 7.3.2, 6.7).
- **Capítulo 3** (Magui no llegó a terminarlo; lo completó Juan Lucas):
  - nuevas **3.1.3** (modelos de lenguaje y multimodales: tókenes, transformer, VLM, prompt, salida
    estructurada, alucinación), **3.3.4** (seguimiento por detección: IoU, método húngaro, SORT con
    Kalman, ByteTrack, ciclo de vida de la pista, fragmentación, votos y ventanas de supresión),
    **3.5.1** (BLE: GAP, GATT, UUID, notificación, ATT MTU) y **3.5.2** (WiFi, punto de acceso, HTTP);
  - en 3.1.1, particiones, hiperparámetros, aumentación y pseudoetiquetado; en 3.2, IoU, AP y mAP
    (mAP@0,5 y @0,5:0,95 se usaban sin definir); en 3.3.1, supresión de no máximos; en 3.3.3, nitidez
    por varianza del laplaciano y similitud de cadenas (Levenshtein, Ratcliff/Obershelp);
  - **3.4 reescrita** como teoría (borde y nube, cuantización PTQ/QAT, aceleradores, inferencia en el
    sensor, formatos de intercambio); el relato del spike de Gemma ya está en 7.2.2;
  - referencias rotas de la reestructuración arregladas (4.1.1→3.1.1, 3.4/3.5→3.3.2/3.3.3, estado del
    arte 3.6/3.4→4.6/4.4, 4.3), negritas fuera del cuerpo, erratas, y «desde 2024» con fuente (RN 0.76).
- **7.4.9**: los parámetros del seguidor (IoU 0,3, perdida a los 0,5 s, recuperable 5 s con IoU 0,2).
- **Bibliografía**: 22 fuentes nuevas, 77 a 98, en una sección al final para no correr la numeración.

### Pendientes

- Audio por PWM y filtro (teoría para 3.7) y el amplificador comprado: probarlo y documentarlo.
- 7.3.6: costo de la impresión de la carcasa, número de figura y la referencia a conclusiones.
- Índice del Doc a mano (3.1.3, 3.3.4, 3.5.1, 3.5.2, 7.3.6, 7.3.7).

## 2026-11-17 (cont.): reentreno de la V100, bibliografía única, figuras en el cuerpo y comentarios de Pancho

- **Importado del Doc** lo que el equipo editó en el día (36 secciones):
  - comillas “”, cita antes del punto y citas nuevas en 3.1;
  - costos de 7.3.6 (impresión 0,86 USD, total 211,12 USD);
  - el diagrama de Pancho en 7.4.1;
  - 2.4.4, que se integró en la introducción;
  - 2.3 sin el entregable de documentación técnica.
  
  Con un conversor nuevo de Doc a Markdown (en el scratchpad). `sync_doc.py` ahora trata las imágenes
  flotantes (posicionadas) como imágenes, porque antes habría borrado el diagrama de 7.4.1.
- **Reentreno de la V100**, con los datos sacados de `best.pt` y `results.csv`, que el usuario dejó en el
  Escritorio:
  - corrida del 15/10, 395 fotos (`find-bus-sign-7`), 120 épocas, lote 16;
  - AdamW automático, con casi toda la aumentación por defecto: no es la tabla del script, y la tesis lo
    aclara;
  - validación, época 105: P 0,940, R 0,926, mAP50 0,967, mAP50-95 0,739.
  
  En la tesis:
  - 7.4.3 cuenta la corrida, con la Figura 16;
  - 7.4.5 compara CPU contra V100 sin borrar las métricas viejas, avisa que las particiones son
    distintas y suma las Figuras 17 y 18;
  - 6.6, 7.9 y el anexo 12.7 quedaron actualizados, con las Figuras 19 a 21.
  
  Los archivos quedaron en `docs/mediciones/2026-10-15-reentreno-v100/`. Queda abierto evaluar el
  pipeline completo con este detector sobre las 117 imágenes.
- **Comentarios de Pancho**:
  - 4.5 escrita: conjuntos de datos, por qué un detector entrenado no escala a un supermercado, apps de
    asistencia y VLM. También se escribió 4.6, que tenía una sola frase.
  - 7.4.7: se sacó el pendiente de Tesseract.
  - 5.6: se sacó el pendiente del registro de reuniones.
  - Quedan para el equipo: el título de la portada (“discapacidad visual”), los diagramas de 7.1.3 y los
    colores de 7.4.1.
- **Bibliografía**:
  - una sola lista numerada del 1 al 98, sin subtítulos (en el Doc cada tema reiniciaba en 1);
  - la documentación interna va con viñetas;
  - las citas de autor y año de 4.4 y 7.6 pasaron a número;
  - 30 entradas nunca se citan en el texto.
- **Figuras en el cuerpo**, con numeración global:
  - capítulo 2: los gráficos de la encuesta que cita el texto (Figuras 1 a 13). Antes «Figura N» era el
    número de pregunta; ahora las preguntas sin gráfico se citan como «pregunta N, anexo 12.2.x»;
  - 4.7: el RTT promedio por protocolo (Figura 14), con aviso de que las condiciones de la medición no
    quedaron registradas;
  - 7.4.1: Figura 15;
  - reentreno: Figuras 16 a 21.
  
  Pancho sacó del Doc los diagramas de 7.1.3 para rehacerlos. Cuando vuelvan, pasan a ser las Figuras 15
  y 16, y las siguientes se corren dos lugares.
  
  Copias en `docs/tesis/figuras/`. Convenciones nuevas en `docs/tesis/README.md` y en la skill.

### Pendientes

- Evaluar el pipeline sobre las 117 imágenes con el detector de la V100.
- Condiciones de la medición de RTT por protocolo (Pancho).
- 7.3.6: “(referencia a conclusiones)” y el capítulo 9.
- Índice del Doc a mano.

## 2026-11-18: revisión del documento completo y publicación

- **Revisión de toda la tesis** con `tackle-review`. La primera ronda la hicieron Opus, Sonnet, Haiku y Codex
  sobre el documento entero; la segunda, Opus, Sonnet y Codex sobre los cambios; la tercera, Codex, que no
  encontró nada. Las correcciones se repartieron por capítulo entre cinco agentes.
- **Lo grave que se corrigió:**
  - los párrafos de Bluetooth y WiFi de 4.7, copiados de blogs, se reescribieron con las especificaciones;
  - el dato del censo (decía MIDES 2011, 7,6%) pasó a INE 2011: 15,9% de la población, con discapacidad
    en general;
  - se agregaron fuentes que faltaban: OMS, Turing, Deep Blue, LeCun, RFC 6455 y 7252, MQTT y la
    Ley 18.331;
  - se corrigió la cita \[6\] de 3.1.2;
  - se bajaron las afirmaciones exageradas: la introducción, la canasta básica «cumplida» y la
    validación con usuarios;
  - se resolvieron contradicciones: el n de la encuesta por pregunta (25 o 26), la prueba de campo del
    19/10, el recuento de ADR y de PR, la línea G, la tabla de OCR y dónde se guarda la evidencia;
  - se sumaron los riesgos de seguridad a 6.7 y la protección de datos en 8.6.3;
  - 4.5 y 4.6 quedaron completas y 12.9 dejó de estar vacía.
- **Bibliografía**: 107 entradas, del 99 al 107 nuevas, en formato APA.
- **Figuras 1 a 23** en el cuerpo:
  - el diagrama nuevo de Pancho en 7.5.1 es la Figura 19;
  - el ícono pasa a ser la Figura 20;
  - las curvas del anexo, las Figuras 21 a 23.
- **`sync_doc.py`** ahora parchea párrafos y celdas en lugar de reescribir secciones enteras, lo que
  reduce la carga a un tercio. Con `--reinsert` también reescribe las secciones que tienen figuras. Doc
  sincronizado con ops=0 y las 23 figuras con su imagen.

### Pendientes (resueltos el mismo día con el usuario)

- **Gemini en la compilación**: es deliberado mientras dure la evaluación de la tesis y se retira después;
  queda declarado en 7.2.3, 8.7.7 y en el requisito RNF-06.
- **Datos personales en el anexo**: el usuario decidió dejarlos como están.
- **Costos**: los precios de 7.3.6 son los pagados en Uruguay, como ya dice el texto.
- **Broker MQTT**: confirmado que sólo se usó para medir; 4.7 ya lo dice.
- **Documento de requisitos**: escrito como anexo 12.12 (10 funcionales, 10 no funcionales, restricciones
  y riesgos con remisión a 6.7 y 8.7.7), y 2.3 lo referencia.
- **Hilos del Doc**: respondidos y resueltos desde jlabreu24 los de Tesseract (7.4.7), 5.6, métricas V100
  (7.4.3) y el anexo de la otra corrida. Quedan abiertos portada y título, diagramas, la cita de
  conclusiones de Pancho y el comentario de audio de 3.7.
- **Sigue pendiente**: el patrón híbrido BLE + WiFi de 4.7 no tiene cita, y el índice del Doc se actualiza
  a mano (todavía muestra los subtítulos viejos de la bibliografía).

## 2026-11-18: PAM8403 instalado y el volumen del dispositivo desde la app

**Qué.** El volumen de la salida directa (ADR 0012) era inviable para la calle, así que se compraron dos
PAM8403 mini (uno de repuesto) y se instaló uno: 5 V en el pin 2, GND en el 6, la entrada de un canal en el
pin 12 con su GND en el 14, y el transductor en la salida + y − del mismo canal. Se retiraron los 260 Ω y
los 47 µF. El problema se invirtió: al 90 % con que arrancaba el daemon, **demasiado fuerte**, y la placa no
tiene botones de volumen.

**Cómo se resolvió.**
- **Parche inmediato desde la microSD**: un archivo `VOLUMEN` en `bootfs` (0 a 100) hace que
  `modo-red.sh` instale un drop-in que reaplica ese nivel 40 s después de que arranca el daemon.
- **El volumen se elige en la app**: Ajustes → *Volumen del dispositivo*. Comando nuevo
  `{"cmd":"volume","value":N}`; la placa lo aplica, lo guarda en `/var/lib/virovision/volume` (gana sobre
  `--volume` en cada arranque) y lo publica como `vol` en `status`. El control es un único elemento
  ajustable para VoiceOver y TalkBack (pasos de 10) con botones − y + y una barra tocable para quien ve; se
  armó con primitivas de React Native para no sumar un módulo nativo, que obligaría a un build nuevo.
  Manda una sola escritura al terminar el gesto (400 ms).
- **El nivel por defecto baja de 90 a 50 %**, para una placa a la que nadie le eligió uno.

Quedó en el ADR 0012 (actualización: PAM8403 instalado), el ADR 0003 (actualización: el comando y el
campo), la tabla de comandos de la tesis (sec. 7.1.4) y los README de `raspi/` y `raspi/boot/`.

### Pendientes

- Desplegar el daemon nuevo en la placa y, una vez que el control de la app funcione, **borrar `VOLUMEN`
  de `bootfs`**: si queda, pisa el nivel elegido 40 s después de cada arranque.
- La tesis (sec. 7.3.1, 7.3.3 y 10.1) todavía describe el prototipo sin amplificador: actualizarla con el
  PAM8403.
- Medir el consumo del amplificador junto con el de la placa.

## 2026-11-18 (cont.): el PAM8403 satura, y actualizar el daemon desde la microSD

**La saturación.** Con el PAM8403 soldado, todo audio sale saturado y al terminar queda un ruido blanco
fuerte. No es el volumen: el pin 12 entrega una onda cuadrada de 0 a 3,3 V (el audio va en el ancho de
los pulsos), y bajar el volumen cambia el ancho, no la amplitud. El PAM8403, con 24 dB fijos, espera
una señal de nivel de línea. El arreglo es un filtro a la entrada: 10 kΩ en serie (en el cable, con
termocontraíble) y 1 kΩ más 22 nF a masa, soldados sobre los pads L y GND del módulo; divide por diez y
corta por encima de unos 8 kHz, como el filtro que las Raspberry con jack traen en su placa. Usar otro
pin no cambia nada: la Zero no tiene salida analógica.

**El daemon por la tarjeta.** Sin red en la placa, el control de volumen (#135) no podía llegar por
SSH. `modo-red.sh` suma un paso: si en `bootfs` hay un `virovision-update.tgz` con el paquete
`virovision/`, lo instala antes de que arranque el daemon, guarda el anterior y renombra el tgz a
`.aplicado`. La placa tenía el daemon de #126; entre eso y `staging` sólo cambió código Python, sin
dependencias nuevas. Se quitó `VOLUMEN` de la tarjeta: el volumen pasa a elegirse desde la app.

### Pendientes

- Soldar el filtro de entrada del PAM8403 y probar.
- Si después del filtro queda ruido en silencio: que el daemon apague el pin entre audios.
- Actualizar las sec. 7.3.1, 7.3.3 y 10.1 de la tesis: el prototipo ya tiene amplificador.

**El soplido que no para.** Con el daemon nuevo, después de cada audio el PAM8403 queda sonando fuerte
indefinidamente: el PWM sigue conmutando sin audio. El daemon ahora desconecta el pin (GPIO 18 a salida
en bajo con `pinctrl`) tras 1 s sin sonar nada y lo reconecta antes del próximo audio; también al
arrancar. Va a la placa por la tarjeta (`virovision-update.tgz`).

## 2026-11-19: el audio con el PAM8403 queda funcionando

Con el daemon nuevo (volumen y pin desconectado entre audios) se resolvió el soplido posterior a cada
audio, pero la voz seguía saturada. La resistencia en serie sola no alcanzaba: con 10 kΩ seguía
saturando y con 20 kΩ la voz quedaba lejana bajo un soplido fuerte, porque una resistencia atenúa voz y
ruido por igual. Un capacitor de 47 µF se descartó por cálculo (20.000 veces el valor necesario). Con
20 kΩ y 1 nF mejoró mucho; el circuito final es un **filtro de dos etapas** con los componentes del kit
cerámico: 10 kΩ + 4,7 nF (472) y 10 kΩ + 2 × 1 nF (102) en paralelo, con el volumen del dispositivo al
máximo desde la app. Corte calculado ~2,1 kHz, −50 dB a 100 kHz. Montado sin placa (la primera
resistencia en el cable con termocontraíble) y entró en la carcasa muy justo. Resultado: **funciona muy
bien**; queda un ruido de fondo leve, de cuantización del PWM, que sólo se va con I2S.

Documentado en el ADR 0012 (actualización 2026-11-19, con la tabla de intentos), la tesis (sec. 7.3.1,
7.3.3, el relato de la placa nueva, 7.9 y la sec. 10.2 reescrita), los README de hardware, el estado
del proyecto y la skill. **No se pasó al Google Doc**: el equipo lo decide después.

### Pendientes

- ~~Pasar los cambios de la tesis al Google Doc~~: publicado el 2026-11-19 con el ok del tutor (`sync_doc.py`, diez secciones; antes se trajeron al repo las ediciones del equipo en 7.2.6 y 7.3.5).
- (#136 y #137 mergeados a `staging` el 2026-11-19.)
- Medir el consumo de la placa con el amplificador.

## 2026-11-19 (cont.): la carcasa en la tesis, con figuras

Con el ok del tutor se publicó en el Doc el capítulo del audio (PR #138). Después, a pedido del usuario,
la sec. 7.3.5 sumó cinco figuras del modelo final (exterior, cara de la cabeza, interior, despiece y una
comparación v0.9 / v0.20 / v0.29) en `docs/tesis/figuras/carcasa-*.png`, y dos hallazgos nuevos: el espacio
interior (de 16,5 a ~23 mm, conectores, cable plano, patilla, y el amplificador que entró justo) y las trabas
a presión (el clic: v0.11, v0.23, v0.25 y el encastre de la copa). La versión final se imprimió en la FLSUN.
Las figuras 15 a 23 pasaron a 20 a 28 (en el Doc, con `replaceAllText`). La guía de armado decía «Pulsador
6 x 6»: corregido a «SMD 4 x 4» y regenerado con `export.sh`. Las imágenes entraron al Doc por
`insertInlineImage` desde el raw de GitHub (repo público). Índice actualizado desde Chrome y uniformado con
`toc_style.py`. **No se tocaron las correcciones del tutor**: se ven cuando él avise que terminó.

### Pendientes

- Fotos reales de la carcasa impresa y armada, si el equipo las tiene (hoy son renders del modelo).
- Correcciones del tutor, cuando avise.

## 2026-11-20: tres arreglos de producto (permiso de Wi‑Fi, cámara al primer uso, audios que se pisan)

Probando en casa el dispositivo completo, el usuario reportó tres problemas. La telemetría (Supabase,
`events`) confirmó los tres y cambió el diagnóstico del segundo.

**El permiso de Wi‑Fi en cada encendido.** iOS muestra «¿Querés unirte a ViroVision?» cada vez que se
llama a `NEHotspotConfiguration` con el teléfono fuera de esa red, aunque la configuración ya esté
guardada (`services/wifi/join.ts`). Como la placa levanta el AP segundos después de anunciar BLE, la app
siempre llegaba a llamarla. Ahora la app recuerda la red a la que el teléfono ya se unió
(`services/storage/joinedNetwork.ts`) y, al conectar, no pregunta: espera hasta 20 s a que iOS vuelva
sola (`mayPrompt: false`, evento `wifi.notJoined` si no vuelve, sin aviso). El permiso queda para cuando
una lectura de supermercado necesita la foto (`joinNetwork`); el modo ómnibus no lo pide nunca. Límite
que no se puede esquivar: con el teléfono en el Wi‑Fi de casa, iOS no se cambia sola a la red de la placa,
y ahí el permiso aparece al usar supermercado.

**La cámara al primer uso.** La telemetría del 2026-11-20 a las 12:16 mostró que la red estaba lista y la
cámara también: el pedido de foto llegó en el mismo instante en que el modo pasaba de ómnibus a
supermercado, y la captura se cruzó en picamera2 con el bucle de cuadros del modo ómnibus que todavía no
había terminado. La captura se colgó 8 s, el reinicio de la cámara no pudo cerrar el sensor y el daemon se
reinició (por eso «al reconectar anda»). Otros días hubo además fotos pedidas con el teléfono uniéndose
todavía al AP y 503 con la cámara arrancando. Arreglos: en la placa, la foto espera (hasta 4 s) a que el
modo ómnibus suelte la cámara (`BusWatcher.wait_released`, `release_camera_for`), también cuando la app
avisa con `X-Mode` que la foto es para otro modo; en la app, la lectura espera la escritura del modo, la
red de la placa (con «Conectando con el dispositivo…» a los 3 s) y reintenta los 503, todo dentro de un
tope total de 30 s por ciclo (`READING_TOTAL_CAP_MS`). Frases nuevas en `es.ts` para red y cámara.

**Los audios que se pisan.** Al cambiar de modo nada cancelaba la lectura de supermercado en curso
(nube, síntesis y POST a la placa), y en la placa la cola de clips de ómnibus arrancaba encima del audio
que estaba sonando y lo dejaba huérfano. Ahora un cambio de modo corta las dos salidas, cancela la
lectura (termina en silencio, sin «tardó demasiado»), y la placa rechaza con 409 un audio de un modo que
ya se dejó. La cola de ómnibus espera a que termine la frase anterior, con un tope de 20 s por clip.

Revisión multi-modelo (Opus, Sonnet y Haiku, cuatro rondas; Codex no corrió porque la cuenta rechazó el
modelo): siete hallazgos importantes, todos corregidos.

### Pendientes

- Daemon de esta rama ya instalado en la placa (2026-11-20, por SSH tras `tools/ap.py`, respaldo en
  `/home/virovision/virovision.bak-*`): arranque limpio, foto con `X-Mode` en 0,24 s y `/audio` de otro
  modo rechazado con 409. Falta la app nueva (build) para la prueba completa: encender, abrir la app (sin
  permiso si ya se unió antes), supermercado al primer intento, y supermercado → ómnibus sin audios
  superpuestos. Probado el 2026-11-23 con el build de TestFlight: los tres arreglos funcionan.
- Sin test: el arranque fallido del modo ómnibus y la espera de cámara de `__main__.py`.
- Riesgo aceptado: si la escritura del modo no llega a la placa en 1,5 s, la foto se saca igual.

## 2026-11-23: un solo aviso de conexión en modo producto

Con los tres arreglos del 2026-11-20 probados en el dispositivo, quedó un detalle: en modo producto la
app decía dos frases al conectar, «Dispositivo conectado.» (el enlace BLE) y después «Red con el
dispositivo lista.» (el Wi‑Fi). Para quien usa el producto son dos pasos de algo que parece que todavía
puede fallar, sin nada que hacer en el medio. Ahora el modo producto dice una sola frase,
«Dispositivo emparejado.», cuando el dispositivo está listo para usarse; el modo desarrollo conserva las
dos, porque al equipo le sirve distinguir un problema de BLE de uno de Wi‑Fi.

«Listo» es la red de la placa lista (supermercado necesita la foto), pero no se espera para siempre: el
modo ómnibus anda sin esa red. Por eso la frase también sale cuando el teléfono está en otra red (el
Wi‑Fi de casa) y, si nada se resuelve, a los 25 s del enlace (`PAIRED_FALLBACK_MS`, por encima de los
20 s que se le dan a iOS para reasociarse sola). Una conexión muda nunca es aceptable. Si la red falla,
se dice sólo la frase de falla, y «emparejado» recién cuando la red vuelve, para no sonar a que la falla
se resolvió. La lógica vive en `app/src/features/device/pairedNotice.ts`, con sus tests.

### Pendientes

- Probar en el dispositivo con el build siguiente: encender la placa y abrir la app en modo producto
  debe decir sólo «Dispositivo emparejado.».

## 2026-11-23 (cont.): los arreglos de producto, documentados en la tesis

PR #141 mergeado a `staging` (sale a TestFlight). Se documentaron los cuatro ajustes de noviembre
(permiso de WiFi, cámara en la primera lectura, audios superpuestos al cambiar de modo y el aviso único
«Dispositivo emparejado») en la nueva sec. 7.6.9 de `docs/tesis/07-desarrollo.md`, en prosa para pasar al
Doc oficial, y se actualizaron la tabla de avisos de la sec. 7.6.8 y el bloque 2 de
`docs/qa-avisos-de-sistema.md`.

### Pendientes

- Pasar la sec. 7.6.9 y la tabla de la 7.6.8 al Doc oficial (lo hace el equipo).
- Probar «Dispositivo emparejado» en el dispositivo con el build del PR #141.

## 2026-11-23 (cont.): el repo en inglés, y ninguna atribución de IA

El equipo pidió que todo lo que no es documentación quede en inglés, PRs incluidos, y que ningún PR
ni commit lleve atribución de IA. Se hizo en tres partes:

- **PRs en GitHub.** Se sacó la línea "Generated with Claude Code" de todas las descripciones que la
  tenían (la última pasada encontró dos más, #101 y #102) y se tradujeron al inglés el título y la
  descripción de los PRs que estaban en español (del #10 al #142), sin nota de traducción. Las frases
  literales que el producto dice o muestra quedaron en español, citadas tal cual.
- **Código.** Se tradujeron los comentarios y las líneas de log que quedaban en español: los scripts
  de arranque de la microSD, `tools/ap.py`, `tools/say.py`, dos tests de la placa y
  `app/jest/styleMock.js`. Los nombres que viven en la tarjeta (`modo-red.sh`, `SIN-AP`, `VOLUMEN`,
  `.aplicado`, …) no se renombraron: las tarjetas grabadas y las unidades de systemd los usan por
  nombre. La migración ya aplicada de `eventos` tampoco se tocó (el log de migraciones es de sólo
  agregar).
- **Reglas.** ADR 0009 enmendado; `CLAUDE.md`, `convenciones.md` y la plantilla de PR dicen ahora que
  los PRs van en inglés y que no se agrega atribución de IA aunque un recordatorio de la herramienta
  lo pida. La documentación sigue en español.

### Pendientes

- Si alguna vez se regraban todas las microSD, renombrar los archivos de la tarjeta al inglés.

## 2026-11-23 (cont.): revisión del codebase entero

Se corrió la revisión multi-modelo (`tackle-review`) sobre todo el código, no sobre un diff: Opus
(app y daemon), Sonnet (servicios de la app), Haiku (funciones de Supabase, CI y tests de la placa)
y Codex, con una segunda vuelta de Opus y Codex sobre los arreglos. Lo que se arregló:

- **App.** La cola de GATT ya no queda trabada detrás de una operación colgada (se libera a los
  5 s), y un listener que falla no silencia a los demás. Un cambio de modo mientras se carga el OCR
  ya no deja el botón de leer deshabilitado. Una falla de red que se repite en cada latido de 15 s
  se dice una sola vez, y el reintento no vuelve a mostrar el aviso de iOS para unirse. Los botones
  de modo de Inicio quedan habilitados durante una lectura (cambiar de modo la cancela).
- **Telemetría.** Un envío exitoso descuenta sólo las pérdidas que informó; un 429 del freno no
  cuenta como intento fallido.
- **Placa.** Repetir la última lectura respeta la salida elegida (antes sonaba siempre en la placa).
  Un arranque de ómnibus que llega después de salir del modo no deja el detector prendido. No se
  saca una foto si ya hay una transferencia en curso. Dos `play` simultáneos ya no superponen
  decodificadores. `--no-audio` también silencia el modo ómnibus. La actualización del código desde
  la tarjeta vuelve atrás si falla a mitad de camino.
- **Supabase.** `telemetry` y `evidence` limitan el cuerpo mientras lo leen (antes lo cargaban
  entero), las tres funciones rechazan un JSON `null` con 400 y `telemetry` tiene freno por IP. El
  freno, la IP del cliente y el lector quedaron en `supabase/functions/_shared/http.ts`.
- **CI.** Los builds ya no llevan claves de proveedores (el secret de Gemini se seguía incrustando
  aunque la app siempre usa el proxy, ADR 0008); las notas y los mensajes de commit pasan por `env`
  y no por interpolación en el shell; `GITHUB_TOKEN` queda de sólo lectura.

### Pendientes

- **Desplegar las funciones de Supabase** (`vision`, `telemetry`, `evidence`): el merge no las
  despliega.
- Borrar los secrets `EXPO_PUBLIC_GEMINI_API_KEY` (y los demás de proveedores, si aparecen) del
  repo en GitHub: ya no se usan.
- Hallazgos que quedaron sin tocar: el archivo `VOLUMEN` de la tarjeta sobrescribe el volumen de la
  app (se decide si se retira); el error "cámara no arrancó" en modo ómnibus va a telemetría pero la
  app no lo dice; el filtro de ecos de modo recuerda una sola escritura; faltan tests de
  `DeviceProvider`; los tests de la placa que dependen de `sleep` pueden ser inestables en CI.

## 2026-11-23 (cont.): los pendientes de la revisión, y ninguna clave en los builds

Se cerraron los hallazgos que la revisión del codebase había dejado abiertos, y se documentó todo en
la tesis (sec. 7.8.5) para pasarlo al Doc oficial.

- **Claves.** Se borró el secret `EXPO_PUBLIC_GEMINI_API_KEY` del repositorio y la línea de Gemini
  del `app/.env` local: el modo supermercado usa OpenAI y Qwen (Groq), los dos por el proxy. La app
  lee las claves de proveedor sólo con `__DEV__`, así que un build de distribución no puede llevar
  ninguna (verificado exportando el paquete con claves ficticias). `npm run keys` exige el proxy.
  ADR 0008 enmendado.
- **App.** La cola de GATT devuelve un error a quien espera una operación colgada (10 s); el error
  «modo ómnibus no disponible» del dispositivo se dice con una frase fija; el filtro de ecos de modo
  recuerda todas las escrituras en vuelo; las decisiones de la red (decir una falla una vez, pedir
  unirse una vez por red) pasaron a `networkCheck.ts` con pruebas; un enlace que se cae durante la
  conexión ya no se informa como conectado; una foto sin respuesta HTTP hace volver a verificar la
  red; el limitador lanza al estar cancelado; el selector de salida de audio usa `DropdownSelect`.
- **Placa.** Se retiró el parche `VOLUMEN` de la microSD (anulaba el volumen elegido en la app); el
  watchdog de red reintenta el AP en modo producto sin bloquear el latido; `hush` corre fuera del
  event loop; la evidencia se poda fuera del lock del modo ómnibus y cada corrida usa su propio
  timeline; las pruebas que dependían de `sleep` se sincronizan con eventos.
- **Servidor y CI.** `evidence` ya no sobrescribe una imagen guardada; la acción de Expo quedó fijada
  a un commit.

### Pendientes

- **Rotar la clave de Gemini** en Google AI Studio: viajó en builds anteriores.
- La prueba nueva de `test_link.py` sólo corre en la placa (en la Mac falta `dbus_next`).

## 2026-11-24: cierre de los pendientes de la revisión

Se resolvieron los pendientes que habían quedado de las dos entradas anteriores (PR #145 y #146):

- **Funciones de Supabase desplegadas** el 2026-11-23 (`vision`, `telemetry`, `evidence`). Se
  verificó que ya corre el código nuevo: un cuerpo JSON `null` ahora devuelve 400 en las tres.
- **Clave de Gemini eliminada** en Google AI Studio (era del plan gratuito, sin tarjeta). El secret
  `EXPO_PUBLIC_GEMINI_API_KEY` ya se había borrado del repositorio el 2026-11-23, y no quedaba
  ningún otro secret de proveedor. El proyecto no usa Gemini: el modo supermercado va con OpenAI y
  Qwen (Groq) a través del proxy, y el modo ómnibus corre entero en la placa.
- **Release a `main`** (PR #147): las versiones de TestFlight y Google Play publicadas incluyen los
  arreglos de la revisión.

Los hallazgos que la entrada del 2026-11-23 listaba como "sin tocar" también se cerraron en el PR
#146 (el archivo `VOLUMEN`, el error de cámara en modo ómnibus, el filtro de ecos de modo, las
pruebas de `DeviceProvider` y las pruebas con `sleep`).

### Pendientes

Ninguno de la revisión. La prueba nueva de `test_link.py`, que sólo corre en la placa, se ejecutó en
la Zero 2 W el mismo día (ver abajo).

## 2026-11-24 (cont.): `test_link.py` corrido en la placa

`tests/test_link.py` se saltea en la Mac y en CI porque necesita `dbus_next`, que sólo está en la
Pi, así que la aserción nueva del PR #146 (un enlace viejo que ya no existe no impide cortar el
siguiente, y la lista queda vacía) no había corrido nunca. Se corrió en la placa: se bajó el AP por
BLE con `tools/ap.py`, se entró por SSH desde la WiFi de casa y se ejecutaron las funciones de test
con el Python del daemon. **Los 6 tests pasaron.**

El entorno del daemon en la placa no tiene `pytest`, y no se instaló: el archivo se copió a `/tmp`,
se llamaron sus funciones directamente con un sustituto mínimo de `pytest.importorskip`, y los
temporales se borraron al terminar. Para correr la suite completa en la placa habría que instalar
`requirements-dev.txt` en su `.venv`, algo que conviene decidir antes de hacerlo, porque suma
dependencias a una tarjeta de 512 MB de RAM.

La placa quedó en la WiFi de casa con el AP apagado hasta el próximo reinicio, que la devuelve al
modo producto.

## 2026-11-24: la revisión del director sobre el informe

El director comentó el informe en el Doc (59 comentarios) y por mensaje (cinco generales). Se resolvió
todo lo que se arregla redactando, sólo en el repo (el Doc lo arma el equipo con otro agente).

- **Estructura.** El capítulo 2 va de contexto y relevamiento a una síntesis nueva (2.2: por qué
  ómnibus y supermercado, y por qué no precios, vencimientos ni cruce de calles), los requisitos (2.3,
  traídos del anexo con su origen en la encuesta y la entrevista), objetivos y alcance. El 7 pasa a
  «Diseño y desarrollo», de la arquitectura a cada componente con sus decisiones. El 9 es nuevo,
  «Evaluación»: datos, métricas con unidad y denominador, resultados por caso de uso, estado de cada
  requisito (9.8) y amenazas a la validez (9.9). Los capítulos siguientes pasan a 10 a 13, con todas
  las referencias remapeadas; el detalle operativo del 8 pasó al anexo 13.13.
- **Tablas.** Las 58 llevan número, título y cita; las figuras también quedaron citadas. `build.py`
  lo exige y genera `build/lists.md` con la lista de tablas y de figuras para el Doc.
- **Audio.** Esquema del circuito y respuesta del filtro (`figuras/src/audio_circuit.py`), teoría en
  3.7 y anexo 13.12 con las cuentas. El PAM8403 es de 24 dB (no 34); el filtro es un pasabajos RC
  pasivo de segundo orden, corte de 2,1 kHz sin carga y 3,5 kHz con la entrada del ampli, más de 50 dB
  sobre la conmutación; las resistencias bajan la ganancia efectiva a unos 17,5 dB.
- **Telemetría como medición.** Los tiempos del modo supermercado por etapa
  (`docs/mediciones/2026-11-23-telemetria-supermercado.md`): con salida por el teléfono unos 2,2 s,
  con salida por el dispositivo unos 4,6 s, fuera del objetivo de 3 a 4 s por la síntesis en la nube.
  Son sumas de medianas: el ciclo completo no se mide con un solo cronómetro.
- **ADRs.** 0003, 0006 y 0007 aceptados y 0004 reemplazado, a pedido del director.
- **App.** La descripción del modo supermercado dice «alimentos y productos de almacén».
- Revisión con tackle-review (Opus, Sonnet, Haiku y Codex, cuatro rondas): el filtro se recalculó con
  la carga del amplificador, la consulta de telemetría pasó a atribuir el modo por sesión y se
  corrigieron plazos, estados de requisitos y referencias.

### Pendientes

- Datos que sólo tiene el equipo, marcados `[PENDIENTE]`: discapacidad visual en el Censo 2011
  desagregado o 2023; cuántas de las 26 respuestas son de personas con discapacidad visual;
  consentimiento de Luciano para publicar con su nombre; peso del dispositivo; autor y licencia del
  modelo base de la carcasa; precios en Uruguay de la tabla de placas y de OrCam; partición de la v7 en
  Roboflow; Android; probabilidad e impacto de los riesgos; confirmar el párrafo del asistente (5.3).
- Leer y, si corresponde, citar los tres trabajos académicos que sugirió el director (4.2).
- Escribir las conclusiones (cap. 10) con las dos limitaciones que pidió destacar.
- En el Doc: título más corto, la tabla de costos en página nueva y la lista de tablas junto al índice.
- `sync_doc.py` no maneja secciones movidas: pegar capítulos enteros.
- Medir el ciclo completo del modo supermercado (doble clic a audio).


## 2026-11-25: la skill `/doc_update_google` y `sync_doc.py` para secciones movidas

El usuario pidió una skill que, cada vez que se invoque, lea lo que entró a `main`, lo pase a la tesis y lo
publique en el Doc oficial respetando el estilo (tercera persona, sin raya larga, prosa narrativa, sin tono
de robot), cuidando la coherencia del documento entero y verificando que cada comentario del director quede
atendido. Quedó en `.claude/skills/doc_update_google/SKILL.md`.

- **Recorrido de la skill.** Rama en un worktree desde `staging` (o desde el PR abierto de la corrida
  anterior); lectura de PRs, bitácora, mediciones y ADRs desde el último `main` revisado; las ediciones que el
  equipo hizo directo en el Doc se detectan comparando el Doc con lo último publicado (`published_sha`) y se
  traen al repo; los comentarios del director (`Sebastian Garcia` en el Doc, 63 abiertos al 2026-11-25) se
  atienden en el texto y se registran en `docs/tesis/revision-director.md` antes de publicar, porque
  reemplazar una sección pierde el anclaje de sus comentarios; revisión de estilo y coherencia; PR; publicación
  con `sync_doc.py` e `img_insert.py`; índice desde Chrome. El estado queda en `docs/tesis/doc-sync.json`
  (última publicación: `681f1aa`, 2026-11-19).
- **`sync_doc.py` empareja por alineación global.** La búsqueda hacia adelante del primer título igual, ante
  la reestructura del PR #149, saltaba de 2.3 a los requisitos del anexo y daba 164 secciones por movidas.
  Ahora una subsecuencia común de peso máximo deja en su lugar lo que no se movió: lo movido sale como `NEW`
  más `ORPHAN`, y `--delete-orphans` borra la copia vieja. También se aplican las secciones nuevas y las
  huérfanas del final del documento, y en las secciones con diagramas del equipo se reescribe sólo el texto
  entre imagen e imagen. `SKIP` mira el título del Doc y el del Markdown.
- **Figuras desde el repo.** `--reinsert auto` toma las figuras marcadas con ruta
  (`<!-- imagen del Doc: figuras/x.png -->`) y las reconoce por el texto del epígrafe, no por el número.
  `img_insert.py` (antes un script del scratchpad que se perdió) las vuelve a poner desde el raw de GitHub. Las
  figuras del reentreno de la V100 (21, 23, 24 y 27 a 29) ahora apuntan a `docs/mediciones/`.
- **Prueba.** Sobre una copia del Doc (ya en la papelera) se aplicó una tanda con los casos nuevos: secciones
  al final, huérfanas al final, cambio de título y reescritura alrededor de un diagrama. El reporte posterior
  confirmó que esas operaciones desaparecieron sin tocar las secciones vecinas.

### Pendientes

- Primera corrida de `/doc_update_google`. La puesta al día con el PR #149 suma unas 230 operaciones y cerca
  de 1 MB de solicitudes: son muchas tandas. Hay que mover a mano, o confirmar, la imagen de la vieja 7.4.5,
  y revisar las cuatro secciones del anexo que el equipo editó en el Doc (13.2.2, 13.2.3, 13.2.5 y 13.11).

## 2026-11-25 (cont.): primera corrida de `/doc_update_google`

Se publicó en el Doc oficial todo lo que estaba en el repo y no en el Doc: la revisión del director (PR #149) y lo
mergeado desde el 19 de noviembre. Antes de tocar nada se hizo una copia de respaldo del Doc en el Drive
(“RESPALDO 2026-11-25 antes de doc_update_google”), que además conserva el historial de versiones.

- **Lo nuevo de `main`.** Sólo faltaba en la tesis la actualización del código del dispositivo desde la tarjeta sin
  red (PR #136): quedó en 8.7.2 y en el anexo 13.13.3, que todavía decía que había que instalar por acceso remoto.
- **Ediciones del equipo en el Doc.** Contra lo último publicado (`681f1aa`) el Doc tenía cuatro diferencias en el
  anexo: los números de pregunta de 13.2 como texto (en el Markdown eran una lista que se reiniciaba en 1) y las
  imágenes por video de 13.11 corregidas a 32 / 45 / 26, que coinciden con `gt.csv` del repositorio de visión. Se
  llevaron al repo, y la misma corrección se aplicó a las dos menciones del capítulo 9.
- **Comentarios del director.** Los 64 comentarios del Doc y los 5 pedidos por mensaje quedaron en
  `docs/tesis/revision-director.md`: 45 resueltos (ahora 46, con el salto de página antes de la tabla de costos), 17
  pendientes del equipo y 2 «punto y seguido» anclados en un signo «:» cuya posición la API no da. En la revisión
  apareció además una referencia equivocada en 5.3 («punto d)» por «punto f)»), corregida.
- **Publicación.** 24 tandas por la API, de abajo hacia arriba, cada una verificada contra el conteo de imágenes y
  tablas, y después la reinserción de 18 figuras desde GitHub. Para que entrara se mejoró `sync_doc.py`: diff por
  párrafo dentro de cada sección (los párrafos iguales no se tocan y conservan sus comentarios), inserción agrupada,
  continuación de listas (la bibliografía siguió en una sola lista de 110) y huecos junto a tablas sin borrar el
  párrafo previo, que la API rechaza. El total bajó de 1 MB a unos 530 KB. Se probó antes sobre dos copias del Doc.
- **Saltos de página.** Una corrida así borró los saltos antes de los capítulos 3, 4, 10 y 11, porque eran el
  último párrafo de secciones reescritas o movidas. Se repusieron y el script ahora nunca toca esos párrafos.
- **Resultado.** El Doc coincide con el repo (0 operaciones pendientes, 13.2.3 incluida), con 56 imágenes, las 58
  tablas con su título, 30 figuras numeradas y el salto de página antes de la tabla de costos.

### Pendientes

- Actualizar el índice desde Chrome (perfil jlabreu24) y uniformarlo con `toc_style.py`: la API no lo refresca.
- Insertar en el Doc la lista de tablas y la de figuras (`docs/tesis/build/lists.md`), junto al índice.
- Ubicar en el Doc los dos «punto y seguido» del director y corregirlos.
- Acortar el título y corregir el año en la carátula (viven sólo en el Doc).
- Los 17 comentarios pendientes del equipo (ver `revision-director.md`).

## 2026-11-27: comentarios del director que se podían cerrar sin el equipo, e índice

Segunda pasada de `/doc_update_google`. De los 17 comentarios pendientes del equipo se resolvieron los que se podían
cerrar con datos del repo, del repositorio de visión o de fuentes públicas, y se publicaron en el Doc (6 secciones, una
tanda, 0 operaciones pendientes después).

- **Censo (sec. 2.1.1).** El 15,9% del Censo 2011 era “alguna discapacidad” de cualquier tipo. Se agregó el dato del
  Censo 2023 del informe de UNICEF, UNFPA y MIDES (Cabrera, 2025): 92.300 personas de 5 años y más con discapacidad
  visual, el 3,1%, con el umbral del Grupo de Washington (mucha dificultad o no puede).
- **Encuesta (sec. 2.1.1).** La gráfica de la pregunta 1, que estaba sólo en el Doc, da la composición: de 25
  respuestas, 7 personas ciegas, 14 con baja visión, 3 que trabajan con el colectivo y 1 familiar.
- **Relación de aspecto (sec. 7.3.1 y 11.3).** Medida sobre las 201 cajas de cartel del conjunto v6 de Roboflow:
  mediana 2,56 y el 28% por debajo del umbral de 2,0. Revisadas a mano, no son sólo carteles de número o laterales:
  también hay frentes en ángulo, destinos en dos renglones y carteles de cartón. El umbral es más estricto de lo que
  el conjunto justifica; queda como trabajo futuro, sin tocar el código.
- **Estado del arte (sec. 4.2).** Los tres trabajos que sugirió el director: Guida et al. (2011), Shafique et al.
  (2025, Génova, YOLOv8 + ESRGAN + EasyOCR + lista de líneas, 95% sobre 120 imágenes) y Vishnu et al. (2026, Raspberry
  Pi). El de Génova es casi el mismo pipeline, a pedido y no en vigilancia. Los dos de Springer se leyeron sólo por su
  resumen.
- **Tabla 6 (sec. 4.1.1).** Precios en Uruguay: la ESP32 entre 514 y 700 pesos en Mercado Libre; la Jetson sin oferta
  local (la Orin Nano Super, 249 USD de lista).
- **Carátula.** El “2026” caía en la página del índice: se sacaron dos renglones vacíos y el índice empieza en página
  nueva (sólo en el Doc).
- **Índice.** Actualizado desde Chrome y uniformado con `toc_style.py`.

### Pendientes

- Siguen pendientes del equipo: probar en Android, la probabilidad y el impacto de los riesgos, la partición de la v7
  (necesita la clave de Roboflow), el consentimiento de Luciano, el peso del dispositivo, confirmar el párrafo del
  asistente, el autor y la licencia del modelo base de la carcasa, el título y las conclusiones (cap. 10).
- Ubicar los dos «punto y seguido».
- Insertar en el Doc la lista de tablas y la de figuras (`build/lists.md`).
- **Más tarde, el mismo día, con respuestas del equipo:** Android verificado (7.1.4, RF-08 cumplido); Luciano consintió
  publicar la entrevista con su nombre (5.7); el reparto del trabajo con el asistente quedó confirmado y ampliado con
  las tres habilidades (contexto, manual de marca, publicación del Doc) y la herramienta tackle-ticket (5.3); la carcasa
  es diseño propio del equipo, no de terceros, con la colaboración de Fernando y Eduardo (laboratorio) y de Gian (7.2.8).
  Todo publicado en el Doc. Peso medido: 96,6 g (7.2.8 y 11.1). Siguen pendientes la partición de la v7 (Magalí) y las conclusiones.

## 2026-11-29: listas de tablas y figuras, OrCam, ley de datos y el censo en la introducción

- **Listas en el Doc.** La lista de tablas (58) y la de figuras (30), de `build/lists.md`, quedaron después del índice,
  cada una en su página. Viven sólo en el Doc, como el índice. `img_insert.py` ahora busca los epígrafes recién desde
  «1. Introducción»: antes habría tomado las líneas de la lista como epígrafes y metido las figuras ahí.
- **OrCam (sec. 4.2).** El MyEye 3 Pro cuesta 4.490 USD de lista (4.250 con descuento) en la tienda oficial de Estados
  Unidos, unas veinte veces los 211,12 USD del prototipo. La misma página da 1,5 a 2 horas de uso activo, igual que la
  estimación del prototipo.
- **Ley de datos (RNF-10).** Declarado que no hubo análisis formal; para una versión pública quedan la base legal y,
  si corresponde, la inscripción ante la URCDP.
- **Introducción (1.1).** El dato del Censo 2023 reemplazó el último `[PENDIENTE]` de la motivación.

### Pendientes

- Del equipo: la partición de la v7 (Magalí), las conclusiones, confirmar que el cuestionario no pedía datos
  personales, elegir título, validar probabilidad e impacto de los riesgos y ubicar los dos «punto y seguido».
- Plan del equipo (29 de noviembre): las conclusiones (cap. 10) se redactan después del encuentro con Luciano del
  lunes 30 de noviembre y de la prueba en la calle; el título y la probabilidad e impacto de los riesgos los decide
  el equipo; la partición de la v7 la consigue Magalí. Los dos «punto y seguido» quedaron como no ubicables (su texto
  se reescribió).
- Tabla 9 (sec. 6.7): 7 riesgos nuevos que fueron apareciendo (acceso a la placa, medidas de la carcasa, resolución a
  distancia, volumen del audio, credencial en las versiones distribuidas, partición de la v7 y umbral de relación de
  aspecto), y las columnas de probabilidad e impacto, que el equipo aprobó el 29 de noviembre. La entrada de la Tabla 9
  en la lista de tablas del Doc se actualizó con el título nuevo.

## 2026-11-30: partición de la versión 7 y prueba en la calle

- Magalí pasó la partición de la versión 7 de find-bus-sign desde Roboflow: 297 imágenes de entrenamiento, 66 de validación y 32 de prueba (suman las 395). Va en la tesis (sec. 7.3.3, 9.2 y 9.9.2, Tabla 9 con el riesgo mitigado) y se publicó en el Doc. El comentario del director DEciEf queda resuelto: se sigue sin saber qué fotografías cayeron en cada partición, y el texto declara indicativa la comparación de mAP (0,391 contra 0,739). La partición de prueba de 32 imágenes no se usó; medir el detector reentrenado sobre ella requiere el `best.pt` de la V100, que no está en esta Mac.
- Con el `best.pt` de la V100 (lo pasó Magalí) y la versión 7 descargada de Roboflow se midieron los tres detectores sobre la partición de prueba de la versión 7, que ninguno usó (`docs/mediciones/2026-11-30-detector-prueba-v7/`). Hallazgos: la versión 7 **conserva la partición de la 6** (las 14 de prueba de la v6 están en la prueba de la v7, así que no contaminan la evaluación del pipeline); el 0,391 de la tesis era del detector **de una clase**; sobre las 32 de prueba el cartel pasa de 0,236 a 0,462 de mAP@0,5:0,95 y la exhaustividad de 0,568 a 0,773, pero sobre las 14 originales el ajuste de cajas no cambia (0,391 → 0,390). Tabla 38 rehecha (sec. 9.4.1), más 6.6, 6.7, 7.3.3, 9.2 y 9.9.2; publicado en el Doc (ops=0, 58 tablas, 56 imágenes).
- La clave de Roboflow pasó por el chat: hay que rotarla.
- El 29 de noviembre el equipo probó el modo ómnibus en la calle y funcionó: detecta el ómnibus a unos 20 m (estimados a simple vista) y avisa con tiempo, sobre todo cuando el ómnibus para porque hay gente en la parada. El 30 de noviembre se prueba con personas ciegas; después se consulta la telemetría de las dos pruebas y se redactan las conclusiones y el trabajo futuro. La Tabla 9 todavía tiene el riesgo «evaluación sobre video y no sobre la calle» como vigente: se actualiza con esos datos.

## 2026-12-01: carcasa v0.30, la tapa del auricular con agujeros

- El usuario pidió reimprimir la tapa del auricular (07) con varios agujeros, para que el sonido salga mejor. La v0.30
  cambia la ranura de 1,6 × 8 por 19 agujeros redondos de Ø 1,8 en panal, a 2,8 mm entre centros (1 mm de plástico
  entre agujeros) y con los centros a no más de 7,2 mm del eje, así que todos caen sobre la boca de la copa (radio
  8,5). Quedan unos 48 mm² abiertos, contra 13 de la ranura. Se imprime igual: el disco sobre la cama y sin soportes.
- Las demás piezas dan el mismo volumen que en la v0.29. `export.sh`: 40 ok. STL en
  `~/Desktop/Modelos 3D/VIA_CLARA_v0_30/` y `versions/v0_30/`.

- Antes de imprimirla, el usuario pidió más agujeros, «que casi no tenga bordes». La **v0.31** hace de la tapa un panal:
  37 agujeros hexagonales de 2,1 mm entre caras, a 2,8 entre centros (almas de 0,7) y con los centros hasta 9,0 del
  eje. Queda un borde macizo de 1,5 para los dedos y unos 141 mm² abiertos. Los agujeros que caen sobre el borde de la
  copa respiran igual, porque el disco está 1,5 mm por encima. `export.sh`: 40 ok; el resto de las piezas es idéntico
  a la v0.29. STL en `VIA_CLARA_v0_31/` y `versions/v0_31/`.

- **v0.32**, con urgencia: la perilla que trae la cámara para ajustar el foco no llega al lente a través de la nariz.
  La pieza nueva 09 la copia con las medidas del usuario: 4 patitas de 1,5 de ancho, repartidas alrededor de un cubo
  de Ø 7 y con 9,8 por fuera, pero de 4 mm de largo. El cubo es un tubo (hueco de 5) para no apretar el vidrio, y el
  mango es de Ø 16 con estrías. Como el agujero del lente en la carcasa mide 8,4, la perilla de 9,8 no entra con la
  carcasa cerrada; se agrega `test_focus_tool_thin`, con 8,2 por fuera de las patitas. El botón baja de Ø 5,0 a 4,8
  porque entraba muy justo y no se puede lijar. `export.sh`: 44 ok. STL en `VIA_CLARA_v0_32/` y `versions/v0_32/`.
- **v0.33**: el usuario aclaró que en la original las patitas van solas, sin un cilindro que las sujete. Se sacó el
  cubo: cada patita es un tramo de anillo entre Ø 7 y Ø 9,8 (1,4 de grueso), de 1,5 de ancho y 4 de largo. La
  variante fina (8,2 por fuera) queda con patitas de 0,6, frágiles. `export.sh`: 44 ok. STL en `VIA_CLARA_v0_33/`.

- 2026-12-02: el usuario imprimió la v0.33 y confirmó que todo funciona (la tapa en panal, el botón de 4,8 y la
  perilla del foco). La v0.33 queda como la carcasa vigente.

### Pendientes

- Ninguno de la carcasa. Falta pasar estos cambios al Doc oficial de la tesis con `/doc_update_google`.

## 2026-12-02: la prueba con usuarios ciegos (1 de diciembre)

- El 1 de diciembre, desde las 17 horas, el equipo probó el prototipo con dos personas ciegas en la parada de 8 de
  Octubre y Pan de Azúcar: Gabriela, una persona ciega adulta que se ofreció a colaborar (contactada por el equipo), y
  Luciano. Después, con Luciano, en un supermercado. El relato del equipo y la telemetría de esa tarde quedaron en
  `docs/mediciones/2026-12-01-pruebas-con-usuarios.md`.
- **Lo que dijeron**: el modo ómnibus detecta bien y les resulta útil (Gabriela frena todos los ómnibus y pregunta,
  sobre todo sola o de noche; saber la línea antes le simplifica la espera); prefirió que el aviso llegue con el ómnibus
  más cerca. El botón afuera y el esquema de gestos (1 clic ómnibus, 2 supermercado, mantener espera) les resultaron
  fáciles. Críticas: el brazo del auricular roza la parte de arriba de la oreja derecha; el audio se oía con dificultad
  (se usó un auricular de reemplazo); el peso. En el supermercado: hubo que aprender a sostener el producto, y con la
  góndola de fondo a veces anunciaba un producto de la góndola; lo resolvieron sosteniéndolo con el piso de fondo.
- **La telemetría**: 20 anuncios de línea entre 17:29 y 18:00 (103 ×5, 404 ×3, 110 ×3, 100 ×2, 546 ×2, 102, 105, 115,
  300 y un destino sin número), mediana de 3 lecturas de OCR por anuncio. Nadie anotó la línea real: la exactitud se
  puede verificar con las fotos de evidencia. Supermercado: 14 lecturas con gpt-5.6-luna (12 con producto, mediana
  2.142 ms) y **2 en que la app dijo «null»** (el modelo devolvió el texto `"null"`); en la parada, Qwen/Groq llegó al
  límite de cuota 5 veces. Batería 65 % → 6 % en 45 minutos (≈75 min con carga completa, por debajo de la estimación de
  1,5 a 2 h); la placa llegó a 60,1 °C.
- **Tesis**: sección nueva 9.8 «Pruebas con usuarios» (la 9.8 vieja pasó a 9.9 y la 9.9 a 9.10, con todas las
  referencias corregidas, también en `revision-director.md`). En 9.4.4 se sumó la prueba del equipo del 29 de
  noviembre (anuncio a unos 20 m) y en 9.1, 9.9 (Tabla 44: RF-02, RF-05, RNF-09) y 9.10 lo que cambió. Se corrigieron
  las frases que decían que no hubo pruebas con usuarios (caps. 1, 2, 3, 5, 6 y 7, incluida la ética en 5.7), la Tabla 9
  (resolución a distancia pasa a «Mitigado») y el cap. 11 (brazo del auricular, peso, autonomía, distancia del aviso
  ajustable, producto del fondo, encuadre, el «null»). En la tesis la participante va sin nombre.

### Pendientes

- Confirmar si Gabriela acepta aparecer con su nombre en la tesis (hoy va anónima, sec. 5.7 y 9.8).
- Verificar los 20 anuncios con las fotos de evidencia.
- Arreglar el «null» hablado en la app (rama aparte).
- Escribir las conclusiones (cap. 10) y pasar todo al Doc con `/doc_update_google`.

## 2026-12-02: tercera pasada de `/doc_update_google`

- Desde la última publicación (`7b6a25f`) entraron a `main` la prueba con usuarios (#158), el arreglo del «null»
  (#159) y la carcasa v0.33 (#157). En el Doc no había ediciones del equipo ni comentarios nuevos del director (los 64
  suyos ya estaban en `revision-director.md`).
- Agregado en la rama: la Tabla 19 suma las filas v0.30 a v0.33 (sin cambiar la numeración de tablas), la 7.2 y la
  2.6 dicen que el cuerpo definitivo es el de la v0.29 y la versión vigente la v0.33; la 9.8.3 da el «null» por
  corregido (PR #159) y el cap. 11 ya no lo pide; la 7.3.10 cuenta la prueba del 29 de noviembre con zoom. El registro
  de la prueba ya no dice «carcasa v0.33», porque la v0.33 se imprimió el 2 de diciembre, después de la prueba.
- Publicado en el Doc en tres tandas más una chica (`ops=0` al final, sin huérfanas; las figuras siguieron en su lugar).
  Índice actualizado desde Chrome (perfil jlabreu24) y uniformado con `toc_style.py`. Las listas de tablas y figuras
  no cambiaron (la Tabla 19 sólo sumó filas). No se corrió `tackle-review` sobre esta pasada.

## 2026-12-02: los 20 anuncios fueron correctos, y Gabriela con nombre

- El usuario aclaró que el equipo verificó cada anuncio en el momento, en la parada: **los 20 fueron correctos**. El
  único ómnibus sin línea anunciada fue un expreso, del que el sistema sólo avisó que se acercaba (correcto: el expreso
  no para ahí). La tesis decía, por suposición mía, que nadie había anotado la línea: se corrigió en 9.4.4, 9.8.2,
  9.8.4, 9.9 (RF-02 pasa a «Cumplido»), 9.10.1, 9.10.4, 6.6, la Tabla 9 (el riesgo de evaluar sobre video pasa a
  «Mitigado»), el cap. 11 y el PENDIENTE del cap. 10. La exhaustividad sigue sin calcularse (no se contaron los
  ómnibus que pasaron).
- Gabriela aceptó figurar con su nombre: va en 5.7, 9.8 y 11.3.
- Propuesta de conclusiones (cap. 10) enviada al usuario para revisar antes de escribirla en el repo.
- Exhaustividad, según el usuario: se detectaron todos los ómnibus que pasaron y todos los del STM tuvieron su línea.
  Sin línea quedaron un expreso (sólo aviso de presencia, correcto), un «7A» al parecer privado y fuera del catálogo
  (correcto, RNF-03) y un camión que el detector tomó por ómnibus (el único error, presencia falsa). En 9.8.2, 9.8.4,
  9.4.4, 9.10.1, la Tabla 44 (RF-01 pasa a «Cumplido») y el registro de la prueba.
- Más observaciones del usuario sobre la prueba: el prototipo resultó fácil de usar (un botón y el interruptor); los
  usuarios valoraron vincularlo una sola vez en la casa y que se conecte solo al encenderlo (no sacar el teléfono en
  la calle, por seguridad) y que el auricular no sea in-ear; Luciano valoró poder elegir entre el modelo rápido y el
  preciso. Van en 9.8.1 y 9.8.3.
- Latencia del supermercado medida con la telemetría (de `reading.requested` a `reading.ok`, 1 de diciembre de 18:03 a
  18:11): mediana 2,4 s con gpt-5.6-luna (14, de 1,8 a 3,8 s) y 1,6 s con Qwen (3, de 1,5 a 3,3 s). El usuario la
  recordaba en menos de 1,5 s; la tesis usa la medición. RNF-02 pasa a «Cumplido con salida por el teléfono».
- Conclusiones (cap. 10) escritas a partir de la propuesta, con la latencia, el funcionamiento sin conexión y la
  facilidad de uso. Los dos comentarios del director que esperaban las conclusiones pasan a «resuelto».
- Título elegido por el equipo: «ViroVision: asistencia auditiva para personas con discapacidad visual». Resuelve el
  comentario del director sobre el título largo; se cambia en la carátula del Doc al publicar.
- Publicado en el Doc (dos tandas, `ops=0` al final): conclusiones, correcciones de 9.x, 5.7, 6.6, Tabla 9 y cap. 11.
  Título de la carátula cambiado con `replaceAllText` a «ViroVision: asistencia auditiva para personas con discapacidad
  visual» (mantuvo negrita y 16 pt). Índice actualizado desde Chrome y uniformado con `toc_style.py`.
- Subtítulo en la carátula (sólo en el Doc), debajo del título, en cursiva 14 pt: «Dispositivo portátil para la
  identificación de líneas de ómnibus y productos de supermercado mediante visión por computadora y aprendizaje
  automático». La carátula sigue entrando en una página, con el año.
- Comentarios del director en el Doc: los 61 que el registro tenía como «resuelto» se respondieron con «ok» y se
  marcaron como resueltos desde Chrome (perfil jlabreu24), a pedido del usuario; verificado por la API (61 RESOLVED,
  una sola respuesta cada uno). En `revision-director.md` su estado en el Doc pasa a `resolved`. Quedan abiertos los
  dos «punto y seguido» del director (texto ya reescrito) y seis del equipo.
- Mensajes de voz de Gabriela del 2 de diciembre (transcritos con whisper.cpp, modelo medium) y contexto del equipo:
  el audio malo fue por un auricular común al final del amplificador (con un parlante de mejor cono se oye mejor), el
  peso incluía unos lentes Ray-Ban Meta usados para grabar la prueba para la defensa, y la línea llega después de la
  presencia porque lejos el cartel no es legible (haría falta una cámara mejor, sin el detector en el sensor). En 9.8
  (intro, 9.8.1 y 9.8.2: se corrige «prefirió el aviso más cerca» por su pedido de la línea antes), 9.10.4, cap. 10,
  11.1, 11.3, 11.6 y un agregado en el registro de la prueba. Los dos participantes consintieron la grabación (en 5.7).
- Cuarta pasada de /doc_update_google: sin ediciones del equipo en el Doc ni comentarios nuevos del director (siguen
  abiertos los mismos 8). Publicadas 9 secciones (5.7, 9.8, 9.8.1, 9.8.2, 9.10.4, 10, 11.1, 11.3, 11.6) en una tanda,
  `ops=0` al verificar. Índice actualizado desde Chrome y uniformado con `toc_style.py`.
- Comentarios abiertos del Doc, a pedido del usuario: se cerraron con «ok» los de Pancho (cita en las conclusiones y el
  término «discapacidad visual»), los dos `[PENDIENTE]` de Magalí y el de Juan Lucas sobre el audio en 3.7 (ya cubierto).
  Los dos «punto y seguido» del director ya estaban resueltos desde la cuenta del usuario. Verificado por la API: queda
  abierto sólo el de Pancho «Se pueden hacer de nuevo estos diagramas» (arquitectura de cada modo), el único trabajo
  pendiente, que Magalí ofreció hacer con la paleta de la marca.
- Diagramas de cada modo (pedido de Pancho en el Doc): `docs/tesis/figuras/src/mode_diagrams.py` dibuja, con la
  paleta y las fuentes de la marca, qué hace el dispositivo, la aplicación y la nube en cada modo, qué se envían, por
  qué enlace (BLE, WiFi o internet) y con qué contenido. Reemplazan a las Figuras 20 (ómnibus, sec. 7.3.1) y 22
  (supermercado, sec. 7.4.1), con epígrafes y párrafos reescritos y una cita en 7.1.3; el usuario los aprobó, sin la
  nota «funciona sin internet» del de ómnibus. Publicados en el Doc: tres secciones, las imágenes viejas (que sólo
  estaban en el Doc) borradas y las nuevas puestas con `img_insert.py`, la lista de figuras corregida a mano y el
  índice actualizado desde Chrome y uniformado con `toc_style.py`; `ops=0` al verificar. Pendiente: cerrar con «ok»
  el comentario de Pancho si el usuario lo pide.

## 2026-12-03: revisión final de la tesis antes de la última lectura del director

- Diagramas mergeados (PR #163 a staging, release #164 a main) y comentario de Pancho cerrado con «ok»: el Doc queda
  sin comentarios abiertos.
- Revisión de la tesis entera con cinco revisores (bloques de capítulos y coherencia global) y corrección en la rama
  `docs/thesis-final-review` (PR #165). Lo principal: texto puesto al día con la prueba del 1 de diciembre (ciclo del
  supermercado medido, autonomía observada, el «null», la línea después de la detección), calendario hasta principios
  de diciembre, detección (no anuncio) a 20 m el 29 de noviembre, salida de audio alternada en la prueba con un
  auricular común en lugar del transductor, dispositivo probado sólo con iPhone, Tabla 20 con la Zero 2 W a precio de
  lista (15 USD; 99,95 pagados en Uruguay) y el PAM8403 (270 pesos): total 132,92 USD (217,87 con el precio local),
  autonomía estimada recalculada (1 a 1,6 h), estados de RF-02, RF-08, RNF-02 y RNF-03 acotados a la evidencia, balance
  de objetivos en 9.9, intervalo de confianza de los 20/20, nueve entradas de la bibliografía citadas, credenciales
  rotadas, respuestas de la encuesta anonimizadas y recorte de repeticiones (audio, credenciales, 8.7 y 13.13).
- Publicado en el Doc en 13 tandas hasta `ops=0`; listas de tablas y figuras corregidas a mano (Tablas 25 y 51,
  Figuras 20 y 22); índice actualizado desde Chrome y uniformado con `toc_style.py`.
- Pendientes para el equipo: fechas de consulta y URLs/DOI faltantes en la bibliografía; NumPy, uv, Expo, Supabase y
  la guía de Sony sin citar; Tablas 53, 55 y 56 del anexo duplican tablas del cuerpo; 23 imágenes del anexo sin
  número; la diferencia de 147 y 145 números de línea; el título «8.6.1 Función de proxy de visión»; la fecha del
  46,9% de la planilla; borrar las fotos de evidencia antes de la versión final, como dice el texto.

## 2026-12-03: pendientes de la tesis resueltos antes de pasársela al director

- Bibliografía: 26 entradas sin enlace recibieron su DOI o URL oficial (verificados); ningún enlace existente estaba
  caído. Siguen sin enlace la 76 (el formulario propio), la 89 (Levenshtein), la 90 (Ratcliff) y la 94 (Lee). Por
  decisión del equipo no se agregan fechas de consulta. NumPy, uv, Expo, Supabase y la guía de Sony quedaron citadas.
- Anexo: se sacaron las Tablas 53, 55 y 56, que repetían las 24, 39 y 36 (se citan éstas; las siguientes se
  renumeraron a 53, 54 y 55). Las 25 imágenes del anexo que no tenían número llevan epígrafe y fuente (Figuras 27 a
  50); la captura de la planilla, que había quedado suelta al final de 13.11, pasó a 13.1 como Figura 26
  (`figuras/planilla-desglose.png`), y las imágenes de 13.3.2 y 13.3.5 estaban cruzadas respecto de sus títulos, por
  lo que se intercambiaron los títulos. Las figuras siguientes pasan a ser la 51 a la 55.
- 7.3.12: la diferencia de 147 y 145 se explicó: los 147 audios «de números» incluyen los dos avisos genéricos; los
  145 números coinciden uno a uno con el catálogo, los 257 destinos dan 240 archivos (16 escritos de varias maneras) y
  el único sin audio es FUERA DE SERVICIO, que entró al catálogo el 6 de octubre.
- 8.6.1 pasa a llamarse «Función del intermediario de visión».
- Evidencia: el equipo decidió no deshabilitarla antes de la versión final, porque la sigue usando para ampliar el
  conjunto de evaluación; el texto (6.7, 8.6.3 y la tabla de 8.8) dice ahora que se retira antes de cualquier versión
  pública. El 46,9% de la planilla queda sin fecha.
- La gráfica de 13.3.1 era la misma imagen que la Figura 25 (sec. 9.6), byte por byte: se sacó del anexo, 13.3.1
  remite a la Figura 25 y las figuras siguientes pasan a ser la 46 a la 54. En el Doc, la respuesta de la Tabla 47
  que nombraba líneas, lugar de trabajo y barrios quedó anonimizada como en el repo (la sección 13.2.3 el script no
  la sincroniza). Publicado hasta `ops=0`, lista de figuras corregida a mano, índice actualizado y uniformado.

## 2026-12-04: la presentación de la defensa

- La presentación de la defensa es un único Google Slides, «ViroVision: defensa del proyecto», con 40 láminas y
  notas del orador (id `1GcSAMO19HqrY_v9DY6sysQZByg6axVz-n5iIpZM3qbA`). Se edita en el lugar con el conector de
  Slides, igual que el Doc oficial; el equipo también la edita a mano, así que antes de cada cambio se relee. Los
  ocho borradores anteriores («[borrador descartado N]», de cuando se re-subía un .pptx por cada cambio) se mandaron a
  la papelera de Drive.
- **Criterios del usuario**: colores y tipografía del manual de marca; tono descriptivo, sin vender ni frases armadas;
  sin fuentes al pie (van en las notas); poco texto y sin jerga («la cámara», no IMX500 en todas partes, aunque los
  componentes se nombran una vez); diagramas en blanco sobre el fondo azul, nunca en un recuadro blanco; los desafíos
  se cuentan donde corresponden en el relato (sin internet → cámara con IA; audio → amplificador → filtro; app → BLE
  porque con el teléfono bloqueado no hay pedidos por WiFi), no en una lámina de «problemas».
- **Correcciones de contenido**: la app ya está en Android (no es trabajo futuro); el supermercado sin conexión no hace
  falta como trabajo futuro; «falta medir el ómnibus con números» era falso; la Pi Zero 2 W costó 99,95 USD en
  Uruguay (unos 15 USD afuera).
- **Láminas nuevas o rehechas**: criterios de diseño con latencia (3 a 4 s por producto), costo (≈211 USD frente a más
  de 4.000) y uso diario; elección de la placa en tarjetas con ventajas y desventajas (la Raspberry Pi resaltada);
  el circuito del audio en blanco sobre azul (regenerado con schemdraw desde `docs/tesis/figuras/src/audio_circuit.py`);
  primer entrenamiento del detector en CPU (140 fotos, 40 épocas: precisión 0,84, recall 0,67, mAP 0,39 en el test de
  la v6) y la comparación con el reentrenamiento en la V100 (395 fotos, 120 épocas) sobre las mismas 32 fotos de
  prueba (Tabla 38: recall 0,77 frente a 0,57).
- **El despiece animado** (lámina 11): un GIF que abre la carcasa v0.33 y termina exactamente en la figura del
  despiece con sus flechas. Sale de una copia de `via_clara_v0_33_guide.scad` con el desplazamiento de las mitades
  como parámetro y la misma cámara ortográfica que `export.sh` usa para `img/guide/exploded.png` (dirección
  0,25/−0,55/1, distancia 480, centro x = 10); el último cuadro coincide con `docs/tesis/figuras/carcasa-despiece.png`
  (recorte 295,147 de la vista de 1800×1000). Se eligió GIF y no video: el video de Drive tarda en cargar al llegar a
  la lámina y el conector no lo puede insertar (`createVideo` da «Permission denied»).
- **Transiciones y animaciones**: «Disolver» rápida en todas las láminas; en cada una el título queda fijo y el cuerpo,
  agrupado, aparece con «Fundido de entrada / Después de la anterior» (en 4, 8, 12, 14, 29 y 35 en dos pasos). La API
  de Slides no maneja transiciones ni animaciones: se hicieron desde Chrome con JavaScript sobre el panel «Movimiento».
  Portada y láminas de sección quedan sin animación.

### Pendientes

- Las capturas de la app para la lámina «Tres pantallas» (las pasa el usuario).
- Confirmar si Gabriela acepta aparecer con su nombre (en la presentación se la nombra).
- Las conclusiones de la presentación son un borrador hasta que se escriba el capítulo 10 de la tesis.

## 2026-12-04: póster del Proyecto de Fin de Carrera

- La facultad pidió un póster con su guía (PowerPoint de 24 láminas en SharePoint): A1 vertical, título de 70 a 90 pt,
  texto de 24 pt (nunca menos de 20), 500 a 1.500 palabras como máximo, al menos la mitad del área en figuras, una o
  dos familias sin serifa, de uno a cuatro colores, estructura encabezado, problema, solución, resultados,
  conclusiones y QR, y el nombre del evento, «Proyecto de Fin de Carrera 2026».
- Se armó en `docs/poster/` como HTML con la marca (Space Grotesk e IBM Plex Sans, paleta del manual) y se exporta a
  PDF a tamaño real con `build.sh` (Chrome sin interfaz). El título dice lo logrado: «Un dispositivo en los lentes
  que le dice a una persona ciega qué ómnibus se acerca». Unas 490 palabras.
- Figuras: render nuevo de la carcasa v0.33 en alta resolución (botón en Verde Lectura), la encuesta como 25
  puntos, los dos flujos de los modos, la exhaustividad de los tres detectores y el costo frente al OrCam. Cada
  cifra con su sección de la tesis en `docs/poster/README.md`. Los participantes de la prueba no se nombran.
- Pendientes: reemplazar el logo de la UM (PNG de 800 px de um.edu.uy) por el vectorial de la facultad; sumar una
  foto real del dispositivo puesto si la hay; las tres pruebas de la guía antes de imprimir (alguien ajeno, 2 m y
  copia en A4).

## 2026-12-05 — Últimos comentarios del director, antes del tribunal

- **Seis comentarios nuevos** del director en el Doc (4 y 5 de diciembre), registrados en `docs/tesis/revision-director.md`.
- **Resumen** de una página (problema, solución, resultados y limitaciones) entre la carátula y el índice, sólo en el Doc;
  el texto vive en `docs/tesis/resumen.md` (fuera del patrón de capítulos, para que `build.py` y `sync_doc.py` no lo tomen).
- **Tabla 9 (riesgos)**: las columnas de ancho igual cortaban las palabras a la mitad. La sección 6.7 pasó a una página
  apaisada, con anchos de columna fijos según el contenido, la letra igual al resto de las tablas y la fila de títulos repetida.
- **VIA Clara**: es el nombre interno del modelo 3D; se aclara una vez en 7.2.8 y se quitó de la Tabla 13 y de las Figuras 15 y 16.
- **Modo supermercado**: el equipo aportó la verificación de la prueba con usuarios del 1 de diciembre. De 14 lecturas con
  el modelo por defecto, 2 tomaron por error la cara de un integrante (las del “null”) y no cuentan; las 12 restantes
  identificaron correctamente un producto presente en la imagen, 9 el que sostenía Luciano y 3 uno de la góndola de atrás.
  Con el producto aislado, el modelo acertó prácticamente siempre en las pruebas del equipo (no registradas). Se reflejó en
  7.4.5, 9.5, 9.8.3, 9.8.4, la Tabla 44 (RF-04 pasa a “cumplido de forma exploratoria”), 9.9, 9.10, el cap. 10 y el resumen.
  También se corrigió el “cumple ese objetivo” del cap. 10, que el director ya había objetado en 9.10.
- **No se hacen** las dos mediciones que sugirió el director (20 a 30 fotos etiquetadas del modo supermercado y el conjunto
  de evaluación con el detector cuantizado): no entran antes de la entrega. Quedan declaradas como limitación.
- Publicado en el Doc (`ops=0`), con el índice actualizado desde Chrome y uniformado.
- Pendiente: marcar como resueltos los comentarios en el Doc si el equipo lo pide.
- **Medición del modo supermercado (misma noche)**: a pedido del director, el equipo leyó con el dispositivo 17 productos
  de supermercado y 5 objetos que no son alimentos, una vez cada uno. Resultado: 15 de 17 correctos (88,2%, IC 95% de
  65,7% a 96,7%) y los 5 objetos rechazados. Los errores: un pimentón anunciado como mermelada, y una mermelada de Los
  Nietitos anunciada como postre lácteo (marca bien, tipo mal). Datos en
  `docs/mediciones/2026-12-05-supermercado-17-productos.md`. Nueva Tabla 42 en 9.5, con lo que las tablas 42 a 55 pasan
  a ser 43 a 56. Se actualizaron 2.5, 7.4.5, 9.2, 9.3, 9.8.3, la Tabla 45 (RF-04), 9.9, 9.10.1, el cap. 10 y el resumen.
- **Páginas preliminares**: descargo de responsabilidad (texto de la plantilla de la universidad, en plural) y
  agradecimientos (en tercera persona, de parte del equipo: el director, Fernando Angeloro y Eduardo Gloria del laboratorio,
  Luciano Di Salvatore, Gabriela Barreiro, Arnaldo Castro S.A. y la Facultad de Ingeniería), antes del resumen. Texto en
  `docs/tesis/preliminares.md`. El resumen del Doc se llevó al 15 de 17 y quedó sin «Palabras clave», que el equipo
  borró en el Doc. Se movió a antes del capítulo 2 un salto de página que había quedado entre 1.1 y 1.2 y dejaba una
  página en blanco. Índice actualizado y uniformado.
- **Interlineado 1,5** en el texto del Doc (preliminares, resumen y capítulos), como pide la universidad; carátula,
  índice, listas y tablas quedan en 1,15. El documento pasó de 239 a 283 páginas. El resumen se acortó (de 516 a unas 440 palabras, sin quitar datos) para que siga entrando en una página.
- **VIA Clara** fuera del texto: se quitó la aclaración de 7.2.8 y las rutas de las fuentes pasan a `hardware/case/`.
  Pendiente: renombrar la carpeta `hardware/case-via-clara/` a `hardware/case/` en el repo.
- **Carpeta de la carcasa renombrada** de `hardware/case-via-clara/` a `hardware/case/` (con `git mv`, se conserva la
  historia), para que coincida con la tesis, que ya no usa el nombre interno «VIA Clara». Se actualizaron las rutas en la
  skill, `PROJECT-STATUS`, el ADR 0003, el README del póster, el de `hardware/` y `.gitignore`. Los archivos `.scad`
  conservan su nombre (`via_clara_v0_33.scad`, …) y las entradas anteriores de esta bitácora, la ruta vieja.
- **Comentarios del director** del 4 y 5 de diciembre respondidos y marcados como resueltos en el Doc (6 de 6).

## 2026-12-17: rediseño del póster con un póster premiado como referencia

- El usuario pasó como referencia un póster ganador de un concurso (Facultad de Medicina, Udelar). Se tomó su
  estructura y no su densidad de texto: bandas de sección a todo el ancho (problema, cómo funciona, resultados,
  conclusiones y trabajo futuro), un diagrama del método con íconos y flechas en lugar de cajas de texto, los
  resultados agrupados bajo dos preguntas («¿Anuncia bien la línea en una parada real?» y «¿Es rápido, barato y
  fácil de usar?») y figuras numeradas con epígrafe (Fig. 1 a 7), a las que remiten las conclusiones.
- Dos gráficas nuevas con datos reales: los 20 anuncios de la prueba por línea (Fig. 4) y el tiempo de una lectura
  del supermercado por etapa, con la franja del objetivo de 3 a 4 s (Fig. 6, Tabla 43 de la tesis). Título a 70 pt
  y nada por debajo de 20 pt.
- Después el usuario pidió más texto y que las cifras coincidieran con las láminas de la defensa. Quedaron unas
  1.100 palabras (texto a 22 pt, epígrafes a 20 pt): la cita de Luciano, la encuesta en porcentajes (64, 72, 60 y
  69 %), el detector con precision, recall y F1 de las dos corridas (Fig. 5), el costo de 211 USD frente a 4.250 del
  OrCam, Bluetooth frente a WiFi (4,5 s y 0,05 s) y lo que funcionó y lo que hay que mejorar según la prueba (Fig. 7).
  Diferencias entre las láminas y la tesis que conviene resolver en las láminas: el supermercado figura con ≈1,5 s
  (la tesis da 2,4 s de mediana en la prueba con usuarios); la nota de la lámina 38 dice que no se registró la línea
  real, pero la tesis verificó los 20 avisos; la lámina 42 dice 2,4 s por aviso de ómnibus (la 31 dice 1,6 s); el
  89 % del destino es del pipeline de dos etapas (la configuración del dispositivo da 85,7 %); y el resultado de
  supermercado del 5 de diciembre (15 de 17) todavía no está en las láminas.
- Versión editable: `build-pptx.sh` exporta el póster a un PPTX de una lámina A1, midiendo cada elemento en Chrome
  (`pptx/extract.js`) y armándolo con pptxgenjs (`pptx/build.js`), para retocarlo en PowerPoint, Keynote o Canva.
- El título del póster pasó a ser el de la tesis, «ViroVision: asistencia auditiva para personas con discapacidad
  visual», con el subtítulo de la carátula debajo; el título quedó a 66 pt para que todo entre en la página.
- El botón del render pasó de verde a naranja, como el del dispositivo impreso. El mismo render, con los íconos de
  los gestos, reemplazó a la imagen de las dos caras en la lámina 10 de la presentación de la defensa.
- A pedido del equipo, el logo de Arnaldo C. Castro S.A. (sponsor: el servidor con la V100) va en el encabezado,
  en una tarjeta blanca propia debajo de la de la UM, centrado y con «Con el apoyo de».
- Pendientes: los mismos del 4 de diciembre (logo vectorial de la UM, una foto real del dispositivo puesto y las
  pruebas de la guía antes de imprimir).
