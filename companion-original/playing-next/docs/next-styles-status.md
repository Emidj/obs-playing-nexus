# Nuevas colecciones — estado de integración

Checkpoint de desarrollo: 5 de diciembre de 2026. El instalador publicado y el OBS habitual no se han actualizado.

| Colección nueva | Integrados en desarrollo | Pendientes |
| --- | --- | --- |
| EDGE | 5 de 5 | Ninguno de implementación inicial |
| ANALOG | 3 de 3 | Ninguno de implementación inicial |
| AURA | 10 de 10 | Ninguno de implementación inicial |

Los recursos gráficos de las tres colecciones están preparados en `creative/next-styles-20261205/`. Esos JSON/SVG documentan la referencia; no son un catálogo que el módulo cargue automáticamente. Las cinco geometrías EDGE se reconstruyen nativamente para el tamaño solicitado.

## EDGE implementados

| Estilo | Referencia aprobada | `pro_preset` persistido | `TrackLayout::proPreset` interno |
| --- | --- | --- | --- |
| Signal Rail | 22 | 17 | 15 |
| Duotone Cut | 23 | 18 | 16 |
| Open Corners | 24 | 19 | 17 |
| Split Capsule | 30 | 20 | 18 |
| Inverted Tension | 40 | 21 | 19 |

Comparten categoría `preset_family=2`, portada con recorte centrado, geometría adaptable, fondo separado y reloj de vídeo por consumidor. Los cinco entran en guardado/exportación/importación. Las comprobaciones específicas y los hashes se conservan en `outputs/OBS-Playing-EDGE-*.md` y sus informes JSON. Los ensayos de cada estilo pertenecen a sus respectivos checkpoints; no son una certificación conjunta de toda la matriz OBS ni de presentación física.

La prueba final de selector recorre los cinco estilos, restaura dimensiones y desplazamientos y conserva el retorno desde vertical. Los cinco tienen evidencia de geometría y muestras breves a 30/60 FPS en OBS 33.0.1 aislado. Persisten límites explícitos de regularidad del vídeo, hardware y validación visual continua.

## ANALOG implementados

Cassette: `preset_family=3`, `pro_preset=22`, estilo interno 20. Dos bobinas
comparten textura, giran detrás de la carcasa y usan el reloj de vídeo; portada,
carcasa y reflejos quedan fijos. Fondo independiente. La cinta de cobre se corrigió
tras comparar la primera implementación con la lámina A1 aprobada.

Evidencia: `outputs/OBS-Playing-ANALOG-Cassette-20261205.md`. Pruebas breves a 30/60 FPS
en OBS 33.0.1 aislado, geometría/transparencia y diferencias visibles de las bobinas;
no nueva certificación de pausa en una sesión DJ real ni presentación física.

Vinyl: `preset_family=3`, `pro_preset=23`, estilo interno 21. Un disco y sus marcas
comparten textura/ángulo; portada, brazo y reflexión quedan fijos. El centro del
disco coincide con el borde derecho de la portada, siguiendo A2. Fondo separado
y línea fina. Evidencia: `outputs/OBS-Playing-ANALOG-Vinyl-20261205.md`.

Reel: `preset_family=3`, `pro_preset=24`, estilo interno 22. Bobina metálica
original giratoria centrada en (59,61), diámetro 110; portada fija (70,16,88,88).
Dos líneas de cobre independientes del fondo. Evidencia:
`outputs/OBS-Playing-ANALOG-Reel-20261205.md`.

## AURA implementados

Los diez usan `preset_family=4`, portada (76,16,88,88), cabecera proporcional y
límite gráfico x168. Texto desde x184 hasta margen derecho16, fondo separado,
hue regulable y brillo suave sobre la silueta, por reloj de vídeo.

| Estilo | pro_preset persistido | Interno |
| --- | --- | --- |
| Crystal Bloom | 25 | 23 |
| Liquid Harmony | 26 | 24 |
| Nexus Flow | 27 | 25 |
| Organic Motion | 28 | 26 |
| Cloudscape | 29 | 27 |
| Sunset Groove | 30 | 28 |
| Artistic Pulse | 31 | 29 |
| Sakura Dreams | 32 | 30 |
| Prism Waves | 33 | 31 |
| Infinite Motion | 34 | 32 |

La integración inicial completa se documenta en
`outputs/OBS-Playing-AURA-Catalogo-20261205.md`, con capturas reales de los diez.
Las animaciones AURA son un brillo compartido; no deforman las cabeceras ni
mueven la portada. Las muestras breves no certifican presentación física.

## Revisión conjunta

Los18 estilos pasan el recorrido combinado en OBS33.0.1 aislado: fuente nueva
frente a reutilizada,intermediarios clásicos/verticales,texto largo,portadas de
proporciones distintas y retorno al aspecto inicial.6440 controles visuales,
105 de recorrido y828 de píxeles sobre144 capturas. No nuevos fallos detectados
en estos casos. Informe:`outputs/OBS-Playing-Nuevos-Estilos-Revision-Conjunta-20261205.md`.

## Siguiente trabajo

EDGE5/5,ANALOG3/3 y AURA10/10 integrados y revisión conjunta completada en desarrollo.
Matriz completada el 6 de diciembre de 2026 en OBS 31.1.2, 32.0.0, 32.0.4,
32.1.2 y 32.2.2: 18 estilos nuevos, catálogo NORMAL/aliases, efectos de color/luz
y carga/cierre de la misma DLL final sin diagnósticos. Por versión: 105 controles
de recorrido, 828 de píxeles nuevos, 526 de capturas anteriores y 39 de efectos,
además de las aserciones nativas del catálogo. Informe:
`outputs/OBS-Playing-Nuevos-Estilos-Compatibilidad-20261206.md`.
El empaquetado 1.2.0 y sus pruebas aisladas se completaron el 6 de diciembre de 2026:
actualizaciones desde 1.1.4/1.1.5, rollback, recuperación de restos, rutas largas,
cinco idiomas, Companion instalado y discovery normal en OBS 31.1.2/32.2.2/33.0.1.
Informe: `outputs/OBS-Playing-NEXUS-1.2.0-Instalador.md`.
Queda una comprobación DJ real nueva del conjunto; no se ha publicado online.
Los ensayos aislados no certifican todos los builds de cada rama ni dos PCs físicos.
Se ha generado un instalador local 1.2.0; el 1.1.5 y el OBS habitual permanecen intactos.
