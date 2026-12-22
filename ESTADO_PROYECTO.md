# Ozen — estado del proyecto

Última actualización: 23 de julio de 2026. **La app ya está en producción (`main`)
con todo lo del rol master, visualizador, La Junta Administrativa y seguridad de
login — práctica y real están sincronizadas.**

## 🔴 Si este chat se cortó y estás empezando uno nuevo, haz esto:

1. Abre Cowork.
2. Entra al proyecto **"Ozen - Página"** (NO abras un chat en blanco cualquiera).
3. Escribe: **"Lee el archivo ESTADO_PROYECTO.md y sigamos con el proyecto."**
4. Listo. Con eso, Claude ya sabe todo lo de abajo sin que tengas que explicar nada.

> Este archivo existe para que, si Santiago abre un chat nuevo con Claude, con solo decir
> "sigue con el proyecto en esta carpeta" y conectar `OZEN-WEB`, Claude pueda leer este
> documento y retomar exactamente donde quedó — sin tener que volver a explicar nada ni
> revisar chats viejos. **Claude: actualiza este archivo cada vez que termines un cambio
> importante o descubras algo relevante.**

## Qué es esto

App interna de OZEN (joyería, varias tiendas físicas) para que los asesores marquen
entrada, inicio de almuerzo, fin de almuerzo y salida con foto, y el área de Gestión
Humana (Santiago) controle asistencia, puntualidad y liquide nómina con esos datos.
Santiago **no sabe programar** — depende 100% de Claude para cualquier cambio, así que
las instrucciones siempre deben ser paso a paso, sin dar por sentado nada técnico.

## Stack y dónde vive cada cosa

- **Frontend**: React + Vite. Todo el código de la app está en un solo archivo:
  `src/App.jsx`. El cliente de Supabase está en `src/supabase.js`.
- **Backend**: Supabase (Postgres + Auth simple por documento/password + Storage para
  fotos). Proyecto Supabase: **OZEN**, plan **Free** (⚠️ sin backups automáticos — ver
  "Incidentes" abajo).
- **Hosting**: Vercel, proyecto `ozen-web` en el workspace `ozen1`.
  URL de producción: **https://ozen-web-ten.vercel.app**
- **Código fuente**: GitHub, repo `enfoquedetalento-design/ozen-web`, rama `main`.
  Vercel está conectado a este repo y publica automáticamente cada `git push` a `main`.
- **Carpeta local**: `~/Desktop/OZEN-WEB`, se edita con VS Code.

## Ambientes: práctica (staging) y real (producción)

Desde el 20 de julio de 2026 hay DOS versiones de la app, para no volver a arriesgar
datos reales al probar cosas:

- **Real / producción**: rama de git `main` → https://ozen-web-ten.vercel.app →
  Supabase proyecto **OZEN**. Datos reales de nómina.
- **Práctica / staging**: rama de git `staging` → URL de preview de Vercel (buscarla en
  Vercel → proyecto ozen-web → Deployments → el más reciente de la rama `staging` →
  botón "Visit") → Supabase proyecto **ozen-staging**
  (URL: `https://crlyzeusnbtvhwkrhcle.supabase.co`; la anon key está guardada en
  Vercel, variables de entorno con scope "Preview", no hace falta repetirla aquí).
  Datos ficticios: admin de prueba `0000`/`0000`, asesores `1111`/`1111` y `2222`/`2222`,
  tienda `Tienda Prueba`.
- Las variables `VITE_SUPABASE_URL` / `VITE_SUPABASE_ANON_KEY` en Vercel están
  configuradas con valores distintos por ambiente: scope "Production" → base real,
  scope "Preview" → base de staging. Así cualquier rama que no sea `main` usa
  automáticamente la base falsa.

## Cómo se publica un cambio (siempre igual — SIEMPRE primero en práctica)

Desde el 21 de julio de 2026, si la carpeta `OZEN-WEB` está conectada al chat, Claude
edita `src/App.jsx` directamente (ya no hace falta copiar y pegar nada). Si en algún
chat futuro la carpeta NO está conectada, se vuelve al método anterior: Claude entrega
el código completo y Santiago lo pega él mismo en VS Code (Cmd+A, Cmd+V, luego Cmd+S).

1. Claude edita el archivo (directo, o Santiago pega el código si no hay carpeta conectada).
2. Si Santiago tiene `src/App.jsx` abierto en VS Code cuando Claude edita directo, puede
   que VS Code le pregunte si quiere recargar el archivo — decir que sí.
3. Terminal, primero a la práctica:
   ```
   git checkout staging
   git add .
   git commit -m "descripción corta"
   git push
   ```
5. Esperar ~1 minuto, abrir la URL de práctica y probar con los datos falsos.
6. Si todo bien, pasar a la real:
   ```
   git checkout main
   git merge staging
   git push
   ```
7. Esperar ~1 minuto, verificar en la URL real.

## Datos del negocio

- Tiendas activas: Unicentro (UT*), Jardín Plaza (JT*), Chipichape (CT*), Oficina (TOF).
- Llanogrande (LT*) se cerró — ya no debería tener turnos nuevos asignados.
- Login: por número de documento + contraseña (inicial = mismo documento). Roles:
  `master` (Santiago — control total), `admin` (Gestión Humana) y `advisor` (asesor).
  Ver "Séptima ronda" más abajo para el detalle del rol master.
- **Horarios / turnos — fecha de corte 2026-07-15**: el 15 de julio de 2026 cambiaron
  las horas de entrada esperadas (usadas para calcular puntualidad). El código tiene
  `SHIFT_HOURS_OLD` (hasta el 14 de julio inclusive) y `SHIFT_HOURS_NEW` (desde el 15),
  y elige cuál usar según la fecha del registro (`CUTOVER_DATE` en `App.jsx`). Solo T2
  cambió de verdad (12:10/12:40 → 12:30/13:00); lo demás quedó igual. Si en el futuro
  vuelven a cambiar horarios, replicar este mismo patrón con una nueva fecha de corte.

## Incidentes conocidos (importante no repetir)

- **20 jul 2026 — pérdida de datos real**: al eliminar un asesor desde el panel admin,
  la base de datos borraba en cascada TODOS sus registros de asistencia (relación
  `registros.user_id → usuarios.id` con `ON DELETE CASCADE`). Como el plan es Free,
  no había backup que restaurar — esos registros se perdieron para siempre.
  **Arreglado en el código**: `deleteUser` y `deleteStore` ahora primero revisan si
  hay registros asociados; si hay, bloquean el borrado y sugieren desactivar
  (`active = false`) en vez de eliminar. Pendiente confirmar si el cierre de la
  tienda Llanogrande también perdió registros (correr
  `select count(*) from registros where store = 'llanogrande';` en Supabase).
- **Pendiente (recomendado, no urgente)**: cambiar la restricción de la base de datos
  de `ON DELETE CASCADE` a `ON DELETE RESTRICT` en `registros.user_id`, como capa
  extra de seguridad por si alguien borra algo directo desde el SQL Editor sin pasar
  por la app.

## Visión de largo plazo (21 jul 2026)

Santiago es el líder de Gestión Humana y quiere que esta app deje de ser solo control
de asistencia y se convierta en su herramienta de trabajo central con su equipo.
Hoy todo esto vive repartido en una carpeta de Google Drive compartida con el equipo
administrativo (que sigue siendo la fuente de verdad para documentos por ahora).

**Módulos que Santiago quiere eventualmente (Gestión Humana):**
1. Reclutamiento y selección
2. Inducción y capacitación
3. Carpetas de los colaboradores (contratación)
4. Bienestar y desarrollo
5. Dotación
6. SST (seguridad y salud en el trabajo)

**Módulos de otras áreas que también le gustaría meter aquí más adelante:**
- Flexipago (plan de separe de productos para clientes)
- Traslados de mercancía entre tiendas
- Arreglos (de joyas, presumiblemente)
- Registro de ventas

**Cómo vamos a abordar esto**: uno por uno, aterrizando bien el alcance de cada
módulo antes de construirlo, probando siempre primero en `staging`. No se está
construyendo todo de una — cada módulo es su propio mini-proyecto. Actualizar esta
lista marcando qué está construido y qué sigue pendiente conforme avancemos.

**Primer módulo en construcción — Junta Admin / rol de Monitor**

