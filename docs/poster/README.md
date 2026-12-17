# Póster del Proyecto de Fin de Carrera 2026

Póster de ViroVision para la muestra de proyectos de fin de carrera de la Facultad de Ingeniería (Universidad de
Montevideo), armado según la «Guía para hacer póster de tu proyecto fin de carrera» de la facultad (21 de octubre de
2026).

| Archivo | Qué es |
|---|---|
| `virovision-poster-a1.pdf` | El póster para imprimir, A1 vertical (594 × 841 mm), fuentes embebidas |
| `virovision-poster-preview.png` | Vista previa a 96 ppp para revisar en pantalla |
| `index.html` | La fuente: se edita acá y se regenera con `./build.sh` (Chrome sin interfaz) |
| `virovision-poster-a1.pptx` | Versión editable (una lámina A1 con cuadros de texto, formas e imágenes sueltas) para PowerPoint, Keynote, Google Slides o Canva; se regenera con `./build-pptx.sh` después de `./build.sh` |
| `pptx/` | El exportador: `extract.js` mide cada elemento del póster en Chrome y `build.js` lo arma con pptxgenjs |
| `assets/device.png` | Render de la carcasa v0.33, a partir de `hardware/case` (OpenSCAD), con el botón naranja como el del dispositivo |
| `assets/qr-repo.svg` | QR a `https://github.com/juanlu-a/viro_vision` |
| `assets/um-logo.png` | Logo de la universidad, tomado de um.edu.uy (800 px de ancho) |
| `assets/sponsor-arnaldo-castro.png` | Logo de Arnaldo C. Castro S.A., que prestó el servidor con la V100 para reentrenar el detector; va debajo del de la UM, con «Con el apoyo de» |

## Cómo sigue la guía

- **Formato**: A1 vertical, el tamaño que pide la facultad.
- **Tamaños de letra**: título 66 pt, encabezados de sección 36 pt, texto de 22 pt y epígrafes de 20 pt.
- **Dos familias**, ambas sin serifa: Space Grotesk (títulos) e IBM Plex Sans (texto), las de la marca.
- **Paleta de la marca** (Azul Profundo, Azul Sensor, Verde Lectura y Gris Niebla), cada color con un solo
  significado; ninguna lectura depende de distinguir rojo de verde.
- **Estructura**: encabezado y cuatro bandas a todo el ancho (problema, cómo funciona, resultados, conclusiones y
  trabajo futuro) con el QR al final. Unas 1.100 palabras, dentro del rango de 500 a 1.500.
- **Figuras numeradas** (Fig. 1 a 7), cada una con su epígrafe, y los resultados agrupados bajo dos preguntas. La
  estructura en bandas, el diagrama del método con íconos y los epígrafes numerados se tomaron como referencia de un
  póster premiado de la Facultad de Medicina (Udelar), sin su densidad de texto.

## Fuente de cada cifra

Las cifras son las de la presentación de la defensa (Google Slides) y, donde la presentación no las trae o quedó
desactualizada, las de la tesis.

| Cifra | Fuente |
|---|---|
| 92.300 personas con discapacidad visual, 3,1 % | Censo 2023 (INE), tesis sec. 2.1; láminas 3 y su nota |
| 26 respuestas, 21 de personas ciegas o con baja visión; 64 %, 72 %, 60 % y 69 % (Fig. 1) | Cuestionario UNCU, tesis sec. 2.1 y 2.2; lámina 3 |
| Cita de Luciano | Entrevista inicial, anexo 13.4; lámina 37 |
| OrCam MyEye 4.250 USD (rebajado; 4.490 de lista); prototipo 211 USD | Láminas 4 y 40 (materiales del prototipo: 211,12 USD) |
| 145 líneas de la STM, zoom de hasta 2×, 4,5 s por Bluetooth y 0,05 s por WiFi | Láminas 22, 30 y 31; tesis sec. 7.1.5 y 7.3 |
| 20 avisos correctos, mediana de 3 lecturas, avisos por línea (Fig. 4) | Prueba del 1 de diciembre de 2026, tesis sec. 9.8.2 y `docs/mediciones/2026-12-01-pruebas-con-usuarios.md`; lámina 38 |
| Precision, recall y F1 del detector: 0,67, 0,57 y 0,61 (CPU) frente a 0,94, 0,77 y 0,85 (V100) (Fig. 5) | Tabla 38, partición de prueba v7, tesis sec. 9.4.1; lámina 33 |
| 92 % del número y 89 % del destino en 117 imágenes | Tabla 39, tesis sec. 9.4.2; lámina 34 |
| 1,6 s de la detección al anuncio | Tesis sec. 9.4.3; lámina 31 |
| Tiempos por etapa del supermercado (Fig. 6): foto 282 ms, modelo 1.941 ms, voz en la nube 2.128 ms, envío 230 ms | Tabla 43 (telemetría, 9 de septiembre a 23 de noviembre de 2026), tesis sec. 9.5; lámina 35 (4,6 s) |
| 12 de 14 lecturas nombraron un producto; 75 min de batería; 96,6 g | Tesis sec. 9.8.1 y 9.8.3, 7.2.8; láminas 12 y 38 |
| Observaciones de la prueba (Fig. 7) | Tesis sec. 9.8.1; lámina 39 |

## Versión editable

El PPTX reproduce el póster elemento por elemento: los textos son cuadros de texto, las tarjetas y las barras de las
gráficas son formas, y los íconos, el render, el QR y el logo son imágenes. Para que se vea igual hay que tener
instaladas Space Grotesk e IBM Plex Sans (están en `fonts/`); sin ellas, el programa las reemplaza y los textos
cambian de largo. Canva tiene las dos en su biblioteca: alcanza con subir el PPTX (o el PDF) desde «Subir» o
«Importar». La fuente de verdad sigue siendo `index.html`: un cambio hecho en el PPTX no vuelve al repositorio.

## Antes de imprimir

La guía pide tres pruebas: mostrárselo a alguien ajeno al proyecto, mirarlo al 100 % desde 2 m y imprimir una copia
en A4 para revisar el conjunto y la ortografía. El logo de la universidad es un PNG de 800 px: a 105 mm de ancho da
unos 190 ppp, por debajo de los 300 que pide la guía, así que conviene reemplazarlo por el vectorial que entregue la
facultad. Una foto real del dispositivo puesto, por ejemplo de la prueba en la parada, reemplazaría con ventaja al
render.
