# Correcciones solicitadas durante las pruebas

Lista iniciada el 14 de octubre de 2026. Se incorporarán aquí los nuevos puntos
que comunique el usuario. Registrar un punto no implica que esté implementado
ni validado.

| ID | Corrección | Estado |
| --- | --- | --- |
| COR-016 | Enviar las carátulas desde Companion al plugin del otro PC. | Implementado en RC3.1; TLS, imágenes tardías, cambio, reconexión y compatibilidad anteriores PASS local. Validación en dos PCs actualizados pendiente. |
| COR-017 | Documentar la configuración Companion con imágenes. | README en español e inglés, HTML offline, cinco esquemas por idioma y captura real con datos de prueba; incluido en ambos paquetes. |
| COR-001 | Obtener y mostrar la portada real de la canción de Rekordbox. | Corregido timeout de búsqueda; biblioteca real devuelve portada Ready; visual OBS pendiente |
| COR-002 | Corregir el tachado (strikeout) y subrayado (underline) del texto. | Implementado; raster por capa PASS |
| COR-003 | Mostrar la imagen de perfil obtenida del canal del streamer; URL manual opcional. | Perfil Twitch visible en OBS oficial, confirmado por usuario y observado en pantalla |
| COR-004 | Al detener la música conservar solo el marco, sin texto ni portada. | Implementado; host y marco PRO en reposo PASS |
| COR-005 | Obtener y mostrar la portada real de la canción de VirtualDJ. | Portada y cambio a otra imagen comprobados visualmente en OBS oficial 32.2.2; caso sin portada pendiente |
| COR-006 | Corregir la ausencia del título de la canción al utilizar Serato. | Usuario confirma título y cambio en 4.0.10 tras activar External Control; portada pendiente |
| COR-008 | Centrar portada y texto en Vertical Vinyl, Retro y Glass; conservar el marco al ajustar opacidad Vinyl. | Implementado; aperturas medidas y capturas de OBS aislado PASS; DLL aplicada al OBS oficial |
| COR-009 | Restaurar la geometría original al seleccionar cualquier estilo. | Recorrido de todos los PRO y retorno PASS en OBS aislado; conserva apariencia |
| COR-010 | Categoría/Estilo debajo de Programa DJ/Lectura y pruebas al final. | Orden de propiedades comprobado en OBS aislado |
| COR-011 | Imagen manual mediante selector de archivo en lugar de campo vacío. | Usuario confirma que abre el selector nativo correctamente; URL opcional en Advanced |
| COR-012 | Retirar perfiles de rendimiento si sus ventajas son mínimas. | Selector retirado; fuente usa cadencia fija Balanced; valores antiguos ignorados |
| COR-013 | Simplificar posición del texto a dos sliders y portada de tamaño automático. | Horizontal/vertical con cero original; prueba de movimiento y retorno sin rerasterizar PASS |
| COR-014 | Rellenar y centrar la portada en todos los horizontales, incluidos Glassmorph, Urban, HUD y Particles. | Nueve aperturas verificadas por píxeles GPU, sin huecos interiores; recorrido OBS PASS |
| COR-015 | Eliminar la mitad transparente del disco giratorio Vinyl. | Recorte de media superficie eliminado en horizontal y vertical; portada superpuesta como ocultación natural; capturas GPU PASS |

## COR-016 — Portadas entre dos PCs

La causa verificada es que PNX1 exportaba la portada local como no disponible;
no transfería sus bytes. La espera de Rekordbox era un problema adicional: los
resultados sin portada se reintentaban cada diez segundos y ahora cada segundo,
solo mientras existe demanda de lectura.

RC3.1 negocia una extensión de imágenes dentro de la conexión TLS autenticada.
La portada se prepara en un worker (hasta 512 px y 60 KiB), se verifica por hash
y se guarda atómicamente en una caché local del receptor. Epoch y secuencia de
snapshot impiden aplicar una imagen a otra canción o a una conexión posterior.
Las rutas locales del emisor no atraviesan la red. La caché tiene un límite de
64 MiB, sin eliminación automática; al agotarlo, las nuevas imágenes no se guardan
y se mantiene la alternativa de perfil. PNG conserva el canal alfa; JPEG se usa
para imágenes opacas cuando es necesario reducir tamaño.

Validación: 45 suites previas y la nueva suite de protocolo de imágenes PASS,
incluidos receptor/emisor anteriores, hash incorrecto, dimensiones y tamaño,
imágenes obsoletas, cambio de canción, pausa, ausencia de archivo y reconexión.
No equivale todavía a comprobar las portadas con los dos PCs físicos actualizados.

## COR-006 — Título de Serato ausente

- Reportado por el usuario: al utilizar Serato no aparece el título de la canción.
- Pendiente de reproducir y comprobar detección, recepción de metadata,
  selección de deck, publicación en Track State y visualización. No se ha
  identificado todavía la causa.
- Validación necesaria: título durante reproducción, cambio de canción y
  comportamiento de pausa/stop conforme a COR-004. No asumir que artista o
  portada funcionen ni añadir fallos no reportados sin verificarlos.

## COR-005 — Portada de VirtualDJ

