# Póster del Proyecto de Fin de Carrera 2026

Póster de ViroVision para la muestra de proyectos de fin de carrera de la Facultad de Ingeniería (Universidad de
Montevideo), armado según la «Guía para hacer póster de tu proyecto fin de carrera» de la facultad (21 de octubre de
2026).

| Archivo | Qué es |
|---|---|
| `virovision-poster-a1.pdf` | El póster para imprimir, A1 vertical (594 × 841 mm), fuentes embebidas |
| `virovision-poster-preview.png` | Vista previa a 96 ppp para revisar en pantalla |
| `index.html` | La fuente: se edita acá y se regenera con `./build.sh` (Chrome sin interfaz) |
| `assets/device.png` | Render de la carcasa v0.33, a partir de `hardware/case-via-clara` (OpenSCAD) |
| `assets/qr-repo.svg` | QR a `https://github.com/juanlu-a/viro_vision` |
| `assets/um-logo.png` | Logo de la universidad, tomado de um.edu.uy (800 px de ancho) |

## Cómo sigue la guía

- **Formato**: A1 vertical, el tamaño que pide la facultad.
- **Tamaños de letra**: título 80 pt, encabezados 44 pt, texto entre 20 y 26 pt.
- **Dos familias**, ambas sin serifa: Space Grotesk (títulos) e IBM Plex Sans (texto), las de la marca.
- **Paleta de la marca** (Azul Profundo, Azul Sensor, Verde Lectura y Gris Niebla), cada color con un solo
  significado; ninguna lectura depende de distinguir rojo de verde.
- **Estructura numerada** de la guía: encabezado, 1 problema, 2 solución, 3 resultados, 4 conclusiones, 5 trabajo
  futuro y el QR. Unas 490 palabras, por debajo del máximo de 500 a 1.500.
- **Figuras**: el render del dispositivo, los dos flujos, la gráfica de la encuesta y las de exhaustividad y costo
  ocupan más de la mitad del área.

## Fuente de cada cifra

| Cifra | Fuente |
|---|---|
| 92.300 personas con discapacidad visual | Censo 2023 (INE), tesis sec. 2.1 |
| 2, 10 y 8 de 25 respuestas sobre identificar la línea; 28 % evita el supermercado | Cuestionario UNCU, tesis sec. 2.2 |
| OrCam MyEye 3 Pro, 4.490 USD; costo de reproducción 132,92 USD | Tesis sec. 4.2, 7.2.9 y cap. 10 |
| 20 de 20 anuncios, IC 95 % de 83 a 100 % | Prueba con usuarios del 1 de diciembre de 2026, tesis sec. 9.8.2 |
| Exhaustividad 57 %, 43 % y 77 % | Tabla 38, partición de prueba v7, tesis sec. 9.4.1 |
| 87,5 % de lectura completa | Tabla 39, tesis sec. 9.4.2 |
| ~1 s por lectura del cartel | Entre 583 y 1.006 ms, tesis sec. 9.4.3 |
| 2,4 s en el supermercado | Mediana de la prueba con usuarios, tesis sec. 9.8.3 |
| 75 min de batería; 96,6 g | Tesis sec. 9.8.1 y 7.2.8 |

## Antes de imprimir

La guía pide tres pruebas: mostrárselo a alguien ajeno al proyecto, mirarlo al 100 % desde 2 m y imprimir una copia
en A4 para revisar el conjunto y la ortografía. El logo de la universidad es un PNG de 800 px: a 105 mm de ancho da
unos 190 ppp, por debajo de los 300 que pide la guía, así que conviene reemplazarlo por el vectorial que entregue la
facultad. Una foto real del dispositivo puesto, por ejemplo de la prueba en la parada, reemplazaría con ventaja al
render.
