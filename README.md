# ⚽ Rombo — control orientado

Entrenamiento para mirar antes de recibir y controlar hacia donde marca la señal. Usa celulares viejos como pantallas alrededor del jugador y tu celular como control.

**Abrir:** https://adrianinafuku.github.io/rombo-trainer/

## Cómo se usa

1. **Control (tu celular):** abrí la página → *Control*. Aparece un número de sala de 4 dígitos.
2. **Pantallas (celulares viejos):** abrí la página → *Pantalla* → poné el número → elegí dónde está ese celular. También sirve abrir directo `…/rombo-trainer/?sala=1234`.
3. En el control tocá **Probar pantallas** para verificar que cada una está donde corresponde.
4. Elegí escenario, nivel y ritmo, y **Empezar**.

Todos los celulares necesitan internet (el wifi de casa alcanza) para encontrarse. La conexión es directa entre ellos (WebRTC vía PeerJS).

### Ritmo
- **Automático:** suena *tic · tic · ¡piii!* en el control. En el *¡piii!* pasás. La señal aparece después de la **demora** configurada, mientras la pelota viaja.
- **Manual:** tocás **¡PASÉ!** cuando pasás. Funciona también con un control remoto Bluetooth de selfie (manda Enter/volumen).

Cuanto más larga la demora, más tarde aparece la señal → más difícil (tiene que escanear justo antes de recibir).

## Escenarios
| Escenario | Situación |
|---|---|
| Rombo | 4 pantallas en las puntas, él en el medio. |
| Cuadrado | 4 pantallas en las esquinas. |
| Pase del central | Vos sos el central. Él viene de frente a pedirla y controla abriéndose a una banda o girando hacia el arco rival. |
| Pase del lateral der./izq. | Vos pasás desde la banda. Él elige: seguir por la banda, meterse adentro o cambiar de frente. |

No hace falta tener todas las pantallas: las señales sólo salen en las posiciones que tienen un celular asignado.

## Niveles
1. **Hacia la luz** — una pantalla verde: controla hacia ahí.
2. **Verde sí, rojo no** — una verde y una o más rojas (✕): hacia la verde.
3. **Toques** — la verde muestra 1, 2 o 3: de primera / control y pase / control, conducción y pase.
4. **Color cantado** — cada pantalla de un color distinto, el control canta uno en voz alta: hacia ese color. Obliga a mirar todas antes de recibir.
5. **Presión** — una pantalla roja (!) = rival desde ahí: controla hacia el lado contrario. Si el rojo está a la espalda (arco / girá), la devuelve de primera.
6. **Mezcla** — nivel al azar en cada pase entre 1, 2, 3 y 5.
7. **Escaneo** — apenas pasás, una pantalla muestra un número mientras la pelota viaja; después se prende la verde. Dice el número en voz alta y controla hacia la verde.
8. **Resorte** — destello amarillo en todas (paso preparatorio: cargar el peso) y enseguida la verde para salir. Hasta tener el alta, cargar sin saltar.

## Una sola pantalla
Sin conexión: un solo celular detrás de quien pasa, dividido en **izquierda / girá / derecha**. Sirve con todos los niveles.

## Tips
- La pantalla no se apaga mientras la app está abierta (Wake Lock). En iPhones viejos, por las dudas, poné *Bloqueo automático: Nunca*.
- En iPhone, el pitido no suena con el interruptor de silencio activado.
- Agregarla a la pantalla de inicio la abre a pantalla completa.
- Para probar en una compu con varias pestañas: `?modo=control&red=local&code=1234` y `?sala=1234&red=local`.

## 🚀 Velocímetro de tiro
`velocimetro.html` (también desde el inicio). El celular escucha con el micrófono el golpe del pie y el de la pared, y con la distancia calcula los km/h. Guarda récord, mejor del día e historial.

1. Pelota quieta frente a la pared; medí la distancia y cargala.
2. Celular en el piso al lado de la pelota (o en el medio) y elegí la opción.
3. Ajustá la sensibilidad para que los golpes pasen la línea amarilla y hablar no.
4. “No vale el último” borra un tiro con mala técnica.

Mide la velocidad promedio pie → pared. Con 4–6 m anda bien.

## ⌚ App para Apple Watch
En `watch-app/`: mide velocidad de pierna, carga, seguimiento y rotación de cadera con el reloj en el tobillo o la cintura. Instrucciones en `watch-app/README.md`.