- Reportado por el usuario: la portada tampoco aparece al utilizar VirtualDJ.
- Pendiente de reproducir y revisar la obtención de artwork en el provider,
  su publicación en Track State y su carga/renderizado. No atribuir todavía
  una causa ni asumir que sea idéntica a la incidencia de Rekordbox.
- Validación necesaria: tema con portada, cambio de canción, portada ausente y
  fallback opcional al perfil del streamer, sin mostrar una portada del tema anterior.

## COR-004 — Layout persistente al detener la música

- Requisito del usuario: al detenerse la música, el layout debe permanecer en
  pantalla; no debe desaparecer la composición completa.
- Pendiente de revisar el comportamiento y reproducir la desaparición.
- Validación necesaria: reproducción → pausa y reproducción → stop, manteniendo
  visible el layout, y reanudación sin desapariciones inesperadas.
- El usuario no ha especificado aún si el texto y la portada deben conservar
  el último tema o cambiar durante la detención; no asumir ese comportamiento.

## COR-003 — Imagen de perfil del streamer

- Reportado por el usuario: la imagen de perfil tampoco se visualiza.
- Requisito: obtener la imagen de perfil desde el canal del streamer para usarla
  como fallback cuando no haya portada. La URL manual debe ser opcional, no un
  requisito para este funcionamiento.
- Pendiente de reproducir el fallo y revisar la integración existente. No se
  afirma todavía una causa ni que la obtención automática esté implementada.
- Falta concretar la plataforma del canal; no asumir Twitch, YouTube u otra.
- Validación necesaria: obtención desde el canal, visualización, fallback ante
  portada ausente, prioridad de la portada disponible y opción manual de URL.

## COR-002 — Tachado y subrayado

- Reportado por el usuario: activar strikeout o underline no produce el efecto
  esperado en el texto.
- Pendiente de reproducir y localizar la causa; no verificado todavía en código.
- Validación necesaria: cada efecto por separado y ambos juntos, en título y
  artista, y conservación de los ajustes al reabrir la fuente.

## COR-001 — Portada de Rekordbox

- Reportado por el usuario al probar la candidata instalada con Rekordbox.
- Hecho verificado en código: los lectores Automatic y History publican título
  y artista, sin referencia de artwork. El renderer y cargador de imágenes ya
  existen, pero falta la obtención de portada en el provider.
- Trabajo pendiente: investigar y verificar la procedencia de la portada,
  integrarla sin bloquear el render ni asociar imágenes tardías a otro tema.
- Validación necesaria: canción con portada, cambio de tema, portada ausente y
  fallback opcional al perfil del streamer. No afirmar compatibilidad real hasta
  verificarla con Rekordbox.
- La ausencia del regulador de posición del texto no se registra como fallo:
  el usuario confirmó que lo encontró en las opciones Advanced.


## COR-007 — Acceso directo del Companion

La instalación de Companion crea «OBS Playing Companion» en el escritorio.
La desinstalación retira solo el acceso directo propio intacto; conserva cambios
ajenos y restaura el anterior si había uno. 37 comprobaciones del instalador final PASS, incluido destino del acceso directo.

## Evidencia de implementación, 14 de octubre

No confundir cambios implementados con compatibilidad DJ certificada.
La cuenta Twitch conectada fue confirmada por el usuario. La validación oficial
sobre el token guardado en el perfil devolvió inicialmente HTTP 401. Tras reconectar la cuenta, obtención de perfil propio y decodificación nativa 300×300 PASS; no se almacenaron ni
mostraron credenciales. La URL HTTPS o ruta local manual sigue siendo opcional.
VirtualDJ: no se ha descifrado ni supuesto el formato de sus cachés propietarios;
la extracción actual lee imágenes embebidas del archivo de la canción identificado
sin ambigüedad en database.xml. El disco de caché está limitado a 64 MiB, sin borrar
archivos al alcanzar el límite. La lectura de portada ocurre en el worker.
Serato: la fuente forzaba antes History; su provider solo acepta Automatic.
Se normalizan modo/ruta/codificación. Esto no prueba telemetría de Serato 4.0.10.

## Verificación posterior, 14–15 de octubre

Rekordbox: la portada de «The Roller Wh0 Remix» existe en la biblioteca real.
La búsqueda tardaba 54–56 ms y excedía el presupuesto anterior de 50 ms.
Se amplió a 250 ms exclusivamente en el worker; la misma lectura nativa devuelve
Ready con referencia local. El perfil solo es fallback; no tiene prioridad sobre
una portada Ready. Falta comprobar la imagen de este tema en OBS actualizado.

VirtualDJ: la biblioteca real del usuario está también en H:/VirtualDJ/database.xml.
El lector anterior solo examinaba AppData y leía Artist en lugar de Author.
Ahora descubre ubicaciones conocidas en discos locales montados, interpreta Author
y el sufijo Remix, y exige una coincidencia única en un escaneo XML completo.
El XML malformado, DTD, duplicados ambiguos o límites excedidos no eligen portada.
La prueba con el provider Automatic real recupera «Sabotage (Sickmix Intro) (Clean)
110 — Beastie Boys», encuentra el archivo sin ambigüedad en 20 ms y extrae su JPEG
de 142116 bytes (Ready). Imagen inspeccionada: portada amarilla «90's Pop Vol.3».
Seis suites relacionadas PASS; lifecycle OBS 32.2.2, 23 originales y cierre Exit=0.

