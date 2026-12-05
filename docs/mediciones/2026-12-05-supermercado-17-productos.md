# Modo supermercado: 17 productos y 5 objetos que no son alimentos (2026-12-05)

Primera tasa de acierto del modo supermercado medida con el dispositivo, a pedido del director (comentario del
5 de diciembre de 2026 sobre la sec. 2.5).

## Protocolo

- Modelo por defecto, `gpt-5.6-luna`, por el intermediario.
- Productos de supermercado (alimentos y bebidas de distintos tipos y envases) elegidos por el equipo, sostenidos de a
  uno frente a la cámara, con el producto aislado. Una sola lectura por producto; cuenta la primera respuesta.
- Intercaladas, cinco lecturas apuntando a objetos que no son alimentos, para verificar que el sistema no anuncia un
  producto donde no lo hay.
- El equipo verificó en el momento el producto real de cada lectura. Las respuestas y los tiempos salen de la telemetría.
- Criterio: una lectura es correcta si el tipo de producto anunciado es el real y la respuesta no nombra una marca ni un
  detalle equivocados. Una respuesta sin marca o sin detalle cuenta como correcta.

## Consulta

```sql
select to_char(occurred_at at time zone 'America/Montevideo','HH24:MI:SS') t, type, ms, detail
from events
where occurred_at > now() - interval '6 hours'
  and type in ('reading.ok','reading.error','reading.fail','reading.empty')
order by occurred_at;
```

22 eventos `reading.ok` entre las 19:54:04 y las 19:57:26, ninguno de error.

## Datos

| # | Hora | Respuesta (`spoken`) | ms | Real y resultado |
|---|---|---|---|---|
| 1 | 19:54:04 | galletas, de arroz | 2.999 | Correcta |
| 2 | 19:54:15 | Elemento no reconocible | 2.263 | Objeto que no es alimento: rechazo correcto |
| 3 | 19:54:25 | crema, crema de leche | 2.181 | Correcta |
| 4 | 19:54:32 | azúcar, blanco refinado, 1 kg | 1.684 | Correcta |
| 5 | 19:54:44 | atún | 2.097 | Correcta, sin marca ni detalle |
| 6 | 19:54:55 | polvo para hornear Royal | 2.034 | Correcta |
| 7 | 19:55:06 | Elemento no reconocible | 1.942 | Objeto que no es alimento: rechazo correcto |
| 8 | 19:55:13 | Elemento no reconocible | 1.825 | Objeto que no es alimento: rechazo correcto |
| 9 | 19:55:19 | Elemento no reconocible | 1.989 | Objeto que no es alimento: rechazo correcto |
| 10 | 19:55:25 | vinagre | 1.797 | Correcta |
| 11 | 19:55:41 | aceite Óptimo, clásico | 3.119 | Correcta |
| 12 | 19:55:51 | aceite, de canola | 4.511 | Correcta |
| 13 | 19:56:02 | Elemento no reconocible | 2.975 | Objeto que no es alimento: rechazo correcto |
| 14 | 19:56:11 | mermelada Plinestón, durazno | 2.679 | Incorrecta: era pimentón |
| 15 | 19:56:19 | dulce Hacendado, manzana | 3.509 | Correcta |
| 16 | 19:56:26 | tomate triturado Pomarola | 2.925 | Correcta |
| 17 | 19:56:31 | tomate | 1.584 | Correcta |
| 18 | 19:56:52 | crema La Serenísima, CasánCrem | 2.109 | Correcta |
| 19 | 19:57:00 | cerveza Mastrea, doble IPA | 2.033 | Correcta |
| 20 | 19:57:07 | gaseosa Schweppes | 1.928 | Correcta |
| 21 | 19:57:17 | gaseosa Salus, frutte doble sabor limón | 2.121 | Correcta |
| 22 | 19:57:26 | postre lácteo Los Nietitos, Tic Frutilla | 2.357 | Incorrecta: era mermelada de frutilla Los Nietitos (marca correcta, tipo equivocado) |

## Resultado

- Productos: 15 correctos de 17, **88,2%**; intervalo de confianza del 95% (Wilson) de **65,7% a 96,7%**.
- Objetos que no son alimentos: 5 de 5 rechazados con la frase fija (intervalo de Wilson de 56,6% a 100%).
- De los 15 aciertos, 7 no incluyeron la marca (1, 3, 4, 5, 10, 12 y 17).
- Consulta al modelo en las 17 lecturas de productos: mediana de 2.121 ms, mínimo 1.584 ms, máximo 4.511 ms.

## Límites

Muestra pequeña, elegida y verificada por el propio equipo, con el producto aislado y fuera de una góndola. No reemplaza
el conjunto de evaluación de la canasta básica fotografiada en una góndola real (sec. 7.4.5 de la tesis).
