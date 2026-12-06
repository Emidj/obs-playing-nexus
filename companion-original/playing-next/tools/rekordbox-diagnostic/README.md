# Diagnóstico v2: contador de reproducción

Esta versión amplía el informe 1.0 que ya confirma lectura de títulos, pero no
reconoce reproducción. No es una corrección del plugin ni cambia su comportamiento.

Extrae este ZIP en una carpeta NUEVA, abre OBS y Rekordbox normalmente y deja
la canción reproduciéndose durante toda la prueba. Ejecuta el EXE de esta carpeta.
Tras unos 25 segundos se guarda otro Playing-NEXUS-Diagnostic-....txt junto al EXE.
La primera línea debe indicar: diagnostic 1.1 (counter trace).

El nuevo informe añade CounterProbe: valores inicial/final, cambios, dirección,
intervalos y pruebas numéricas acotadas de campos cercanos. No registra canciones,
contraseñas, direcciones de memoria ni volcados. Los campos CandidateOffset son
observaciones numéricas; no están validados como señales de reproducción.
No cambies permisos ni reinstales los programas para esta prueba.
# Playing NEXUS — diagnóstico de Rekordbox

## Para comparar los dos PCs

1. Abre OBS y Rekordbox como los utilizas normalmente. En Playing selecciona
   Rekordbox, lectura automática, y desactiva el tema ficticio.
2. En Rekordbox deja una canción cargada y reproduciéndose en PERFORMANCE.
   Comprueba que título y artista se ven en el propio deck. Para comparar los
   equipos usa el mismo modo y distribución de decks.
3. Extrae el ZIP y abre Playing-NEXUS-Rekordbox-Diagnostic.exe normalmente.
4. Espera unos 25 segundos. Se crea Playing-NEXUS-Diagnostic-....txt junto al EXE
   (si esa carpeta no permite escribir, la ruta alternativa se muestra en pantalla).
5. Envía ese TXT a quien está revisando el fallo. El programa no lo envía solo.

No se instala nada. No cambia OBS, Rekordbox, el firewall ni el antivirus. No escribe
memoria de procesos ni inyecta código. El informe no guarda títulos, artistas,
rutas de canciones, credenciales ni volcados de memoria. Solo versiones, huellas
de ejecutables, elevación, posibilidad de acceso y resultados de los decks.
El diagnóstico NO controla ni silencia el audio; utiliza el volumen que quieras.

## Qué significa el informe

- Rekordbox.ProcessCount=0: no se encontró rekordbox.exe.
- MULTIPLE_REKORDBOX_PROCESSES: hay más de un proceso con ese nombre; el lector no
  elige arbitrariamente uno de ellos. Cierra las instancias que no utilices.
- ReadAccessError=5: Windows ha denegado el acceso solicitado al proceso.
  Compara OBS.Elevated y Rekordbox.0.Elevated. Si son distintos, prueba primero a
  abrir ambos normalmente. Como comprobación, se puede repetir SOLO el diagnóstico
  mediante clic derecho → Ejecutar como administrador. Guarda ambos informes.
  Que la segunda prueba funcione no identifica por sí solo al programa que bloquea.
- AUTOMATIC_READER_WORKS: este lector obtiene metadatos de un deck con avance.
  Si OBS sigue vacío, revisa fuente, programa/modo, tema ficticio y huella de DLL.
- METADATA_READABLE_NO_AUTOMATIC_PLAYING_DECK: se lee el título de algún deck,
  pero no se ha seleccionado uno reproduciéndose. Puede estar pausado o fallar
  la detección de actividad/MASTER.
- INTERFACE_LAYOUT_NOT_READABLE: no se ha validado la estructura de interfaz
  requerida por el lector. No equivale a un fallo de red.
- NO_METADATA_OR_NO_MOVING_DECK: no se obtuvo un título válido. Comprueba que hay
  canción cargada/reproduciéndose y que sus datos no están ocultos.
- DISCOVERY_INCOMPLETE: el lector no terminó de localizar su raíz en esa muestra.

Memory.FailedReads>0 y Memory.LastReadError=299 pueden ser normales al explorar
punteros candidatos. Por sí solos NO prueban bloqueo, antivirus ni incompatibilidad.

Rekordbox incluye una opción para ocultar título, artista y portada:
Preferences → Display → Display type → Deck track information display →
Hide Title, Artist, and Artwork. Compara su estado entre equipos; su relación con
este fallo concreto aún debe verificarse. No desactives el antivirus ni añadas
exclusiones generales para realizar estas pruebas.
Referencia oficial: https://rekordbox.com/en/support/faq/operation-hints-7/

## English

Open OBS and Rekordbox normally, leave a track playing with visible title/artist
in PERFORMANCE mode, extract the ZIP and run the diagnostic EXE. Wait about
25 seconds and share the generated TXT manually. It uses the unchanged production
reader, requires no install/Qt runtime, and stores no track names or credentials.
Run normally first. Only if ReadAccessError=5, compare process elevation and, if
needed, repeat the diagnostic as administrator for an access comparison.
This tool does not control or mute audio. Failed pointer reads alone do not prove
antivirus interference. No live compatibility is established by fixtures alone.

## Italiano

Apri OBS e Rekordbox normalmente. Lascia un brano in riproduzione in modalità
PERFORMANCE, con titolo e artista visibili nel deck. Estrai lo ZIP e apri il file
EXE del diagnostico. Dopo circa 25 secondi trovi un rapporto TXT nella stessa
cartella. Invia solo quel rapporto a chi sta verificando il problema.
Non installa nulla e non modifica i programmi, il firewall o l'antivirus. Non
registra titoli dei brani o credenziali. Il diagnostico non silenzia l'audio.
Se ReadAccessError=5, confronta i privilegi; solo come prova ripeti il diagnostico
con «Esegui come amministratore». Non disattivare le protezioni del PC.

## Recompilar

Visual Studio 2022 x64 y CMake >=3.28. Fuentes MIT en sources/playing-next.
Configura sources/playing-next/tools/rekordbox-diagnostic y compila Release.
CMake usa /MT y las fuentes originales del lector, sin Qt ni renderer.
reader-contract-tests y reader-dependency-tests contienen comprobaciones de
contrato y variantes controladas; no sustituyen la prueba en el PC que falla.
