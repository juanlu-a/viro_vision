# 6. Planificación

El proyecto se desarrolló en un período de aproximadamente nueve meses, desde marzo de 2026 hasta los primeros días de diciembre. El desarrollo se planificó para cerrar a mediados de noviembre, con el 30 de noviembre como fecha límite, y las últimas dos semanas se reservaron para la integración final, la corrección de defectos y las pruebas conjuntas de los tres pilares. La prueba con usuarios ciegos y los últimos ajustes de la carcasa se hicieron después de esa fecha, en los primeros días de diciembre.

Aunque la metodología de trabajo fue ágil (sec. 5.1), se complementó con una línea de referencia temporal (anexo 13.1): un desglose de entregables con estimación de complejidad y tiempo, y un cronograma de hitos que ordena las dependencias entre pilares. El sentido de esa línea de referencia en un proyecto iterativo no era fijar el contenido de cada semana, sino hacer visibles las dependencias duras (qué no puede empezar hasta que otra cosa termine) y las paralelizaciones posibles, lo que permitió que tres personas trabajaran sobre tres dominios distintos sin bloquearse.

## 6.1 Estructura del desglose y medición del avance

El desglose de entregables se organizó en épicas y subtareas. A cada subtarea se le asignó una estimación de complejidad y de tiempo, de las que se derivó un peso ponderado. El avance del proyecto se calculó entonces como la relación entre los pesos alcanzados y el total, y no como una apreciación subjetiva del equipo.

Esta mecánica fue la base de la instancia formal de justificación de 30% de avance: al momento de esa entrega la planilla registraba 211 puntos ponderados totales y 99 alcanzados (46,9%), cifra que el equipo utilizó para justificar un avance superior al 30% exigido, argumentando que las etapas fundacionales (validación del problema con usuarios, priorización de casos de uso, selección tecnológica y planificación) ya estaban cerradas con evidencia verificable.

## 6.2 Etapa 0: investigación y validación (marzo a junio de 2026)

La primera etapa estuvo orientada a validar que el problema existía antes de comprometerse con una solución técnica, y a delimitar el alcance.

Actividades principales:

1. Relevamiento con la población objetivo: encuesta distribuida con apoyo de la UNCU (26 respuestas) y entrevista semiestructurada a un usuario ciego.
1. Análisis cuantitativo y cualitativo de las respuestas. El resultado ordenó las prioridades del proyecto: en transporte, el problema más reportado fue saber qué línea se aproxima; en supermercados, la lectura de precios y vencimientos y la identificación de productos.
1. Revisión de soluciones existentes (OrCam MyEye, Microsoft Seeing AI, Google Lookout) y de sus limitaciones en el contexto local.
1. Redacción de la propuesta: problema, alcance, objetivos generales y específicos, entregables.
1. Primer trazado del estado del arte y del marco teórico.

Esta etapa produjo además las dos restricciones que gobiernan todo el diseño posterior: la accesibilidad como criterio de diseño y no como una capa, y el funcionamiento sin conectividad para las capacidades esenciales.

## 6.3 Etapa 1: andamiaje y arquitectura inicial (julio de 2026)

Con el alcance definido, la segunda etapa construyó la infraestructura sobre la que iba a correr todo lo demás. El criterio fue tener, lo antes posible, un camino completo desde el repositorio hasta un teléfono real.

1. Se armó el monorepo con los tres pilares, para que un cambio que cruzara una frontera se revisara en un solo *pull request* (sec. 5.5).
1. Se construyó una aplicación móvil inicial en React Native (Expo \[65\]), con una pantalla accesible y síntesis de voz funcionando, para probar desde el comienzo en un teléfono real.
1. Se configuró la integración continua, con análisis estático, verificación de tipos, pruebas y compilación de prueba en cada *pull request*, para que ningún cambio llegara a las ramas compartidas sin verificar.
1. Se escribieron los primeros documentos de decisión: el ADR 0001 (funcionamiento sin conexión, inferencia local) y el ADR 0002 (capa de cuenta), que fijaron las restricciones de partida.
1. Se definió el modelo de dos ramas y el flujo de trabajo (sec. 5.5), para separar las versiones de prueba de las publicadas.

Dos resultados de esta etapa condicionaron el resto del proyecto. El primero fue la regla de no apilar *pull requests*, aprendida a costa de un conflicto de fusión. El segundo fue la decisión, tomada a fines de julio, de publicar la aplicación sin inicio de sesión: el núcleo del producto es offline y una cuenta no agregaba valor al usuario, de modo que la capa de autenticación quedó implementada pero archivada.