Serato: el usuario confirma recepción y cambio de título en 4.0.10 después de
activar OBS Playing en Setup → Expansion Packs → External Control.
La retirada del panel Serato Remote no demuestra la retirada del protocolo local.
Se evitan nombres Bonjour en conflicto entre lectores simultáneos y se conserva
el número de error en el diagnóstico. La portada de Serato sigue pendiente;
no se ha implementado ni certificado con esta actualización.

El 15 de octubre se aplicó al OBS oficial, con autorización y copia de seguridad,
la DLL SHA256 1161B4B0B143FBE77955A99E1EC9E7F78E1E0A0BAFC77C06DE55BA3FEE692877.
Se conservaron escenas, configuración y versiones anteriores. Es un parche de
prueba sobre RC2; aún no se ha generado ni cerrado RC3. Evidencias en
outputs/official-vdj-live-cover-probe.txt, official-vdj-regression-authorized.txt,
official-vdj-lifecycle-run.txt y official-artwork-update.json.

Comprobación visual en OBS oficial 32.2.2 el 15 de octubre: VirtualDJ Automatic,
tema ficticio desactivado, «Turn Your Lights Down Low (Redrum) — Bob Marley &
Lauryn Hill» muestra en la fuente PRO Vertical Urban la portada blanca DJPool,
igual que en el deck de VirtualDJ. El perfil del streamer deja de ocupar la
portada cuando llega la imagen real. Cambio entre dos portadas distintas todavía
pendiente de observación en ese momento; esta evidencia no certifica todos los temas/versiones.

Verificación posterior del cambio solicitado: el usuario cargó «Bohemian Rhapsody
(Dj Mhark Redrum) (Clean) — The Braids». OBS oficial muestra la portada azul con
las dos integrantes y el texto «Bohemian Rhapsody», igual que el deck B de
VirtualDJ. La imagen blanca DJPool del tema anterior fue sustituida. Cambio de
título, artista e imagen comprobado visualmente; no se midió latencia ni se
observó toda la transición intermedia. Caso sin portada todavía pendiente.

## Geometría y panel, 15 de octubre

Vinyl, Retro y Glass utilizan el centro y límites de las aberturas medidos en
sus assets preservados. Una portada más pequeña se centra en ambos ejes.
Todas las portadas PRO rellenan su caja manteniendo proporciones y con recorte
centrado; pruebas con imágenes cuadradas, horizontales y verticales PASS.
El fondo de Vinyl se separa antes de aplicar el mismo recorte/rotación que el
marco. Detalles dorados permanecen en la capa fija; el fondo no cubre la portada.

Al cambiar de estilo en el selector se restablecen sus medidas originales:
lienzo, portada, márgenes, separación y cajas de texto. Tipografía, colores y
animación se conservan. No se recuperan los ajustes geométricos de un estilo
abandonado, según la petición explícita posterior del usuario. Abrir propiedades
sin cambiar estilo conserva la geometría actual; cargar un preset guardado
sigue aplicando su apariencia guardada.

Programa DJ, Lectura, Categoría y Estilo son los primeros cuatro controles.
Tema ficticio, pruebas anterior/siguiente y portada de prueba quedan al final.
Seleccionar imagen manual abre QFileDialog nativo; cancelar no modifica ajustes.
URL HTTPS opcional se introduce mediante diálogo en Advanced; quitar la imagen
manual permite volver al perfil automático sin borrar el archivo seleccionado.

El informe de fase 24 no demuestra ahorro causal de CPU/GPU entre perfiles en
el equipo medido. El usuario solicita retirarlos: la fuente fija perfil interno
Balanced y omite el selector, manteniendo lectura de ajustes antiguos.
No se altera la API de cadencia utilizada por los bancos ni el motor compartido.

Validación: banco completo anterior 191 comprobaciones y 95 capturas; banco
focalizado final 133 comprobaciones, 21 capturas, 23 originales, Exit=0. Dos
suites CPU/host PASS, incluyendo preservación de luces, imágenes no cuadradas
y centrado al cambiar tamaño. Se corrigió el diagnóstico TEST_HOOKS que intentaba
leer metadata de un frame de reposo; esta instrumentación se excluye de la DLL
de producto. Primer crash de banco conservado en work/vertical-layout-pro-pilot.

Petición posterior: en diseños automáticos PRO/solo texto, los controles de
margen, separación, distancia desde arriba/portada y tamaño de portada se ocultan.
La geometría base del estilo se fija; la portada PRO ocupa automáticamente su
abertura. Dos sliders firmados mueven el bloque de título/artista sin desplazar
portada ni marco. Cero conserva la base; las traslaciones se limitan al lienzo.
Los offsets se restablecen al cambiar estilo y no invalidan el frame visible.
La adaptación escala con proporciones conservadas y recorte centrado, sin deformar
una portada rectangular. Se conservan los datos anteriores y la geometría manual
BASIC. La separación de líneas propia de los clásicos permanece disponible.

Recorrido posterior final: 270 comprobaciones, incluyendo dos recorridos por
todos los clásicos y todos los PRO, y 21 capturas de los tres verticales.
Movimientos +20/-20 y retorno a cero verificados en OBS, sin nuevas rasterizaciones
ni frame visible vacío. CPU/host: dos suites PASS; tamaños cuadrado, horizontal,
vertical y rectangular no desplazan el centro de imagen. Prueba y DLL sin hooks
quedan identificadas en outputs/final-all-style-geometry-run.txt y los informes
de actualización; el instalador RC3 sigue pendiente de las demás correcciones.

