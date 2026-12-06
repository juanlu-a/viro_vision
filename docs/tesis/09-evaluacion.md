# 9. Evaluación

Este capítulo evalúa el sistema terminado. El capítulo 7 describió cada componente con las mediciones que justificaron sus decisiones de diseño; aquí se reúnen los resultados que indican qué tan bien funciona el conjunto, con los conjuntos de datos sobre los que se obtuvieron, la forma en que se calcula cada métrica y los límites de lo que esas cifras permiten afirmar. Se presentan primero el enfoque, los conjuntos de datos y las métricas, luego los resultados por caso de uso y del enlace con el dispositivo, la verificación del software, las pruebas con usuarios ciegos, el grado de cumplimiento de los requisitos de la sec. 2.3 y, por último, las amenazas a la validez.

## 9.1 Enfoque de la evaluación

El objetivo específico 7 (sec. 2.4.2) pide evaluar el prototipo en tres dimensiones: la precisión del reconocimiento, el tiempo de respuesta y la utilidad para el usuario. La precisión se mide sobre conjuntos de datos anotados, y el tiempo, con mediciones sobre el dispositivo y con la telemetría del sistema en uso. La utilidad para el usuario se evaluó de forma exploratoria, en una prueba con dos personas ciegas en una parada de ómnibus y en un supermercado (sec. 9.8). El equipo agregó un criterio que el objetivo no nombra, la confiabilidad del software, que se evalúa con las pruebas automatizadas y las revisiones de código (sec. 9.7).

Las mediciones se hicieron en tres entornos distintos, y conviene distinguirlos porque sus resultados no son intercambiables. La precisión de los pipelines se midió en la computadora de desarrollo, sobre imágenes fijas; los tiempos de respuesta, sobre el dispositivo real, en su mayoría frente a videos reproducidos en una pantalla; y el comportamiento en uso, con la telemetría que la aplicación registra mientras el equipo usa el sistema. A esos tres entornos se sumaron, al final del proyecto, tres pruebas en la calle: una preliminar del equipo, otra del equipo con el sistema terminado y la prueba con usuarios ciegos (sec. 9.4.4 y 9.8).

Como criterio general, el proyecto prioriza la precisión de lo que se anuncia frente a la exhaustividad (sec. 3.2 y RNF-03): para quien no ve, un anuncio equivocado puede llevarlo a subir al ómnibus incorrecto, mientras que un anuncio que no se hace sólo lo deja como estaba antes de usar el sistema. Por eso, además de la tasa de acierto, se informa la precisión de los anuncios cuando el dato existe.


## 9.2 Conjuntos de datos

La evaluación usa cuatro conjuntos de datos, cada uno con un alcance distinto.

El primero son las particiones del conjunto de entrenamiento del detector, sobre las que se calculan las métricas de detección. La versión 7 del conjunto find-bus-sign, de 395 fotografías, se divide en 297 de entrenamiento, 66 de validación y 32 de prueba. La de validación es además la que se usó para elegir la mejor época del entrenamiento (sec. 7.3.3 y 7.3.4), por lo que la comparación entre detectores se hace sobre la de prueba. La versión 7 conservó la partición de la versión 6, y la partición de prueba de esa versión, de 14 imágenes con 24 carteles, es aquella en la que se había evaluado la primera versión del detector.

El segundo es el conjunto propio que se construyó para evaluar el pipeline completo de ómnibus, anotado con lo que el sistema debe decir, cuya composición se resume en la Tabla 36 y en el anexo 13.11. Es independiente de las imágenes de entrenamiento, salvo por las 14 imágenes tomadas de Roboflow: pertenecen a la partición de prueba de la versión 6, que la versión 7 conservó como prueba, de modo que no se usaron para entrenar ninguno de los detectores.

Tabla 36: Composición del conjunto de evaluación del pipeline de ómnibus.

| **Propiedad** | **Valor** |
|---|---|
| Imágenes | 117 |
| Con ómnibus presente | 102 |
| Con cartel legible | 68 |
| Con número esperado | 48 |
| Con destino esperado | 56 |
| Procedencia | tres videos (32 / 45 / 26 imágenes) y el conjunto de prueba de Roboflow (14) |

Cada fila registra la imagen, el número y el destino esperados, la presencia de ómnibus y de cartel, y una nota con el texto literal del cartel cuando difiere de la denominación oficial.

Los tres videos de origen provienen de redes sociales y no de la cámara del dispositivo; se usaron sólo para la evaluación académica y no se redistribuyen. Por ese origen, todas las métricas obtenidas sobre este conjunto corresponden a imágenes distintas de las de uso real. La construcción de un conjunto de evaluación con fotografías tomadas por el propio dispositivo es la principal tarea pendiente de este componente; la evidencia que guarda el modo ómnibus (sec. 7.3.9) se incorporó para ese fin.

El tercero corresponde al modo supermercado. Es la imagen de referencia, una única fotografía de alto contraste de un producto, de 768 × 1024 píxeles, sobre la que se compararon los modelos de nube con cinco corridas por modelo (sec. 7.4.2), y una primera medición con el propio dispositivo, del 5 de diciembre de 2026, con 17 productos de supermercado y 5 objetos que no son alimentos, elegidos por el equipo y leídos una vez cada uno (sec. 9.5). El conjunto de evaluación del modo, formado por los productos de la canasta básica fotografiados con el dispositivo en una góndola real, no está construido (sec. 7.4.5).

El cuarto son los eventos de telemetría registrados por la aplicación entre el 9 de septiembre y el 23 de noviembre de 2026, que incluyen el tiempo de cada etapa de una lectura (sec. 9.7.4). Provienen del uso del sistema por el equipo durante el desarrollo, con un único teléfono, y no de un protocolo de prueba diseñado.


## 9.3 Métricas y su cálculo

La sec. 3.2 define las métricas de clasificación en términos de verdaderos y falsos positivos y negativos. Aplicarlas al sistema exige precisar, para cada una, qué se cuenta (la unidad) y sobre cuántos casos se calcula (el denominador). La Tabla 37 lo resume.

Tabla 37: Métricas de la evaluación, con su unidad y su denominador.

| **Métrica** | **Unidad** | **Cómo se calcula** | **Denominador** |
|---|---|---|---|
| Precisión y exhaustividad del detector | Caja delimitadora | Una detección es correcta si su IoU con una caja anotada de la misma clase alcanza 0,5 | Detecciones del modelo (precisión) o cajas anotadas (exhaustividad) de las particiones de prueba v6 y v7; la de validación, como referencia del entrenamiento |
| mAP@0,5 y mAP@0,5:0,95 del detector | Caja delimitadora | Área bajo la curva precisión-exhaustividad, promediada por clase; la segunda promedia además sobre umbrales de IoU de 0,5 a 0,95 | Particiones de prueba v6 y v7; la de validación, como referencia del entrenamiento |
| Precisión, exhaustividad y F1 del cartel | Imagen | Una imagen con cartel anotado es un verdadero positivo si el pipeline recorta un cartel en ella; F1 es la media armónica de precisión y exhaustividad | Imágenes en las que se recortó un cartel (precisión) o con cartel anotado (exhaustividad), entre las 117 del conjunto |
| Acierto del número | Imagen | El número anunciado coincide con el esperado, después de normalizar mayúsculas y espacios; una imagen en la que no se anuncia nada cuenta como error | Las 48 imágenes con número esperado |
| Precisión del número | Imagen | Imágenes con el número correcto, sobre las imágenes en las que se anunció algún número, incluidas las que no tenían número esperado | Imágenes con un número anunciado |
| Acierto del destino | Imagen | El destino anunciado coincide con el esperado | Las 56 imágenes con destino esperado |
| Lectura completa | Imagen | Número y destino correctos a la vez; si el cartel no tiene destino esperado, se exige que no se anuncie ninguno | Las 48 imágenes con número esperado |
| Acierto del modo supermercado | Lectura | En la imagen de referencia, los tres campos (tipo, marca y detalle) coinciden con el producto; en la medición con el dispositivo, el tipo anunciado es el real y no se nombra una marca ni un detalle equivocados | Corridas sobre la imagen de referencia; los 17 productos de la medición con el dispositivo |
| Tiempos | Ejecución | Mediana, y percentil 90 cuando hay suficientes muestras | Ejecuciones de cada medición |

Las métricas de acierto del pipeline no son la exactitud de la sec. 3.2, que se calcula como (VP + VN) / total sobre todos los casos. Se calculan sólo sobre las imágenes en las que había algo que leer, es decir, sobre los casos positivos, y equivalen a una exhaustividad de la lectura: miden qué fracción de los carteles legibles se leyó correctamente. Por eso se las denomina tasas de acierto y no exactitud. La precisión del número completa esa medida desde el lado de los anuncios, porque cuenta también los números equivocados anunciados en imágenes sin un número esperado.


## 9.4 Resultados del modo ómnibus

Esta sección presenta los resultados del modo ómnibus en tres niveles: el detector solo, el pipeline completo sobre el conjunto de evaluación y el sistema funcionando en el dispositivo.


### 9.4.1 El detector y el costo de la cuantización