## 6.4 Etapa 2: exploración técnica y definición de pipelines (agosto de 2026)

Esta etapa concentró el mayor riesgo técnico del proyecto: determinar qué se puede ejecutar localmente y qué no.

1. Reunión de seguimiento con el director (10 de agosto). De ella surgió la propuesta de una pasarela de modelos que permita derivar una inferencia a la nube cuando hay cobertura y eso aporta precisión, manteniendo lo local como respaldo garantizado. Se formalizó como enmienda al ADR 0001.
1. *Spike* de visión local (12 y 13 de agosto). Se midieron los cuatro caminos posibles de inferencia multimodal sobre un teléfono real. El hallazgo estructural fue que la limitación no estaba en el hardware del teléfono sino en el estado de las librerías disponibles.
1. Definición de pipelines por caso de uso (ADR 0006) y del modelo de interacción por gestos del botón físico (ADR 0007), acordados en reunión de equipo.
1. Identidad visual y manual de marca.
1. Primer envío a distribución interna y configuración de los dos canales de publicación.

Al cierre de la etapa quedó definida la arquitectura que el proyecto sostuvo hasta el final: el modo ómnibus se resuelve localmente y el modo supermercado en la nube, cada uno con su propio pipeline.

## 6.5 Etapa 3: integración, hardware y medición (septiembre de 2026)

La etapa en la que el sistema pasó de componentes separados a un producto que funciona de punta a punta, y en la que se concentran las campañas de medición que sustentan el capítulo 7.

1. Se completó el modo supermercado y, con el ADR 0008, las claves de los proveedores de nube salieron del binario de la aplicación y pasaron a un intermediario propio, para que no pudieran extraerse de una versión distribuida.
1. Se midieron los modelos de nube (2 de septiembre). La campaña cambió dos decisiones de producto y puso en evidencia tres defectos que no eran visibles de otro modo.
1. Se escribió el ADR 0003 y se midió el caudal de BLE (4 y 5 de septiembre). El resultado obligó a rediseñar el enlace: BLE como plano de control, WiFi como plano de datos.
1. Se armó el dispositivo físico, con el servicio del dispositivo en la Raspberry Pi, el botón físico, la alimentación con batería y la cámara con inferencia en el sensor, para que el sistema corriera sobre el hardware del prototipo.
1. Se integró el camino del modo ómnibus desde el repositorio de visión hasta la placa, que lo consume como una dependencia instalable (sec. 5.5).
1. Se adoptaron el ADR 0009, que pasó todo el código al inglés para mantener la coherencia (sec. 5.5.2), y el ADR 0010, que publica la aplicación con un solo tema (sec. 5.2.4).
1. Se alcanzó el hito principal de la etapa (15 de septiembre): el modo ómnibus corre entero en la placa, con 1,27 segundos entre el gesto del usuario y la línea anunciada.

## 6.6 Etapa 4: validación en campo y cierre (octubre a principios de diciembre de 2026)

La etapa final comprendió las tareas siguientes; para cada una se indica su estado al cierre de este informe.

