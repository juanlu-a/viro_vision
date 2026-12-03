# Pruebas con usuarios ciegos (1 de diciembre de 2026)

Primera prueba del prototipo completo con personas ciegas. Fuente de la sec. 9.8 de la tesis. Las
observaciones provienen del relato del equipo después de la prueba; las cifras, de la tabla `events`
de la telemetría (consultas al final), con la hora de Montevideo (UTC−3).

## Participantes y lugar

- **Gabriela**, una persona ciega adulta que se ofreció a colaborar y fue contactada por el equipo.
  Aceptó que su nombre figure en la tesis.
- **Luciano**, el usuario ciego entrevistado al inicio del proyecto (anexo 13.4).
- **Lugar**: la parada de 8 de Octubre y Pan de Azúcar (Montevideo), concurrida y con varias
  líneas, a partir de las 17 horas. Después, con Luciano, un supermercado.
- **Equipo**: un único dispositivo y un iPhone con la salida de audio por el
  teléfono. Por un problema de disponibilidad se usó un auricular que no era el óptimo y que ya se
  sabía que se oía con dificultad.

## Desarrollo

1. Se explicó a cada participante el uso del dispositivo: los gestos del botón, dónde va la
   patilla del lente y cómo se apoya el auricular, y se les preguntó por la comodidad.
2. Gabriela usó el modo ómnibus en la parada; después lo hizo Luciano.
3. Con Luciano se probó además el modo supermercado frente a las góndolas.

## Observaciones

### Hardware

- **El brazo del auricular no es ergonómico**: roza la parte superior de la oreja derecha y
  molesta. Fue la crítica principal de los dos participantes.
- **El audio se oía con dificultad** por el auricular. Se atribuye en buena parte al auricular de
  reemplazo, pero coincide con lo que la tesis ya registra sobre el volumen (sec. 7.2.2).
- **El peso** (96,6 g en una sola patilla) se percibe; los participantes lo entendieron como
  propio de un prototipo con piezas genéricas.
- **El botón del lado de afuera** se identificó con facilidad. El esquema de gestos (un clic,
  ómnibus; dos, supermercado; mantener, espera) les resultó fácil, incluida la forma de volver
  atrás, por la que preguntaron.

### Modo ómnibus

- Los dos participantes consideraron que detectó bien los ómnibus.
- Gabriela dudó al principio entre que el aviso llegara con el ómnibus lejos o
  cerca, y terminó prefiriendo que fuera más cerca.
- Su práctica actual, sobre todo cuando está sola o es de noche, es frenar todos los ómnibus que
  llegan y preguntar la línea; saber de antemano cuál es le simplifica la espera. Con más gente en
  la parada suele preguntar, y el dispositivo también le serviría ahí.
- Luciano hizo críticas parecidas y quedó conforme con el reconocimiento.

### Modo supermercado

- **Hubo un período de adaptación** para aprender a sostener el producto frente a la cámara: el
  equipo, que ve, encuadra sin pensarlo; una persona ciega tiene que aprender a hacerlo.
- **El producto de la góndola de atrás**: con el producto en la mano y la góndola detrás, el
  sistema a menudo anunciaba un producto de la góndola y no el que el usuario sostenía. La
  solución improvisada fue sostenerlo con el piso de fondo.

## Telemetría

### Modo ómnibus

Entre las 17:26 y las 18:01 el dispositivo estuvo en el modo ómnibus en varios tramos (con los
participantes, en particular de 17:42 a 17:50 y de 17:56 a 18:01). En ese lapso:

| Qué | Valor |
|---|---|
| Anuncios de línea (`bus.evidence`, `what = decided`, `announced = true`) | 20 |
| Líneas anunciadas | 103 (×5), 404 (×3), 100 (×2), 110 (×3), 546 (×2), 102, 105, 115, 300, y un destino sin número («Ciudadela») |
| Lecturas de OCR hasta decidir (`attempts`) | mediana 3, de 1 a 6 |
| Ómnibus seguidos entre 17:42 y 18:01 (`what = bus`) | 48 identificadores de seguimiento |

