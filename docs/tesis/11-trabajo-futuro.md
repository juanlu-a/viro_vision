# 11. Trabajo futuro

Este capítulo reúne las líneas de trabajo que surgen de las limitaciones del prototipo (sec. 9.10) y de los objetivos que quedaron fuera del alcance del proyecto. Se agrupan en seis ejes: el hardware, la amplificación del audio, el reconocimiento de líneas de ómnibus, el reconocimiento de productos, los objetivos opcionales y la preparación del sistema para su uso real.

## 11.1 Hardware

El tamaño y el peso del dispositivo actual están determinados por componentes de propósito general: una Raspberry Pi Zero 2 W, un módulo de alimentación que se apila sobre ella con sus propios conectores, separadores y tornillos, y una cámara unida por un cable plano. La carcasa mide 89,2 × 28,5 × 39,8 mm sin el brazo del auricular (sec. 7.2.8) y buena parte de ese volumen corresponde a conectores, separadores y espacios de montaje que el dispositivo no necesita. El paso siguiente es diseñar una placa dedicada, que integre en un solo circuito el procesador (o un módulo de cómputo compacto), la gestión de la batería, la salida de audio y el pulsador, y que reciba la cámara sin el recorrido actual del cable. Con ella el dispositivo podría ser más liviano y compacto, y la carcasa podría diseñarse en torno a la forma de la patilla y no del conjunto de placas. El peso fue una de las observaciones de los dos usuarios ciegos que probaron el prototipo (sec. 9.8.1), aunque en esa prueba incluía el de los lentes con cámara usados para grabarla.

La otra observación de esos usuarios sobre el hardware, y la principal, fue el brazo del auricular, que roza la parte superior de la oreja derecha y molesta con el uso. Su rediseño debe partir de la forma de la oreja y no sólo de la posición del transductor, con un brazo ajustable o un apoyo detrás de la oreja, una patilla más curva que enganche mejor, y probarse con el transductor de conducción ósea del diseño, en lugar del auricular común que se usó como parlante en la prueba (sec. 9.8). La carcasa debería ofrecerse para cualquiera de las dos patillas, porque hay personas que oyen mejor de un oído y porque en la parada el lado de la calle es el más ruidoso. Para el uso diario falta además resolver cómo se guarda el dispositivo al subir al ómnibus: unos lentes plegables, un estuche y un bloqueo que impida que el botón se apriete dentro de una mochila.

La autonomía estimada con la batería actual de 1.000 mAh es de 1 a 1,6 horas de uso activo (sec. 7.2.4), y en la prueba con usuarios la lectura de la propia placa indicó unos 75 minutos con el modo ómnibus activo (sec. 9.8.1), lo que alcanza para pruebas pero no para una jornada. Una celda de 2.000 mAh duplicaría la autonomía estimada, a cambio de unos 16 g más (el prototipo pasaría de 96,6 a unos 113 g); con una placa dedicada, el espacio liberado podría destinarse a una batería mayor sin aumentar el tamaño total. Antes de elegirla conviene medir el consumo real con un medidor en serie, que reemplace las estimaciones de terceros con las que se trabajó.

La salida de audio del prototipo se genera por PWM y pasa por un amplificador analógico con un filtro a la entrada. Funciona, pero conserva un ruido de fondo propio del PWM; su reemplazo por una salida digital se presenta en la sec. 11.2.

Para un uso diario, queda evaluar materiales más resistentes que el PLA para la carcasa.

## 11.2 La salida de audio del dispositivo

La evolución de la salida de audio se describe en la sec. 7.2.2 y en el ADR 0012: de la conexión del transductor al pin de la placa, con un volumen insuficiente para la calle, al amplificador PAM8403 con un filtro RC de dos etapas a la entrada, incorporado el 18 de noviembre de 2026. El resultado es una voz inteligible, con el volumen del dispositivo fijado al máximo (sec. 7.2.2); en la prueba con usuarios, con un auricular común en lugar del transductor, se oyó con dificultad (sec. 9.8.1). Las alternativas evaluadas para la amplificación se resumen en la Tabla 46; las cifras provienen de hojas de datos y de vendedores, y están pendientes de medición propia.

Tabla 46: Alternativas evaluadas para la salida de audio del dispositivo.