- Pruebas en campo reales: una parada de ómnibus con vehículos en movimiento y una góndola de supermercado. Salvo una prueba de campo preliminar el 19 de octubre de 2026 (sec. 7.3.10), la evaluación del modo ómnibus se hizo contra video reproducido en pantalla, y cerrar esa brecha fue la prioridad de la etapa. Parcial: el 29 de noviembre el equipo repitió la prueba en la calle con el sistema terminado y el 1 de diciembre se probó con usuarios ciegos en una parada y en un supermercado, con los 20 anuncios de línea correctos según la verificación en el momento, pero sin medir la distancia del anuncio (sec. 9.4.4 y 9.8).
- Construcción del conjunto de evaluación del modo supermercado, con fotografías tomadas por el propio dispositivo. No realizada (sec. 9.5).
- Medición del costo de la cuantización INT8 del detector, que no se pudo realizar porque el modelo convertido sólo se carga en el entorno del fabricante (sec. 9.4.1).
- Entrenamiento del detector en la GPU puesta a disposición por Arnaldo Castro. Realizado: se ejecutó el 15 de octubre, con 395 fotografías y 120 épocas; el primer ajuste fino, en CPU, había usado 140 imágenes y 40 épocas. Sobre la partición de prueba, que ningún detector usó para entrenar, la exhaustividad en los carteles pasó de 0,568 a 0,773 y el mAP@0,5:0,95 de 0,236 a 0,462 (sec. 7.3.4 y 9.4.1).
- Alcance de lectura del cartel: zoom digital del procesador de imagen sobre el cartel (19 de octubre, probado en la placa el 22) y ajuste de los márgenes del recorte (21 y 22 de octubre). Realizado y medido contra video; probado en la calle el 29 de noviembre: a unos 20 metros, estimados a simple vista, el sistema detectó el ómnibus y avisó su presencia, y la línea se anunció después, con el ómnibus más cerca, con tiempo para hacerle una seña (sec. 9.4.4).
- Cierre del hardware: la lectura del monitor de batería quedó integrada el 6 de octubre y el arranque bajó a 16 segundos hasta que la placa es visible para el teléfono. La carcasa se diseñó en OpenSCAD y se iteró sobre impresiones de prueba desde el 14 de octubre; la versión 0.20 se imprimió y se armó con todo el hardware el 30 de octubre, la 0.29 fijó el cuerpo definitivo y la 0.33, del 2 de diciembre, es la versión vigente (sec. 7.2.8). El audio sale por PWM hacia un amplificador PAM8403, con un filtro de entrada de dos etapas, y de ahí al transductor de conducción ósea (sec. 7.2.2). Realizado, salvo la medición del consumo con instrumental propio: la autonomía sólo se observó en uso real, con la lectura de la propia placa (sec. 9.8.1).
- Pruebas de usabilidad con usuarios ciegos y ajuste de los tiempos de interacción. Parcial: el 1 de diciembre se realizó una prueba exploratoria con dos personas ciegas, en una parada de ómnibus y en un supermercado (sec. 9.8); los tiempos del botón no se ajustaron.
- Documentación final, presentación y demostración. Documentación realizada; presentación y demostración, previstas para la defensa.
- Reserva de dos semanas al final del desarrollo para integración, corrección y pruebas conjuntas. Realizada: en ella se hizo la integración del producto completo y sus ajustes (sec. 7.5.10) y la segunda revisión del código (sec. 9.7.5). La prueba con usuarios del 1 de diciembre y la carcasa v0.33, del 2 de diciembre, quedaron después de la fecha límite del 30 de noviembre.

## 6.7 Riesgos identificados y su tratamiento

La Tabla 9 reúne los riesgos del proyecto. Sólo dos se identificaron al inicio, ambos técnicos y ambos tratados de la misma forma, midiendo antes de depender del supuesto; el resto apareció durante el desarrollo, a medida que se incorporaban componentes, se probaba el prototipo o se revisaban el código y este informe, registrándose en ese momento. El estado distingue los riesgos que se materializaron, los que siguen vigentes al cierre y los que el equipo aceptó para el prototipo de forma explícita. La probabilidad y el impacto se clasifican en *alta*, *media* o *baja*. Esas valoraciones no se registraron durante el proyecto: el equipo las asignó al cierre, por lo que, en los riesgos materializados, reflejan también lo que se sabe después de que ocurrieron.

Tabla 9: Riesgos del proyecto, momento en que se identificaron, probabilidad, impacto, estado y mitigación.