Los 48 identificadores no equivalen a 48 vehículos distintos, porque el seguidor puede asignar más
de uno al mismo ómnibus cuando la persona gira la cabeza (sec. 7.3.9). **El equipo verificó cada anuncio en el momento** contra el cartel del ómnibus: **los 20 fueron
correctos** (el destino sin número incluido). Según el equipo, **todos los ómnibus que pasaron se
detectaron** y todos los del sistema metropolitano tuvieron su línea anunciada. Quedaron sin línea:

- un **expreso**, que no para en esa parada: sólo el aviso de que se acercaba un ómnibus (correcto);
- un ómnibus con destino **«7A»**, al parecer privado y fuera del catálogo: sin línea, porque sólo se
  anuncia lo que el catálogo confirma (correcto);
- un **camión** que el detector tomó por un ómnibus: el único error, un aviso de presencia falso.

La exhaustividad sale de la observación del equipo, no de un conteo registrado.

A las 17:37 y 17:38 se pidieron cuatro lecturas manuales en el modo ómnibus que no encontraron
ningún cartel («No pude leer el cartel»).

### Modo supermercado

| Tramo | Modelo | Lecturas | Resultado |
|---|---|---|---|
| 17:28 a 17:38 (en la parada) | `qwen/qwen3.8-27b` | 9 respuestas y 5 fallas | Las 9 dijeron «Elemento no reconocible»; las 5 fallas fueron el límite de cuota de Groq (7.000 tokens de entrada por minuto) |
| 18:03 a 18:05 (supermercado) | `qwen/qwen3.8-27b` | 3 | Dulce de leche Waltons, galleta «Mostaza» California, dulce de leche Delícia |
| 18:05 a 18:11 (supermercado) | `gpt-5.6-luna` | 14 | 12 con un producto (golosinas Takis, galletitas Porteñitas, Oreo, gaseosa Pritty, arroz Gallo, cereal Río, aceite Cocinero, aceite Cañuelas, pan Bimbo, entre otros) y **2 en que la aplicación dijo «null»** |