La primera versión del detector, de una sola clase (el cartel) y entrenada en CPU, se evaluó en precisión flotante de 32 bits sobre la partición de prueba de su conjunto (14 imágenes, 24 carteles). Su precisión era aceptable, 0,838, pero la exhaustividad de 0,667 indicaba que no encontraba uno de cada tres carteles, y el mAP@0,5:0,95 de 0,391 mostraba que, aun cuando los encontraba, las cajas se ajustaban mal a ellos. En el modo vigilancia, un cartel que no se detecta es un ómnibus que no se anuncia, y una caja mal ajustada es un recorte que puede dejar afuera el primer dígito del número (sec. 7.3.6). Esos dos problemas, junto con la evidencia de que 40 épocas no alcanzaban para que el entrenamiento terminara de mejorar, fueron los que justificaron el reentrenamiento en la V100 (sec. 7.3.4).

La Tabla 38 compara, sobre la clase cartel, los tres detectores que tuvo el proyecto: el de una clase y el de dos clases entrenados en CPU, y el de dos clases reentrenado en la V100. Como la versión 7 del conjunto conservó la partición de la versión 6 (sec. 7.3.3), sus 32 imágenes de prueba, las 14 de la versión 6 más 18 nuevas, no se usaron para entrenar ninguno de los tres ni para elegir su época. Es el conjunto en que ningún detector vio las imágenes evaluadas, aunque las 18 nuevas comparten origen con las imágenes que sólo el detector reentrenado usó para entrenar, lo que lo favorece.

Tabla 38: Métricas de los tres detectores sobre la clase cartel, en las particiones de prueba de las versiones 6 y 7 y en la de validación de la versión 7.

| **Detector** | **Conjunto y épocas** | **Evaluación** | **Precisión** | **Exhaustividad** | **mAP@0,5** | **mAP@0,5:0,95** |
|---|---|---|---|---|---|---|
| Una clase, CPU | 140 imágenes, 40 épocas | Prueba v6 (14 imágenes) | 0,838 | 0,667 | 0,781 | 0,391 |
| Dos clases, CPU | 140 imágenes, 40 épocas | Prueba v6 (14 imágenes) | 0,857 | 0,542 | 0,662 | 0,386 |
| Dos clases, V100 | 395 imágenes, 120 épocas | Prueba v6 (14 imágenes) | 0,903 | 0,760 | 0,786 | 0,390 |
| Una clase, CPU | 140 imágenes, 40 épocas | Prueba v7 (32 imágenes) | 0,665 | 0,568 | 0,577 | 0,236 |
| Dos clases, CPU | 140 imágenes, 40 épocas | Prueba v7 (32 imágenes) | 0,610 | 0,427 | 0,446 | 0,201 |
| Dos clases, V100 | 395 imágenes, 120 épocas | Prueba v7 (32 imágenes) | 0,935 | 0,773 | 0,793 | 0,462 |
| Dos clases, V100 | 395 imágenes, 120 épocas | Validación v7 (66 imágenes), época 105 | 0,908 | 0,887 | 0,955 | 0,594 |

Fuente: elaboración propia; mediciones del 30 de noviembre de 2026 con los pesos de cada corrida sobre las particiones descargadas de Roboflow (docs/mediciones/2026-11-30-detector-prueba-v7/).

Sobre las 32 imágenes de prueba, el detector reentrenado encuentra el 77% de los carteles, frente al 57% del detector de una clase y al 43% del de dos clases entrenado en CPU, y su mAP@0,5:0,95 en el cartel duplica el del detector de una clase (0,462 frente a 0,236). Contando las dos clases, sobre la partición de prueba v7, el mAP@0,5:0,95 del detector de dos clases pasa de 0,407 (CPU) a 0,644 (V100). Sobre las 14 imágenes de la versión 6, en cambio, la ganancia está en la exhaustividad, de 0,667 a 0,760, y no en el ajuste de las cajas, que queda igual (0,391 y 0,390). El reentrenamiento mejoró, por lo tanto, sobre todo la capacidad de encontrar carteles en fotografías distintas de las del primer conjunto, y no la precisión con que la caja se ajusta a los carteles que ya se encontraban.

Las cifras de validación son más altas que las de prueba: un mAP@0,5:0,95 de 0,594 en el cartel y de 0,739 contando las dos clases, que es la cifra que registró el entrenamiento. Esa partición se usó para elegir la época, y con 66 y 32 imágenes las diferencias entre particiones pesan mucho, por lo que la cifra de referencia del detector es la de prueba. Las mediciones de la Tabla 38 se repitieron en CPU con los pesos de cada corrida; la de validación reproduce la del entrenamiento (0,736 frente a 0,739).

Por clase, el ómnibus se detecta algo mejor que el cartel (Figura 23), con un mAP@0,5 de 0,979 frente a 0,955, lo que es esperable porque el cartel es un objeto más pequeño y su aspecto cambia con el brillo de los LED. La matriz de confusión (Figura 24) confirma que el detector casi no confunde una clase con la otra: detecta con la clase correcta el 99% de los ómnibus y el 91% de los carteles de validación. Sus errores son, sobre todo, detecciones donde no hay nada: de los falsos positivos, el 62% son carteles y el 38% ómnibus. Un cartel falso no llega por sí solo a un anuncio, porque su lectura tiene que coincidir con el catálogo de líneas (sec. 7.3.8).

<!-- imagen del Doc: ../mediciones/2026-10-15-reentreno-v100/BoxPR_curve.png -->

Figura 23: Curva precisión-exhaustividad del detector reentrenado, por clase y para ambas clases, sobre la partición de validación.

Fuente: elaboración propia, a partir de los registros de entrenamiento de Ultralytics.

<!-- imagen del Doc: ../mediciones/2026-10-15-reentreno-v100/confusion_matrix_normalized.png -->

Figura 24: Matriz de confusión normalizada del detector reentrenado sobre la partición de validación. Cada columna corresponde a la clase real y cada fila a la clase predicha.

Fuente: elaboración propia, a partir de los registros de entrenamiento de Ultralytics.

Estas métricas miden al detector solo. La evaluación del pipeline completo sobre las 117 imágenes de evaluación (sec. 9.4.2) no se repitió con el detector reentrenado, por lo que el efecto de la mejora sobre la lectura del número y del destino no está cuantificado.

Para cargarlo en el sensor, el modelo se convierte a enteros de 8 bits mediante cuantización posterior al entrenamiento: los pesos se redondean a enteros con factores de escala por canal y algunas activaciones se conservan en 16 bits. La calibración no implica reentrenamiento. El supresor de no máximos queda incorporado en el modelo convertido, con umbrales fijos de confianza 0,25 e intersección sobre unión 0,7. En la primera conversión documentada, la del detector de una clase entrenado sobre la versión 6, la calibración usó las 28 imágenes de validación de esa versión y el tamaño pasó de 5,2 MB a 2,64 MB; como el archivo de pesos de Ultralytics guarda los pesos en media precisión (16 bits), el paso a 8 bits reduce el tamaño a la mitad. Para la conversión del detector reentrenado, que es el que usa el dispositivo, no quedó registrado qué imágenes se usaron para la calibración.

El costo en precisión de esa cuantización no se pudo medir. El modelo convertido no puede cargarse fuera del entorno provisto por el fabricante, porque requiere operadores propietarios cuyas bibliotecas entraron en conflicto entre sí en todas las combinaciones de versiones probadas. La solución, un contenedor con el entorno del fabricante y un script que compara el modelo flotante contra el entero sobre la misma partición y con la misma métrica, está preparada en el repositorio y pendiente de ejecución. Es el riesgo abierto más relevante de este componente.

### 9.4.2 El pipeline completo sobre el conjunto de evaluación

La Tabla 39 presenta el resultado del pipeline completo con la configuración que adoptó el dispositivo, el detector de una etapa y dos clases, junto al esquema de dos etapas descartado por la memoria del sensor (sec. 7.3.5). La medición vigente es del 12 de octubre de 2026, con el reconocedor latino, el margen vertical de 0,06 y las reglas del catálogo de la sec. 7.3.8, en la computadora de desarrollo y con el detector entrenado en CPU.

Tabla 39: Tasas de acierto del pipeline completo sobre las 117 imágenes del conjunto de evaluación (12 de octubre de 2026).

| **Detector** | **Número (48)** | **Destino (56)** | **Lectura completa (48)** | **Detección (mediana)** |
|---|---|---|---|---|
| Una etapa, dos clases (la arquitectura del dispositivo, con el detector de CPU) | 91,7% | 85,7% | 87,5% | 18 ms |
| Dos etapas | 91,7% | 89,3% | 91,7% | 35 ms |

Fuente: README del repositorio bus-banner-recognizer, sección *Results*, y anexo 13.10.

Con 48 imágenes, cada imagen vale 2,1 puntos de lectura completa, por lo que la diferencia de 4,2 puntos entre los dos esquemas son dos imágenes. Una sola imagen, el cartel nocturno de la línea 109, cambia el resultado del número entre versiones de las bibliotecas (sec. 7.3.5). Las cifras deben leerse, por lo tanto, como un orden de magnitud: con esta configuración el pipeline lee correctamente el número en unas nueve de cada diez imágenes con número esperado, y el número y el destino a la vez en algo menos.