| **Riesgo** | **Identificación** | **Probabilidad** | **Impacto** | **Estado** | **Mitigación adoptada** |
|---|---|---|---|---|---|
| El enlace inalámbrico no alcanza para mover la imagen | Al inicio, antes de medir | Alta | Alto | Materializado | Medido antes de depender de él; rediseño a dos planos (sec. 7.1.5) |
| La inferencia multimodal local no es viable en el teléfono | Al inicio | Media | Alto | Materializado | *Spike* de dos días; se adoptó un pipeline por caso de uso |
| Rotura del hardware de desarrollo | Durante (septiembre) | Media | Alto | Materializado | El conector de cámara de la placa original se rompió; se continuó sobre una placa prestada (Raspberry Pi 3 B+), dejando constancia de que las mediciones de radio no son transferibles. El 19 de septiembre se volvió a la Raspberry Pi Zero 2 W, y con ella vuelven a valer las mediciones de radio originales. A comienzos de noviembre la placa volvió a dañarse y se reemplazó; como toda la configuración vive en la tarjeta de memoria, la placa nueva funcionó sin reinstalar nada (sec. 7.2.10) |
| Dependencia de servicios de nube con cuota gratuita | Durante (agosto, al adoptar la nube) | Media | Medio | Vigente | Intermediario propio que permite rotar o cortar una clave sin publicar una versión; tope de gasto configurado en cada proveedor |
| Pausa automática del proyecto de backend por inactividad | Durante | Alta | Medio | Materializado | Documentado como riesgo operativo; requiere actividad periódica. Una pausa deja sin modo supermercado a todas las versiones distribuidas (sec. 8.6.4) |
| La precisión del detector cuantizado es desconocida | Durante (septiembre, al convertir el modelo) | Media | Alto | Vigente | No se pudo medir: el modelo convertido sólo se carga en el entorno del fabricante (sec. 9.4.1); la receta de validación queda preparada |
| Red local del dispositivo con clave fija y servidor HTTP sin autenticación | Durante (noviembre, revisión de código) | Baja | Medio | Aceptado | Con una sola unidad y sin adversario plausible en el alcance de la tesis, no se mitiga en el prototipo; para una versión distribuible, clave por unidad y token por sesión (ADR 0003, actualización del 3 de noviembre) |
| Evaluación realizada sobre video y no sobre la calle | Durante (octubre, prueba de campo) | Alta | Alto | Mitigado | Prioridad de la etapa 4; la primera prueba de campo (19 de octubre) mostró que el cartel sólo se leía con el ómnibus muy cerca, lo que motivó el zoom digital. Las pruebas del 29 de noviembre y del 1 de diciembre, esta última con usuarios ciegos y con los 20 anuncios correctos, llevaron el sistema a la calle; queda medir la distancia del anuncio y probar otras paradas y condiciones de luz (sec. 9.4.4 y 9.8) |
| Intermediario de visión sin autenticación, con un límite de solicitudes por dirección de origen que cada instancia de la plataforma lleva por separado | Durante (septiembre, al diseñar el intermediario) | Baja | Medio | Aceptado | El abuso de la cuota de los proveedores se acota con la lista de destinos permitidos y el tope de gasto configurado en cada proveedor; aceptado para el prototipo (sec. 7.1.6 y 8.6.1) |
| Característica de control BLE sin autenticación | Durante (noviembre, revisión de código) | Baja | Bajo | Aceptado | Un central cercano podría enviar comandos al dispositivo; se acepta en el prototipo, con una sola unidad, y la clave por unidad queda como trabajo futuro (sec. 7.2.3 y 11.6) |
| Función de evidencia sin sesión que guarda fotografías de la vía pública, con personas y matrículas | Durante (octubre) | Media | Medio | Vigente | Son datos personales; la función sigue habilitada porque el equipo la usa para ampliar el conjunto de evaluación, en almacenamiento privado, y debe deshabilitarse antes de cualquier versión pública (sec. 8.6.3) |
| Pérdida de acceso a la placa, que no tiene pantalla ni teclado | Durante (al configurar la red de la placa) | Alta | Medio | Materializado | El equipo perdió el acceso más de una vez; desde entonces el modo de red se cambia con un archivo en la partición de arranque, editable desde cualquier computadora (sec. 7.2.5) |
| Medidas reales de los componentes distintas de las supuestas al diseñar la carcasa | Durante (octubre, primeras impresiones) | Alta | Medio | Materializado | Modelo paramétrico derivado del conjunto medido; cada impresión que no calzaba dio lugar a una versión nueva (sec. 7.2.8) |
| Resolución insuficiente para leer el cartel a distancia | Durante (19 de octubre, prueba de campo) | Alta | Alto | Mitigado | Zoom digital sobre el cartel, medido contra video (sec. 7.3.10); en la calle, el 29 de noviembre, el sistema detectó el ómnibus a unos 20 metros, estimados a simple vista, y anunció la línea después, con el ómnibus más cerca y con tiempo para hacerle una seña (sec. 9.4.4) |
| Volumen insuficiente de la salida de audio por PWM | Durante (noviembre) | Alta | Medio | Materializado | Amplificador PAM8403 con un filtro a la entrada; el ruido de fondo propio del PWM sigue vigente (sec. 7.2.2 y 11.2) |
| Credencial de un proveedor de visión incluida en las versiones distribuidas de la aplicación | Durante (23 de noviembre, revisión de código) | Media | Alto | Materializado | Se retiraron las credenciales de la integración continua y la aplicación sólo las lee en compilaciones de desarrollo (sec. 9.7.5) |
| Partición del conjunto de entrenamiento ampliado sin registrar, que impide comparar las métricas del reentrenamiento | Durante (noviembre, revisión del director) | Media | Medio | Mitigado | Se recuperó la versión 7 de Roboflow: conservó la partición de la versión 6, y los tres detectores se midieron sobre su partición de prueba, que ninguno usó para entrenar (sec. 7.3.3 y 9.4.1) |
| Umbral de relación de aspecto del cartel más estricto de lo que justifican los datos | Durante (noviembre, revisión del director) | Media | Medio | Vigente | Medido sobre el conjunto y declarado; el ajuste queda como trabajo futuro (sec. 7.3.1 y 11.3) |