| **Alternativa** | **Entrada** | **Potencia máxima en 4 ohmios** | **Consumo en reposo** | **Tamaño** | **Observaciones** |
|---|---|---|---|---|---|
| Salida directa | PWM | ~0,16 mW | nulo con el PWM detenido | dos componentes | menor consumo, volumen bajo |
| Seguidor complementario de dos transistores | PWM | 5 a 18 mW | nulo | cuatro componentes | 15 a 20 dB más que la salida directa |
| LM386 | analógica | unos cientos de mW (clase AB) | ~4 mA más el indicador luminoso | grande | menos eficiente; su ganancia de 200 amplifica el ruido del PWM |
| PAM8403, módulo mini (actual) \[109\] | analógica | ~3 W (clase D) | ~10 mA | 21 × 18 × 3,4 mm | disponible en Uruguay; requiere filtro de entrada; amplifica el ruido de cuantización del PWM |
| PAM8302 | analógica | ~2,5 W (clase D) | ~4 mA | 15 × 20 mm | sin oferta local encontrada |
| MAX98357A | digital (I²S) | ~3,2 W (clase D) | ~2,4 mA; menos de 1 µA apagado | 18 × 19 mm | elimina el ruido del PWM; importado |
| Circuito original de los auriculares | Bluetooth o USB | suficiente | alto | similar al de la placa | descartado: el amplificador está integrado en un chip que incluye radio, cargador y lector de tarjetas |

Lo que queda pendiente es el ruido de fondo. Parte del ruido del PWM es ruido de cuantización que cae dentro de la banda de la voz y que ningún filtro elimina sin eliminar también la voz. Sólo desaparece con una salida digital, por I²S. Hay dos formas de obtenerla. La primera es el MAX98357A, que reúne en un módulo de 18 × 19 mm el conversor y un amplificador clase D, y cuya entrada de apagado permite que el dispositivo lo active sólo al hablar, con un consumo en reposo de unos 2,4 mA, menor que el del PAM8403 actual. La segunda es un conversor PCM5102A delante del mismo PAM8403, que aprovecha el amplificador ya instalado a cambio de un módulo y varias conexiones más. En ambos casos el bus I²S usa los pines que hoy ocupa la salida PWM: el GPIO 18 pasa a ser el reloj de bit (BCLK), el GPIO 19 el reloj de trama (LRCLK) y el GPIO 21 la línea de datos (DIN). La integración consiste en retirar el filtro, cablear el módulo y reemplazar una línea de la configuración de arranque. El espacio interior de la carcasa, con el cuerpo definitivo (v0.29), alcanzó con justeza para el amplificador y el filtro; si se reimprimiera, convendría reservar de forma explícita el lugar del módulo de audio.

En todas las alternativas el consumo mientras el dispositivo habla crece con el volumen, del orden de 0,1 a 0,5 W según la estimación del ADR 0012. Queda pendiente medirlo junto con el consumo general de la placa (sec. 7.2.4).

## 11.3 Reconocimiento de líneas de ómnibus

La prioridad es evaluar el sistema en condiciones reales. Esto implica construir un conjunto de evaluación con fotografías tomadas por el propio dispositivo en paradas reales, a partir de la evidencia que ya registra el modo ómnibus (sec. 7.3.9), y realizar la prueba en la calle con y sin zoom digital, midiendo a qué distancia se anuncia la línea (sec. 7.3.10). Sobre ese conjunto debe evaluarse el pipeline completo con el detector reentrenado en la GPU V100 y medirse el costo de la cuantización a 8 bits, con el contenedor del fabricante ya preparado (sec. 9.4.1).

La cobertura debe extenderse a las zonas donde el procesamiento local es más necesario. En la periferia de Montevideo esto significa incorporar al entrenamiento y a la evaluación carteles de líneas con letras, que el sistema admite pero cuyo reconocimiento aún no se midió de forma suficiente (sec. 7.3.13). En el interior y en las líneas suburbanas e interdepartamentales significa, además, ampliar el catálogo con los datos de otras empresas y departamentos, y generar los anuncios pregrabados correspondientes; sin esa ampliación, el sistema no anuncia esas líneas aunque lea el cartel.

La relación de aspecto mínima que se exige al cartel frontal (2,0) descarta el 28% de los carteles etiquetados en el conjunto de entrenamiento, entre ellos carteles frontales fotografiados en ángulo o con el destino en dos renglones (sec. 7.3.1). Queda por medir en el conjunto de evaluación cuántas lecturas se ganan al bajarlo y cuántos carteles laterales se cuelan.

El pedido principal de la prueba con usuarios fue que la línea se anuncie antes, poco después del aviso de que se acerca un ómnibus (sec. 9.8.2). Con la cámara actual el cartel se vuelve legible bastante después de que el ómnibus se detecta, por lo que adelantar el anuncio requiere aprovechar la resolución completa del sensor, que la Zero 2 W no soportó (sec. 9.4.4), o evaluar una cámara de mayor resolución o con zoom óptico, que sería más cara y probablemente no tendría el detector dentro del sensor, como el IMX500 actual (sec. 9.8.2). La distancia del aviso de presencia, en cambio, podría ajustarse en la aplicación, como un umbral del tamaño del ómnibus en la imagen a partir del cual se anuncia. Queda además probar el sistema mientras la persona camina, por ejemplo con varios ómnibus en fila.