La precisión del número, que no se guardó para la medición del 12 de octubre, sí está disponible para la del 16 de septiembre con el mismo detector y sin las reglas del catálogo: 0,935, con una exhaustividad de 0,896 y un F1 de 0,915 (resultados guardados del repositorio de visión, results/single_v006). Es decir, de cada cien números anunciados, unos seis o siete eran incorrectos antes de que el catálogo filtrara las lecturas que no corresponden a una línea existente. El catálogo debería reducir esa proporción, pero la reducción no se midió. En la misma medición, el detector encontró el cartel en el 97,1% de las imágenes que lo tenían, con una precisión de 0,776 por imagen (anexo 13.10).

La configuración que corre en el dispositivo no coincide con ninguna de las dos filas: usa el detector reentrenado en la V100 y cuantizado a 8 bits, que no se evaluó con el pipeline completo, con imágenes de la cámara y no de videos (sec. 9.10).


### 9.4.3 Latencia en el dispositivo

La primera medición del ciclo completo se hizo el 15 de septiembre de 2026 sobre la Raspberry Pi 3 B+ prestada, con la misma cámara y disparando el modo con el botón físico (docs/mediciones/2026-09-15-omnibus-en-placa.md). La Tabla 40 muestra el tiempo de cada etapa.

Tabla 40: Primera medición del ciclo completo del modo ómnibus en la placa (Raspberry Pi 3 B+, 15 de septiembre de 2026).

| **Etapa** | **Tiempo desde el gesto** |
|---|---|
| Clic del botón; el modo cambia a ómnibus | 0 |
| Vigilancia iniciada | 5 ms |
| El OCR devuelve la lectura | 1,27 s |
| Se anuncia “Ómnibus 115, Luis Braille” | 1,27 s |

Las lecturas siguientes demoraron 971, 1.001 y 1.006 ms. Sobre la Raspberry Pi Zero 2 W, el 22 de septiembre y con el mismo video de la línea 115, la línea se anunció 1,6 segundos después de que el sensor detectó el ómnibus, tras dos lecturas de OCR de 932 y 583 ms, con 75 cuadros cada 5 segundos y detecciones en el 95% de ellos (docs/SESSION-LOG.md, 22 de septiembre de 2026). Las dos cifras no se miden desde el mismo punto: en la Pi 3 B+ se cuenta desde el botón y en la Zero 2 W desde que el sensor detecta el ómnibus.

En ambos casos el tiempo está dominado por el OCR, de entre 583 y 1.006 ms por lectura, porque la detección se ejecuta en el sensor sin costo para la placa. El anuncio de presencia, que no espera al OCR, llega antes. Las dos mediciones se hicieron con un video en pantalla y con un único cartel, la línea 115, por lo que no representan la variedad de carteles ni de condiciones de luz de una parada real.


### 9.4.4 Zoom digital y prueba de campo

La primera prueba del modo ómnibus en la calle se hizo el 19 de octubre de 2026, antes de incorporar el zoom. El sistema detectó el ómnibus desde lejos, pero leyó el cartel sólo con el vehículo prácticamente encima, demasiado tarde para que el usuario pueda hacerle una seña a uno que no se detiene. Ese resultado fue decisivo para el modo ómnibus, porque todas las demás cifras se obtuvieron sobre imágenes fijas o videos en una pantalla, en los que el cartel ocupa más píxeles que a la distancia real, y motivó el zoom digital que se describe a continuación.

El zoom digital (sec. 7.3.10) se midió en la placa el 22 de octubre de 2026, con la Zero 2 W y contra un video de la línea 115 en pantalla (docs/mediciones/2026-10-22-zoom-omnibus.md). La Tabla 41 resume el resultado.

Tabla 41: Medición del zoom digital en la placa (22 de octubre de 2026).

| **Qué** | **Resultado** |
|---|---|
| Zoom con el cartel en cuadro | 2,0× |
| Cuadros con detecciones, por intervalo de 5 s | entre 68 y 75, a 15 cuadros por segundo |
| Cartel lejano (~10 px de alto; el mínimo sin zoom es 22 px) | anunciado a los 7,6 s, tras tres lecturas ilegibles |
| Cartel más cercano | anunciado a 1,0 s, con una lectura |
| Modo de sensor completo (hasta 4×) | 10 cuadros por segundo, 65 MB libres de 415 y la cámara se bloqueó |

Con el zoom, el sistema anunció un cartel de unos 10 píxeles de alto, menos de la mitad de la altura mínima que necesita sin zoom, aunque tardó 7,6 segundos y tres lecturas ilegibles en lograrlo. El modo de sensor completo, que permitiría llegar a 4×, se descartó porque redujo la tasa de cuadros y bloqueó la cámara. El 29 de noviembre de 2026 el equipo repitió la prueba en la calle con el sistema terminado, zoom incluido. El sistema detectó el ómnibus a unos 20 metros, una distancia estimada a simple vista, y anunció la línea después, con el ómnibus más cerca, con tiempo para hacerle una seña, en especial cuando el ómnibus se detenía porque había gente en la parada. Dos días después, el 1 de diciembre, el modo ómnibus se probó con dos personas ciegas en una parada con varias líneas, en la que anunció 20 líneas entre las 17:29 y las 18:00, y las 20 fueron correctas según la verificación que el equipo hizo en el momento, sin que quedara sin anunciar ningún ómnibus del sistema metropolitano (sec. 9.8.2). Ninguna de las dos pruebas midió la distancia del anuncio, de modo que la comparación con y sin zoom sigue sin cuantificarse (sec. 9.10).


## 9.5 Resultados del modo supermercado

La primera medición de la precisión del modo supermercado usó una sola imagen de alto contraste: los tres modelos comparados devolvieron correctamente los tres campos en las cinco corridas de cada uno, quince de quince (sec. 7.4.2). El resultado muestra que los modelos son capaces de la tarea, pero no estima la precisión en una góndola real, con productos parecidos, envases arrugados, luz desfavorable y el encuadre que da una cámara en la patilla de unos lentes. El conjunto de evaluación con la canasta básica fotografiada por el dispositivo en una góndola real, sobre el que se calcularían exhaustividad, precisión, exactitud y F1, no está construido (sec. 7.4.5).

Para tener una primera tasa de acierto con el dispositivo, el 5 de diciembre de 2026 el equipo leyó con el modelo por defecto 17 productos de supermercado, alimentos y bebidas de distintos tipos y envases, sostenidos de a uno frente a la cámara y con una sola lectura por producto. Entre ellos intercaló cinco lecturas apuntando a objetos que no son alimentos, para verificar que el sistema no anuncia un producto donde no lo hay. El equipo verificó en el momento el producto real de cada lectura, y las respuestas y sus tiempos provienen de la telemetría. La Tabla 42 presenta el resultado.

Tabla 42: Lecturas del modo supermercado sobre 17 productos y 5 objetos que no son alimentos (5 de diciembre de 2026).

| **Objeto presentado** | **Respuesta del sistema** | **Resultado** |
|---|---|---|
| Galletas de arroz | “galletas, de arroz” | Correcta |
| Crema de leche | “crema, crema de leche” | Correcta |
| Azúcar blanco refinado, 1 kg | “azúcar, blanco refinado, 1 kg” | Correcta |
| Atún | “atún” | Correcta, sin marca ni detalle |
| Polvo para hornear Royal | “polvo para hornear Royal” | Correcta |
| Vinagre | “vinagre” | Correcta |
| Aceite Óptimo clásico | “aceite Óptimo, clásico” | Correcta |
| Aceite de canola | “aceite, de canola” | Correcta |
| Pimentón | “mermelada Plinestón, durazno” | Incorrecta: otro producto |
| Dulce de manzana Hacendado | “dulce Hacendado, manzana” | Correcta |
| Tomate triturado Pomarola | “tomate triturado Pomarola” | Correcta |
| Tomate | “tomate” | Correcta |
| Crema La Serenísima CasánCrem | “crema La Serenísima, CasánCrem” | Correcta |
| Cerveza Mastrea doble IPA | “cerveza Mastrea, doble IPA” | Correcta |
| Gaseosa Schweppes | “gaseosa Schweppes” | Correcta |
| Gaseosa Salus Frutté limón | “gaseosa Salus, frutte doble sabor limón” | Correcta |
| Mermelada de frutilla Los Nietitos | “postre lácteo Los Nietitos, Tic Frutilla” | Incorrecta: marca correcta, tipo equivocado |
| Cinco objetos que no son alimentos | “Elemento no reconocible”, en los cinco | Correctas |

Fuente: tabla de eventos de la telemetría (sec. 8.6.2), eventos reading.ok del 5 de diciembre de 2026 entre las 19:54 y las 19:57, con el modelo gpt-5.6-luna, y verificación del equipo en el momento; datos en docs/mediciones/2026-12-05-supermercado-17-productos.md.

El sistema identificó correctamente 15 de los 17 productos, el 88,2%, con un intervalo de confianza del 95% de 65,7% a 96,7%, y respondió “Elemento no reconocible” ante los cinco objetos que no son alimentos. Una lectura se contó como correcta cuando el tipo de producto anunciado era el real y la respuesta no nombraba una marca ni un detalle equivocados. Con ese criterio, siete de los quince aciertos no incluyeron la marca, y en el atún la respuesta tampoco dio el detalle; se contaron como aciertos porque el tipo de producto, que es lo esencial para el usuario, fue correcto. Los dos errores son de naturaleza distinta. En el pimentón, el modelo leyó mal la etiqueta y anunció otro producto, una mermelada de durazno, el error más grave para quien no ve, porque se anuncia con la misma seguridad que un acierto. En la mermelada de frutilla de Los Nietitos acertó la marca pero no el tipo, y la tomó por un postre lácteo de la misma marca. La mediana de la consulta al modelo fue de 2.121 ms, entre 1.584 y 4.511 ms, en línea con la de la Tabla 43.

