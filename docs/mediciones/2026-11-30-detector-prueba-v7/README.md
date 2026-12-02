# Los tres detectores sobre la partición de prueba de la versión 7 (30 de noviembre de 2026)

Pedido del director (comentario sobre la sec. 7.3.3): el mAP@0,5:0,95 de 0,739 del reentrenamiento en la V100 se
calculó sobre la partición de validación, y el 0,391 anterior sobre la de prueba de la versión 6, así que no eran
comparables. Esta campaña mide los tres detectores sobre las mismas imágenes.

## Datos

- `find-bus-sign-hzvgl`, versión 7, descargada de Roboflow en formato YOLOv11: 297 imágenes de entrenamiento, 66 de
  validación y 32 de prueba. La prueba tiene 20 ómnibus y 31 carteles.
- **La versión 7 conserva la partición de la versión 6**: comparando los nombres originales de las fotografías, las
  98 de entrenamiento, 28 de validación y 14 de prueba de la versión 6 están en la misma partición de la versión 7, y
  ninguna fotografía aparece en dos particiones. Las 255 nuevas se repartieron en 199, 38 y 18.
- Ojo con el orden de las clases: en la versión 6 de dos clases es `['bus_sign', 'bus']` y en la versión 7,
  `['bus', 'bus_sign']`. Para medir el detector de dos clases de CPU sobre la versión 7 se intercambiaron las
  etiquetas; para el de una clase se dejaron sólo los carteles.

## Pesos

| Detector | Archivo | Entrenamiento |
|---|---|---|
| Una clase, CPU | `bus_sign_v6_yolo11n.pt` (bus-banner-recognizer) | 140 imágenes (v6), 40 épocas |
| Dos clases, CPU | `bus_2classes_yolo11n.pt` (bus-banner-recognizer) | 140 imágenes (v6), 40 épocas |
| Dos clases, V100 | `best.pt` de la corrida del 15 de octubre (lo tiene el equipo; ver `2026-10-15-reentreno-v100/`) | 395 imágenes (v7), 120 épocas |

Medición: Ultralytics 8.4.142, `model.val(split=..., imgsz=640, batch=16, device="cpu")`, en una Mac M4 Pro.

## Resultados, clase cartel

| Detector | Evaluación | P | R | mAP@0,5 | mAP@0,5:0,95 |
|---|---|---|---|---|---|
| Una clase, CPU | Prueba v6 (14) | 0,838 | 0,667 | 0,781 | 0,391 |
| Dos clases, CPU | Prueba v6 (14) | 0,857 | 0,542 | 0,662 | 0,386 |
| Dos clases, V100 | Prueba v6 (14) | 0,903 | 0,760 | 0,786 | 0,390 |
| Una clase, CPU | Prueba v7 (32) | 0,665 | 0,568 | 0,577 | 0,236 |
| Dos clases, CPU | Prueba v7 (32) | 0,610 | 0,427 | 0,446 | 0,201 |
| Dos clases, V100 | Prueba v7 (32) | 0,935 | 0,773 | 0,793 | 0,462 |
| Dos clases, V100 | Las 18 imágenes nuevas de la prueba v7 | 0,992 | 0,789 | 0,785 | 0,571 |
| Dos clases, V100 | Validación v7 (66) | 0,908 | 0,887 | 0,955 | 0,594 |

## Resultados, las dos clases

| Detector | Evaluación | P | R | mAP@0,5 | mAP@0,5:0,95 |
|---|---|---|---|---|---|
| Dos clases, CPU | Prueba v6 (14) | 0,928 | 0,691 | 0,805 | 0,624 |
| Dos clases, V100 | Prueba v6 (14) | 0,951 | 0,848 | 0,866 | 0,632 |
| Dos clases, CPU | Prueba v7 (32) | 0,721 | 0,543 | 0,585 | 0,407 |
| Dos clases, V100 | Prueba v7 (32) | 0,952 | 0,815 | 0,866 | 0,644 |
| Dos clases, V100 | Validación v7 (66) | 0,940 | 0,926 | 0,967 | 0,736 |

## Lectura

- La medición reproduce las dos cifras que ya estaban en la tesis: el 0,391 del detector de una clase (las cuatro
  métricas, idénticas) y el 0,739 de validación del reentrenamiento (0,736 en CPU).
- El 0,391 era del detector **de una clase**, no del de dos clases que se reentrenó.
- Sobre la prueba de la versión 7, que ningún detector vio, el reentrenamiento duplica el mAP@0,5:0,95 del cartel
  (0,236 → 0,462) y sube la exhaustividad de 0,568 a 0,773. Sobre las 14 de la versión 6 el ajuste de las cajas
  no cambia (0,391 → 0,390); la mejora está en la exhaustividad.
- Va en la tesis en la Tabla 38 (sec. 9.4.1), 7.3.3, 9.2 y 9.9.2.