- **Defecto**: dos veces el modelo devolvió el texto `"null"` (entre comillas) en lugar del valor
  nulo, y la aplicación lo pronunció como si fuera el producto. Se corrigió en la aplicación
  (PR #159), que trata ese texto como un campo vacío.
- En el vino, el modelo puso «Rosado» como marca y «Vudú» como detalle, al revés.
- Con `gpt-5.6-luna`, la consulta al modelo tuvo una mediana de 2.142 ms (14 lecturas).
- Las lecturas de la parada con Qwen no tienen un producto delante y no cuentan como errores; sí
  muestran que con el modelo gratuito de Groq el límite de cuota se alcanza en una demostración.

### Batería y temperatura

La batería bajó de 65% a las 17:25 a 6% a las 18:10, con el modo ómnibus la mayor parte del tiempo:
unos 59 puntos en 45 minutos, lo que equivale a unos 75 minutos de uso continuo con la carga
completa, por debajo de la estimación de 1,5 a 2 horas (sec. 7.2.4). La temperatura que informa la
placa llegó a 60,1 °C. Ambas cifras son lecturas del propio dispositivo, sin un medidor externo.

## Agregado del 2 de diciembre: contexto del equipo y mensajes de Gabriela

**Contexto del equipo** (relato de Juan Lucas):

- El brazo del auricular ya se sabía poco ergonómico.
- El audio malo se debió a que al final de la cadena (amplificador PAM8403 y filtro RC) se conectó
  un auricular común como parlante; con un parlante de mejor cono el equipo ya comprobó que se oye
  mejor.
- El prototipo es más grande y pesado que lo deseable. Además, el dispositivo se montó sobre unos
  lentes Ray-Ban Meta para grabar a la vez, con su cámara, lo mismo que veía el dispositivo y
  mostrarlo en la defensa (donde no se puede hacer una prueba en vivo); el peso percibido fue el del
  conjunto.
- La línea se anuncia más tarde que la presencia por una razón física: el ómnibus se detecta antes
  porque es grande, pero lejos los caracteres del cartel ocupan pocos píxeles y no se pueden leer.
  Leerlos antes exige una cámara mejor, más cara y que probablemente no tenga un sensor que ejecute
  el detector como el IMX500.

**Mensajes de voz de Gabriela** (dos audios de WhatsApp a Francisco, 2 de diciembre, transcritos
con whisper.cpp; los audios no se versionan):

- La propuesta le parece muy valiosa tal como está; pregunta por el costo y sugiere un convenio con
  la UNCU. No llegó a probar el modo supermercado.
- El aviso de presencia llega “como a una cuadra” y eso está bien; pediría que la línea se anuncie
  enseguida después, porque si llega con el ómnibus a 2 o 3 m no hay tiempo de pararlo. Si no tiene
  arreglo, le haría seña igual y al acercarse le indicaría que sí o que no. Esto precisa la
  observación anterior de que “prefería el aviso más cerca”.
- Sugiere probar caminando, con dos o tres ómnibus en fila.
- Los lentes son pesados y le quedaban flojos en la oreja derecha; sugiere una patilla más curva.
- Propone versiones para la patilla derecha o la izquierda (hay quien oye mejor de un oído, y los
  ómnibus pasan por la derecha, el lado más ruidoso).
- Pregunta si los lentes se pliegan, dónde se guardan al subir al ómnibus y qué pasa si el botón
  se aprieta en la mochila; sugiere un estuche.
- Pregunta cómo y dónde se carga la batería.
- Prefiere que el audio salga del dispositivo y no depender del teléfono, porque estar pendiente de
  dos aparatos le resulta estresante.

## Conclusiones para el trabajo futuro

1. Rediseñar el brazo del auricular para que no apoye sobre la oreja (y probar con el auricular
   correcto).
2. Reducir el peso (placa dedicada, sec. 11.1).
3. En el modo supermercado, aislar el producto que el usuario sostiene: la selección por
   señalamiento (sec. 11.5) o una instrucción al modelo para que priorice el objeto en primer plano
   o en la mano.
4. Ofrecer una guía de uso para aprender a sostener el producto frente a la cámara.
5. Anunciar la línea antes (cámara de mayor resolución o zoom óptico) y ajustar la distancia del
   aviso de presencia según la preferencia del usuario.
6. Medir el consumo y la autonomía con un medidor en serie.
7. Carcasa para cualquiera de las dos patillas, patilla más curva, estuche y bloqueo del botón.
8. Probar caminando, con varios ómnibus en fila.

## Consultas

```sql
-- Resumen por tipo de evento
select type, detail->>'mode' as mode, count(*)
from events
where occurred_at >= '2026-12-01 17:20:00-03' and occurred_at < '2026-12-01 18:15:00-03'
group by 1, 2 order by 1, 2;

-- Anuncios de línea
select occurred_at at time zone 'America/Montevideo', detail->>'number', detail->>'destination',
       detail->>'attempts'
from events
where occurred_at >= '2026-12-01 17:20:00-03' and occurred_at < '2026-12-01 18:02:00-03'
  and type = 'bus.evidence' and detail->>'what' = 'decided'
order by occurred_at;

-- Lecturas del modo supermercado
select occurred_at at time zone 'America/Montevideo', ms, detail->>'model', detail->>'spoken'
from events
where occurred_at >= '2026-12-01 17:20:00-03' and occurred_at < '2026-12-01 18:15:00-03'
  and type in ('reading.ok', 'reading.failed') and detail->>'mode' = 'supermarket'
order by occurred_at;
```