La medición es pequeña y la hizo el propio equipo, que eligió los productos y verificó las respuestas, por lo que su intervalo es amplio y no sustituye un conjunto de evaluación representativo de la canasta básica en una góndola real. Da, sin embargo, una primera tasa de acierto medida con el dispositivo, coherente con la prueba con usuarios, en la que las 12 lecturas con un producto delante identificaron correctamente un producto presente en la imagen, 9 de ellas el que el usuario sostenía (sec. 9.8.3).

El tiempo de respuesta sí puede estimarse con datos de uso. La telemetría registra por separado la duración de cada etapa de una lectura, y la Tabla 43 resume los eventos registrados hasta el 23 de noviembre de 2026.

Tabla 43: Duración de las etapas de una lectura del modo supermercado, según la telemetría (9 de septiembre a 23 de noviembre de 2026).

| **Etapa** | **Lecturas** | **Mediana** | **Percentil 90** |
|---|---|---|---|
| Descarga de la fotografía desde el dispositivo | 110 | 282 ms | 900 ms |
| Consulta al modelo gpt-5.6-luna (por defecto) | 81 | 1.941 ms | 3.072 ms |
| Consulta al modelo qwen/qwen3.8-27b | 27 | 1.142 ms | 1.861 ms |
| Síntesis de voz en la nube (sólo con salida por el dispositivo) | 38 | 2.128 ms | 2.842 ms |
| Envío del audio al dispositivo (envíos exitosos) | 38 | 230 ms | 657 ms |

Fuente: tabla de eventos de la telemetría (sec. 8.6.2), eventos photo.ok, reading.ok, audio.synthesis y audio.send; consulta y resultados en docs/mediciones/2026-11-23-telemetria-supermercado.md.

Los eventos de la Tabla 43 no registran el ciclo completo de una lectura con un único cronómetro, por lo que el tiempo total se estima sumando las medianas de cada etapa, lo que da un valor aproximado. Con la salida por el teléfono, que usa la voz del sistema sin demora apreciable, una lectura con el modelo por defecto demora unos 2,2 segundos desde que se pide la fotografía, lo que sugiere que cabe en el objetivo de 3 a 4 segundos (RNF-02). La prueba con usuarios lo confirmó de forma exploratoria, con salida por el teléfono: desde que la aplicación recibe el doble clic hasta que tiene el resultado, la mediana fue de 2,4 segundos con el modelo por defecto (sec. 9.8.3), una medición que no incluye el gesto por BLE ni la voz. Con la salida por el dispositivo, la síntesis en la nube y el envío del audio suman unos 2,4 segundos más, y la lectura llega a unos 4,6 segundos, por encima del objetivo. Según esta estimación, el objetivo se alcanza sólo con la salida por el teléfono, y la síntesis en la nube es la etapa que habría que acelerar, por ejemplo sintetizando en el teléfono y enviando el audio ya generado. A esos tiempos se suma el del gesto y su llegada por BLE, que no se registra.

Las cifras corresponden al uso del sistema por el equipo durante el desarrollo, con un único teléfono y en distintas condiciones de red, y no a un protocolo de prueba. Son, aun así, la medición más cercana al uso real de la que se dispone, y reemplazan a la estimación de entre 3 y 3,5 segundos que se hizo al diseñar el enlace (sec. 7.1.5).


## 9.6 Resultados del enlace y del dispositivo

El enlace entre el dispositivo y el teléfono se evaluó en dos momentos. El primero fue la comparación de protocolos de aplicación sobre la red WiFi, realizada al comienzo del proyecto, cuyo resultado se muestra en la Figura 25. MQTT obtuvo el menor tiempo promedio, del orden de 1,2 segundos, seguido por WebSocket y HTTP, entre 1,5 y 2 segundos, y por BLE, algo por encima de 2 segundos; CoAP superó los 10 segundos, el máximo de la escala, en varias de las mediciones. Las demás gráficas de la medición se presentan en el anexo 13.3.

<!-- imagen del Doc: figuras/rtt-promedio-por-protocolo.png ancho=450 -->

Figura 25: Tiempo de ida y vuelta promedio por protocolo de comunicación.

Fuente: mediciones del equipo.

Estos valores deben tomarse con cautela. Un tiempo de ida y vuelta de uno o dos segundos en una red local es varios órdenes de magnitud mayor que el esperable, que es de milisegundos, lo que indica que la medición no aisló el protocolo: probablemente incluye el establecimiento de la conexión, el tamaño de los mensajes, que incluían imágenes y audio, y la carga de la placa. Las condiciones de la medición (la red utilizada, el tamaño de los mensajes y la cantidad de repeticiones) no quedaron registradas, por lo que el resultado no se puede reproducir y permite, a lo sumo, una comparación aproximada entre protocolos. Por esa razón no se usó para elegir el protocolo: la elección de HTTP se basó en que no requiere componentes adicionales (sec. 7.1.4).

El segundo momento fue la medición que decidió la arquitectura del enlace, realizada con criterios de aceptación escritos antes de medir (sec. 7.1.5). Una fotografía de 53 KB tardó una mediana de 4.470 ms por BLE, 2,2 veces por encima del criterio de 2 segundos, y 46 ms por HTTP sobre la red del dispositivo. Esa diferencia de dos órdenes de magnitud, a diferencia de la anterior, no depende de los detalles de la medición, y llevó a separar el plano de control del de datos.

Sobre el dispositivo se midieron además el arranque y la interacción física. Después de reorganizar el arranque, el dispositivo se anuncia por BLE a los 16,2 segundos, la cámara está lista a los 21,3 y el modo ómnibus queda operativo a los 33,6, contados desde el arranque del núcleo del sistema operativo (Tabla 14, sec. 7.2.3). Con los tiempos del botón recalibrados se realizaron treinta gestos consecutivos sin errores de reconocimiento, en una prueba con personas videntes y con un pulsador distinto del de la carcasa (sec. 7.2.7). El consumo no se midió con instrumental: las cifras de la sec. 7.2.4 son estimaciones a partir de mediciones de terceros, y falta medirlo con un medidor en serie. De la autonomía hay una primera observación en uso real, unos 75 minutos de uso continuo según la lectura de la propia placa durante la prueba con usuarios (sec. 9.8.1).


## 9.7 Verificación del software

### 9.7.1 Cobertura de pruebas automatizadas

La Tabla 44 resume las pruebas automatizadas de cada componente.

Tabla 44: Pruebas automatizadas por componente.

| **Componente** | **Pruebas** | **Alcance** |
|---|---|---|
| Aplicación móvil | 397 (345 en 38 suites al 9 de noviembre) | Decisiones puras, contratos de frontera, contraste, orden de ejecución |
| Servicio del dispositivo | 220 (197 y 2 omitidas al 9 de noviembre) | Núcleo independiente del transporte, gestos del botón, modos, modo ómnibus, zoom, batería, evidencia |
| Pipeline de ómnibus | 96 | Geometría del recorte, detector, seguimiento, interpretación, catálogo |

Cifras al 23 de noviembre de 2026 para la aplicación y el dispositivo, con las del 9 de noviembre entre paréntesis (npx jest en app/ y pytest en hardware/raspi/; sec. 9.7.5), y al 22 de octubre de 2026 para el repositorio bus-banner-recognizer (rama feat/bus-line-reader, commit becd2f0).

Entre las pruebas, cuatro grupos reflejan mejor la orientación del proyecto. El primero verifica el contraste: implementa el cálculo de relación de contraste de WCAG y comprueba el nivel AAA (7:1) para texto, 4,5:1 para el color de acento y 3:1 para bordes de control, e incluye los límites conocidos de la paleta de marca y el motivo de cada corrección, de modo que un cambio de color que no cumpla el criterio hace fallar la compilación. El segundo verifica la lectura con la pantalla bloqueada: comprueba el orden de las etapas (confirmación acústica, envío y liberación de la sesión de audio) y no sólo el resultado, porque lo que puede fallar en ese escenario es la secuencia. El tercero cubre el enrutamiento de los avisos, incluido el caso de que nunca se devuelva al dispositivo una falla originada en él. El cuarto verifica los contratos duplicados: que la aplicación sólo nombre archivos de audio que el dispositivo tiene, que no queden archivos que nada pueda solicitar y que un comando de modo entre en una sola escritura Bluetooth.

### 9.7.2 Revisión de toda la base de código