## Portadas horizontales y superficie del disco, 15 de octubre

El usuario detectó que las aproximaciones cuadradas no ocupaban los huecos reales
de varios horizontales. Se sustituyen por la abertura cerrada del asset original,
con su contorno y borde suavizado. Marco y portada comparten la misma transformación:
Minimal y Glassmorph recortan primero el margen del recurso original. Urban conserva
la inclinación mediante un cuadrilátero y máscara, sin una segunda rotación.
Las fotos de diferentes proporciones se escalan y recortan desde el centro; los
bordes decorativos permanecen delante. No se alteran los archivos gráficos originales.

El disco tenía un clip explícito que eliminaba la mitad izquierda (horizontal)
o inferior (vertical), dejando una zona transparente cuando la portada no coincidía
con ese límite. Se dibuja ahora su superficie completa y después la portada y el
marco. Conserva la animación del sello y los reflejos existentes.

Los desplazamientos text_offset_x/y se incluyen en guardar, actualizar, cargar,
exportar e importar presets, con validación de enteros entre -2048 y 2048.
Se actualiza la ayuda del panel a los dos sliders y portada automática.

Validación final: tres suites CPU/host/presets PASS; tres proporciones de imagen
en los nueve horizontales sin huecos interiores. OBS portable 32.2.2, 333 checks,
95 capturas, 23 fuentes originales y cierre normal Exit=0. Análisis independiente
de los PNG GPU confirma nueve aberturas sin píxeles transparentes interiores y
la superficie antes recortada del disco horizontal/vertical. La DLL de producto
sin exports de prueba pasa lifecycle con consumidor compartido, 23 originales y
Exit=0. Evidencias horizontal-cover-cpu-tests.txt, horizontal-cover-normalized-all-pro-*
y horizontal-cover-gpu-pixels.json en outputs. Las primeras iteraciones fallidas
se conservan en work; no se presentan como validación final.

DLL de producto: SHA256 24F30273133917438F1BE3C8013796BF3FD8DB8A411F01741ADAC6FE58C87865,
copia congelada en work/horizontal-cover-product-20261015. RC3 no se cierra:
portada de Serato y comprobación visual de Rekordbox continúan pendientes.

Actualización oficial completada: DLL y hash de propiedad del instalador coinciden
con esa versión. Copia anterior verificada (94650C31...) y estado de instalación
conservados en work/official-horizontal-cover-backup-20261015. La solicitud de
elevación anterior terminó ejecutándose con retraso, después de que el usuario
informara que no veía el aviso. Se comprobó el resultado antes de preparar otro
actualizador; no se generó ni ejecutó una segunda actualización.

## Cierre de correcciones para RC3, 15 de octubre

Las catorce aberturas PRO se obtienen del contorno del recurso original, con la
misma transformación que el marco. Incluye Vinyl, Urban, Retro, Glass y Liquid
verticales; se elimina la doble rotación de Urban. Las proporciones de la foto
se conservan con recorte centrado. El texto de Vertical Vinyl se centra por su
contorno visible, comprobado también con fuentes de márgenes asimétricos.
Neon Club controla la opacidad de todo su interior siguiendo el borde escalonado,
sin eliminar los raíles ni alterar la intensidad de luz independiente.

Serato 4.0.10 comunica la ruta del archivo por su protocolo local de External
Control. El lector extrae la portada embebida en el worker, solo desde unidades
locales, con caché acotada; una canción sin ruta no reutiliza la portada anterior.
Dos canciones reales y dos imágenes distintas verificadas en las sondas nativas.
No se transmite la ruta local al otro PC. El crédito al final del panel conserva
el texto solicitado: «NEXUS OSB Plugins by DjEmiMas».

Validación previa al empaquetado: seis suites CPU/providers PASS; banco OBS
32.2.2 con 334 comprobaciones, 95 capturas y 23 originales, cierre normal.
Análisis de píxeles: las 14 aberturas no dejan huecos transparentes interiores;
discos horizontal y vertical completos. DLL de producto sin hooks validada en
lifecycle, instalada con copia y estado de propiedad actualizado. SHA256:
F5EB85E2113D366F8A27FF2856B6190BFAA9902AD747B7DA60F405F1A5495D9D.
Evidencias: outputs/vertical-neon-serato-*, serato-artwork-*-probe.txt y
official-vertical-neon-serato-update.json. El usuario confirma posteriormente
«ahora todo funciona» y solicita RC3. Esta aceptación no sustituye una nueva
matriz completa OBS 32.x ni la prueba LAN física aplazada.

## Nombre de producto solicitado tras RC3

El nombre visible pasa a «OBS Playing NEXUS» en la lista de fuentes y descripción
del módulo, instalador, guía y entrada de desinstalación. Se retira la etiqueta
Development del nombre mostrado. El ID obs_playing_next_development, las rutas
de instalación, claves de registro, ownership y perfiles conservan su identidad.
El nombre del instalador y ZIP de fuentes incorpora NEXUS; RC3 mantiene versión
1.0.0-rc3. La RC3 anterior se conserva por separado.