Contexto: el equipo administrativo se reúne todos los martes 9:00am a revisar avances.
Hoy todo se registra en un Excel de la Junta ("lo que no queda en el Excel, no es
válido"). La idea es que este módulo reemplace (o al menos acompañe al inicio) ese
Excel. Miembros de la junta = los usuarios que ya existen con rol `admin`.

**Líder del equipo**: Edwin (fijo, no rota — distinto del rol de Monitor).

**Rol de Monitor — rota cada 2 meses**, empezando por Santiago (para modelar el
protocolo). El monitor de turno sigue el guion de abajo tal cual, no su estilo
personal.

Funciones del Monitor — lo que SÍ hace:
- Garantiza que la reunión pase siempre el martes 9:00am; si hay que reprogramar, lo
  resuelve el mismo día.
- Conduce la sesión con el guion fijo de 5 momentos (ver abajo), sin improvisar.
- Operacionaliza tareas vagas: qué es exactamente, cómo, cuánto tiempo, qué resultado
  queda.
- Registra todo (plan de cada uno, cumplimiento, evidencia, acuerdos) — hoy en Excel.
- Ante algo incumplido, ayuda a destrabarlo ("¿cómo lo resolvemos?"), no pregunta el
  porqué.

Lo que NO hace (esto blinda el rol):
- No juzga ni reprocha.
- No lidera el equipo (eso es de Edwin) — solo hace seguimiento de la semana.
- No ejecuta el trabajo de otros, solo lo hace visible.
- No reporta hacia arriba ni interpreta — el reporte es a la propia Junta, en vivo.

**El guion fijo de cada martes, en 5 momentos, en este orden:**

1. **Revisión de la semana anterior** (siempre se abre así)
   - ¿Qué te comprometiste a hacer la semana pasada?
   - ¿Qué quedó hecho y qué no?
   - ¿Cuál es la evidencia de lo hecho?
2. **Planeación individual de la semana** (uno por uno, todos escuchan)
   - ¿Qué vas a hacer esta semana?
   - ¿Cómo, día por día?
   - ¿Qué queda como resultado verificable de cada tarea?
3. **Operacionalización** (cuando una tarea llega vaga)
   - Eso concretamente, ¿es hacer qué? ¿Cuánto tiempo toma? ¿Con quién/dónde/con qué?
   - ¿Qué evidencia deja? Si no deja nada, ¿cómo sabremos que se hizo?
4. **Trabajo grupal** (lo compartido entre varios)
   - ¿Quién toma qué parte? ¿De qué/quién depende cada parte? ¿Acuerdo concreto y
     para cuándo? → queda registrado.
5. **Cierre — lo no previsto**
   - Además de lo planeado, ¿qué te cayó la semana pasada que no estaba previsto?
   - Importante: en un trabajo tan reactivo como el de ellos, mucho del esfuerzo real
     no fue agendado un martes. Esta pregunta existe para que ese trabajo también
     cuente y sea visible, no solo lo planeado.

**Decisiones confirmadas por Santiago (21 jul 2026)**: este módulo REEMPLAZA el Excel
desde ya (no corre en paralelo).

**Rediseño (21 jul 2026, segunda vuelta, tras la primera versión)**: Santiago pidió
tres cambios grandes sobre la primera versión:
1. Que al entrar a la sesión aparezca primero una pantalla para elegir entre
   **"La Junta Admin"** y **"Registro de Asistencia"** — son dos herramientas que no
   tienen que ver entre sí, así que se separan desde el login (solo aplica a usuarios
   admin; los asesores entran directo a marcar asistencia, igual que siempre).
2. Que los "líderes" de la Junta ya NO sean los usuarios admin del sistema (que sirven
   para iniciar sesión), sino una lista aparte de cargos: **Líder 1, Líder 2... Líder
   N**, cada uno con el nombre de quien lo ocupa en texto libre, y que se puedan
   agregar o quitar líderes cuando haga falta.
3. Que "Seguimiento semanal" sea una lista de checklist simple (tarea, quién la hace,
   fecha estimada, comentarios, check de completado) en vez de la estructura de 5
   momentos por persona que tenía la primera versión.

**Estado: construido en código (rama `staging`), pendiente de**:
1. Correr el SQL de abajo en Supabase de PRÁCTICA (`ozen-staging`) — este SQL
   REEMPLAZA las tablas de la primera versión (`junta_perfiles` y las columnas
   `junta_orden`/`junta_lider` en `usuarios` quedan sin usar, no hace falta borrarlas).
2. Publicar en la URL de práctica y probarlo con calma.
3. Desde "La Junta Admin" → "Equipo y perfiles", agregar los líderes reales (ya viene
   con espacio para 5, se pueden agregar o quitar) y usar las flechas ▲▼ para dejar a
   Santiago como Líder 1 (así la rotación mensual empieza con él).
4. Cuando esté aprobado: correr el mismo SQL en Supabase REAL (proyecto `OZEN`) y
   fusionar `staging` a `main`.

**Qué se construyó**:
- **Pantalla de selección de área** (solo para admins, justo después de iniciar
  sesión): dos botones grandes, "La Junta Admin" y "Registro de Asistencia". Cada uno
  lleva a su propio menú lateral independiente. Hay un botón "🔀 Cambiar de área" para
  volver a elegir sin cerrar sesión.
- **La Junta Admin**, con 3 pestañas en este orden:
  - **Equipo y perfiles** (primera pestaña): la lista de liderazgos — "Líder 1",
    "Líder 2", etc. — cada uno con nombre libre, objetivo y procesos macro editables,
    botón para marcar cuál es el líder fijo del equipo, y botones para agregar o
    quitar líderes.
  - **Seguimiento semanal**: checklist por semana (selector de "martes de la
    semana"). Cada tarea tiene: descripción, quién la hace (elegido de la lista de
    líderes), fecha estimada de término, comentarios/avance de texto libre, y un
    check para marcarla completada.
  - **Explicación del rol** (última pestaña): quién es el Monitor de turno (calculado
    solo según la rotación), quién es el líder fijo del equipo, la lista de funciones
    que sí/no hace el Monitor, y el guion de los 5 momentos de la reunión como
    referencia de lectura.
- **Registro de Asistencia**: exactamente lo mismo que ya existía (Panel, Registros,
  Asesores, Tiendas, Informes), ahora como su propia área separada de la Junta.

**Datos en la base de datos**: tabla `junta_lideres` (un renglón por liderazgo: orden,
nombre, objetivo, procesos_macro, si es el líder fijo del equipo) y tabla
`junta_compromisos` (un renglón por tarea del checklist: semana, descripción, a qué
líder está asignada, fecha estimada, comentarios, si está completada). Ya no se usan
`junta_perfiles` ni las columnas `junta_orden`/`junta_lider` de `usuarios` de la
primera versión — quedaron huérfanas en la base pero no estorban.

**Rotación del Monitor**: arranca el 21 de julio de 2026 con quien tenga el número más
bajo en "Equipo y perfiles" (debe quedar Santiago = Líder 1), rota cada 2 meses según
el orden de la lista. Se calcula solo, no hay que tocarlo cada semana.

**Segunda ronda de ajustes (21 jul 2026)**: Santiago pidió dos cosas más, ambas por la
misma preocupación de fondo — que alguien pueda decir después "esto nunca existió" o
manipular la información a su favor:

1. **Fecha de creación y última actualización visibles en cada perfil de líder**
   (pestaña "Equipo y perfiles"). Se agregó la columna `updated_at` a
   `junta_lideres` y se muestra debajo de cada perfil "Creado: ... · Última
   actualización: ...".
2. **Nueva pestaña "Acuerdos y decisiones"** (la última, con candado 🔒): para
   guardar decisiones tomadas en la Junta (ej. "desde la semana X la reunión es a
   las 8am"). Registra fecha del acuerdo, el texto, quién lo registró (el admin que
   tiene la sesión abierta) y el momento exacto en que se guardó.
   **Estos acuerdos NO se pueden editar ni borrar desde la aplicación — ni siquiera
   Santiago puede hacerlo una vez guardados.** Esto no es solo una regla de la
   pantalla: se configuró también a nivel de la base de datos (tabla
   `junta_acuerdos` solo tiene permiso de "agregar" y "leer", no de "modificar" ni
   "borrar"), así que aunque alguien intente cambiarlo por fuera de la aplicación,
   la base de datos lo rechaza. Es la única parte de todo el sistema con esta
   protección — el resto de los datos (incluidos los perfiles de líderes y las
   tareas del checklist) sigue siendo editable normalmente, como el resto de la app.

**Tercera ronda de ajustes (21 jul 2026)** — solo cambios de código, sin SQL nuevo:
- **Se quitó el concepto de "líder del equipo" fijo** (el botón para marcarlo, la
  insignia, todo). Santiago no le vio utilidad práctica. La columna `lider_equipo`
  en `junta_lideres` queda sin usar en la base de datos (no estorba).
- **Rotación del Monitor: ahora es mensual**, no cada 2 meses.
- **Orden de rotación editable con flechas ▲▼** en "Equipo y perfiles" — antes el
  orden solo se podía definir agregando en el orden correcto; ahora cada tarjeta
  tiene botones para subir o bajar de posición en la lista, y esa posición es
  literalmente el orden de rotación (Líder 1 primero, etc.).
- **"Explicación del rol" rediseñada**: se actualizó el texto a "rota cada mes" y se
  le dio una apariencia más profesional (números en círculos para los 5 momentos,
  cajas verdes/rojas para "sí hace / no hace" en vez de listas con viñetas planas).
- **Objetivo y Procesos macro ahora son campos de texto de varias líneas**: se puede
  dar Enter para hacer una lista numerada o con saltos de línea, y esos saltos se
  respetan al mostrarlo (antes era una sola línea de texto).
- **El texto de "Creado / Actualizado" en cada perfil ahora usa el beige de la
  marca** (`textMuted`) en vez de un gris genérico.

**Cuarta ronda — Indicadores de cumplimiento del Monitor (21 jul 2026)**: nueva
pestaña **"📊 Indicadores"** (entre "Seguimiento semanal" y "Explicación del rol").
Sin SQL nuevo — todo se calcula al vuelo con los datos que ya se estaban guardando:
- **Sesiones hechas**: de los martes que tuvo el mes (normalmente 4), cuántos tienen
  al menos una tarea registrada en el checklist.
- **Cumplimiento de tareas**: de las tareas creadas ese mes, qué % quedó marcado como
  completado.
- Muestra el mes en curso destacado arriba, y abajo un **historial mes a mes** desde
  que arrancó el módulo (julio 2026), con el nombre del monitor de cada mes — así se
  puede comparar el desempeño entre personas con el tiempo.
- La tarjeta "Monitor de turno" se movió de "Explicación del rol" hacia aquí (tiene
  más sentido junto a los indicadores). "Explicación del rol" quedó como manual de
  consulta puro (guion + funciones del Monitor), sin datos dinámicos.

**Quinta ronda (21 jul 2026)** — feedback de Santiago tras mostrárselo a Felipe:

1. **"Monitor de turno" se movió de nuevo**, esta vez a la parte de arriba de
   "Seguimiento semanal" (antes estaba en "Indicadores"). En "Indicadores" el mes en
   curso ahora solo muestra el nombre del monitor en una línea chica junto a las
   métricas, sin la tarjeta grande — el historial de abajo ya lo muestra por mes.

2. **"Equipo y perfiles" ahora tiene dos vistas** (botones arriba: "👤 Por líder" /
   "🗂️ Por área"):
   - **Por líder** (la vista que ya existía, mejorada): al editar un líder, ya no hay
     un solo campo de "procesos macro". Ahora hay un selector de **áreas** (chips que
     se activan/desactivan) y, por cada área que el líder tenga marcada, se abre un
     cuadro de texto propio para escribir los procesos macro que hace en *esa* área
     específica. Se puede crear una área nueva sin salir de la edición.
   - **Por área** (nueva): aquí se crean y administran las áreas (solo el nombre). Por
     cada área, la pantalla junta automáticamente los procesos macro que cada líder
     escribió para esa área — así se arma solo un mapa de "quién hace qué" por área,
     sin tener que definirlo aparte.
   - Un mismo líder puede pertenecer a varias áreas a la vez, y una misma área puede
     tener procesos de varios líderes.
   - El campo `procesos_macro` que antes vivía directo en `junta_lideres` ya no se usa
     (queda huérfano en la base, no estorba) — ahora ese texto vive por combinación
     de líder + área, en la tabla nueva `junta_lider_areas`.

**Datos nuevos en la base**: tabla `junta_areas` (id, nombre) y tabla
`junta_lider_areas` (relación líder↔área, con su propio texto de `procesos_macro` y
timestamps; un líder no puede tener la misma área dos veces — restricción `unique`).

**Sexta ronda (21 jul 2026)** — ajustes finales antes de presentar a la Junta:
- **Logo dentro de la app**: el menú lateral y el encabezado móvil ya no repiten el
  logo completo (el vertical con "OZEN" y la frase, pensado para pantalla de login).
  Ahora usan `public/logo-icon.png` — un ícono redondo compacto que ya existía en el
  proyecto pero no se estaba usando — y se quitó el texto ("REGISTRO DE
  ASISTENCIA"/"JUNTA ADMIN") que iba debajo. El logo completo se queda solo en la
  pantalla de login. Pendiente: Santiago mandó una imagen nueva del logo en el chat;
  si la quiere usar en vez del ícono redondo actual, debe arrastrarla directamente a
  la carpeta `public` del proyecto (Finder) y avisar el nombre del archivo para
  conectarla — desde el chat no es posible guardar imágenes adjuntas directo al
  proyecto.
- **Pestañas de La Junta Admin renombradas**: "Equipo y perfiles" → **"Perfiles y
  áreas"**, "Explicación del rol" → **"Rol de Monitor"**.
- **Orden final de las pestañas**: Seguimiento semanal, Acuerdos y decisiones,
  Perfiles y áreas, Rol de Monitor, Indicadores. Al entrar a "La Junta Admin" ahora
  abre directo en Seguimiento semanal (antes abría en Perfiles y áreas).

**Séptima ronda (21 jul 2026)** — nombre del módulo, rol master y seguridad del login:

- **El módulo se renombró a "La Junta Administrativa"** (antes "La Junta Admin"),
  en el botón del selector de área.

- **Nuevo rol `master`**: Santiago pidió una cuenta superior a `admin` que pueda ver
  y administrar a TODOS los usuarios (incluyendo otros admins), algo que antes solo
  se podía hacer directo en Supabase. Ahora existe un tercer rol, `master`, que:
  - Ve exactamente las mismas áreas que un `admin` (Registro de Asistencia y La
    Junta Administrativa) — el rol master no cambia lo que se ve ahí.
  - Dentro de "Registro de Asistencia", la pestaña "Asesores" es reemplazada por una
    pestaña **"🗝️ Usuarios"**, visible solo para cuentas master, que lista TODOS los
    usuarios (master, admin y asesor) — no solo asesores. Desde ahí se pueden crear
    usuarios de cualquier tipo, editar nombre/documento/tipo, activar/desactivar, y
    **cambiar la contraseña de cualquier usuario** con un botón nuevo (🔑) que abre
    un campo para escribir una contraseña nueva.
  - Los admins normales (no master) siguen viendo la pestaña "Asesores" de siempre,
    limitada a los asesores — no ven ni pueden tocar cuentas admin o master.
  - **Pendiente en Santiago**: convertir su propia cuenta a `master` corriendo el SQL
    de abajo (una vez en práctica, y luego en la real cuando esté aprobado).

- **Seguridad del login**:
  - El formulario de inicio de sesión ahora es un `<form>` real, así que con solo
    presionar Enter se ingresa (antes solo funcionaba el clic en "Ingresar").
  - Se le puso `autoComplete="off"` al campo de documento y `autoComplete="new-password"`
    al de contraseña, para que el navegador deje de ofrecer guardar o autocompletar
    esas credenciales. **Aviso importante**: esto reduce mucho el problema, pero
    ningún truco de código puede garantizar al 100% que un navegador nunca guarde ni
    sugiera una contraseña — cada navegador decide por su cuenta. Como medida
    adicional (fuera del código), conviene que en los computadores compartidos de
    tienda alguien borre de vez en cuando las contraseñas guardadas del navegador
    (Configuración → Contraseñas), sobre todo ahora al inicio mientras el cambio
    toma efecto en los equipos que ya tenían contraseñas guardadas de antes.

**SQL pendiente de correr** (primero en práctica, luego en la real):
```sql
-- Defensivo: por si existiera una restricción vieja que no deje usar 'master'
alter table usuarios drop constraint if exists usuarios_role_check;

-- Sustituye 'TU_DOCUMENTO' por el número de documento con el que Santiago inicia sesión
update usuarios set role = 'master' where documento = 'TU_DOCUMENTO';
```

**Octava ronda (23 jul 2026)** — nuevo rol Visualizador (solo lectura):

- **Nuevo rol `visualizador`**: Santiago pidió un perfil que vea exactamente lo mismo
  que un `admin` (Registro de Asistencia y La Junta Administrativa, con todas sus
  pestañas) pero que **no pueda editar, crear ni borrar absolutamente nada** — solo
  mirar. Pensado para dar acceso a personas que necesitan consultar la información
  sin riesgo de que modifiquen algo sin querer.
  - Técnicamente se hizo con un mecanismo de React llamado "contexto de solo
    lectura": quien entra con rol `visualizador` activa una bandera interna que cada
    pantalla revisa para decidir si muestra o esconde sus botones de crear/editar/
    borrar. No se duplicó ninguna pantalla — es la misma pantalla del admin, solo que
    con esos controles ocultos.
  - Pantallas ya bloqueadas para visualizador (no aparece ningún botón de crear,
    editar, activar/desactivar, borrar, ni campos donde se pueda escribir):
    "Asesores", "Tiendas", "Perfiles y áreas" (vista por líder y por área),
    "Seguimiento semanal" (no puede marcar tareas como hechas, comentar, crear ni
    borrar tareas) y "Acuerdos y decisiones" (no puede crear acuerdos nuevos — los
    acuerdos ya de por sí nadie los puede editar ni borrar, ni siquiera un master).
  - "Indicadores" y "Rol de Monitor" son pantallas de solo consulta para todo el
    mundo, así que no necesitaron ningún cambio.
  - Un visualizador **no** ve la pestaña "🗝️ Usuarios" (esa sigue siendo exclusiva de
    master) — si algún día alguien con perfil visualizador necesita cambiar de
    contraseña, eso lo debe hacer un master desde esa pestaña.
  - **Pendiente en Santiago**: crear o convertir una cuenta de prueba a `visualizador`
    corriendo el SQL de abajo, primero en práctica.

**SQL pendiente de correr** (primero en práctica):
```sql
-- Opción A: convertir un usuario existente a visualizador
update usuarios set role = 'visualizador' where documento = 'TU_DOCUMENTO';

-- Opción B: crear un usuario nuevo directamente como visualizador
insert into usuarios (nombre, documento, password, role, activo)
values ('Nombre Apellido', 'documento_aqui', 'contraseña_temporal', 'visualizador', true);
```

- **Seguridad del login — aviso de Santiago (23 jul 2026)**: Santiago probó el login
  después del cambio anterior y confirmó que el navegador **sí** ofreció guardar la
  contraseña, y al volver a entrar la autocompletó — es decir, el intento anterior
  con `autoComplete="new-password"` no fue suficiente.

- **Refuerzo del bloqueo (mismo día)**: Santiago pidió específicamente que los
  campos de documento y contraseña del login solo acepten caracteres escritos con
  el teclado. Se reforzó así:
  - Los dos campos ahora **ignoran cualquier valor que no venga de una tecla
    presionada de verdad** — si el navegador intenta rellenarlos solo (autocompletar)
    o si alguien pega texto (Ctrl+V) o lo arrastra, el campo lo rechaza y se queda
    como estaba.
  - Se bloqueó explícitamente pegar y arrastrar texto en ambos campos.
  - Se agregó una detección adicional (un truco de CSS) que nota cuando Chrome o
    Safari rellenan un campo con el resaltado amarillo típico del autocompletado, y
    lo vacía al instante.
  - Se agregaron dos campos "señuelo" invisibles antes de los campos reales, para
    que el navegador intente ofrecer guardar/autocompletar ahí y no en los campos
    verdaderos.
  - Se le cambió el nombre interno a los campos reales (ya no dicen "usuario" ni
    "contraseña" por dentro) para que el navegador los reconozca menos como un
    login típico.
  - **Sigue sin ser un 100% garantizado** — ningún truco de código puede asegurar
    eso al 100%, porque la decisión final siempre es del navegador — pero esta
    combinación es mucho más fuerte que el intento anterior y cubre los casos que
    Santiago probó. Falta que Santiago la pruebe en práctica para confirmar. La
    recomendación de borrar de vez en cuando las contraseñas guardadas en los
    computadores compartidos de tienda (Configuración → Contraseñas del navegador)
    sigue siendo una buena medida adicional mientras tanto.

**Novena ronda (23 jul 2026)** — cada usuario puede cambiar su propia contraseña, y se vence cada 90 días:

- **Botón "🔑 Mi contraseña"** disponible para TODOS los roles (asesor, admin, master,
  visualizador), en el menú lateral (computador) y en el encabezado (celular). Pide
  la contraseña actual + la nueva dos veces, valida que la actual sea correcta antes
  de guardar, y no se puede usar para ver o cambiar la contraseña de nadie más — solo
  la propia. Esto no lo bloquea el modo Visualizador, porque es sobre la propia
  cuenta, no sobre los datos de la empresa.
- **Vencimiento automático cada 90 días**: si a un usuario le corresponde cambiar la
  contraseña (pasaron 90 días desde el último cambio, o nunca se ha registrado un
  cambio), al iniciar sesión le aparece una pantalla obligatoria para cambiarla antes
  de poder ver cualquier otra cosa de la app — no se puede omitir, solo cerrar sesión.
- Para que esto funcione hace falta una columna nueva en la base de datos:
  `password_updated_at` en la tabla `usuarios`. El SQL de abajo la crea y, para que
  nadie quede forzado a cambiar su contraseña el primer día, marca a todos los
  usuarios existentes como "cambiada hoy" — el conteo de 90 días empieza a correr
  desde que se publique este cambio, no antes.
- El botón de master en "Usuarios" para cambiar la contraseña de cualquier persona
  (de la Séptima ronda) también se actualizó para que reinicie el contador de 90
  días — si un master le cambia la contraseña a alguien, a esa persona no le vuelve
  a salir la pantalla obligatoria hasta dentro de otros 90 días.

**SQL pendiente de correr** (primero en práctica):
```sql
alter table usuarios add column if not exists password_updated_at timestamptz;
update usuarios set password_updated_at = now() where password_updated_at is null;
```

**Décima ronda (23 jul 2026)** — la pestaña "Usuarios" es ahora el centro de contraseñas para master:

- Santiago notó que no tenía sentido que la cuenta master también tuviera el botón
  "🔑 Mi contraseña", porque esa cuenta ya controla las contraseñas de todos desde la
  pestaña "Usuarios". Se quitó ese botón solo para cuentas master (los demás roles
  —asesor, admin, visualizador— lo siguen teniendo, para cambiar la suya propia).
- La pestaña **"Usuarios"** ahora muestra, debajo de cada persona, su contraseña
  actual (oculta con puntos por defecto, con un botón "👁 Ver" para revelarla) y la
  fecha de la última actualización. Como esa información sale directo de la base de
  datos cada vez que se abre o se refresca la pantalla, siempre refleja lo último que
  haya hecho cada quien — si un asesor cambia su propia contraseña desde "Mi
  contraseña", a Santiago le aparece ahí mismo la nueva, con la fecha del cambio.
- El botón 🔑 junto a cada usuario se mantiene para que master pueda forzar una
  contraseña nueva cuando haga falta (por ejemplo, si alguien la olvidó) — ese cambio
  también actualiza la fecha visible y reinicia el conteo de 90 días para esa
  persona.
- **Corrección el mismo día**: Santiago probó cambiando la contraseña de un asesor
  desde la cuenta de ese asesor, y en la sesión de master (que ya llevaba un rato
  abierta) no aparecía el cambio. La causa: la pantalla de Usuarios usaba los datos
  que se cargaron al entrar a la app, y no se actualizaban solos con lo que pasa en
  otras sesiones (así funcionan casi todas las apps web, no es un error de guardado —
  el dato sí quedó bien guardado en la base de datos). Se corrigió para que la
  pestaña "Usuarios" **siempre traiga los datos más recientes de la base de datos
  apenas se entra a ella**, y además se le agregó un botón "🔄 Actualizar" por si se
  necesita refrescar sin salir y volver a entrar a la pestaña.

**Onceava ronda (23 jul 2026)** — reunión movida de día (miércoles, jueves) o que cruza de mes:

- Santiago preguntó qué pasa si la reunión de la Junta no se puede hacer el martes
  exacto, sino un día después (miércoles o jueves) — y qué pasa si el último día del
  mes es martes y la reunión se corre a miércoles, que ya es del mes siguiente.
- Antes, el campo "Semana del martes" en Seguimiento semanal guardaba literalmente el
  día que se eligiera. Si alguien elegía un miércoles o jueves en vez del martes, esa
  semana quedaba archivada bajo una fecha que no es martes — y como Indicadores solo
  cuenta martes reales de cada mes, esa sesión **desaparecía** de las estadísticas
  (no contaba ni para el mes viejo ni para el nuevo).
- **Corregido**: ahora, sin importar qué día se elija en ese campo, la aplicación lo
  archiva sola bajo el martes real de esa semana — incluso si ese martes queda en el
  mes anterior al de la fecha elegida. Se probó exactamente el caso que Santiago
  planteó (30 de junio de 2026, que es martes, con la reunión corrida a miércoles 1
  de julio) y queda archivada correctamente bajo el 30 de junio. Se le agregó un
  mensaje de ayuda debajo del campo explicando este comportamiento.
- El Monitor del mes no se ve afectado por nada de esto — rota por mes calendario,
  no por martes específicos (ver la conversación anterior sobre meses de 5 martes).

**Doceava ronda (23 jul 2026)** — primer paso a producción:

- Se llevó la base de datos REAL (`OZEN`) al mismo estado que práctica: se borró la
  cuenta de prueba "Admin" (documento 2548, confirmado sin registros asociados), se
  crearon las tablas de La Junta Administrativa con la misma seguridad (Acuerdos
  sigue sin poderse editar ni borrar), se agregó la columna de vencimiento de
  contraseña, y se asignaron los roles: Santiago Rodríguez → master, Shanon Montero
  y Sebastián Montero → visualizador.
- Las dos cuentas de Paolo García (admin + advisor) se dejaron tal cual — es
  intencional, hace turnos de asesor además de su rol admin.
- Se fusionó `staging` a `main` y se publicó en la URL real
  (https://ozen-web-ten.vercel.app). Santiago confirmó que todo quedó funcionando
  correctamente y que no se perdió ningún registro ni usuario existente.
- **Desde ahora, `main` tiene todo lo que tenía `staging`** — los dos ambientes están
  sincronizados. Cualquier cambio nuevo debe seguir el mismo proceso: primero
  `staging`, probar, y solo después fusionar a `main`.

## Módulo "Inducciones y capacitaciones" (29 sep 2026) — en `staging`, sin probar

**Estado**: código listo en `staging` (`src/App.jsx`) + SQL en `sql/capacitaciones.sql`.
Pendiente: correr el SQL en Supabase de PRÁCTICA, probar, y después (SQL en la real +
fusionar a `main`).

- **Área nueva "Capacitación"** (en celular dice "Cursos") para admins, y pestaña
  "Capacitación" para asesores.
- **Cursos → lecciones en orden** (video por link de YouTube/Drive, PDF subido al
  Storage `capacitacion-pdfs`, o texto) → **quiz final** de opción múltiple.
- El quiz se habilita cuando la persona marcó todas las lecciones como vistas. Se
  aprueba con el % mínimo del curso (por defecto 80). Reintentos ilimitados; preguntas y
  opciones salen en orden aleatorio en cada intento; al terminar ve puntaje + correcciones.
- **Fecha de finalización** = primer intento aprobado. Curso sin preguntas = completado al
  ver todas las lecciones.
- **Permisos**: toman cursos asesores y admins (no visualizador ni cuentas de tienda);
  crean/editan cursos master y admin_turnos; ven "Progreso" todos los admins y visualizador.
- Lecciones vistas e intentos solo se agregan (la base no deja editarlos ni borrarlos).
  Un curso con avance no se puede eliminar, solo archivar. `usuario_id` se guarda como
  texto sin relación a `usuarios`, para que borrar un usuario nunca toque este historial.
- **Lecciones tipo "Presentación" (7 oct 2026)**: se pega el link de Canva, Google
  Slides, PowerPoint en línea (código de "Insertar") o un .pptx en Google Drive, y la app
  muestra solo las diapositivas, con botón de pantalla completa. Requiere el SQL
  `sql/capacitaciones_02_presentaciones.sql` (ya incluido en `sql/capacitaciones.sql`
  para cuando se corra en la base real).
- En las pestañas "Mis cursos" y "Administrar cursos" el cierre por inactividad es de 2
  horas (antes, a los 5 min se cerraba la sesión en medio de un video).
- Limitación conocida: como el login no usa Supabase Auth, alguien con conocimientos
  técnicos podría ver las respuestas correctas desde el navegador (igual que hoy puede
  leer cualquier tabla). Solución de fondo: migrar el login a Supabase Auth (proyecto aparte).

- **Quiz por lección (8 oct 2026)**: cada lección puede tener su propio quiz; con
  "en orden" activo, la siguiente lección se desbloquea al aprobar el quiz (80%) o, si la
  lección no tiene preguntas, al marcarla como vista. Preguntas de una o de varias
  respuestas correctas (todas o nada), con imagen (Storage `capacitacion-imagenes`) y
  explicación opcional. SQL: `sql/capacitaciones_03_quiz_por_leccion.sql`.
- **Curso "Inducción Asesor Comercial"**: `sql/capacitaciones_04_curso_induccion.sql`
  crea el curso, 8 lecciones (Presentación, sin link) y las 66 preguntas de la evaluación
  #1 del Forms. Las 14 fotos de tejidos están en `public/capacitacion/tejidos/`. Las 8
  presentaciones (diseño "Momento presente") se entregaron como .pptx para subir a
  Google Drive y pegar el link en cada lección. Pendiente: contenido de la lección 3
  (Siigo, la arma Felipe), quiz de la lección 4, evaluaciones 2 a 5 del Forms.

- **Escuela OZEN y navegación (8 oct 2026)**: el módulo se llama "Escuela OZEN" (en celular,
  "Escuela"); internamente el área sigue siendo `capacitacion`. Todos los admins (master,
  admin, admin finanzas, admin turnos) pueden administrar cursos; el visualizador solo ve
  el progreso. Los asesores ahora también ven la pantalla de módulos al entrar
  (Asistencia y Escuela OZEN) y el selector de áreas arriba. "Firmar documento" dejó de ser
  módulo/pestaña: se abre desde el menú de la cuenta (la inicial, arriba a la derecha),
  para todos menos las cuentas de tienda.

## Módulo "Permisos" (9 nov 2026) — Fase 1 en `staging`, sin probar por Santiago

Tablero SOLO para master que muestra qué puede hacer cada rol y cada persona. Se construye en 4
fases; cada una se cierra confirmando con Santiago antes de seguir.

- **Fase 1 (hecha, solo lectura, no cambia ningún comportamiento):** en `src/App.jsx`, justo antes
  de `TiendasAccesoScreen`, están `PERM_GRUPOS` y `PERMISOS` (59 permisos en 9 grupos, 18
  sensibles), `permDePersona`, `permEtiquetasDe`, `permAvisos`, `PermisosScreen` y
  `UsuariosYPermisos`. Se entra igual que a Usuarios (mantener presionado el logo): ahora hay dos
  pestañas, Usuarios y Permisos. Permisos tiene "Matriz por rol" y "Por persona". No hace ninguna
  consulta nueva a Supabase: usa `users` y `juntaLideres` que ya están cargados.
- **Ojo:** `PERMISOS` es una FOTO de las comprobaciones repartidas por el código
  (`user.role==="master"`, `esAdminDeVentas`, `puedeGestionarTurnos`, `soloLectura`...). Todavía
  ninguna pantalla lee de ahí. Si se cambia una comprobación, hay que actualizar su fila.
- Santiago decidió: el tablero muestra lo que el código HACE (no lo que dice el texto
  `ROLE_PERMISOS`, que en "Administrador" está mal: dice que puede crear/editar asesores y tiendas
  y en realidad solo master y admin_turnos pueden). La entrada va escondida junto a Usuarios.
- Inventario para que Santiago lo revise y comente: documento "Inventario de permisos — OZEN-WEB
  (Fase 1)" → https://claude.ai/artifact/XQpDVq6WPUMC7H3vpnohGa
- **Revisión del inventario por Santiago (9 nov 2026, noche):** subió la Fase 1 a `staging`
  (commit `1f21166`) y corrigió el documento. Ya aplicado en `staging`: el Visualizador ahora VE
  la pestaña Registrar venta en modo solo ver, igual que un Admin (`puedeVerRegistrar`); se
  corrigieron los textos de `ROLE_PERMISOS` (Administrador, Admin Turnos, Visualizador); y el
  inventario quedó al día. Confirmó que quiere dejar así: Admin y Admin Turnos pueden llenar
  Registrar venta sin guardar ("me gusta que vean cómo funciona"), ven Caja sin poder tocar y sí
  reciben recolecciones; el Visualizador marca asistencia y firma documentos.
- **Paolo / "Equipo admin" en Métricas:** el Top junta en una sola fila a los administrativos que
  tienen meta ese mes; Paolo queda por fuera (aparece solo, como un asesor) porque cubre un turno
  completo de asesor. Los otros 4 ya no cubren turnos, así que esa fila ya casi no aparece. Sigue
  escrito por nombre en el código (`FUERA_DE_EQUIPO_ADMIN`); no se cambió nada.
- **Fase 2 (hecha en `staging` el 9 nov 2026, falta que Santiago corra el SQL y la pruebe):**
  - `sql/permisos_fase2.sql` crea `permisos_roles` (una fila = ese rol SÍ tiene ese permiso;
    `condicion` vacía = siempre), `permisos_excepciones` y `permisos_historial`, y siembra
    `permisos_roles` con exactamente lo que dice `PERMISOS` (61 permisos, 200 filas). Los
    `usuario_id` van como texto y sin relación a `usuarios`, igual que en capacitaciones.
    Si se cambia `PERMISOS` hay que regenerar ese archivo (sale del propio código).
  - El tablero consulta `permisos_roles` UNA vez al abrirse y muestra si la base coincide con el
    código (`permCompararConBase`). El código sigue mandando: nada lee todavía de la base.
  - Tablero rediseñado (Santiago lo veía "ladrilludo"): pestañas Roles (tarjetas con nivel de
    acceso por área), Personas, ¿Quién puede…?, Monitor y líderes, y Tabla completa.
  - **Líder ↔ cuenta:** columna `junta_lideres.usuario_id`; se enlaza en Permisos → Monitor y
    líderes (solo master). `liderEsDeUsuario` usa el enlace y, si no hay, compara por nombre como
    antes. Cada enlace deja rastro en `permisos_historial`.
  - **Pedir borrado de tareas:** columnas `borrado_solicitado_por` / `_en` en
    `junta_compromisos`. El monitor pide borrar una tarea vencida o cumplida; master ve los
    pedidos arriba en Seguimiento y aprueba (borra) o rechaza.
- **Fase 3 (en curso — Caja migrada en `staging` el 12 nov 2026, falta que Santiago la pruebe):**
  - Santiago cerró la Fase 2 el 12 nov: base al día (200 de 200), probó enlazar líderes y pedir
    borrado, y el tablero nuevo le gustó.
  - Función única `puede(user, "permiso", hechos?)` en `src/App.jsx` (después de
    `permCompararConBase`). Orden: excepción personal → rol en `permisos_roles` → si la base no se
    pudo leer, última copia buena en el navegador y, si no hay, el código (`PERMISOS`). Un
    permiso desconocido nunca se concede; uno SENSIBLE sin sembrar en la base solo lo tiene
    master; master nunca pierde `cuenta.permisos` ni `cuenta.usuarios`.
  - `permisos_roles` y `permisos_excepciones` entran a `FUENTES` (se cargan al abrir, con el pulso
    de versiones). `sql/permisos_fase3.sql` les instala el disparador del pulso.
  - **Caja ya pregunta con `puede()`**: pestaña, registrar, fecha libre, recolección (registrar y
    quién recibe), aprobar/editar novedades, borrar, pedir y resolver borrados, detalle del
    cálculo. Probado rol por rol contra las comprobaciones viejas: cero diferencias. Lo de "su
    tienda" de la cuenta de tienda sigue amarrado a `esCuentaTienda` (no es un permiso).
  - **Ventas migrada el 13 nov 2026 (en `staging`, falta que Santiago la pruebe):** Registrar,
    Lista y correcciones (dentro de `VentaCard`) y Métricas preguntan con `puede()`; las pestañas
    salen de `PERMISO_DE_TAB_VENTAS`; `esVendedorPosible` usa `ventas.vendedor`. Para "solo hoy"
    se pasa `{ hoy: v.fecha===todayStr }`. Probado rol por rol: cero diferencias. Sigue por rol
    (no es permiso todavía): entrar al área Ventas (`puedeUsarVentasArea`, `areasPara`).
  - Decisión de Santiago (13 nov): seguir migrando en `staging` y pasar TODO a `main` al terminar
    la Fase 3, no por partes.
  - Santiago probó Ventas el 13 nov (revisión rápida con las tres cuentas): bien.
  - **Asistencia y Turnos migrados el 13 nov 2026 (en `staging`, falta que Santiago los pruebe):**
    pestañas con `PERMISO_DE_TAB_ASISTENCIA` (`tabsAsistencia`, `tabsAsesor`); corregir
    marcaciones = `asistencia.registros.corregir`; avisos de marcación = `asistencia.avisos`.
    Turnos ya no usa un solo "puedeGestionar": `permisosTurnos(user)` da editar, publicar,
    asesores, tiendas, especiales, horarios y mallaActivos por separado, y `TurnosScreen`,
    `TurnosEditarScreen` y `TurnosAdminScreen` reciben `permisos`. Cero diferencias rol por rol.
  - Santiago probó Asistencia y Turnos el 13 nov (revisión rápida): bien.
  - **La Junta, Escuela y Cuenta migrados el 13 nov 2026 (en `staging`, falta que los pruebe):**
    `puede()` ahora entiende las condiciones "si es Monitor" y "si es su tarea" con
    `{ monitor:… }` / `{ suTarea:… }`. Perfiles y áreas usa `JuntaEquipoEditarContext`. En el
    menú de la cuenta, "Acceso tiendas" y "Mi contraseña" salen solo si el permiso es sin
    condición (`permCondicion(...)===null`), para que master siga sin verlos (los maneja desde
    Usuarios). El logo abre Usuarios con `cuenta.usuarios` y la pestaña Permisos con
    `cuenta.permisos`. Cero diferencias rol por rol (147 comparaciones).
  - **Lo único que sigue por rol:** la navegación entre áreas (`puedeUsarAreas`, `areasPara`,
    `eligeModulo`, `puedeUsarVentasArea`, `AreaSelector`) y "Operaciones" (su chat). Con eso la
    Fase 3 queda lista para pasar a `main` cuando Santiago lo apruebe: ANTES correr en la base
    real `sql/permisos_fase2.sql` y `sql/permisos_fase3.sql`. El tablero todavía pinta desde `PERMISOS` (código).
  - **13 nov 2026 — Santiago probó Caja en `staging` (11 pasos, 3 tipos de cuenta): equivalente.**
    Ajustes que pidió ese día: (1) quien solo mira Caja (admin, admin turnos, visualizador) ahora
    entra por Registrar, sin el velo transparente ni el aviso: puede llenar los campos pero
    ningún guardar le funciona (`avisoSoloVer`); (2) borrar y pedir/aprobar borrados en Caja usan
    una confirmación propia de la app (`pedirConfirmacion`) en vez de `window.confirm`, porque en
    su navegador la ventanita no salía y borraba sin preguntar; (3) en Registrar venta, el
    "Recibo en curso" muestra la fecha completa en vez de "Hoy".
  - Para probar hay datos falsos en práctica: `sql/staging_datos_prueba.sql` (15 días de ventas y
    caja marcados con [PRUEBA]; se detiene solo si la base tiene movimiento real reciente) y
    `sql/staging_datos_prueba_borrar.sql`. No hace falta subirlos con git.
- **REGLA PARA TODOS LOS CHATS — confirmaciones:** ya NO se usa `window.confirm`. Para preguntar
  "¿seguro?" se usa `confirmar("texto")` (definida antes de `Card` en `src/App.jsx`), dentro de una
  función `async`: `if(!await confirmar("¿Borrar esto?")) return;`. Muestra un recuadro propio de
  la app (`ConfirmacionGlobal`, montado en `App`). Motivo: en el navegador de Santiago la ventanita
  del navegador no salía y la acción seguía sin preguntar. El 13 nov 2026 se cambiaron las 20 que
  había en toda la app (Asistencia, Usuarios, Turnos, La Junta, Escuela) y las 6 de Caja.
  Tampoco se usa `window.prompt`: cuando hay que ESCRIBIR una palabra para confirmar se usa
  `if(!await confirmarEscribiendo("texto", "BORRAR")) return;` (mismo recuadro, con un campo; no
  importan mayúsculas). Así quedaron las 4 de Ventas: reabrir Flexipago (REABRIR), Notacrédito y
  Corregir factura (CORREGIR) y Eliminar venta (BORRAR). Nota: en la máquina de práctica ESLint
  sobre `src/App.jsx` ya tarda unos 3 minutos; si se corta, correrlo otra vez o por fuera.
- **Navegación por permisos (18 dic 2026, en `staging`, falta que Santiago la pruebe):** módulos,
  pestañas y pantallas ya NO se deciden por rol. `tieneArea(user, id)` dice si alguien entra a un
  módulo (Ventas: alguna pestaña de `tabsVentas`; Operaciones: `operaciones.ver`; Asistencia: algún
  permiso `asistencia.*`, o `turnos.ver` si no es cuenta de tienda; La Junta: `junta.ver`; Escuela:
  alguna pestaña de `tabsCapacitacion`). `areasPara`, `eligeModulo`, `AreaSelector` y `tabsPara`
  salen de ahí. Asistencia usa el estilo de administrador (Turnos con Malla/Informes/Mi Historial y
  Registros) si la persona tiene `asistencia.panel`, `asistencia.registros.ver` o
  `asistencia.informes` (`asistenciaEstiloAdmin`); si no, el del asesor. `renderScreen` pinta cada
  pantalla por módulo + permiso, sin ramas por rol (la cuenta de tienda conserva su Ventas/
  Operaciones; si le habilitan otro módulo, entra con `area`). Con los permisos de siempre cada rol
  ve lo mismo de antes (probado rol por rol). **Un módulo nuevo debe sumarse a `tieneArea`,
  `tabsPara` y `renderScreen` con sus permisos, nunca con `user.role`.**
- **REGLA PARA TODOS LOS CHATS — permisos de módulos nuevos:** un módulo nuevo NO edita la lista
  `PERMISOS`. Declara sus permisos junto a su propio código con
  `registrarPermisos({ grupo, label, ic, permisos:[{ id, label, r:{ rol:1 | "condición" },
  sensible?, soloVer?, pedir?, pasivo?, nota? }] })` (tiene que ir más abajo de donde se define
  esa función) y pregunta con `puede(user, "modulo.accion")` en vez de `user.role===...`. El
  tablero de Permisos los muestra solo y avisa si falta sembrarlos en la base. Operaciones ya usa
  este formato (17 nov 2026, ver su sección).
- **Fase 4 (en curso).** Santiago probó La Junta, Escuela y Cuenta (Fase 3 completa en `staging`)
  y decidió pasar TODO a `main` junto, al final de la Fase 4.
  - **Parte 1 — edición (17 nov 2026, en `staging`, falta que la pruebe):** el tablero ya lee de
    la base (`permValorRol`, `permExcepcionDe`) y sus interruptores escriben en ella. En "Roles"
    un interruptor da/quita el permiso a todo el rol (`permisos_roles`); en "Personas" crea o
    quita una excepción solo para esa persona (`permisos_excepciones`, "Extra personal" en verde
    o "Quitado a esta persona" en rojo). Todo pide confirmación (`confirmar`), queda en
    `permisos_historial` y se ve en la pestaña nueva "Historial". Master nunca puede perder
    `cuenta.permisos` ni `cuenta.usuarios` (interruptor bloqueado). Un permiso de módulo que aún
    no esté en la base se siembra con lo del código antes de tocarlo. El chip de arriba ahora dice
    "La base manda · N cambios frente al código" cuando hay cambios hechos desde el tablero.
  - Santiago probó la edición el 17 nov (quitar a un rol, dar a una persona, historial, deshacer): bien.
  - **Parte 2 — "Ver como" y alertas (17 nov 2026, en `staging`, falta que la pruebe):**
    En Permisos, al ver un rol o una persona hay un botón "Ver la app como…". En `App` el estado
    de sesión ahora se llama `usuarioSesion` y `user = verComo || usuarioSesion`, así toda la app
    se pinta como esa persona sin cerrar sesión. Mientras dura, NADA se guarda: `supabase.from`
    (insert/update/delete/upsert), `supabase.storage` y `supabase.functions.invoke` responden con
    un error (`permModoVerComo`, se activa con `permVerComoActivar`). Arriba sale una franja ámbar
    con "Salir de «Ver como»", que vuelve a Usuarios/Permisos. Ver un ROL usa una cuenta de
    ejemplo (`id: "rol:<rol>"`), sin excepciones personales.
    Alertas nuevas en `permAvisos`: rol (no master) con un permiso sensible que el código no le
    daba; persona con un permiso sensible como extra personal; excepciones de cuentas inactivas
    o borradas.
  - **17 nov 2026: Santiago probó "Ver como" y las alertas: bien. Módulo Permisos TERMINADO en
    `staging` (Fases 1 a 4).**
  - **17 nov 2026, noche: Permisos PUBLICADO en `main` (producción), sin esperar a Operaciones.**
    Santiago cambió de idea: Permisos sale ya y cada módulo pasa a la real cuando esté listo.
    Cómo se hizo: en una copia aparte de `main` (`git worktree add _publicar main`) se llevaron
    desde `staging` (lo ya subido, no lo que Operaciones tenía a medias) `src/App.jsx`,
    `ESTADO_PROYECTO.md` y `sql/{operaciones,permisos_fase2,permisos_fase3}.sql`. `main` conservó
    su `.env` y `scripts/congelar-mes-junta.js` (apuntan a la base real). No se usó `git merge`:
    las ramas tienen historias separadas y daba 26 choques; `main` no tenía nada que `staging` no
    tuviera, salvo la fecha "creada" en las tareas de La Junta, que `staging` ya había quitado.
  - **Operaciones está ESCONDIDO en `main`** con `const OPERACIONES_VISIBLE = false;` (SOLO existe
    en `main`, junto a `ADMIN_TABS_OPERACIONES`): oculta el área, la pestaña de la cuenta de tienda,
    la tarjeta del selector de módulos y su pantalla. Sus tablas ya están creadas en la base real.
    **Cada vez que se pase `staging` a `main`, volver a poner este interruptor** hasta que Santiago
    diga que Operaciones está listo; ese día se cambia a `true` (o se quita).
    **18 nov 2026: Operaciones LISTO (lo aprobó Santiago). Al publicarlo se lleva el `src/App.jsx`
    de `staging` tal cual, SIN el interruptor (ya no hace falta esconderlo).**
  - El SQL de Permisos y de Operaciones ya se corrió en la base REAL el 17 nov (ver abajo).
  - (Lo que sigue era el plan anterior, cuando el paso a `main` esperaba a Operaciones.)
  - **Paso a `main`: EN ESPERA de Operaciones.** No se puede pasar solo Permisos: la Fase 2 de
    Permisos subió en el mismo commit que Operaciones parte 1, y las dos tocan las mismas partes
    de `src/App.jsx`. Santiago decidió (17 nov) que Operaciones todavía no se puede publicar, así
    que TODO `staging` pasa a `main` junto, cuando el chat de Operaciones diga que su módulo está
    listo. Mientras tanto, en producción siguen las ventanitas del navegador (`window.confirm`).
  - **Cuando llegue el momento** (lo prepara el chat de Permisos, paso a paso, confirmando antes
    en qué rama está la carpeta):
    0. **YA HECHO el 17 nov 2026 (Santiago, en la base REAL):** `sql/pulso_versiones.sql` (28
       tablas), `sql/permisos_fase2.sql` (200 filas), `sql/permisos_fase3.sql` (2 filas) y
       `sql/operaciones.sql`. Ese día solo falta correr el SQL NUEVO que Operaciones haya agregado
       después. Los pasos de abajo quedan como referencia.
    1. En la base REAL (proyecto OZEN), en este orden: `sql/permisos_fase2.sql`,
       `sql/permisos_fase3.sql` y el SQL de Operaciones (`sql/operaciones.sql` y lo que ese chat
       indique). `sql/pulso_versiones.sql` ya debería estar en la real (main ya tiene el pulso):
       confirmarlo.
    2. Pasar `staging` a `main` CUIDANDO EL `.env`: está guardado en git y es distinto en cada
       rama (cada una apunta a su base). `main` debe quedarse con el suyo.
    3. Probar en la real con Master: Permisos, Caja y una confirmación.
  - Para el chat de Operaciones, antes de publicar: pasar `OPER_PERMISOS` al formato común
    (`registrarPermisos` + `puede()`, ver la REGLA más arriba) para que sus permisos salgan en el
    tablero. Es recomendable, no obligatorio.

- Las ramas `main` y `staging` tienen historias distintas (100 y 37 commits propios) aunque el
  código es casi igual: revisar con cuidado antes de pasar este módulo a `main`.

## Módulo "Operaciones" (10 nov 2026) — TERMINADO en `staging`; listo para publicar (18 nov 2026)

Reemplaza al Excel "Operaciones" de Google Sheets (hojas OP EXTERNO, OP INTERNO, ORDEN y Gestión
de garantías). Alcance definido con Santiago el 10 nov 2026; se construye en 4 partes, cada una
probada en práctica antes de seguir.

**Decisiones de Santiago (no cambiar sin preguntarle):**
- Área nueva "Operaciones". Entran las cuentas de tienda y los administradores; el Visualizador
  solo mira; los asesores con su cuenta individual NO entran.
- **Líder de Operaciones: Edwin**, de internas y de externas. No va amarrado al nombre en el
  código: Master lo elige en la pantalla (tabla `operaciones_config`, clave `lider_usuario_id`).
  El líder (y Master) es quien cancela, devuelve una etapa, decide las garantías y cierra internas.
- **Externas** (todo lo que tiene que ver con un cliente): Arreglo, Marcación, Garantía, Traslado
  y Pedido. Separado, Factura y Grabado NO entran: se quedan en Ventas.
- **Toda orden nace en Operaciones** al recibir la pieza. El cobro en Registrar venta se enlazará
  a la orden después (parte 4). Ojo: Registrar venta hoy solo guarda datos del cliente en Flexipago.
- Etapas: arreglo / marcación / garantía = Recibida en tienda → En taller o gestión → Lista en
  tienda → Entregada al cliente. Traslado = Solicitado → Enviado por la tienda de origen →
  Recibido en la tienda destino → Entregado al cliente. Pedido = Solicitado → Pedido en gestión →
  Llegó a tienda → Entregado al cliente. Cualquiera se puede Cancelar (con motivo; no se reabre).
- Garantía: no avanza hasta que el líder marque "Se cubre" o "No se cubre" con su respuesta. Si no
  se cubre, salta de Recibida a Lista en tienda (para devolverle la pieza al cliente).
- Estado de pago: Pago, Debe o No aplica (como en el Excel).
- **Internas** (lo que no tiene que ver con clientes): Insumos, Novedad, Arreglo del inventario,
  Arreglo del punto; tienda o "Global". Estados: Nueva → En gestión → Completada o Rechazada (con
  motivo). Se quitó "En revisión" del Excel. Toda solicitud nace "Nueva" (en el Excel se quedaban
  sin estado y había 26 abiertas desde 2024-2025).
- Primera versión incluye: orden para el cliente (con el aviso de los 60 días y la fecha estimada
  de entrega), indicadores y alertas de atraso. La foto de la pieza quedó para después.
- **Atraso = 5 días hábiles sin moverse** (internas y externas), más el aviso de pieza sin
  reclamar a los 60 días. Falta confirmar con Santiago si el sábado cuenta como hábil.
- Se empezó en limpio: no se pasa el historial del Excel; la numeración sigue desde **1802**.

**Parte 1 — Externas (hecha en `staging`, falta que Santiago corra el SQL y la pruebe):**
- `sql/operaciones.sql` crea `operaciones_externas`, `operaciones_internas` (ya queda lista para
  la parte 2) y `operaciones_config`. Ids de usuario y tienda como texto, sin relación a
  `usuarios`/`tiendas`. A propósito NO hay permiso de borrar: una orden se cancela, no se borra.
- En `src/App.jsx`, justo antes de `export default function App`: bloque "OPERACIONES" con
  `OPER_PERMISOS` / `puedeOper`, `OPER_ETAPAS`, `OperNuevaOrden`, `OperOrdenCard`,
  `OperOrdenCliente`, `OperLider` y `OperacionesExternasScreen`. Área `operaciones` en
  `AREAS_NAV` y `AreaSelector`, pestaña `op_externas`; la cuenta de tienda la ve como una pestaña
  más ("Operaciones") junto a Ventas y Turnos.
- **Permisos por acción con nombre** (para pasarlos luego al tablero de Permisos; hoy NO están en
  `PERMISOS` ni en `permisos_roles`): `operaciones.ver`, `operaciones.externas.crear`,
  `.externas.avanzar`, `.externas.pago`, `.externas.devolver`, `.externas.cancelar`,
  `operaciones.garantias.decidir`, `operaciones.lider.asignar`.
- **Consumo de Supabase:** Operaciones NO va en `loadAll`. `cargarOperaciones` (en `App`) solo
  corre al entrar al área, trae lo abierto + lo cerrado en los últimos 90 días (la cuenta de
  tienda, solo lo suyo y los traslados donde es origen o destino) y no repite si la última carga
  tiene menos de 5 minutos. "Traer todo el historial" usa `traerTodo`.
- Cada cambio se guarda solo si la orden sigue en la etapa que se estaba viendo (evita que dos
  computadores se pisen). Cada movimiento queda en `historial` (jsonb) con quién y cuándo; en la
  cuenta de tienda se elige el nombre de quien hace el movimiento.
- Revisado el 10 nov 2026: parseo con `@babel/parser` OK y `eslint` sin errores de `no-undef`.

**Ajustes tras la primera prueba de Santiago (10 nov 2026, en `staging`, sin SQL nuevo):**
- **Traslado y Pedido salieron del módulo**: ya se manejan en OZEN Club (página de catálogo e
  inventarios, https://catalogo.ozenjoyeria.com/catalogo). Externas = Arreglo, Marcación y
  Garantía. Las etapas de traslado/pedido siguen en `OPER_ETAPAS` solo para mostrar órdenes viejas.
- **Días hábiles = lunes a viernes sin festivos de Colombia** (`festivosColombia`, `esDiaHabil`,
  `sumarDiasHabiles`, `diasHabilesEntre`; los festivos se calculan para cualquier año). La fecha
  estimada de entrega se sugiere a 5 días hábiles (corregido el 17 nov; antes 15); el atraso (parte 3) son 5 días hábiles.
- **Cliente**: solo nombre y teléfono (sin documento). Al escribir 2 o más caracteres en
  cualquiera de los dos se sugieren clientes que ya existen (órdenes cargadas + Flexipagos).
- **Una orden no puede quedar en $0**: o lleva valor (nace "Debe") o se marca "No aplica".
- **Cobro (reemplaza la "parte 4")**: la orden tiene un botón "Cobrar" que lleva a Registrar venta
  con tipo, valor y observación ya puestos (`ordenACobrar` en `App`). Al registrar la venta, el N.º
  de factura queda como `OP-<numero>` (si en el recibo va un producto, manda el de Siigo), y la
  orden pasa sola a "Pago" con `venta_id` y un movimiento "cobro" en su historial. Cobran quienes
  ya pueden guardar ventas: cuentas de tienda, Master y Admin Finanzas
  (`operaciones.externas.cobrar`). El pago a mano solo lo corrige el líder o Master.

**Cobro, ajustes tras la prueba del 17 nov 2026 (Santiago probó lo demás: bien):** al cobrar una
orden, Registrar venta pone sola al asesor que ATENDIÓ la orden (bloqueado; si ya no está activo
se deja elegir) y el N.º de factura fijo en `OP-<numero>` en su propio campo (ya no en Notas).
Mientras se cobra una orden solo se pueden agregar servicios (arreglo, marcación, grabado): ni
producto ni Flexipago, así el N.º de factura siempre es el de la orden.

**Permisos en el formato común (17 nov 2026, en `staging`, sin SQL nuevo):** el antiguo
`OPER_PERMISOS` se reemplazó por `registrarPermisos({ grupo:"operaciones", ... })` con 9 permisos
(`operaciones.ver`, `.externas.crear`, `.externas.avanzar`, `.externas.cobrar`, `.externas.pago`,
`.externas.devolver`, `.externas.cancelar`, `operaciones.garantias.decidir`,
`operaciones.lider.asignar`); los 4 sensibles son solo de Master. `puedeOper(user, accion, liderId)`
ahora es `puede(user, accion)` **o** ser el líder de Operaciones para las acciones de
`OPER_ACCIONES_LIDER` (crear, avanzar, pago, devolver, cancelar, decidir garantías). El líder va
aparte del tablero porque es una persona elegida en Operaciones, no un rol. Se comprobó con una
prueba de todos los roles, con y sin líder: 0 diferencias en quién puede qué frente a antes. La
pestaña "Operaciones" de la cuenta de tienda ahora también depende de `operaciones.ver`. Sin
sembrar en la base todo funciona igual (lo del código manda); el tablero los siembra solo al
tocarlos por primera vez.

**Parte 2 — Internas (17 nov 2026, en `staging`, falta que Santiago la pruebe; sin SQL nuevo, la
tabla `operaciones_internas` ya existía):** pestaña "Internas" en el área (los admins); la cuenta de
tienda tiene UNA sola pestaña "Operaciones" con un selector Externas / Internas arriba
(`OperacionesTiendaScreen`). Tipos: Insumos, Novedad, Arreglo del inventario, Arreglo del punto;
tienda o "Global" (Global solo lo eligen los admins). La cuenta de tienda elige quién hace la
solicitud. Estados: Nueva → En gestión → Completada (respuesta opcional) o Rechazada (motivo
obligatorio); solo el líder o Master las mueven. La tienda ve lo suyo y lo Global. Se cargan junto
con Externas en `cargarOperaciones` (abiertas + cerradas de 90 días). Permisos nuevos en el mismo
`registrarPermisos`: `operaciones.internas.crear` (mismos roles que crear una orden) y
`operaciones.internas.gestionar` (solo Master), los dos también del líder.

**Parte 3 — Alertas e Indicadores (18 nov 2026, en `staging`, falta que Santiago la pruebe; sin SQL):**
- **Atrasada** = abierta y 5 días hábiles sin moverse, contados desde que llegó a su etapa/estado
  actual (`etapa_desde` / `estado_desde`). Una orden "Lista en tienda" NO cuenta como atrasada
  (espera al cliente): para esas está **sin reclamar** = 60 días calendario desde la fecha del
  recibo. Funciones `operExtAtrasada`, `operSinReclamar`, `operIntAtrasada`.
- **Dónde salen (decisión de Santiago):** una franja roja arriba en Externas e Internas
  (`OperAvisoAtrasos`) con el número y un botón "Ver" que filtra la lista; y en Indicadores.
- **Pestaña Indicadores** (`OperacionesIndicadoresScreen`, permiso `operaciones.indicadores.ver`:
  admins y Visualizador, no tiendas): "Ahora mismo" (abiertas, atrasadas, sin reclamar, por
  cobrar), tabla de alertas por tienda, y "Por mes" (recibidas, entregadas/canceladas, tiempo
  promedio en días hábiles, y tablas por tipo × tienda). Usa los datos ya cargados (abiertas + 90
  días); para un mes más viejo ofrece "Traer todo el historial".

**Estado de pago fijo (18 nov 2026):** una vez creada la orden, el estado de pago (Debe o No aplica)
ya NO se puede cambiar a mano, ni siquiera el líder o Master: solo pasa a "Pago" al cobrarla en
Registrar venta (pedido de Santiago). Se quitó el permiso `operaciones.externas.pago`. Al cobrar, se
reintenta marcar la orden hasta 3 veces; si aun así falla, la venta queda guardada y avisa.

**Fecha de entrega y "a tiempo" (18 nov 2026, en `staging`; requiere `sql/operaciones_02_fecha_entrega.sql`):**
toda orden muestra su fecha de entrega en la lista y en el detalle. Al crearla se sugiere a 5 días
hábiles y es obligatoria; quien la crea la puede cambiar ahí sin que cuente en contra. Después de
creada solo el líder o Master la cambian (permiso `operaciones.externas.fecha`, con motivo) y la
orden queda `reprogramada` = **No a tiempo** aunque se cumpla en la nueva fecha (como una tarea
reabierta en La Junta). **Cumplida = llegó a "Lista en tienda"** (`lista_en`), decisión de
Santiago: si el cliente tarda en recoger no cuenta en contra. Etiquetas (`operTiempo`): En plazo,
Vence hoy, Vencida, Reprogramada · No a tiempo, A tiempo, No a tiempo. La franja de Externas
suma "órdenes vencidas"; Indicadores suma "Vencidas" (ahora), "Cumplidas a tiempo" (% del mes) y
"Tiempo hasta Lista". Columnas nuevas: `fecha_entrega_original`, `reprogramada`, `lista_en`. Las
órdenes sin fecha guardada usan recibo + 5 días hábiles. **En la real: correr
`operaciones_02_fecha_entrega.sql` ANTES de publicar el código** (si no, crear una orden falla).
El SQL del Excel ya trae la fecha de entrega (recibo + 5 días hábiles) y necesita el 02 antes.

**Campana de avisos (18 nov 2026, en `staging`):** las alertas ya no son una franja roja: son la
misma campana 🔔 de Flexipagos (`CampanaAvisos`, con grupos). En **Registrar venta** la campana de
la tienda muestra Flexipagos + "Órdenes de Operaciones" de esa tienda (toca código de Ventas, a
pedido de Santiago); en **Operaciones** (Externas e Internas, junto a "Nueva …") muestra solo lo
de Operaciones. Avisos de órdenes (`operItemsCampana`): vencidas, vencen hoy, vencen el próximo
día hábil, y sin reclamar (60+ días, "llamar al cliente"); de internas (`operItemsCampanaInt`):
atrasadas. Tocar un aviso lleva a esa orden/solicitud abierta (`opFoco` en `App`, `useOperFoco`).
Para Registrar venta, `App` trae solo las órdenes ABIERTAS con pocas columnas, como mucho cada 5
min y solo en esa pestaña (`opCampana`); si Operaciones ya está cargado, usa eso.

**Filtros y tablero (18 nov 2026, propuesta aprobada por Santiago):** `OperFiltros` reemplaza los
botones y listas desplegables: arriba fichas de estado con su número (Externas: Abiertas, Vencidas,
Vencen hoy, Listas para entregar, Sin reclamar, Entregadas, Canceladas; Internas: Abiertas, Nuevas,
En gestión, Atrasadas, Completadas, Rechazadas), debajo tiendas (con su color; en Internas también
Global) y tipos (con ícono) que se combinan, buscador, y vista **Lista / Tablero** (`OperTablero`,
columnas por etapa; Entregadas/Completadas muestran las 15 más recientes). Tocar una tarjeta del
tablero abre esa orden en la lista. La cuenta de tienda no ve el filtro de tiendas.

**Rendimiento y detalle compacto (18 nov 2026):** con los datos del Excel la página se congelaba
varios segundos al entrar a Operaciones o cambiar de pestaña: `diasHabilesEntre`/`sumarDiasHabiles`
avanzaban día por día con `sumarDias`/`fmt`, que usan `toLocaleString` con zona horaria (muy
lento), cientos de miles de veces por pantalla. Ahora usan aritmética UTC pura + memo
(`operMemoHabiles`), y `operFechaCol` también recuerda sus resultados. Comprobado: mismos
resultados (186 fechas 2024-2027, 0 diferencias). OJO para cualquier cálculo nuevo de fechas en
bucles: NO usar `fmt`/`sumarDias` dentro de un bucle grande. Además: el detalle de una orden o
solicitud es más compacto (pasos más pequeños, datos en menos espacio, sin "Registró", descripción
en un recuadro) y los Movimientos quedan plegados (`OperMovimientos`); la lista de clientes
conocidos solo se arma al crear una orden.

**Indicadores rediseñados (18 nov 2026):** miden el trabajo del líder con "¿se cumplió a tiempo?",
**meta 90%** (verde ≥90, ámbar 70-89, rojo <70), separados en Externas / Internas, por periodo
(este mes, 3, 6 meses, o tocando un mes en las barras). Arriba: % grande con anillo, cuántos de
cuántos, cambio frente al periodo anterior y tiempo promedio; barras mes a mes con la meta; por
tienda; por tipo; "Ahora mismo". **Externas:** cada orden cuenta en el mes en que debía estar lista
(fecha original); a tiempo = `operTiempo` "a_tiempo"; las abiertas vencidas o reprogramadas cuentan
como no a tiempo; las que aún no vencen no cuentan. **Internas (decisión de Santiago):** a tiempo =
completada o rechazada dentro de 5 días hábiles desde su creación; cuenta en el mes en que se
cumplían esos 5 días. Lo cerrado del Excel no se mide (sin fecha de Lista/cierre). Trae solo
columnas necesarias, 12 meses + lo abierto, de a 1000 filas, con caché de 5 min (`operIndCache`).

**Valor por definir (18 nov 2026, requiere `sql/operaciones_03_valor_por_definir.sql`):** al crear
una orden, "¿Se cobra?" tiene tres opciones: Sí, tiene valor (Debe) / **Valor por definir** / No
aplica. Una orden por definir muestra "Poner valor" (permiso `operaciones.externas.valor`: cuentas
de tienda, Master y el líder — decisión de Santiago); al guardarlo pasa a Debe y ya no se cambia.
**Ninguna orden en Debe o Valor por definir se puede pasar a "Entregada al cliente" sin cobrarla**
(`operDebePlata`), para todas las órdenes con valor (decisión de Santiago). **En la real: correr el
03 ANTES de publicar** (si no, crear una orden "por definir" falla).

**Panel "Mi tienda" (18 nov 2026):** Santiago aclaró que los Indicadores (el % a tiempo, que mide
al líder) son solo para la junta. Para las tiendas se hizo `OperPanelTienda`: "Para hacer hoy"
(Por llevar al taller, Listas para entregar, Por cobrar con el total en $, Valor por definir, Sin
reclamar — tocar uno abre Externas con ese filtro, `OPER_FILTROS_EXTRA` / `opPedido` en `App`) y
"Así va en <mes>" (recibidas por tipo, entregadas, cobrado por servicios, cuánto tardan los
clientes en recoger, solicitudes internas respondidas y en cuántos días). Sin % a tiempo ni
comparación entre tiendas. La cuenta de tienda lo ve arriba de su Operaciones (solo su tienda, y sigue su selector
Externas / Internas). **Orden final (18 nov, decisión de Santiago):** 1) Externas · clientes / Internas
· tiendas (pestañas para admins; selector para la cuenta de tienda), 2) **Para hacer hoy**
(`OperPanelTienda`, arriba de cada lista; las gráficas del mes van plegadas en "Ver cómo va el
mes"), 3) la lista de Operaciones externas / internas. Tocar una ficha filtra la lista de abajo; en
admins el panel sigue la tienda si hay UNA elegida en los filtros. La pestaña **Indicadores** es solo
el % a tiempo ("Tiempos de entrega y de respuesta", `OperacionesIndicadoresScreen`). Más visual:
fichas con ícono (`IndFicha`), barras de 2 series de 3 meses (`IndBarrasPar`), dona por tipo
(`IndDona`, colores fijos `OPER_COLOR_TIPO`).
Permiso `operaciones.tienda.ver` (tiendas, admins, Visualizador; los asesores no entran a Operaciones).

**18 nov 2026: Santiago probó todo en práctica (incluido el celular): bien. Operaciones queda LISTO
para pasar a `main` junto con Permisos** (ver "Orden para publicar en la REAL" abajo y la sección
de Permisos: el paso a `main` lo prepara ese chat, cuidando el `.env`).

**Ajustes del 18 nov 2026 (tarde):**
- **Venta eliminada → la orden vuelve a Debe:** `eliminarVenta` (Ventas) llama a `operVentaEliminada`,
  que busca la orden por `venta_id` o por el N.º `OP-<numero>` y la pasa a Debe con un movimiento
  "Cobro anulado". Corregir una factura (Notacrédito / Corregir) NO toca la orden (decisión de Santiago).
- **Garantía que no se cubre** (requiere `sql/operaciones_04_garantia_arreglo.sql`): al decidir "No
  se cubre" se elige si se hace arreglo. Sin arreglo → No aplica y salta a Lista en tienda. Con
  arreglo (`garantia_con_arreglo`) → sigue como un arreglo y se elige: con valor (Debe) / Valor por
  definir / No aplica. Cubierta → No aplica.
- **Avisar por WhatsApp:** en una orden Lista en tienda, botón que abre WhatsApp al cliente con el
  mensaje listo (`operMensajeListo`; número de 10 dígitos → +57) y deja "Se le avisó al cliente por
  WhatsApp" en los movimientos. Santiago quiere lo mismo para Flexipagos (es de Ventas).
- **Excel:** el SQL de carga enlaza el asesor (y quien pidió, en internas) con su cuenta por nombre
  (sin tildes; igual o comienzo del nombre; solo si hay UNA cuenta que coincide).
- Avisos push a Edwin: no (el sistema de push de Turnos nunca funcionó bien). Foto de la pieza: no
  por ahora (los PC de mesa no tienen buena cámara y la cuenta solo abre en un dispositivo).
- **Orden para publicar en la REAL:** `operaciones.sql` → `operaciones_02` → `operaciones_03` →
  `operaciones_04` → publicar código → elegir a Edwin como líder → cargar el Excel
  (`operaciones_importar_excel.sql`, una sola vez).

**Datos reales del Excel (18 nov 2026):** Santiago cambió la decisión de "empezar en limpio": los
datos del Excel se pasan a la app, en práctica para probar y en la REAL justo después de publicar.
`sql/operaciones_importar_excel.sql` (⚠️ NO va a git: tiene nombres y teléfonos de clientes) carga
395 órdenes (solo arreglo, marcación y garantía, con su N° del Excel) y 318 solicitudes internas
(las abiertas, aunque sean viejas, entran abiertas: decisión de Santiago). Llanogrande (tienda
cerrada) NO se carga (decisión de Santiago, 18 nov). Todo queda con
`registrado_por = '[EXCEL]'`; `sql/operaciones_importar_excel_borrar.sql` lo quita. Si un N° ya
existe o está repetido, esa orden recibe uno nuevo; la numeración sigue después del mayor. En la
real se corre UNA sola vez y con el Excel congelado (lo que se anote en el Excel después de
descargarlo no entra). Corrido en práctica el 18 nov: 395 + 318 cargadas.

**Lo que sigue:** Santiago prueba la parte 3. Pendiente para después: foto de la pieza al recibirla.
Cuando Santiago diga que Operaciones está listo, se publica en `main` junto con Permisos (ver la
sección de Permisos: lo prepara ese chat).

### Operaciones · Dos fechas de entrega y plazo legal de garantías (6 dic 2026) — en `staging`
- Cada orden tiene **fecha estimada** (5 días hábiles: meta de Operaciones y lo que se le promete al cliente) y **fecha máxima** (15 días hábiles: tope interno). La estimada no puede pasar de la máxima al crear la orden.
- Se mide hasta "Lista en tienda" contra la estimada ORIGINAL: a tiempo (≤ estimada), tarde (≤ máxima), grave (> máxima, pide motivo al pasar a Lista). Reprogramar la fecha ya no cuenta en contra por sí solo; la medición no se mueve.
- **Garantías:** plazo legal de 15 días hábiles desde el recibo para decidirse (Ley 1480 art. 58). Las fechas estimada y máxima se cuentan desde la decisión. Las no cubiertas sin arreglo no se miden.
- Campana: graves, vencidas, vencen hoy/mañana y garantías por decidir (aviso a 3 días hábiles o menos; urgente si se vence).
- Indicadores: meta **80 %** (antes 90 %; aplica también a Internas), con conteo de tarde y graves, y una tarjeta de garantías decididas en el plazo legal (meta 100 %).
- Sin SQL: todo se calcula con columnas que ya existían (`fecha`, `fecha_estimada_entrega`, `fecha_entrega_original`, `lista_en`, `garantia_decidida_en`).
- La orden para el cliente muestra "Fecha estimada de entrega" y "Fecha máxima de entrega" (o "Respuesta de la garantía" si está por decidir). La captura `a03_recibo` del video para las tiendas tiene el formato anterior.

### Operaciones · Producto (18 nov 2026) — en `staging`, sin probar por Santiago

Reemplaza el Excel **"Modelo Pricing"** (generador de etiquetas). Pestaña **Producto** dentro de
Operaciones, solo para **Edwin (como líder) y Master** (decisión de Santiago). Código: bloque
"Operaciones · Producto" en `src/App.jsx` (`OperacionesProductoScreen`, `ProdGenerar`, `ProdLotes`,
`ProdProductos`, `ProdCodex`). Permisos: `operaciones.producto.ver/generar/codex/precio` (rol master;
el líder los tiene por `OPER_ACCIONES_LIDER`).

- **Cómo funciona el Excel (y la app igual):** hoja Codex = cada opción con código de 2 cifras y
  valor. Referencia = códigos pegados en orden línea, modelo, categoría, material base, material
  adicional, tamaño, talla, grosor, motivo (18 cifras; 19 si el motivo pasa de 99). Precio =
  REDONDEAR.MAS((línea + mat. base + mat. adicional + modelo + tamaño + grosor) × factor de
  categoría; -4) − 1.000. Categorías Golden (`por_costo`): costo × factor. Proveedor, talla y motivo
  no suman. **PLU va por referencia** (no por proveedor); código de etiqueta = código proveedor + PLU
  (14 + 2135 = 142135); en la etiqueta va el precio en miles (189). PLU nuevo = mayor + 1.
- **Tablas** (`sql/operaciones_05_producto.sql`): `producto_codex`, `producto_productos`,
  `producto_lotes`, `producto_entradas`. El lote se guarda con la función `producto_guardar_lote`
  (asigna los PLU en la base con candado, para que dos personas no saquen el mismo).
- **Decisiones de Santiago:** Edwin y Master editan el Codex (agregar opciones y cambiar valores; el
  código lo pone la app). El precio de la fórmula se puede cambiar a mano con motivo. Una referencia
  que ya existe conserva su precio (la app muestra lo que daría la fórmula hoy). Reparto solo entre
  las tiendas OZEN que venden. Siigo maneja productos POR LÍNEA: el archivo para Siigo sale solo
  para líneas nuevas (`siigo_codigo` vacío).
- **Descargas por lote:** NiceLabel (mismas columnas y nombres del Consolidado; la impresora
  DigitalPOS imprime con NiceLabel, la app no imprime), Excel para David / OZEN Club (sin costos) y
  reparto por tienda (resumen + código por unidad, como "Asignación por punto"). Los .xlsx se arman
  sin librerías (`prodXlsx`).
- **Datos del Excel:** `sql/producto_importar_excel_1.sql` a `_4.sql`, en orden (⚠️ NO van a git: tienen costos; en un solo archivo de 800 KB el editor de Supabase no lo corría) cargan el
  Codex (385 opciones), 2.007 productos, 9 lotes (por N° de pedido P0226-1…; lo demás en "Histórico
  del Excel") y 2.120 filas (11.108 etiquetas). Próximo PLU: 3007. Se puede recargar mientras no haya
  lotes guardados desde la app. El reparto histórico no se cargó.
- **Orden:** `operaciones_05_producto.sql` → `producto_importar_excel_1` → `_2` → `_3` → `_4` → probar en práctica.
- **Felipe** (creó el Excel de etiquetas) también entra a Producto para probarlo y corregir:
  `sql/operaciones_producto_felipe.sql` siembra los 4 permisos de Producto solo para Master y le da
  a Felipe excepciones "extra" (operaciones.ver + los 4 de Producto). Santiago aprobó Producto en
  práctica el 18 nov 2026 ("todo perfecto") y pidió publicarlo en `main`.

## Ventas — Flexipago: avisar por WhatsApp y recibo (18 nov 2026; probado en `staging`, publicado en `main` el 19 nov 2026)

- **Avisar por WhatsApp:** en cada Flexipago por vencer (30+ días o 5 días o menos) o vencido, en la
  campana de Registrar venta y en la tarjeta de la venta (`FlexiAvisarWhatsApp`). Abre
  `wa.me/<número>` con `operNumeroWhatsApp` (10 dígitos → 57) y el mensaje `flexiMensajeWhatsApp`:
  primer nombre, tienda, N° de factura, saldo pendiente y fecha límite (60 días desde el primer
  abono; "fue el…" si ya pasó). Sin teléfono → "Sin teléfono para avisar".
- **Constancia del aviso:** tabla nueva `ventas_flexipago_avisos` (`sql/ventas_flexipago_avisos.sql`,
  con disparador del pulso; en `FUENTES`; se reparte con `FlexiAvisosContext`). Tabla aparte para
  que un aviso no haga bajar otra vez toda la tabla `ventas`. Si ya se avisó hoy, en vez del botón
  sale "✓ Avisado hoy por WhatsApp · <cuenta>"; si hubo uno antes, "Último aviso: <fecha>". Quien
  solo mira (`useReadOnly`) no ve el botón. Quién avisó = nombre de la cuenta.
  `CampanaAvisos` ganó un campo opcional `accion` por aviso (no cambia nada para Operaciones).
- **Recibo del Flexipago:** el botón "🖨️ Imprimir" de la tarjeta pasó a "Recibo para el cliente"
  (`FlexipagoRecibo`): ventana sobre la página como la orden de Operaciones (Copiar foto con
  `capturarTarjetaCaja`, Imprimir, Cerrar), con el documento del Flexipago (decisión de Santiago:
  es el más completo). Imprimir usa `imprimirFlexipago`, el mismo comprobante de la térmica de 80 mm
  de antes. Cambios en el comprobante: se agregó "Fecha límite de pago" y el saldo ahora descuenta el
  descuento del renglón Flexipago (antes el impreso no lo restaba y podía mostrar un saldo mayor
  que la tarjeta). El aviso legal no cambió.
- **Publicado en la REAL el 19 nov 2026:** SQL corrido en las dos bases; código en `main` (commit 4c09caa).
- Se le pasó al chat de Operaciones la propuesta de usar el mismo formato (y la impresión de 80 mm)
  en su orden para el cliente; si lo hace, revisar aquí que los dos recibos queden iguales.

## Ventas — Flexipago: pasar un producto a un Flexipago nuevo (20 nov 2026; probado en `staging`, publicado en `main` el 20 nov 2026)

Caso real: una clienta con varios anillos en un Flexipago decide pagar solo unos y dejar otro en un
Flexipago nuevo. Botón "↪️ Pasar un producto a un Flexipago nuevo" en la tarjeta del Flexipago
(abierto, no vencido sin reabrir, un solo renglón Flexipago y 2+ productos con valor; permiso
`ventas.abono.registrar`). Ventana `FlexiPasarProducto`: se elige el producto, muestra cómo quedan
los dos y se confirma escribiendo PASAR.
- **Base:** `sql/ventas_flexipago_pasar_producto.sql` → columna `ventas.flexipago_separaciones`
  (constancia: fecha, valor, código, quién, venta nueva, traslado) y función
  `flexipago_pasar_producto` que hace TODO en una transacción (si falla, no cambia nada).
- **Qué hace:** el original baja renglón, `total`, `valor_bruto` y `valor_original` en el valor del
  producto. Se crea el nuevo (mismo cliente, tienda y asesor; observación "Producto pasado desde…").
  Si lo abonado < lo que queda: el original sigue abierto. Si lo abonado ≥ lo que queda: el
  original se cierra ese día con un abono `medio_pago='traslado'` de −sobrante y el nuevo recibe
  uno de +sobrante (su plazo de 60 días arranca ese día; sin traslado, con su primer abono).
- **Regla de cálculo (no tocar sin revisar):** `flexiValorEnFecha` — para fechas ANTERIORES a una
  separación, el Flexipago vale lo de antes. `flexiIdxCierre` decide el abono que lo completa; sin
  separaciones es exactamente la regla de siempre (probado con 5.000 Flexipagos al azar: idéntico).
  Lo usan `calcularCierresFlexipago` (Métricas, metas, Consultas), Caja (`resumenDia`) y la Lista
  (fila de la venta y grupos de abonos). Los días pasados no cambian.
- **Traslado = no es plata nueva:** Caja no lo suma al ingreso (cuando el cierre es por traslado, la
  venta sale como "Flexipago redimido" y se reparte por los medios de sus abonos); efectivo no lo
  ve (no es efectivo); Métricas ("con servicios") y Consultas no lo cuentan como ingreso.
  Ejemplo probado: 4 × $300.000 con $1.000.000 abonados → original $900.000 cerrado ese día (Caja:
  ventas $900.000, ingreso $0) y nuevo $300.000 con $100.000 trasladados; al completarlo con
  $200.000: ventas $300.000, ingreso $200.000.
- Un abono de traslado no se puede corregir, y un Flexipago con separación o traslado no se puede
  eliminar desde la app (el otro quedaría descuadrado).
- **Para publicar en la REAL:** correr `sql/ventas_flexipago_pasar_producto.sql` antes de subir a `main`.
- **21 nov 2026 — fecha de la separación (publicado en `main` el 21 nov, commit bbabac6):** quien tiene `ventas.fecha_libre` puede poner en la
  ventana la fecha en que de verdad pasó (entre el día de la venta y hoy). Motivo: en la real se
  separó el caso Matteos con fecha de hoy y luego se abonó con fecha atrás (11 nov); como el abono
  quedó "antes" de la separación, Caja y Métricas no daban el Flexipago por completado. Se arregló
  con SQL (separación y Flexipago nuevo al 11 nov; recolección del 13 nov a $1.249.000, lo que de
  verdad se recogió). Orden correcto: primero separar con la fecha real, después el abono.

## Ventas — cuentas de tienda ven todas las tiendas (20 nov 2026; probado en `staging`, publicado en `main` el 20 nov 2026)

- **Lista de ventas:** la cuenta de tienda ya no está amarrada a su tienda: arranca con su tienda
  marcada en el filtro y puede ver cualquier otra o todas (filtro Tienda y columna Tienda visibles).
  En una venta de OTRA tienda todo queda en solo ver: en `VentaCard` las acciones preguntan con
  `puedeAqui` (= `puede` y que la venta sea de su tienda); el WhatsApp del Flexipago también.
- **Caja:** sigue solo con su tienda (decisión de Santiago).
- **Métricas:** la cuenta de tienda ve la tabla "Ventas por asesor" (la misma de "Todas las
  tiendas": venta, meta, IDC, MDA) también en la vista de cada tienda, con lo de la tienda elegida
  arriba y solo los asesores que vendieron algo ahí en el mes (`tablaVentasAsesor`). No muestra el
  Top. Para Master y demás roles sigue sin aparecer en la vista de una tienda (pedido anterior).

## Ventas — Lista de ventas: buscador y filtros nuevos (21 nov 2026; probado en `staging`, publicado en `main` el 21 nov 2026)

Pedido de Santiago: el menú anterior (periodos, Tipo, Medio de pago, "Más", cifras de resumen) no
servía para la operación. Ahora (`VentasListaScreen`):
- Buscador (igual). Fecha: "Todas las fechas" de entrada; un día (Hoy, Ayer o calendario) o rango.
  Tienda y Asesor (varias). Un solo botón "Flexipagos": solo Flexipagos, un renglón por cada uno
  con su estado de HOY y cuánto debe (sin los renglones de abonos por día).
- Sin filtros de fecha de entrada: todo, de lo más nuevo a lo más viejo (por día, con "Ver más").
- Cuenta de tienda: arranca con su tienda marcada (decisión de Santiago, para no confundir); para
  ver otra la elige. "Quitar filtros" vuelve a como arranca.
- Tarjeta del cliente: si lo escrito (3+ letras o 4+ números de cédula) es de un cliente, arriba sale
  su ficha (nombre, cédula, teléfono) con sus Flexipagos, estado y saldo. Solo los Flexipagos
  guardan datos del cliente. Respeta Tienda y Asesor, no la fecha.
- Tabla (`TablaVentas`, también en Ventas de hoy): ninguna celda se sale de su columna; la píldora
  de tipo se corta con "…" (texto completo al pasar el mouse). Con "Flexipagos" la píldora dice el
  estado y lo que debe sale debajo del total.
- Se quitaron: cifras de resumen, burbuja de meta, filtros Tipo / Medio de pago / Más y la hoja de
  filtros del celular (en el celular salen las mismas fichas; la listita se acomoda si no cabe).

## Ventas — Métricas › Consultas como tabla dinámica (21 nov 2026; probado en `staging`, publicado en `main` el 21 nov 2026)

Pedido de Santiago y Felipe: la frase se quedaba corta (no se podía, p. ej., medios de pago por
tienda y por día, ni cumplimiento de un asesor del 1 al 16 contra otro periodo). `ConsultasVentas`
ahora es una tabla dinámica sencilla:
- **Filas** (uno o varios campos, uno dentro del otro, con subtotales y ▸/▾ para plegar),
  **Columnas** (un campo), **Valores** (uno o varios: Ventas sin servicios, Ingreso total,
  Servicios, N.º de ventas, Ticket promedio, Descuentos, Meta, Cumplimiento %) y **Filtros**
  (Tienda, Asesor, Tipo, Medio de pago, Día de la semana). Campos: los de `CONS_GRUPOS`.
- Periodo (atajos o fechas) y **Comparar con**: nada, periodo anterior, mes pasado, año pasado u
  **otro periodo** (fechas). Al comparar, cada valor trae lo del otro periodo y la diferencia
  (cumplimiento en puntos).
- **Consultas comunes** (`CONS_COMUNES`) en un menú: arman todo solas. Las guardadas (por equipo,
  localStorage) salen en el mismo menú; las viejas se convierten con `consCfgDesdeViejo`.
- **Tabla primero** (Felipe); gráficos a un toque con el 1.er campo de Filas, las Columnas y el
  1.er Valor; el equipo recuerda la última vista. **Descargar a Excel** (CSV con ;).
- **Meta (decisión de Santiago, opción c):** metas DIARIAS de cada tienda. Tienda: meta del mes
  repartida según sus metas por día (si no hay, por igual). Asesor: su meta del mes por tienda
  (días/30 × meta personal, igual que Métricas) repartida con esa misma curva. Mes completo = meta
  de Métricas. Cumplimiento = ventas sin servicios ÷ meta. Solo con Tienda, Asesor, Día, Semana,
  Mes o Día de la semana (no Hora, Tipo ni Medio de pago). Con Asesor en filas/columnas/filtro se usa
  la meta personal; si no, la de tienda.
- Se quitaron la frase, los atajos sueltos y los 4 recuadros de cifras.
- **Ajustes (21 nov, noche):** menú por temas (`CONS_COMUNES` con `grupo`: Metas y cumplimiento,
  Ventas, Días y horas, Caja y medios de pago, Servicios y Flexipagos). Botones "Quitar filtros"
  (caja Filtros) y "Empezar de cero". **"Las que más usas"** (por equipo, `ozen-consultas-uso` en
  localStorage): una consulta cuenta si queda 20 s en pantalla, máximo una vez al día; sube al menú
  al usarse en 3 días distintos de los últimos 30 (máx. 5); lo que no se usa en 60 días se borra.
- **Diseño (21 nov):** cada caja con su color (`CONS_ZONAS`: Filas azul, Columnas Sombra, Valores
  verde, Filtros ámbar), ícono y fichas teñidas con ícono por campo/valor; menú "Consultas listas"
  destacado; Periodo y Comparar en dos franjas. Selector de gráfico: Tabla de primera y solo los
  gráficos que aplican (los demás no se muestran).
- **Excel con la marca (21 nov):** "Descargar Excel" ya no baja un CSV: arma un .xlsx de verdad sin
  librerías (`ozenExcel` + `ozenZipSinComprimir`, antes de `CONS_VALORES`). Título OZEN, datos de la
  consulta (filas, columnas, valores, periodo, comparación, filtros, fecha de generación),
  encabezado Sombra con letra blanca, subtotales en crema, total resaltado, números reales (pesos,
  %, puntos), sin cuadrícula, encabezado y columnas de nombres fijos. Se puede reusar para otros
  Excel de la app.

## Ventas — navegación nueva (22 nov 2026; probado en `staging`, publicado en `main` el 22 nov 2026)

Pedido de Santiago: el módulo más intuitivo.
- **Barra:** Métricas · ( + ) · Lista de ventas (`ADMIN_TABS_VENTAS`; "mas" no es pantalla). En
  computador el + es un botón redondo entre las pestañas; en celular, redondo grande y levantado en
  la barra de abajo. Todos entran por Métricas (también las cuentas de tienda; `login`).
- **Registrar venta = ventana** encima de todo (`modalRegistrar` en `App`, con
  `VentasRegistrarScreen enVentana`): sin título grande, sin burbuja y sin "Ventas de hoy". Arriba,
  selector de tienda (cuentas que no son de tienda) y ✕. Al guardar NO se cierra (para no cortar la
  celebración y seguir con la siguiente venta). Una vez abierta queda montada (escondida al cerrar):
  lo escrito no se pierde. "Cobrar" una orden de Operaciones abre esta ventana sin cambiar de módulo.
- **Caja dentro de Métricas:** `SelectorVistaMetricas` (Resumen · Consultas · Caja) arriba de las tres;
  Caja sigue siendo la pestaña "caja" (la barra ilumina Métricas). Quien tiene Caja sin Métricas la
  conserva como pestaña.
- **"Hoy" en Métricas** (`HoyVentas`, reemplaza la burbuja): tarjeta por tienda (la de la cuenta de
  tienda o la elegida, primera y más grande) con vendido vs meta del día, %, falta/pasó, N.º de ventas
  y ticket, abonos de Flexipago de hoy (sin traslados) y las últimas 3 ventas, con "Ver todas las de
  hoy" → Lista con esa tienda y Fecha: hoy (`listaPedido`).
- **Sin tienda elegida:** en vez de pantalla vacía, `ElegirTiendaTarjetas` (las tiendas como tarjetas
  con lo vendido hoy). La última tienda elegida se recuerda en el equipo (`ozen-tienda-elegida`).
- **Ajustes del 22 nov (tarde):**
  - Barra de arriba y pestañas **centradas** (en TODOS los módulos: `BarraSuperior` y `BarraPestanas`
    en rejilla de 3 columnas). Con más pestañas (cuenta de tienda), `centrarMas` deja el + en el centro
    y reparte lo demás a los lados: Turnos · Métricas · + · Lista · Operaciones.
  - La ventana de Registrar sale **del +** como una nube (colita que lo señala; en celular sube desde el
    + de abajo). "Ventas de hoy" volvió dentro de la ventana. Selector de tienda centrado en la ventana.
  - Caja: el selector de tienda pasó de la barra de arriba al centro de la página, debajo de
    Resumen · Consultas · Caja (`propsBarra.mostrarTienda` en false; la franja de color sigue).
  - "Hoy" por tarjetas se cambió por **`CarreraDelDia`**: un solo cuadro con las tiendas como carrera
    (ordenadas por % de la meta del día, medallas), fecha cambiable (‹ fecha › y "Hoy") para ver días
    pasados, total de todas y "Ver ›" a la Lista con esa tienda y ese día. La tienda de la cuenta (o la
    elegida en Métricas) va resaltada.
  - **Carrera compacta (22 nov):** franja delgada (una línea fina por tienda, barra de 6 px, día
    pequeño "‹ Hoy ›" que abre calendario, total a la derecha). El detalle (ventas, ticket, abonos)
    sale al pasar el mouse. Título en pantalla: "Meta de hoy" ("Meta del día" al ver otro día); en el
    código sigue llamándose `CarreraDelDia`.
  - **Cuentas de tienda en computador:** pestañas en una barra flotante abajo y centrada
    (`DockTienda`), + en el medio; "Nadie en turno" pasa a la barra de arriba (`extraDerecha`). La
    ventana de Registrar sube desde el + cuando el + está abajo (`haciaArriba`).
  - **Ajustes (22 nov, tarde 2):** el + del celular ya no queda tapado por el contenido (barra de
    abajo con zIndex); tarjetas para elegir tienda centradas; recuadros de Métricas centrados cuando
    caben (`justifyContent:"safe center"`); colita de la nube en curva (SVG); **campana de avisos**
    (Flexipagos y órdenes de Operaciones) pasó de Registrar a la barra de arriba, junto al perfil
    (`CampanaVentas`; cuenta de tienda: solo la suya; demás: todas las tiendas, con el nombre).
  - **Aplicar Notacrédito, venta normal (22 nov, caso factura 3321 de Jardín Plaza):** lo ya
    registrado queda bloqueado (valor, medios, fecha; solo se cambia el tipo) y lo que el cliente paga
    de más va en "Excedente que paga hoy el cliente" (`ncExc`): renglón aparte producto,
    `es_original:false`, `fecha_item` = hoy (o la fecha real si master/admin finanzas), que entra a
    Caja y Métricas de ese día. El N.º de Siigo nuevo SIEMPRE queda en `ventas_ajustes`, vinculado
    a la factura original (sin excedente → `es_cambio_producto`). Antes había que subir el valor del
    renglón además de agregar el medio; si no, la plata quedaba en el día de la venta y el N.º se
    perdía. Lista de ventas: el registro de la factura muestra "3321 · 3351" y el de la Notacrédito
    "3351 · 3321"; el registro del día de la venta ya no muestra los medios del excedente.
  - **Reto Diciembre (11 dic):** tarjeta en Métricas (solo dic 2026, `RETOS_MES`): Reto #1 = 100 % de la
    meta personal con ventas hasta el 24 dic ($300.000); Reto #2 = 150 % hasta el 31 dic ($500.000);
    se pueden ganar los dos. Mismo cálculo que el cumplimiento (ventas sin servicios, Flexipago al
    completarse, Notacrédito en su fecha). Sin el Equipo admin. Con tienda elegida, solo asesores con
    días en esa tienda. Estado por reto: ✓ premio / Faltan $X / No alcanzó (cuando pasa la fecha).
  - **Campaña de Navidad (6 dic 2026 – 15 ene 2027):** dos promociones nuevas en `PROMOCIONES`:
    🎄 Dije de navidad (total a pagar desde $299.000) y 🎁 Bono navideño (desde $349.000; el bono es
    para la siguiente compra, al usarlo se registra como descuento). Solo ventas normales. Una venta
    puede llevar varias: `ventas.promocion` guarda los id separados por coma (`promosDeVenta`,
    `promoAlcanza` con `minimo`). En Registrar el botón se habilita solo si el total alcanza; en la
    venta se marca/quita cada una; Lista y Consultas (filtro Promoción) las leen todas. Sin SQL nuevo.
  - **Historial de ventas de los Excel en Consultas (27 nov):** tabla aparte `ventas_historico`
    (sql/ventas_historico.sql + 4 partes de datos, que NO van a git) con las ventas de jul 2021 a
    jul 2026 de los 4 Excel, agrupadas por día/tienda/asesor/tipo/medio con `n` = N.º de ventas.
    Solo la usa Consultas (`cargarHistorico`, una vez por sesión, no está en FUENTES): hasta el
    31 jul 2026 manda el Excel y desde el 1 ago 2026 la página (`HISTORICO_CORTE`). No toca ventas,
    Caja, Lista ni Flexipagos. Nombres unidos con el archivo de Santiago (51 personas; las 3
    Alejandras separadas por tienda y fecha; ventas de "Edwin y David" repartidas por facturas
    completas, marcadas `compartida`). "BN SEP" = Flexipago completado; abonos de separado = abonos
    de Flexipago; F01/F02 = fotograbado; NC y BONO = el cliente pagó con bono → solo Descuentos.
    Medios desde nov 2024; antes "Sin dato (Excel)". Faltan del Excel: Jardín Plaza abr 2023, jun y
    jul 2024 (pendientes por si aparecen). Proceso en Python, fuera del repo.
    Métricas: al elegir un mes anterior a agosto 2026 se ve `MetricasMesHistorico` (ventas, ingreso,
    N.º, ticket con % vs el mismo mes del año anterior; por tienda y por asesor; sin metas, Caja ni
    Flexipagos). Llanogrande ya no está en la página: `TIENDAS_SOLO_HISTORICO` / `tiendaHist` la
    muestran en Consultas y en esos meses de Métricas (botón "(solo Excel)").
    Consultas · Periodo (27 nov): menú agrupado (Días y semanas · Meses · Años · Otro) con "Últimos 12
    meses", "Un mes…" (mes + año), "Año pasado", "Un año…" y "Todo el historial" (desde
    `CONS_INICIO_HISTORIAL` = jul 2021). Comparar "Periodo anterior" con "Un mes…" toma el mes completo anterior.
  - **#producto en ventas normales y Black Weekend (26 nov):** en Registrar venta, el renglón
    "Venta" (producto) se llena igual que el Flexipago: un #producto (texto libre desde el 18 dic; antes 6 dígitos) y su valor por
    pieza, "+ Agregar otro producto"; el valor del renglón es la suma (se guarda en
    `ventas_items.codigos_producto`, el mismo campo del Flexipago). El descuento sigue igual.
    Corregir factura / Notacrédito Siigo conservan los códigos al reescribir renglones. Promociones:
    `PROMOCIONES` (hoy Black Weekend 27-30 nov 2026) + columna `ventas.promocion`
    (sql/ventas_promocion.sql). Botón para marcar en el recibo (solo ventas normales, solo si la fecha
    está en la promoción); en la tarjeta de la venta "Marcar/Quitar" con permisos de Corregir
    factura; en la Lista etiqueta + filtro + búsqueda por #producto; en Consultas el campo
    "Promoción" y las medidas "Piezas vendidas" y "Piezas por venta" (solo cuenta ventas que tienen
    #producto). Marcar la promoción no cambia ningún número.
  - **Lista conectada con Métricas y barra de arriba sin montarse (24 nov):** Lista de ventas lleva
    arriba el selector Lista · Consultas · Caja (`conSelectorLista`; Consultas y Caja llevan a
    Métricas, según permisos). En computador, `BarraSuperior` usa columnas
    `minmax(max-content, 1fr)` para que los lados nunca se monten sobre los módulos; si la ventana es
    angosta, los módulos van con nombre corto y más juntos (`apretado`, <1360 px con "en turno"),
    sin íconos (<1060 px), y "en turno / en almuerzo" queda solo con el número (`compacto`).
  - **N.º de Siigo de una Notacrédito nunca repetido (22 nov, regla de Santiago):** en Aplicar
    Notacrédito, Notacrédito Siigo y Cambio de producto, el N.º nuevo no puede ser igual al de la
    factura original ni al de otra Notacrédito de esa factura (`avisoNumeroSiigoRepetido`, compara
    sin espacios ni mayúsculas; al reeditar una Notacrédito, su propio número sí vale).
  - **Consultas: plata que entró vs. venta del Flexipago (22 nov):** tres medidas nuevas en
    Consultas, sin tocar las demás (ni Métricas, Caja o Lista): **Dinero recibido** (igual a Ingreso
    total, salvo que los abonos de Flexipagos ya cerrados cuentan en el día de cada abono y no el
    valor completo en el cierre), **Abonos Flexipago (antes de terminar)** y **Abono final
    Flexipago** (el abono que lo terminó de pagar, y los posteriores). Traslados no cuentan. Siempre:
    antes + final = todo lo abonado. `calcularCierresFlexipago` ahora también devuelve
    `abonoCierreId`. Consulta común nueva: "Dinero recibido por tienda, día a día". Verificado con
    6.000 ventas simuladas: las medidas de siempre dan idéntico.
  - **Pestañas abajo para todos (22 nov, decisión de Santiago):** en celular y en computador,
    arriba van los módulos, la campana y el perfil; abajo, las pestañas del módulo con el + en el
    medio. En computador todos usan la barra flotante de abajo (`DockPestanas`, antes `DockTienda`,
    que era solo de las cuentas de tienda); se quitó `BarraPestanas` (pestañas arriba). Si un área
    tiene una sola pestaña y no tiene +, no sale la barra. "Nadie en turno" va arriba en Ventas. Las
    pantallas dejan 120 px libres abajo para que la barra no tape lo último. Ningún módulo debe
    volver a poner pestañas arriba.
  - **Una sola campana para todo (22 nov, decisión de Santiago):** ya no hay campana de Ventas y
    campana de Operaciones por separado (se quitó `OperCampana`). `CampanaGeneral` va en la barra de
    arriba, junto al perfil, en **todas** las áreas, y junta lo que la persona puede ver: Flexipagos
    por recordar (si tiene `ventas.lista.ver`), órdenes de clientes y solicitudes internas atrasadas
    (si tiene `operaciones.ver`; internas no para cuentas de tienda). Cada aviso lleva a su sitio
    (Lista de ventas u Operaciones). Datos: si Operaciones no está cargada, consulta liviana de lo
    abierto (externas e internas, solo columnas de la campana) cada 5 min como máximo.

## Asistencia — navegación nueva (22 nov 2026; en `staging`, falta que Santiago lo pruebe)

Pedido de Santiago: la misma navegación de Ventas.
- **Barra (admins):** Turnos · ( + ) · Registros (`ADMIN_TABS_ASISTENCIA`, ordenadas con `centrarMas`).
  El + tiene id `"marcar"` (el de Ventas sigue siendo `"mas"`; `esBotonMas` reconoce los dos).
  Desaparecen las pestañas Panel, Marcar Asistencia e Informes.
- **Asesores:** Turnos · ( + ) · Mi Historial (`ADVISOR_TABS`). Entran por Turnos.
- **Cuentas de tienda:** sin cambios (no entran a Asistencia; su Turnos sigue siendo solo la malla).
- **Turnos** abre por defecto (`inicioAsistencia`) y arriba lleva el selector Malla · Informes ·
  Mi Historial (`VISTAS_TURNOS_ASISTENCIA`, `SelectorVistas`, `conSelectorTurnos`). Cada opción sale
  solo con su permiso (turnos.ver, asistencia.informes, asistencia.historial). Las vistas son
  pestañas "escondidas" (`reports`, `mi_historial`); la barra ilumina Turnos.
- **+ = ventana en burbuja** para marcar (`modalMarcar` con `CheckInScreen enVentana`). La nube es
  ahora un componente compartido, `VentanaNube`, que también usa Registrar venta (mismo dibujo y
  animación). La de Marcar se desmonta al cerrarse (apaga la cámara); la cámara y los avisos de
  CheckIn se pintan encima de todo (portal) cuando va en la burbuja. Sale si tiene asistencia.marcar.
- **Ajuste (22 nov, tarde):** se quitó la vista Resumen (y el Panel). En la Malla el orden es: Hoy en
  las tiendas (ayer · hoy · mañana, ahora SIEMPRE visible: si no hay turnos publicados esos días lo
  dice) · Turnos y horarios · **Asistencia de hoy** (`AsistenciaHoyCuadro`, solo con
  asistencia.panel) · Malla · Alertas. El cuadro tiene Faltan · Llegaron tarde · En turno · Aún no
  llegan (`resumenAsistenciaDia`). Tarde = mismo cálculo de Registros (`calcPuntualidad` contra el
  turno publicado del día). Falta = turno publicado hoy con tienda, nada marcado hoy y ya pasó su
  hora de entrada (`entrada_custom` o horario vigente); antes de esa hora sale en "Aún no llegan";
  sin horario definido nunca es falta. Solo lee; no cambia cómo se evalúa ninguna jornada.
- **Informes rediseñados (22 nov, en `staging`):** `ReportsScreen` nuevo, por MES CALENDARIO (la
  nómina de OZEN es mensual y se paga el 1.º). Dos vistas:
  - **Nómina del mes** (`novedadesNominaMes`): por persona — días trabajados/programados, ausencias,
    llegadas tarde (n.º y minutos; las que tienen excusa no cuentan), almuerzos de más de 60+5 min,
    salidas antes y tiempo después de su salida (±5 min contra la salida esperada), horas después de
    las 7 p. m., domingos/festivos (`festivosColombia`), horas trabajadas, N/R y días sin salida.
    **Reincidente = 3 o más tardes sin excusa en el mes** (decisión de Santiago, `REINCIDENCIA_TARDES`).
    Exporta a Excel (CSV) con resumen y detalle. Son conteos para revisar; la liquidación la decide GH.
  - **Tiendas** (`coberturaTiendasMes`): por tienda y día — hora en que debía abrir (primera entrada
    esperada) vs. primera entrada real, días sin apertura marcada, tiempo sin nadie y con 1 sola
    persona entre apertura y cierre esperados, faltas.
- **Excusa de llegada tarde (con aprobación):** columnas `registros.excusa_tarde` (motivo) y
  `registros.excusa_estado` ('aprobada' | 'no_aprobada') — `sql/registros_excusa_tarde.sql`, correr en
  staging y en producción. En Registros, botón "Excusar" junto al "Tarde": se escribe el motivo y se
  elige ✓ Aprobar / ✕ No aprobar (o Quitar excusa); solo con `asistencia.registros.corregir`.
  **Solo la excusa APROBADA hace que la tardanza no cuente** (`excusaAprobada`) en Informes,
  reincidencia y "Asistencia de hoy"; una no aprobada sigue contando como tarde sin excusa válida
  (decisión de Santiago, 22 nov 2026).

## La Junta — navegación nueva (22 nov 2026; en `staging`, falta que Santiago lo pruebe)

Pedido de Santiago: la misma navegación de Ventas y Asistencia.
- **Barra:** Seguimiento · ( + ) · Perfiles y áreas · Rol de Monitor (`ADMIN_TABS_JUNTA`, en ese
  orden a propósito; NO pasa por `centrarMas`, que movería Rol de Monitor a la izquierda). El + tiene
  id `"junta_mas"` (`esBotonMas` reconoce mas, marcar y junta_mas). Salen las pestañas Indicadores y
  Acuerdos y decisiones (si alguien llega a esos ids, se muestra Seguimiento y la barra ilumina Seguimiento).
- **Permisos:** todas las pestañas siguen pidiendo `junta.ver`. El + sale solo a quien puede crear
  tareas (`junta.tareas.gestionar` "si es Monitor", `juntaPuedeCrearTarea`) o acuerdos
  (`junta.acuerdos.crear`) — `tabsJunta`. `tabsPara` y `BottomNav` reciben ahora `juntaLideres`.
- **+ = ventana en burbuja** (`VentanaNube`, `modalJuntaNueva` en `App`): arriba el selector
  Tarea · Acuerdo (solo las opciones que la persona puede crear; con una sola, sale su título). Usa los
  formularios de siempre, sacados tal cual: `JuntaNuevaTareaForm` y `JuntaNuevoAcuerdoForm`. Al
  guardar se cierra. Se desmonta al cerrar.
- **Seguimiento = pantalla principal:** título "Seguimiento", Monitor actual y un solo selector
  ‹ mes › (desde agosto 2026 hasta el mes calendario en curso) para indicadores y lista.
  - Arriba `JuntaIndicadoresCompacto`: franja Sesiones · Cumplimiento · A tiempo + % de cada líder
    (siempre visibles). "Ver detalle" despliega `JuntaIndicadoresTab embebido` (rankings, botón
    "Congelar este mes ahora" e historial; clic en un mes del historial lo elige arriba). Mismos
    cálculos: foto fija si el mes está congelado; si no, `statsDelMes`/`statsPorLiderDelMes`.
  - Abajo el selector Tareas · Acuerdos. Tareas: lista seguida, sin encabezados por semana; se quitó
    el filtro Semana 1-4 (solo cambiaba lo visible, nunca los indicadores). Siguen los filtros
    Activas/Todas/Cumplidas/Vencidas, por líder y el orden (más vieja primero o por líder). "Activas"
    sigue mirando todas las tareas vivas, sin importar el mes. Acuerdos: todos, del más reciente al
    más viejo (`JuntaAcuerdosLista`), no se acotan al mes.
  - El botón "Nueva tarea" del encabezado se quitó (lo reemplaza el +).
- **Rol de Monitor dentro de Perfiles y áreas (22 nov 2026):** ya no es pestaña; la barra queda
  Seguimiento · + · Perfiles y áreas. Es la tercera opción junto a "Por líder" y "Por área"
  (`JuntaEquipoTab`, props `monitor`, `verMonitor`, `vistaInicial`) y muestra `JuntaGuionTab` tal cual.
  Mismo permiso de antes (`junta.ver`). Si algo llega con el id viejo `guion`, abre Perfiles y áreas
  con Rol de Monitor elegido.

## La Junta — reabrir tareas activas (22 nov 2026; en `staging`, falta probar)

Pedido de Santiago: poder reabrir una tarea que todavía no está vencida, a una fecha más lejana.
- Solo tareas **activas** (ni vencidas ni cumplidas — "las cumplidas ya se cumplieron"); solo quien
  gestiona tareas (Monitor de turno / master). Botón "Reabrir a una nueva fecha" (gris) en la tarea.
- La nueva fecha tiene que caer en una **semana posterior** al plazo actual (mínimo `fecha_estimada`
  + 7; las semanas van de martes a lunes, así que el lunes siguiente al plazo seguiría siendo la
  misma semana). Pide confirmación.
- Queda en el historial `reaperturas` con `anticipada: true`. **Regla nueva:** una reapertura
  anticipada hace que la tarea, aunque luego se cumpla, cuente **cumplida pero NO a tiempo**
  (`tuvoReaperturaTardia`). Las reaperturas viejas no tienen la marca: no cambian. Meses congelados
  no cambian.
- La misma regla vive en 3 sitios que deben ir iguales: `src/App.jsx`, `scripts/congelar-mes-junta.js`
  y la función `congelar_mes_junta()` de Supabase (`sql/junta_reapertura_anticipada.sql` — correr en
  staging y en producción ANTES de subir el código a main).
- Si la nueva fecha cae en el mes siguiente, la tarea deja de contar en este mes y cuenta en el mes
  en que se cierre (igual que al reabrir una vencida).

- **Progreso de la Escuela OZEN (25 nov 2026)**: la pestaña Progreso ahora tiene 4 vistas —
  Resumen (cursos, "necesitan atención": 3+ intentos sin aprobar, 7 días inactivo o sin empezar;
  actividad reciente), Por curso (persona × lección con mejor puntaje e intentos, filtros por
  tienda/estado y descarga CSV), Por persona (avance e historial de quizzes con cada respuesta) y
  Preguntas (las más falladas y el error más común). La tienda de cada persona sale de los turnos
  (donde más turnos tuvo en 60 días). Sin tablas nuevas.

## La Junta — check doble y "a tiempo" con autorreporte (1 dic 2026; en `staging`, falta probar)

Problema (Santiago): si el Monitor no hace la reunión, las tareas de todos se vencen por culpa suya;
pero si "Marcar como realizada" cuenta a tiempo, ¿para qué se vencen?
- **Regla nueva** (`cerradaTardeSinAutorreporte`, dentro de `cumplidaATiempo`): una tarea marcada
  cumplida DESPUÉS del domingo de su plazo cuenta a tiempo SOLO si su responsable la autorreportó
  antes de ese domingo (`autorreportado_en`); si no, cumplida pero NO a tiempo. "Cumplimiento" no
  cambia; solo "A tiempo". La falla del Monitor se ve en "Sesiones hechas". Misma regla en
  `scripts/congelar-mes-junta.js` y en `congelar_mes_junta()` (`sql/junta_a_tiempo_autorreporte.sql`,
  incluye también la regla del 22 nov; correr en staging y producción antes de subir a main).
- **Check estilo WhatsApp** (`CheckWhatsApp`, decisión de Santiago; se probó y descartó un cuadro
  partido en diagonal): un solo cuadro. Vacío = pendiente · ✓ azul = "ya la hice" (autorreporte) ·
  ✓✓ verde = check final del Monitor (el que cuenta) · ✕ ámbar = vencida. El ✓ lo pone/quita quien
  tenga `junta.tareas.autorreportar` (responsable "si es su tarea"; master si se lo dan en el tablero
  de Permisos — de código no lo tiene), aunque sea el Monitor. Quien puede las dos cosas ve un menú
  para elegir. Leyenda debajo de los filtros.
- **"Marcar como realizada"** avisa cómo va a contar; si hubo autorreporte a tiempo dice quién y cuándo
  y pide confirmar solo si se verificó en la reunión que sí se hizo (si no, "Reabrir a una nueva fecha").
- Riesgo de autorreporte falso (alguien marca ✓ sin haberla hecho y la termina antes de la siguiente
  reunión): se habló de pedir prueba al autorreportar y de que el Monitor eligiera "a tiempo / tarde";
  Santiago decidió CONFIAR (1 dic 2026) — no se construyó.

## Pendiente / roadmap operativo (registro de asistencia)

- Reportes / exportar a Excel.
- Notificaciones de inasistencia (WhatsApp o correo).
- ~~Gestión de más de un admin desde la propia app~~ — resuelto: rol `master` +
  pestaña "Usuarios" (ver "Séptima ronda" arriba).
- ~~Perfil de solo consulta~~ — resuelto: rol `visualizador` (ver "Octava ronda"
  arriba).
- ~~Reforzar bloqueo de guardar/autocompletar contraseña en el login~~ — reforzado
  (ver "Octava ronda" arriba). Pendiente que Santiago lo pruebe en práctica para
  confirmar que ya no se guarda ni autocompleta.
- La idea de convertir esto en un producto para vender a otras empresas quedó
  mencionada pero no decidida — no es prioridad mientras la operación de Ozen no
  esté 100% estable.

## Cosas que Santiago necesita que Claude tenga siempre presentes

- Cero conocimiento de programación, literal cero — ni un término técnico sin explicar.
  El 20 de julio de 2026 Santiago pidió explícitamente: instrucciones de a un paso a la
  vez, sin mezclar explicaciones de "por qué" con el paso a seguir, y que Claude diga
  siempre explícitamente si un paso es sobre la página de **práctica** o la **real**
  para que nunca tenga que adivinar.
- Cualquier cambio que involucre `DELETE` o pueda perder datos reales de nómina debe
  tratarse con máxima precaución — confirmar antes de sugerir cualquier `UPDATE`/`DELETE`
  directo en Supabase con datos reales de producción.
- Desde ahora, cualquier cambio de código se prueba primero en `staging` (ver sección
  de ambientes arriba) antes de pasar a `main`. No saltarse este paso.

- **Meta asesores: el DNR cuenta como día de tienda (21 dic 2026).** Antes solo el Descanso contaba; el DNR restaba como el DR. Ahora `turnoCuentaComoDiaTienda` trata Descanso y DNR (id "dnr" o nombre DNR/no remunerado) igual: se suman a la tienda donde más trabajó y no aparecen como novedad. DR, vacaciones, incapacidad y cumpleaños siguen restando. Metas ya guardadas no cambian solas: hay que darle "Traer de la malla" + Guardar.

- **Meta de hoy contaba doble las Notacrédito con excedente (arreglado 21 dic 2026).** `calcularMetaHoyTienda` y `calcularMetaMesTienda` (guirnalda Navidad) sumaban el renglón del excedente (por su fecha_item) y además el ajuste. Ahora usan `productoNetoSinExcedente` (misma regla de recorte que Métricas): la venta original cuenta en su fecha sin el excedente, y el excedente solo por el ajuste en la fecha de la Notacrédito. Métricas, Top asesores, Reto y Consultas ya estaban bien.

- **Ventas por asesor de hoy (22 dic 2026).** `vendidoDiaPorAsesor` (misma regla que Meta de hoy: producto sin excedente + Flexipagos completados ese día + Notacrédito del día). Se usa en el mensajito (title) de cada barra de la Carrera del día (lista asesor y lo vendido) y en Métricas → Ventas por asesor, que ahora tiene selector Mes · Hoy (Hoy: vendido, N.º y ticket por asesor, sin meta del día).
- **Lista de ventas: filtro "Tipo" (22 dic 2026).** Flexipagos y las promociones (Black Weekend, Dije/Bono de navidad) van en un solo desplegable en vez de botones sueltos.

- **Ventas sin N.º Siigo (22 dic 2026, en staging).** Registrar venta y el abono que completa un Flexipago ya NO exigen el N.º de Siigo. `ventaFaltaSiigo` / `ventasSinSiigo`: venta normal con renglón producto o Flexipago completo, sin numero_factura. Se marca "Falta N.º Siigo" en la tabla (Lista y Ventas de hoy); en el detalle de la venta hay campo + Guardar (permiso ventas.registrar.guardar, solo su tienda). Caja: con alguna pendiente de la tienda (de cualquier fecha) no deja cierre parcial ni definitivo y lista cuáles con botón "Poner" (abre la Lista en esa venta). Campana: grupo "Ventas sin N.º Siigo". No cambia ningún número. Solo aplica desde `SIIGO_PENDIENTE_DESDE` (2026-12-22): lo anterior sin número (un Flexipago de Jardín Plaza de jun 2026 sin factura en Siigo) queda como excepción.