Si la prueba en la calle muestra que el límite está en el detector, que desde lejos no encuentra el cartel, el zoom puede extenderse a la zona de entrada del detector, para que el sensor también analice el ómnibus detectado con mayor resolución (sec. 7.3.10).

## 11.4 Reconocimiento de productos

El modo supermercado necesita un respaldo local que cumpla por completo la garantía del ADR 0001 (sec. 7.4.6). El candidato es un modelo multimodal pequeño ejecutado en el teléfono, por ejemplo de la familia Gemma, cuya precisión y latencia deben evaluarse sobre productos reales (sec. 7.4.6). Esa evaluación requiere el conjunto de evaluación con la canasta básica fotografiada por el propio dispositivo, que permitirá además comparar los modelos de nube con métricas reproducibles (sec. 7.4.5).

La prueba en un supermercado real con un usuario ciego mostró dos problemas que deben resolverse antes que cualquier ampliación (sec. 9.8.3). El primero es que, con la góndola de fondo, el sistema puede anunciar un producto de la góndola en lugar del que el usuario sostiene. Una primera mitigación, de bajo costo, es indicar al modelo que priorice el objeto en primer plano o en la mano y que, si no hay uno, lo diga; la solución completa es la selección por señalamiento (sec. 11.5). El segundo es el encuadre: una persona ciega necesita aprender a sostener el producto frente a la cámara, y el sistema podría ayudarla con una guía de uso y con una respuesta que indique cuándo el producto está fuera de cuadro o demasiado cerca.

El alcance puede ampliarse de los alimentos al resto de los productos de supermercado, como los de limpieza e higiene personal, en los que confundir un producto con otro tiene consecuencias para la salud. La ampliación requiere ajustar la instrucción al modelo y verificar que se mantengan la precisión y el tiempo de respuesta.

## 11.5 Objetivos opcionales

Quedan como trabajo futuro dos funcionalidades que no se implementaron: el único objetivo opcional del proyecto, la selección por señalamiento (sec. 2.4.3), y la lectura de etiquetas.

La primera es la selección por señalamiento: que, ante varios productos en la imagen, el sistema anuncie sólo el que el usuario señala o toca con el dedo índice. Requiere detectar la mano y la punta del dedo en la imagen y relacionarla con el producto más cercano, y reduce la cantidad de información que el usuario debe escuchar en una góndola con muchos productos.

La segunda es la lectura de etiquetas mediante OCR, para obtener información complementaria del producto, como la variedad, el sabor, la presentación o la fecha de vencimiento. En parte ya la resuelve el modelo de visión, que devuelve un campo de detalle (sec. 7.4.3), pero una lectura dedicada permitiría responder preguntas concretas sobre la etiqueta y funcionar sin conexión. Junto a la fecha de vencimiento podría leerse el precio en la etiqueta de la góndola; su dificultad está en asociar cada etiqueta al producto que le corresponde, porque la etiqueta está en el estante y no en el envase, y en una góndola suele haber varias contiguas.

## 11.6 Preparación para el uso real

La prueba exploratoria con dos personas ciegas (sec. 9.8) confirmó la utilidad del modo ómnibus, con los 20 anuncios de línea correctos, y que el esquema de gestos se aprende con facilidad. Antes de ampliar el uso del sistema, deben realizarse pruebas de usabilidad sistemáticas con más personas ciegas o con baja visión, con tareas definidas, en distintas paradas y condiciones de luz y registrando el producto real en el supermercado, que permitan medir la exhaustividad y la distancia de los anuncios y ajustar los tiempos del botón, el contenido y el orden de los anuncios y el volumen (sec. 7.2.7). Las instrucciones de uso, incluida la carga de la batería, deben ofrecerse en un formato accesible, por ejemplo como un audio embebido en la aplicación.

En cuanto a la seguridad, una versión distribuible necesita una clave de red distinta para cada unidad, un *token* por sesión en el servidor HTTP del dispositivo y autenticación en la característica de control BLE (sec. 7.2.3); las credenciales que circularon durante el desarrollo ya se rotaron (sec. 8.7.5). Por último, la distribución en Android requiere activar la cuenta de Google Play, cuyo flujo de publicación ya está configurado (sec. 8.5), y la tarjeta de memoria del dispositivo debe poder reconstruirse desde una imagen reproducible (sec. 8.7.5).