Si Windows deniega escritura al instalar o retirar el plugin, el instalador
solicita elevación con runas y reintenta la misma operación. No requiere reinicio
manual como administrador. La confirmación UAC pertenece a Windows y requiere
aceptación del usuario. Companion continúa por usuario; no se eleva por defecto.

## RC3.7 — anuncios opcionales en el chat de Twitch

Casilla desactivada por defecto, mensaje con {artist}/{title}, espera configurable de 1–30 s (3 s inicial), autorización de chat independiente mediante el navegador y credenciales DPAPI. Envío centralizado solo con una canción real mientras OBS transmite a la cuenta Twitch autorizada. Deduplicación entre fuentes, mínimo 10 s entre intentos, cancelación al desactivar/parar y sin repetición automática de un POST no confirmado. Companion no requiere configuración de chat. UI y autorización en cinco idiomas; validación local documentada en outputs/OBS-Playing-NEXUS-RC3.7.md. La autorización de usuario y el ensayo contra Twitch real quedan pendientes.

## 1.0.0 estable — 22 de octubre de 2026

El usuario cierra la versión estable sobre RC3.9 e incluye un Companion más
compacto. Se mantienen las identidades de fuente/instalación y perfiles para
preservar escenas, dispositivos y presets. Versiones RC anteriores conservadas.
Instalación en otro PC y compatibilidad OBS aceptadas como completadas por el
usuario. No se afirma un benchmark nuevo, anuncios reales a Twitch ni una nueva
prueba física Traktor entre dos PCs: quedan como seguimiento posterior.

El panel de clientes del Companion muestra conexiones actuales; los PCs guardados
se administran aparte en configuración. Desconectar retira el equipo del panel,
sin borrar su vinculación ni confundir la selección de revocación al refrescar.

## Próximas incorporaciones — selección visual del 5 de diciembre de 2026

Estado: diseños seleccionados por el usuario, pendientes de implementación y
validación. No codificar ni integrar hasta recibir autorización expresa. No
pertenecen a la versión publicada 1.1.5. Las selecciones visuales anteriores a
las siguientes quedan sustituidas.

### Categoría EDGE

- 22 · Signal Rail.
- 23 · Duotone Cut.
- 24 · Open Corners.
- 30 · Split Capsule.
- 40 · Inverted Tension.

Referencias conservadas en `outputs/proximos-estilos-20261205/`:
`EDGE-referencia-22-23-24-30.png` y `EDGE-referencia-40.png`. Solo se incorporarán
los números indicados; los demás diseños de esas láminas no están seleccionados.

### Colección analógica (nombre de categoría propuesto: ANALOG)

- A1 · Cassette: carcasa compacta y proporcionada; portada fija; giran las dos
  bobinas interiores. Se conserva la cinta decorativa inferior de la referencia.
- A2 · Vinyl: disco giratorio y brazo fijo; portada fija. Se elimina la franja
  inferior ancha y se sustituye por una línea fina para liberar espacio al texto.
- A3 · Reel: bobina metálica giratoria y portada fija. Fondo del texto oscuro,
  letras claras y bordes superior e inferior finos en cobre; descartado el fondo
  claro de versiones anteriores del concepto.

Referencia visual final: `outputs/proximos-estilos-20261205/ANALOG-aprobado.png`.
Iluminación fija sobre los elementos giratorios, con pequeñas variaciones de
reflejo para dar realismo; no girar una capa de iluminación junto con el objeto.

### Categoría AURA

Diez estilos aprobados para próxima incorporación:

- 01 · Crystal Bloom.
- 02 · Liquid Harmony.
- 03 · Nexus Flow.
- 04 · Organic Motion.
- 05 · Cloudscape.
- 06 · Sunset Groove.
- 07 · Artistic Pulse.
- 08 · Sakura Dreams.
- 09 · Prism Waves.
- 10 · Infinite Motion.

Referencia visual aprobada: `outputs/proximos-estilos-20261205/AURA-aprobado.png`.
Conservar los motivos expresivos exclusivamente en la cabecera alrededor de la
portada. El resto queda reservado a título y artista, sin paneles decorativos,
marcos, líneas, subrayados, ondas, partículas, ramas ni otros elementos gráficos
que se prolonguen hacia la derecha. Mantener separación entre la cabecera y el
texto, portada cuadrada centrada y tipografía elegida por el usuario. No utilizar
como referencia final las propuestas anteriores con decoración a todo el ancho.
Las animaciones concretas de AURA quedan pendientes de definición y aprobación;
la selección de esta lámina estática no implica que estén implementadas.

### Preparación de recursos y requisitos adicionales

El usuario autoriza preparar los recursos gráficos, sin integrar aún los presets.
Paquete de preparación v1: `creative/next-styles-20261205/`, con gráficos SVG/PNG,
capas, máscaras, cajas y montajes de referencia. Los archivos todavía no son
presets cargables por el renderer actual ni forman parte de un instalador nuevo.

Requisito de todos los estilos: control de opacidad del fondo 0–100 %, separado
de portadas, marcos, adornos, texto y piezas animadas. El fondo a cero no debe
borrar parte del diseño. En AURA el área del texto permanece limpia de adornos.