Entre el 2 y el 3 de noviembre de 2026 se revisó la base de código completa con el flujo de revisión multimodelo (PR #126). A diferencia del uso habitual del flujo, en el que varios revisores, con modelos distintos, examinan el mismo cambio (sec. 5.3), la base se repartió en cinco partes (servicios de la aplicación, servicio del dispositivo, interfaz y servidor, contratos entre componentes, y pruebas e integración continua), cada una asignada a un revisor basado en uno de los tres modelos de Anthropic; Codex no se ejecutó en esa revisión. Siguieron cuatro rondas de revisión sobre lo corregido. Los defectos encontrados no habían aparecido en las pruebas porque dependían de condiciones de uso poco frecuentes. Entre ellos:

- En la aplicación, el envío de audio a la placa no respetaba el plazo de 8 segundos; la copia de una lectura de ómnibus a la placa se enviaba aunque la salida elegida fuera el teléfono, y se escuchaban dos voces; al reconectarse, la aplicación no volvía a leer el modo del dispositivo, que podía haberse reiniciado; y sin red, la telemetría descartaba lotes completos de eventos.
- En el dispositivo, una pulsación del botón durante la carga del OCR no anunciaba “preparando la lectura”; el zoom del modo ómnibus no se deshacía antes de una foto de supermercado, que salía recortada; y una excepción al guardar la evidencia detenía la lectura.
- En el servidor, el intermediario de visión validaba el proveedor pero no la ruta, lo que permitía enviar la credencial a cualquier dirección del proveedor; además se agregaron límites de tamaño y de tiempo y un límite de solicitudes en la función de evidencia.

### 9.7.3 Pruebas dependientes del entorno de ejecución

Una prueba verificaba que, sin intermediario configurado, la solicitud se enviara directamente al proveedor. Pasaba en las computadoras del equipo y fallaba en la integración continua, porque la configuración se leía del entorno del proceso y el entorno era distinto en cada caso. La prueba dependía del entorno y no del código. Se corrigió haciendo inyectables las credenciales y el reloj que usa el limitador de solicitudes, y ese criterio se extendió al resto del código.

### 9.7.4 Telemetría como instrumento de medición

La aplicación registra eventos de ejecución en el servidor propio, con el tiempo de cada etapa por separado (descarga de la fotografía, lectura, síntesis y envío de audio) y no sólo el total, porque cada etapa falla o demora por motivos distintos. Esta información permitió detectar defectos que no se manifestaban en la interfaz y reemplazó a la información de diagnóstico que se retiró de la pantalla (sec. 7.6.3).

### 9.7.5 Segunda revisión completa y retiro de las claves de la aplicación

El 23 de noviembre de 2026, con el producto ya completo, se repitió la revisión de toda la base de código (PR #145 y PR #146). Esta vez sí participó Codex junto a los tres modelos de Anthropic: Opus revisó la aplicación y el servicio del dispositivo, Sonnet los servicios de la aplicación, Haiku las funciones del servidor, la integración continua y las pruebas del dispositivo, y Codex hizo una pasada transversal centrada en defectos de corrección. Después de cada corrección, Opus y Codex revisaron sólo lo modificado, para detectar defectos introducidos por los propios arreglos. Como en la primera revisión, del 2 y 3 de noviembre (sec. 9.7.2), los defectos no se manifestaban en las pruebas porque dependían de una secuencia de eventos poco frecuente, pero varios tenían consecuencias directas sobre lo que escucha el usuario.

El hallazgo de mayor gravedad fue de seguridad. Desde la puesta en marcha del intermediario propio (ADR 0008) ninguna solicitud de la aplicación iba directo a un proveedor, pero la integración continua seguía pasando al compilado una credencial de Gemini guardada como secreto del repositorio. Como las variables públicas de Expo se copian dentro del código de la aplicación, cada versión distribuida por TestFlight y cada paquete instalable de Android generado por la integración continua llevaba esa credencial legible, aunque no la usara. Se eliminó el secreto, se retiraron de los flujos de compilación las cuatro credenciales de proveedores, y se cambió la aplicación para que sólo las lea en una compilación de desarrollo: en una compilación de distribución el empaquetador reemplaza la condición por un valor falso y descarta el texto de la credencial. Se verificó compilando el paquete de producción con credenciales ficticias, que no aparecieron en el resultado, mientras que la dirección del intermediario sí. El modo supermercado usa hoy los modelos de OpenAI y Qwen (este último servido por Groq), ambos a través del intermediario, de modo que la aplicación ya no necesita ninguna credencial.

En la aplicación se corrigieron cuatro defectos que afectaban la retroalimentación auditiva. La cola que ordena las operaciones Bluetooth (sec. 7.5.5) esperaba indefinidamente a una operación colgada, y con ella quedaban detenidos la confirmación acústica del botón y la orden que silencia el dispositivo antes de que hable el teléfono; ahora la cola sigue adelante a los 5 segundos y quien pidió la operación recibe un error a los 10. Un cambio de modo durante la carga inicial del modelo de OCR dejaba el botón de lectura deshabilitado hasta el siguiente cambio de modo. Cuando la red del dispositivo fallaba de manera persistente, cada latido de estado, uno cada 15 segundos, repetía la frase de falla y podía volver a mostrar el permiso de iOS para unirse a la red; desde entonces la falla se dice una vez y el reintento es silencioso, y esa decisión se separó en un módulo propio con pruebas (app/src/features/device/networkCheck.ts). Por último, el error del dispositivo cuando el modo ómnibus no puede arrancar, por ejemplo porque la cámara no inició, sólo llegaba a la telemetría, y el usuario, que ya había escuchado “preparando la lectura”, quedaba en silencio; ahora escucha una frase fija con la acción que puede tomar, coherente con el ADR 0011.

En el dispositivo, el defecto más visible era que repetir la última lectura con un clic en el modo ómnibus la hacía sonar siempre por el parlante del dispositivo, aunque la salida elegida fuera el teléfono, de modo que quien escuchaba por el teléfono no oía nada. También se corrigió que un arranque del modo ómnibus que llegaba después de haber salido del modo dejara el detector funcionando, que dos reproducciones simultáneas superpusieran sus voces, que se capturara una fotografía que nadie iba a recibir y que la actualización del código desde la microSD pudiera dejar el servicio a medio instalar. El archivo de volumen de la microSD, un parche previo al control de volumen desde la aplicación (sec. 7.5.6), se retiró, porque si quedaba en la tarjeta anulaba el nivel elegido por el usuario en cada arranque.

En el servidor, las funciones de telemetría y de evidencia leían el cuerpo completo de la solicitud antes de comprobar su tamaño, y la de telemetría no tenía límite de solicitudes por dirección. Se unificaron en un módulo compartido el límite de solicitudes, la lectura acotada del cuerpo y la identificación del cliente, que antes estaban copiados en cada función, y la función de evidencia dejó de permitir que una solicitud sobrescribiera una imagen ya guardada. En la integración continua, los textos que se insertaban en los comandos (las notas de una versión y el mensaje de un commit) pasaron a leerse como variables de entorno, para que no pudieran ejecutarse como código, y el permiso del token de GitHub quedó en sólo lectura.

Las pruebas automatizadas pasaron de 345 a 397 en la aplicación y de 197 a 220 en el servicio del dispositivo entre el 9 y el 23 de noviembre de 2026 (sec. 9.7.1). Además, las pruebas del dispositivo que dependían de esperas de tiempo fijo, y que por eso podían fallar en un servidor de integración continua cargado, se reescribieron para sincronizarse con eventos, y las que sólo comprobaban que no se produjera una excepción pasaron a verificar el comportamiento esperado.

## 9.8 Pruebas con usuarios

El 1 de diciembre de 2026 el prototipo completo se probó por primera vez con personas ciegas. Participaron dos personas: Gabriela, una persona ciega adulta que se ofreció a colaborar y fue contactada por el equipo, y Luciano, el usuario entrevistado al comienzo del proyecto (anexo 13.4). La prueba se realizó a partir de las 17 horas en la parada de 8 de Octubre y Pan de Azúcar, en Montevideo, una parada concurrida por la que pasan varias líneas, y continuó con Luciano en un supermercado. Se usaron el dispositivo armado y un iPhone, y la salida de audio se alternó entre el teléfono y el dispositivo. Por un problema de disponibilidad, el dispositivo llevaba como parlante un auricular común en lugar del transductor de conducción ósea de 4 ohmios del diseño, conectado al mismo amplificador y filtro (sec. 7.2.2). Como en la defensa del proyecto no es posible una prueba en vivo, el dispositivo se montó sobre unos lentes Ray-Ban Meta, que tienen su propia cámara, para grabar al mismo tiempo lo que veía el dispositivo y mostrarlo en la presentación. Fue una prueba exploratoria, sin un protocolo de tareas ni mediciones por participante: las observaciones provienen de lo que expresaron los participantes y de lo que el equipo registró después, y las cifras, de la telemetría del sistema (docs/mediciones/2026-12-01-pruebas-con-usuarios.md). Las condiciones de consentimiento y el tratamiento de la grabación se describen en la sec. 5.7.

### 9.8.1 El dispositivo y la interacción

Antes de usarlo, el equipo explicó a cada participante los gestos del botón, dónde se apoya la patilla del lente y cómo queda el auricular, y les preguntó por la comodidad. Los dos identificaron el botón sin dificultad, por estar en la cara exterior de la carcasa, y el esquema de gestos les resultó fácil de aprender: un clic para el modo ómnibus, dos para el modo supermercado y una pulsación larga para volver a la espera. Lo primero que preguntaron fue cómo volver atrás, y la respuesta, mantener el botón apretado, les pareció sencilla. Es la primera evidencia con usuarios ciegos de que los gestos calibrados por el equipo (sec. 7.2.7) son utilizables, aunque sus tiempos no se midieron. En conjunto, los participantes encontraron el prototipo fácil de usar, con un solo botón y el interruptor de encendido como únicos controles.

Dos decisiones de diseño recibieron una valoración que el equipo no había anticipado. La primera es que el dispositivo se vincula con el teléfono una sola vez, por ejemplo en la casa, y desde entonces se conecta solo cada vez que se enciende (sec. 7.5.10). Los participantes destacaron que eso les evita sacar el teléfono en la calle, algo que prefieren no hacer por seguridad, y que poder configurarlo en el hogar tiene valor en sí mismo. La segunda es que el auricular no se introduce en el oído, lo que también señalaron como un acierto.

Las críticas al hardware fueron coincidentes y, en su mayoría, ya conocidas por el equipo. La principal fue el brazo del auricular, que no apoya de forma ergonómica: roza la parte superior de la oreja derecha y, con el tiempo, molesta. Gabriela agregó que los lentes le quedaban flojos y no se enganchaban bien en esa oreja, y sugirió una patilla más curva. La segunda crítica fue el audio, que se oía con dificultad. La causa estaba en el último eslabón de la cadena: a la salida del amplificador y del filtro (sec. 7.2.2) se conectó un auricular común en lugar del transductor de conducción ósea del diseño, y el equipo ya había comprobado que con un parlante de mejor cono el audio se oye mejor, de modo que la dificultad se debe en buena parte al parlante usado. La tercera fue el peso. El prototipo es, como tal, más grande y más pesado que lo deseable, con 96,6 g sobre una sola patilla (sec. 7.2.8), y en esta prueba se sumaba el de los lentes con cámara usados para la grabación, por lo que el peso que percibieron los participantes fue el del conjunto y no sólo el del dispositivo. Los participantes lo entendieron como propio de un prototipo armado con piezas de propósito general.

Después de la prueba, Gabriela envió al equipo sus impresiones en dos mensajes de voz, de los que surgen tres observaciones más sobre el uso diario. La primera es que algunas personas oyen mejor de un oído que del otro, y que en la parada los ómnibus pasan por la derecha, que es también el lado con más ruido, por lo que convendría ofrecer el dispositivo para cualquiera de las dos patillas. La segunda es qué ocurre con el dispositivo al subir al ómnibus: si los lentes se pliegan, dónde se guardan y si el botón puede apretarse dentro de una mochila; sugirió un estuche. La tercera es cómo y dónde se carga la batería, algo que no se le explicó en la prueba. Por último, insistió en que prefiere que el audio salga del propio dispositivo y depender lo menos posible del teléfono, porque estar pendiente de dos aparatos conectados le resulta estresante. Esa preferencia confirma la valoración de la vinculación única con el teléfono, pero también marca un límite del diseño actual, en el que el teléfono sigue siendo necesario para el modo supermercado y para la configuración.

La telemetría registró además el estado de la batería, que pasó de 65% a las 17:25 a 6% a las 18:10, con el modo ómnibus activo la mayor parte del tiempo. Son unos 59 puntos en 45 minutos, lo que equivale a unos 75 minutos de uso continuo con la carga completa, dentro de la estimación de 1 a 1,6 horas de la sec. 7.2.4. La temperatura que informa la placa llegó a 60,1 °C. Ambas cifras son lecturas del propio dispositivo y no de un instrumento externo, pero son la primera medición de la autonomía en uso real. El porcentaje se calcula a partir de la tensión de la celda (sec. 7.2.4), que cae bajo carga, por lo que la extrapolación es aproximada.

### 9.8.2 El modo ómnibus en la parada

Los dos participantes consideraron que el sistema detectaba bien los ómnibus. Entre las 17:29 y las 18:00 el dispositivo anunció 20 líneas: 19 con su número (103 cinco veces, 404 y 110 tres veces cada una, 100 y 546 dos veces cada una, y 102, 105, 115 y 300 una vez) y una sólo con el destino, porque el número no se leyó. Cada anuncio necesitó una mediana de tres lecturas del cartel, con un mínimo de una y un máximo de seis. El equipo, que estaba en la parada, verificó cada anuncio en el momento contra el cartel del ómnibus: los 20 fueron correctos, por lo que en esta prueba ningún anuncio llevó a confundir una línea con otra (RNF-03). Con 20 aciertos en 20, el intervalo de confianza del 95% (Clopper-Pearson) de la precisión de los anuncios va de 83% a 100%. Según la observación del equipo, el sistema detectó todos los ómnibus que pasaron y anunció la línea de todos los del sistema metropolitano. Quedaron sin línea tres vehículos, y en ninguno el comportamiento llevaría a subir a un ómnibus equivocado. Un servicio expreso recibió sólo el aviso de que se acercaba un ómnibus; como no se detiene en esa parada, no hacía falta su línea. Un ómnibus con destino “7A”, al parecer de una empresa privada fuera del catálogo, no tuvo su línea anunciada, porque el sistema sólo anuncia lo que el catálogo confirma (RNF-03). Por último, el detector tomó un camión por un ómnibus: es el único error observado, un aviso de presencia falso, sin línea. Las cifras describen una sola tarde y una sola parada, y la exhaustividad surge de la observación del equipo, no de un conteo registrado de los vehículos que pasaron.

En la parada, Gabriela dudó entre que el aviso llegara con el ómnibus lejos o cerca. En sus mensajes posteriores lo precisó: el aviso de que se acerca un ómnibus, que llega con el vehículo a una cuadra, le da el tiempo que necesita, y lo que pediría es que la línea se anunciara enseguida después de ese aviso, porque si llega con el ómnibus a dos o tres metros ya no hay tiempo de hacerle una seña. Mientras tanto, su estrategia sería hacerle la seña igual y, cuando se acerque, indicarle al conductor si es o no la línea que espera. La diferencia entre los dos avisos tiene una causa física. El ómnibus se detecta antes porque ocupa una parte grande de la imagen, mientras que a esa distancia los caracteres del cartel ocupan pocos píxeles y no se pueden leer, aun con el zoom digital (sec. 9.4.4). Leer la línea desde más lejos requiere aprovechar la resolución completa del sensor, que la Zero 2 W no soportó (sec. 9.4.4), o una cámara de mayor resolución o con zoom óptico, que sería más cara y probablemente no tendría el detector dentro del sensor, como el IMX500 de la cámara actual (sec. 7.2.6). Gabriela sugirió también probar el sistema caminando, por ejemplo cuando llegan dos o tres ómnibus en fila y la persona se desplaza hacia el segundo. Su descripción de cómo resuelve hoy la espera explica el valor del sistema: cuando está sola o es de noche, hace señas a todos los ómnibus que llegan, pregunta la línea y, si no es la suya, el ómnibus sigue. Saber de antemano qué línea se acerca le simplifica esa espera. Cuando hay más gente en la parada suele preguntar a quienes esperan, y señaló que el dispositivo también le serviría en ese caso. Luciano coincidió con las críticas al hardware y quedó conforme con el reconocimiento. En sus mensajes, Gabriela calificó la propuesta como muy valiosa tal como está, preguntó por su costo y sugirió un convenio con la UNCU para que el dispositivo llegue a otras personas ciegas. Es la primera evidencia directa de la utilidad del modo ómnibus para una persona ciega, y confirma la necesidad que había surgido del cuestionario y de la entrevista (sec. 2.1).

### 9.8.3 El modo supermercado

Con Luciano se probó después el modo supermercado frente a las góndolas, y aparecieron dos problemas que las pruebas del equipo no habían mostrado. El primero es el encuadre: los integrantes del equipo, que ven, orientan el producto hacia la cámara sin pensarlo, mientras que Luciano necesitó un período de adaptación para aprender a sostenerlo frente a ella. El segundo es el fondo: con el producto en la mano y la góndola detrás, el sistema anunció varias veces un producto de la góndola y no el que Luciano sostenía. La solución improvisada fue sostenerlo con el piso de fondo, donde no hay otros productos. El problema corresponde al objetivo opcional de selección por señalamiento (sec. 2.4.3), que no se implementó.

En el supermercado se hicieron 17 lecturas, 3 con el modelo de Groq y 14 con el modelo por defecto. De estas últimas, 12 se hicieron con un producto delante y nombraron un producto, por ejemplo “arroz Gallo, blanco” o “aceite Cañuelas, girasol”, con una mediana de 2.142 ms en la consulta al modelo, en línea con la de la Tabla 43. Según la verificación que el equipo hizo en el momento, las 12 identificaron correctamente un producto que estaba en la imagen: 9 nombraron el que Luciano sostenía y las otras 3, un producto de la góndola de atrás, bien identificado pero distinto del que se quería consultar. Ninguna lectura confundió un producto con otro; los tres desaciertos corresponden al problema del fondo descrito arriba. En las otras dos lecturas la cámara había tomado, sin querer, la cara de un integrante del equipo, sin ningún producto delante, por lo que no cuentan para el acierto. En ellas el modelo devolvió el texto “null” en lugar de un valor nulo, y la aplicación lo pronunció como si fuera el nombre del producto. El defecto se corrigió después de la prueba: la aplicación trata ese texto como un campo vacío y dice la frase fija “Elemento no reconocible” (PR #159). En otra lectura, la de un vino, el modelo invirtió la marca y el detalle. Antes, en la parada, el modelo de Groq había alcanzado su límite de cuota en cinco lecturas consecutivas, como anticipaba la medición de la sec. 7.4.2. El producto real de cada lectura no quedó registrado de forma sistemática, sino en la verificación del momento, y doce lecturas no alcanzan para estimar una tasa de acierto con un margen estrecho; el resultado coincide, de todos modos, con lo que el equipo observó en sus propias pruebas con el producto aislado frente a la cámara, y con la medición de la sec. 9.5, en la que el sistema identificó correctamente 15 de 17 productos.

El tiempo de respuesta sí quedó registrado de punta a punta, desde que la aplicación recibe el doble clic del botón hasta que tiene el resultado para decirlo. Con el modelo por defecto, la mediana fue de 2,4 segundos (14 lecturas, entre 1,8 y 3,8 s), y con el modelo de Groq, de 1,6 segundos (3 lecturas, entre 1,5 y 3,3 s). La medición no incluye la llegada del gesto por BLE ni la voz. Ambos quedan dentro del objetivo de 3 a 4 segundos que el equipo se había fijado (RNF-02) y confirman, de forma exploratoria, la estimación por etapas de la sec. 9.5. Los participantes no percibieron la espera como un problema. Cuando el equipo le planteó a Luciano la posibilidad de elegir entre un modelo más rápido, con un límite de uso bajo, y el modelo por defecto, sin ese límite, consideró que esa opción era un acierto; hoy el selector de modelo sólo está en el modo desarrollo de la aplicación (sec. 7.5.8).

### 9.8.4 Alcance de las pruebas

La prueba es exploratoria y su alcance es limitado. Participaron dos personas, una de ellas vinculada al proyecto desde el relevamiento inicial, en una sola parada y una sola tarde, sin tareas definidas de antemano y, en el supermercado, con el producto real verificado en el momento y no registrado de forma sistemática. Sus resultados no son representativos del colectivo ni alcanzan para estimar la precisión con un margen de error estrecho (con 20 aciertos en 20, el intervalo de confianza del 95% de la precisión de los anuncios va de 83% a 100%, sec. 9.8.2), pero aportan lo que ninguna otra evaluación del proyecto podía aportar: los primeros anuncios de línea verificados en una parada real, todos correctos y sin ómnibus del sistema metropolitano omitidos, la valoración de personas ciegas sobre la utilidad del modo ómnibus, la confirmación de que el esquema de gestos se aprende con facilidad y tres problemas concretos, la ergonomía del brazo del auricular, el producto del fondo en la góndola y el aprendizaje del encuadre, que se retoman en el capítulo 11.

## 9.9 Cumplimiento de los requisitos

La Tabla 45 presenta el estado de cada requisito de la sec. 2.3 al cierre de este informe y la evidencia que lo respalda. Un requisito figura como cumplido cuando está implementado y verificado por el equipo, y como cumplido en laboratorio cuando la verificación se hizo sólo con videos o imágenes y no en el entorno real de uso. Los requisitos no fijan un umbral cuantitativo; “cumplido” indica que la función existe y se verificó, no que alcance una tasa determinada. La prueba exploratoria con dos usuarios ciegos (sec. 9.8) aporta evidencia sobre algunos de ellos, en particular los gestos del botón; una evaluación sistemática con usuarios puede modificar varios más, sobre todo los que dependen de la percepción del usuario.

Tabla 45: Estado de los requisitos al cierre del informe.

| **Código** | **Estado** | **Evidencia** |
|---|---|---|
| RF-01 | Cumplido | Modo vigilancia probado en la placa contra videos (sec. 7.3.9 y 9.4.3) y en una parada real, donde detectó todos los ómnibus que pasaron y tomó un camión por un ómnibus una vez (sec. 9.8.2) |
| RF-02 | Cumplido | Lectura completa de 87,5% con el detector entrenado en CPU, no con el del dispositivo (sec. 9.4.2); en la calle, el cartel se leyó tarde antes del zoom y con tiempo después; en la prueba con usuarios, 20 anuncios, los 20 correctos según la verificación en la parada (sec. 9.4.4 y 9.8.2) |
| RF-03 | Cumplido en laboratorio | Selección por área de la caja delimitadora (sec. 7.3.1); no se midió con varios ómnibus reales |
| RF-04 | Cumplido en una primera medición; sin conjunto de evaluación representativo | Quince de quince lecturas correctas sobre una sola imagen; 15 de 17 productos identificados correctamente con el dispositivo y 5 de 5 objetos que no son alimentos rechazados (sec. 9.5); en la prueba con usuarios, las 12 lecturas con un producto delante identificaron correctamente un producto de la imagen, 9 el que el usuario sostenía y 3 uno de la góndola de atrás, según la verificación del equipo en el momento (sec. 9.8.3) |
| RF-05 | Cumplido | Treinta gestos sin errores (sec. 9.6); calibrado con personas videntes; dos usuarios ciegos aprendieron el esquema sin dificultad (sec. 9.8.1) |
| RF-06 | Cumplido | sec. 7.1.2 |
| RF-07 | Cumplido | sec. 7.2.4 y 7.5.5 |
| RF-08 | Cumplido | sec. 7.5.5 y 7.5.10; verificado con iPhone; en Android existe la compilación de la aplicación, pero no se probó con el dispositivo |
| RF-09 | Cumplido | sec. 7.5.4 y 7.5.6 |
| RF-10 | No cumplido en el modo producto | La imagen sólo se muestra en el modo desarrollo, como herramienta del equipo (sec. 7.6.4) |
| RNF-01 | Cumplido | Detección en el sensor y OCR en la placa, sin conexión (sec. 7.3.2 y 7.2.6) |
| RNF-02 | Cumplido en la mediana con salida por el teléfono, sin contar el gesto por BLE ni la voz (sec. 9.8.3); fuera del objetivo con salida por el dispositivo según la suma de medianas (sec. 9.5) | En la prueba con usuarios, mediana de 2,4 s con el modelo por defecto y de 1,6 s con el de Groq, desde la llegada del doble clic hasta el resultado (sec. 9.8.3); con salida por el dispositivo, unos 4,6 s según la suma de medianas por etapa (sec. 9.5) |
| RNF-03 | Cumplido en el modo ómnibus; parcial en el modo supermercado | Sólo se anuncia lo que el catálogo confirma (sec. 7.3.8 y 7.3.9), y los 20 anuncios de la prueba con usuarios fueron correctos (sec. 9.8.2); en el modo supermercado se anunciaron productos del fondo y, hasta el PR #159, el texto “null” (sec. 9.8.3) |
| RNF-04 | Cumplido | sec. 7.1.2 |
| RNF-05 | Parcial | Contraste verificado de forma automatizada (sec. 9.7.1); sin pruebas con usuarios de lectores de pantalla |
| RNF-06 | Cumplido | Ninguna credencial en los paquetes distribuidos desde el 23 de noviembre de 2026 (sec. 7.1.6 y 9.7.5) |
| RNF-07 | Cumplido | Unos USD 0,0003 por lectura (sec. 7.4.2) |
| RNF-08 | Cumplido | sec. 7.5.4 y 7.6.3 |
| RNF-09 | Cumplido; autonomía observada de unos 75 minutos | sec. 7.2.4 y 7.2.8; lectura de la batería durante la prueba con usuarios (sec. 9.8.1) |
| RNF-10 | Parcial | La evidencia se guarda en un almacenamiento privado, restringido al equipo, y debe retirarse antes de una versión pública (sec. 8.6.3 y 5.7); no se hizo un análisis formal de cumplimiento de la ley. Para una versión pública queda definir la base legal del tratamiento y, si corresponde, inscribir la base de datos ante la Unidad Reguladora y de Control de Datos Personales |
| RNF-11 | Cumplido | Costo de reproducción de 132,92 USD con la placa a su precio oficial de lista, y de 217,87 USD con el precio pagado en Uruguay (sec. 7.2.9); la comparación con los productos comerciales se presenta en el cap. 10 |

Los resultados de la Tabla 45 permiten revisar también los objetivos específicos de la sec. 2.4.2. Se cumplieron los de diseñar la arquitectura, construir el dispositivo físico, implementar la captura y el procesamiento de imágenes en los dos casos de uso, desarrollar la retroalimentación auditiva e integrar el dispositivo con la aplicación móvil: el prototipo funciona de punta a punta en los dos modos (cap. 7) y se usó en una parada y en un supermercado (sec. 9.8), con la salvedad de que, con un auricular común en lugar del transductor del diseño, la voz del dispositivo se oyó con dificultad (sec. 9.8.1). El de entrenar e integrar modelos para los objetos definidos se cumplió para el modo ómnibus, cuyo detector se entrenó en CPU y se reentrenó en la V100 (sec. 7.3.4 y 9.4.1); el modo supermercado usa un modelo de nube de propósito general, elegido por comparación y sin ajuste (sec. 7.4.2). El criterio de priorización entre varios ómnibus se cumplió en parte: está implementado, con la selección del vehículo de mayor área (sec. 7.3.1), pero no se midió con varios vehículos reales. El de evaluación también se cumplió en parte: en el modo ómnibus, la precisión y el tiempo se midieron sobre conjuntos de datos y en el dispositivo, pero la configuración que corre en el dispositivo no se evaluó sobre el conjunto de evaluación (sec. 9.4.1); en el modo supermercado se midieron el tiempo de respuesta y una primera tasa de acierto con el dispositivo, 15 de 17 productos, y el acierto se observó también en la prueba con usuarios, con 9 de 12 lecturas sobre el producto sostenido y las otras 3 sobre uno del fondo, pero no se midió sobre un conjunto representativo (sec. 9.5 y 9.8.3). La utilidad para el usuario se evaluó en una única prueba exploratoria con dos personas (sec. 9.8 y 9.10.4). El único objetivo opcional, la selección por señalamiento (sec. 2.4.3), no se implementó.


## 9.10 Amenazas a la validez

El prototipo funciona de punta a punta en el laboratorio y en tres pruebas en la calle, una de ellas con usuarios ciegos. Esta sección reúne las razones por las que los resultados anteriores pueden no reflejar su desempeño en el uso real, agrupadas según el tipo de amenaza, para que cada cifra del capítulo se lea con su alcance.

### 9.10.1 Validez externa: del laboratorio a la calle

La amenaza principal es que el modo ómnibus se evaluó en su entorno de uso en pocas condiciones. Las tasas de acierto provienen de imágenes extraídas de videos de redes sociales y de Roboflow, y los tiempos, de videos reproducidos en una pantalla. Las pruebas en la calle mostraron que, sin zoom, el cartel se leía con el ómnibus prácticamente encima, y que con zoom el sistema anuncia la línea con tiempo; en la prueba con usuarios ciegos los 20 anuncios fueron correctos (intervalo de confianza del 95% de la precisión de los anuncios, de 83% a 100%), ningún ómnibus del sistema metropolitano quedó sin anunciar y el único error fue tomar un camión por un ómnibus (sec. 9.4.4 y 9.8.2). Son, sin embargo, una sola parada y una sola tarde, sin medir la distancia del anuncio. En una parada real influyen la distancia, el ángulo, la velocidad del vehículo, la luz del día o de la noche, los reflejos y la oclusión por otros vehículos o personas, ninguno de los cuales está representado de forma controlada en el conjunto de evaluación. Repetir la prueba en otras paradas, de noche y con otras condiciones de luz, registrando cada vehículo que pasa y a qué distancia se anuncia, con y sin zoom, es la evaluación pendiente más importante del proyecto.

La configuración que corre en el dispositivo tampoco es la que se evaluó. Las tasas de acierto del pipeline corresponden al detector entrenado en CPU, en precisión flotante y en la computadora de desarrollo. El dispositivo usa el detector reentrenado en la V100, cuantizado a 8 bits y ejecutado en el sensor, y ni la evaluación del pipeline con ese detector ni el costo en precisión de la cuantización se pudieron medir (sec. 9.4.1). La precisión de lo que efectivamente anuncia el dispositivo sólo se conoce, por lo tanto, por los 20 anuncios de la prueba con usuarios, todos correctos (sec. 9.8.2): un resultado alentador, pero de una muestra demasiado chica y de una sola parada para estimarla.

El modo supermercado tiene la misma limitación de forma más marcada: su precisión se midió sobre una imagen favorable y sobre 17 productos elegidos por el equipo, con un intervalo de confianza amplio, y se observó en una prueba exploratoria de doce lecturas, sin un conjunto representativo (sec. 9.5), y esa prueba en un supermercado real mostró que, con la góndola de fondo, el sistema puede anunciar un producto distinto del que el usuario sostiene (sec. 9.8.3). Además, el reconocimiento de líneas con letras, propias de la periferia, prácticamente no está medido, y las líneas fuera del sistema metropolitano no se anuncian (sec. 7.3.13), por lo que los resultados describen mejor el centro de Montevideo que las zonas donde el procesamiento local más se justifica.

### 9.10.2 Validez interna: cómo se construyeron los conjuntos

El conjunto de evaluación del modo ómnibus tiene 117 imágenes, pero 103 provienen de sólo tres videos (32, 45 y 26 imágenes). Los cuadros de un mismo video son muy parecidos entre sí, porque muestran los mismos ómnibus, con la misma luz y desde el mismo lugar, de modo que el tamaño efectivo de la muestra es mucho menor que 117 y los porcentajes tienen una incertidumbre mayor que la que sugiere ese número. Con 48 imágenes con número esperado, además, cada imagen vale 2,1 puntos porcentuales.

La versión 7 del conjunto de entrenamiento conservó la partición de la versión 6: ninguna fotografía cambió de partición, y las 255 nuevas se repartieron en 199 de entrenamiento, 38 de validación y 18 de prueba. Las 14 imágenes del conjunto de evaluación tomadas de Roboflow, que forman la partición de prueba de la versión 6, tampoco se usaron, por lo tanto, para entrenar el detector reentrenado. Las métricas de validación de ese detector están sesgadas a favor, porque con esa partición se eligió la mejor época; por eso los detectores se compararon sobre la partición de prueba de la versión 7, que ninguno usó (sec. 9.4.1). Esa partición es chica, 32 imágenes con 31 carteles (24 en las 14 imágenes de la versión 6 y 7 en las 18 nuevas), de modo que cada cartel vale algo más de 3 puntos de exhaustividad.

La sec. 3.1.1 advierte que una decisión tomada mirando el resultado sobre la partición de prueba sesga esa medición. El proyecto lo respetó sólo en parte. El margen vertical del recorte se eligió sobre el propio conjunto de evaluación, por lo que su efecto está sesgado a favor, aunque es pequeño (0,7 puntos, sec. 7.3.6); los márgenes laterales y los umbrales de la lógica de anuncio, en cambio, deliberadamente no se ajustaron contra ese conjunto (sec. 7.3.6 y 7.3.9). Las reglas del catálogo se desarrollaron mirando errores observados en la placa y en el conjunto, por lo que su mejora sobre el destino, con el detector de dos etapas, de 76,8% a 89,3%, también puede estar sobreestimada.

### 9.10.3 Validez de constructo: si se mide lo que importa

Las tasas de acierto miden si el sistema lee bien un cartel en una imagen, pero no si el usuario sube al ómnibus correcto. Entre una y otra cosa intervienen el momento del anuncio, que puede llegar tarde (sec. 9.4.4), el seguidor de objetos, que puede romper la identidad de un vehículo cuando la persona gira la cabeza (sec. 7.3.9), y la decisión de anunciar o no una lectura dudosa. El ciclo completo del modo supermercado se midió sólo en la prueba exploratoria con usuarios, con salida por el teléfono y sin incluir el gesto por BLE ni la voz (sec. 9.8.3); con salida por el dispositivo se estimó sumando medianas de etapas (sec. 9.5). Y varias decisiones de interacción son hipótesis del equipo que la prueba con usuarios no llegó a validar: el orden de la frase del producto (sec. 7.4.3), los tiempos del botón, calibrados con personas videntes y con otro pulsador (sec. 7.2.7), cuyo esquema sí resultó fácil de aprender pero cuyos tiempos no se midieron (sec. 9.8.1), y el presupuesto de 3 a 4 segundos (RNF-02), cuya espera los participantes no percibieron como un problema, pero que no se validó de forma sistemática. La prueba mostró además que la distancia a la que conviene avisar de un ómnibus es una preferencia del usuario y no un parámetro único (sec. 9.8.2).

### 9.10.4 Lo que no se evaluó

La utilidad del prototipo para el usuario se evaluó en una única prueba exploratoria con dos personas ciegas (sec. 9.8), sin tareas definidas y sin un registro sistemático del producto real en el supermercado, por lo que el objetivo específico de evaluarla (sec. 2.4.2) se cumple sólo en parte. La autonomía de la batería se conoce por una estimación a partir de mediciones de terceros (sec. 7.2.4) y por la lectura del propio dispositivo durante esa prueba, unos 75 minutos (sec. 9.8.1), sin un medidor externo. El audio, con el amplificador y el filtro, tiene un volumen suficiente evaluado de oído por el equipo, sin medición de nivel sonoro, y conserva un ruido de fondo propio del PWM (sec. 7.2.2); en la prueba con usuarios, con un auricular común como parlante, se oyó con dificultad (sec. 9.8.1). El dispositivo sólo se probó con iPhone: la aplicación tiene una compilación para Android, pero no se probó con el dispositivo.

### 9.10.5 Limitaciones del prototipo que condicionan su uso

Algunas limitaciones no afectan la validez de las mediciones pero sí el uso del prototipo fuera del desarrollo. El modo supermercado depende de la nube y no tiene respaldo local (sec. 7.4.6). La evidencia del modo ómnibus son fotografías de la vía pública que pueden contener personas y matrículas, es decir, datos personales; su uso se limita al desarrollo y debe retirarse antes de cualquier versión pública (sec. 8.6.3). Existe una única unidad, con la clave de su red local fija y el servidor HTTP sin autenticación (sec. 7.2.3). La carcasa es un prototipo impreso en PLA, del tamaño que impone una placa de propósito general con su módulo de alimentación (sec. 7.2.8).

Las líneas de trabajo que permitirían superar estas limitaciones se presentan en el capítulo 11.