Vinyl incorpora una marca asimétrica de desgaste cerca del borde y un pequeño
detalle de etiqueta que giran con el disco; los reflejos permanecen fijos.
El usuario exige animación muy fluida, sin saltos: avance basado en tiempo real,
fase continua y transformación de capas ya preparadas por fotograma. Evitar
generar/rasterizar de nuevo toda la imagen para cada paso de giro. La revisión
de posiciones estáticas no certifica fluidez: queda pendiente verificarla en OBS
a 30 y 60 FPS, junto a sus tiempos de fotograma y cambios de ajustes.

Total seleccionado para próximas incorporaciones: EDGE (5), colección analógica
(3) y AURA (10), 18 estilos. Las propuestas S1–S9 no están seleccionadas.

Checkpoint 2026-12-05: Signal Rail integrado como primer estilo EDGE en desarrollo.
Geometría adaptable, portada cuadrada, fondo separado y recorrido de luz por líneas.
449 checks visuales, 171 del gestor, OBS 33.0.1 aislado 17 checks/5 capturas,
18 comprobaciones de píxeles; cierre normal, sin modificar OBS habitual ni instalador.
Evidencia: outputs/OBS-Playing-EDGE-Signal-Rail-20261205.md.
Pendiente verificar fluidez a 30/60 FPS y los otros 17 estilos.

Continuación 2026-12-05: Signal Rail sincroniza ahora el recorrido con cada
timestamp de vídeo, sin temporizador GUI para ese movimiento. Ensayos aislados
OBS 33.0.1 a 30/60 FPS: posiciones repetidas 2→0 y 11→0; sin rasterizaciones ni
subidas de textura adicionales. 4.787 checks visuales PASS. Persisten intervalos
de vídeo prolongados de causa no determinada; no certificar cero tirones del
equipo ni presentación física. Evidencia: outputs/OBS-Playing-EDGE-fluidez-20261205.md.
Quedan los otros 17 estilos y la revisión visual continua.

Checkpoint siguiente 2026-12-05: Duotone Cut integrado como segundo EDGE.
Bandas crema/azul, corte diagonal y acento coral fieles a los recursos aprobados;
margen interior del texto corregido para no salir del corte. Fondo independiente,
portada cuadrada con recorte centrado, geometría adaptable y brillo ligado al vídeo.
Se corrige también el orden de capas de Signal Rail para conservar los adornos con
el fondo al 100 %. 4.837 checks visuales, 173 del gestor y 30 comprobaciones de
píxeles PASS. En OBS 33.0.1 aislado: dos bancos de geometría, dos de animación
30/60 FPS y lifecycle sin instrumentación, todos con cierre normal. Sin fases
repetidas en las muestras breves; persisten intervalos de vídeo prolongados de
causa no establecida. Instalación habitual y versión estable intactas.
Evidencia: outputs/OBS-Playing-EDGE-Duotone-Cut-20261205.md.
Restan 16 estilos; siguiente Open Corners.

Checkpoint siguiente 2026-12-05: Open Corners integrado como tercer EDGE.
Esquinas violeta/turquesa abiertas, centro limpio y portada cuadrada; geometría
reconstruida a cada ancho. Fondo independiente 0–100 %, con un margen adicional
en el artista para evitar el tramo vertical derecho. El brillo recorre los tramos
de ambas esquinas con fase ligada al vídeo, sin generar nuevas imágenes.
4.882 checks visuales, 175 del gestor y 33 comprobaciones de píxeles PASS.
OBS 33.0.1 aislado: geometría 17 checks/5 capturas, animación breve 30/60 FPS
sin fases repetidas y lifecycle final sin instrumentación; todos cierran normalmente.
No certificar presentación física ni cero tirones del equipo: se observaron
intervalos de vídeo prolongados a 60 FPS. Versión estable y OBS habitual intactos.
Evidencia: outputs/OBS-Playing-EDGE-Open-Corners-20261205.md.
Restan 15 estilos; siguiente Split Capsule.

Checkpoint siguiente 2026-12-05: Split Capsule integrado como cuarto EDGE.
Dos bandas con extremos redondeados y separación central, fondo independiente
0–100 %, portada cuadrada y ancho adaptable sin estirar las curvas. Texto con
margen interior respecto al contorno. Animación de borde en sentidos opuestos,
ligada al vídeo y sin nuevas rasterizaciones por fotograma.
4.927 checks visuales, 177 del gestor y 35 comprobaciones de píxeles PASS.
OBS 33.0.1 aislado: geometría 17 checks/5 capturas, muestras a 30/60 FPS sin fases
repetidas y lifecycle final sin instrumentación, todos con cierre normal.
Hubo intervalos prolongados en el vídeo: no certificar cero tirones del equipo.
Versión estable y OBS habitual intactos.
Evidencia: outputs/OBS-Playing-EDGE-Split-Capsule-20261205.md.
Restan 14 estilos; siguiente Inverted Tension, último de EDGE.

Checkpoint siguiente 2026-12-05: Inverted Tension integrado; EDGE 5/5 en desarrollo.
Bandas crema/oscura con cortes diagonales, línea violeta independiente y portada
cuadrada. Texto recolocado dentro de las bandas y con margen respecto a los cortes.
Dos reflejos se acercan y regresan sobre la línea, ligados al vídeo, sin generar
nuevas imágenes por fotograma. Fondo 0–100 % conserva línea y contornos.
4.972 checks visuales, 179 del gestor y 41 comprobaciones de píxeles PASS.
OBS 33.0.1 aislado: 27 checks de geometría/selector, cinco capturas, muestras
30/60 FPS sin fases repetidas y lifecycle final sin instrumentación; cierres normales.
El selector recorre los cinco EDGE y restaura dimensiones y desplazamientos.
No certificar presentación física ni cero tirones del equipo: hay intervalos
prolongados en vídeo a 60 FPS. Versión estable y OBS habitual intactos.
Evidencia: outputs/OBS-Playing-EDGE-Inverted-Tension-20261205.md.
Estado de colecciones: playing-next/docs/next-styles-status.md.
Restan 13 estilos: ANALOG 3 y AURA 10. Siguiente Cassette, categoría independiente.

Checkpoint siguiente 2026-12-05: Cassette integrado como primer ANALOG.
Categoría 3 y selección persistida 22; EDGE conserva sus IDs y límites. Dos bobinas
comparten textura, giran detrás de las ventanas; carcasa, portada y reflejos fijos.
Fondo independiente, ancho adaptable y recorte centrado de portada a 76 × 76.
Corrección solicitada durante la revisión: la línea preparada de 2 px no reproducía
la cinta de la lámina A1. Ahora tiene cuerpo de cobre de 8 px, reflejos, sombreado
y vuelta final amplia; se actualizan renderer, SVG, galería y márgenes del artista.
5.020 checks visuales, 181 del gestor, 33 comprobaciones de píxeles/hashes PASS.
OBS 33.0.1 aislado: 17 checks/5 capturas; diferencias visibles en ambas bobinas,
carcasa/portada fijas y pruebas 30/60 FPS con luz a cero. Sin fases repetidas ni
rasterización por fotograma. Lifecycle sin instrumentación con cierre normal.
Límites de muestra breve y presentación física explícitos; pausa sin nueva sesión
DJ real. Versión estable y OBS habitual intactos. Recursos ZIP v1 histórico intacto.
Evidencia: outputs/OBS-Playing-ANALOG-Cassette-20261205.md.
Restan 12 estilos: Vinyl y Reel de ANALOG, diez AURA. Siguiente Vinyl.

Checkpoint siguiente 2026-12-05: Vinyl integrado como segundo ANALOG.
Selección persistida 23, estilo interno 21. Disco y marca de giro comparten textura
y ángulo; brazo, portada, marco y reflejo fijos. Fondo independiente y línea fina.
Superposición ajustada a la lámina A2: centro del disco (110,62), diámetro 110,
portada 88 × 88 en (22,16) y brazo en (0,0,168,56). Media cara y etiqueta visibles.
5.064 checks visuales, 183 del gestor y 32 comprobaciones de píxeles/hashes PASS.
OBS 33.0.1 aislado: 17 checks/5 capturas; portada opaca completamente rellena,
brazo/portada fijos, cambio visible del disco y pruebas 30/60 FPS con luz a cero.
Sin fases repetidas ni rasterización por fotograma. Lifecycle sin instrumentación
con cierre normal. Límites de muestra breve, presentación física y pausa sin nueva
sesión DJ real explícitos. Versión estable y OBS habitual intactos.
Evidencia: outputs/OBS-Playing-ANALOG-Vinyl-20261205.md.
Restan 11 estilos: Reel de ANALOG y diez AURA. Siguiente Reel.

### Criterios comunes

Formato base 1000 × 120 px. Ancho adaptable sin deformar la portada, los motivos
gráficos ni los elementos giratorios; centro extensible y extremos proporcionados.
Zona de título/artista disponible hasta el extremo derecho con margen de seguridad.
Tipografía clásica común solo para previsualizar: el usuario elegirá su fuente.
Los estilos deben diferenciarse por estructura, composición y materiales, no solo
por color o tipografía. Las láminas son conceptos estáticos, no pruebas de
animación, geometría, transparencia o redimensionado del plugin.


## 2026-12-05 — ANALOG Reel (desarrollo)

Integrado Reel con bobina original giratoria, portada/reflejo fijos y dos líneas
de cobre independientes del fondo. Guardado y selector ANALOG ampliados a 24.
5108 controles visuales, 185 de presets y pruebas aisladas OBS 33.0.1 de geometría,
alfa y muestras 30/60 FPS. Cierre final sin hooks PASS. Informe:
`outputs/OBS-Playing-ANALOG-Reel-20261205.md`. Sin nuevo instalador.


## 2026-12-05 — AURA Crystal Bloom (desarrollo)

Nueva categoría AURA, Crystal Bloom persistido25/interno23. Cabecera original
proporcional, portada centrada y fondo independiente. Brillo sobre los pétalos
por reloj de vídeo, sin rasterización por fotograma.5144 comprobaciones visuales,
187 de presets; pruebas aisladas OBS33.0.1 de geometría/alfa y muestras30/60FPS.
Informe `outputs/OBS-Playing-AURA-Crystal-Bloom-20261205.md`. Sin instalador nuevo.


## 2026-12-05 — AURA completo (desarrollo)

Integrados los diez AURA: selección25..34, interno23..32. Cabeceras aprobadas con
crop/proporción propios, portada completa, fondo independiente y brillo por reloj
de vídeo.5468 controles visuales,205 de presets;232 controles de catálogo OBS33.0.1,
240 de píxeles/hashes,60 capturas de geometría y20 muestras de movimiento30/60FPS.
HooksOFF final y cierre normalPASS. Informe outputs/OBS-Playing-AURA-Catalogo-20261205.md.
EDGE5/5,ANALOG3/3,AURA10/10 en desarrollo. Sin nuevo instalador ni OBS habitual.


## 2026-12-05 — Revisión conjunta de18 estilos (desarrollo)

Sin nuevos fallos de producto observados. Añadidas pruebas de fuente reutilizada
entre categorías y de títulos/artistas largos.6440 controles visuales,105 de
recorrido y828 de píxeles,144 capturas en OBS33.0.1 aislado. Portadas centradas,
texto recortado y geometría recuperada tras clásicos/verticales. Final sin hooks
carga/cierra normalmente. Informe:outputs/OBS-Playing-Nuevos-Estilos-Revision-Conjunta-20261205.md.
Instalador y OBS habitual intactos; siguen pendientes matriz31/32 y empaquetado.


## RESUELTO EN DESARROLLO — Portadas Rekordbox con coincidencias duplicadas (2026-12-05)

Confirmado en6.8.8: título/artista/reproducción funcionan y una portada real pasó
OBS aislado. Otro tema tiene dos entradas exactas y dos archivos de portada
idénticos; library-artwork.hpp descarta la imagen al encontrar la segunda fila.
Resolver equivalencia de portada de forma segura,manteniendo rechazo si los
candidatos difieren. No es un bloqueo de versión. Corrección y cierre documentados más abajo.
Evidencia:outputs/OBS-Playing-Rekordbox-6.8.8-20261205.md.


## 2026-12-05 — Cierre de portadas duplicadas y revisión Companion

Portadas idénticas entre coincidencias aceptadas; conflictos rechazados de forma
explícita.156 controles nuevos y cuatro suites de RekordboxPASS. El tema real que
fallaba en6.8.8 ya dibuja portada en OBS33.0.1 aislado. Plugin final hooksOFF y
Companion de desarrollo compilados. Informe:outputs/OBS-Playing-Rekordbox-Portadas-Duplicadas-20261205.md.

Companion:9 suites/460 comprobacionesPASS con perfiles ficticios. App y transporte
coinciden con1.1.5;solo cambió el resolutor compartido de portadas. Incluye arranque,
envío/imágenes,TLS,vinculación,reconexión,persistencia y ventana compacta. No nueva
prueba de dos PCs físicos ni instalador actualizado. Informe:
outputs/OBS-Playing-Companion-Revision-20261205.md.

## 2026-12-06 — Matriz de los nuevos estilos en OBS 31/32

PASS en 31.1.2, 32.0.0, 32.0.4, 32.1.2 y 32.2.2: 18 estilos nuevos,
23 NORMAL y tres aliases, geometría/portadas/texto, transparencia/transiciones
y tres representantes de tono/luz/movimiento. Misma DLL instrumentada durante
las pruebas; DLL final sin diagnósticos verificada en los cinco runtimes.
El banco del catálogo ahora espera metadata real antes de exigir demanda activa;
se conserva el intento anterior fallido. Sin cambios adicionales al producto.
No se modificaron OBS habitual ni instalador estable 1.1.5. Informe:
outputs/OBS-Playing-Nuevos-Estilos-Compatibilidad-20261206.md.

## 2026-12-06 — Instalador local 1.2.0

Generados instalador único plugin/Companion y ZIP de fuentes correspondientes.
Actualización directa desde 1.1.4 y 1.1.5 PASS en cuatro modalidades; pruebas de
rollback, conservación, rutas largas, cinco idiomas y recuperación de restos PASS.
Discovery normal y render del paquete instalado PASS en OBS 31.1.2, 32.2.2 y 33.0.1;
Companion instalado: 60 comprobaciones PASS. Sin instalación habitual ni publicación
online. Informe: outputs/OBS-Playing-NEXUS-1.2.0-Instalador.md.


## 2026-12-06 — VirtualDJ 8.5.9644.0: compatibilidad pendiente

Diagnóstico confirmado: la lectura automática admite solo 8.5.9295.0; además,
las ubicaciones globales antiguas no contienen contador/decks válidos en 9644.
Acceso de lectura al proceso PASS. No basta ampliar el filtro de versión:
requiere adaptar localización y validar metadata/portadas/selección/pausa.
Sin cambios al código lector ni al producto instalado. Informe:
outputs/OBS-Playing-VirtualDJ-9644-Diagnostico-20261206.md.


## 2026-12-06 — VirtualDJ 9644 corregido en desarrollo (1.2.1)

Layout exacto nuevo para 8.5.9644.0, conservando 8.5.9295.0; versiones desconocidas
siguen rechazadas. Cinco suites / 181 controles PASS. Lectura real de título,
artista y portada; cambio deck 1→2, pausa total/reanudación y vistas de 2/4 decks.
OBS 33.0.1 aislado: 8 controles PASS, portada renderizada y dos consumidores
comparten lector, cierre normal. Build final hooks OFF en plugin y Companion.
Instalación habitual todavía pendiente. No prueba nueva de dos PCs físicos.
