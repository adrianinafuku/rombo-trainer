# ⌚ Patada — app para Apple Watch

Mide cada patada con el giroscopio del reloj (100 veces por segundo):

- **Modo Pierna** (reloj en el tobillo): velocidad de giro de la pierna (°/s), velocidad aproximada del pie (km/h), **carga atrás**, **seguimiento** y **recorrido total** en grados.
- **Modo Cadera** (reloj en la cintura, atrás): velocidad de rotación de la cadera (°/s) y cuántos grados gira.
- Récord, mejor del día, historial y botón “No vale”.

Pantallas (deslizar hacia arriba/abajo o con la corona): principal → detalle del último → historial → ajustes.

## Instalarlo (una vez)

Requisitos: Mac con **Xcode** (App Store), el iPhone emparejado con el reloj y tu Apple ID (alcanza la cuenta gratis).

1. **Xcode → Settings → Components**: instalar la plataforma **watchOS**.
2. **File → New → Project… → watchOS → App**.
   - Product Name: `Patada`
   - Team: tu Apple ID (Personal Team). Si no aparece: *Xcode → Settings → Accounts → +*.
   - Interface: SwiftUI · Language: Swift · sin tests.
   - Si pregunta, elegí **Watch-only App**.
3. En el navegador de archivos de Xcode, dentro de la carpeta **Patada Watch App**, borrá `ContentView.swift` y `PatadaApp.swift` (*Move to Trash*).
4. Arrastrá los 3 archivos de `watch-app/Patada/` (`PatadaApp.swift`, `ContentView.swift`, `MotionEngine.swift`) a esa carpeta. Marcá **Copy items if needed** y el target **Patada Watch App**.
5. Seleccioná el target **Patada Watch App → Signing & Capabilities → + Capability → Background Modes**, y en *Session Type* elegí **Physical therapy**. Esto permite que siga midiendo aunque se apague la pantalla.
6. En *General*, poné **Minimum Deployments: watchOS 10.0**.
7. **Modo desarrollador**:
   - En el iPhone: *Ajustes → Privacidad y seguridad → Modo de desarrollador* → activar (reinicia).
   - En el reloj: *Configuración → Privacidad y seguridad → Modo de desarrollador* → activar (reinicia). Si no aparece, aparece después de intentar correr la app una vez desde Xcode.
8. Arriba en Xcode elegí como destino tu **Apple Watch** y tocá ▶︎ (Run). La primera vez tarda (prepara el reloj para desarrollo). Tené el reloj desbloqueado y cerca del iPhone/Mac.
9. Si el reloj dice que el desarrollador no es confiable: en el iPhone, *Ajustes → General → VPN y gestión de dispositivos* → tu Apple ID → *Confiar*.

Con cuenta gratis, la app **vence a los 7 días**: se vuelve a instalar con ▶︎ desde Xcode y listo (los récords se conservan).

## Uso

- **Pierna**: reloj en el tobillo de la pierna que patea, del lado de afuera, con una malla de velcro (Sport Loop) bien firme.
- **Cadera**: enganchado atrás en el elástico del pantalón o en un cinto, al medio de la espalda.
- Tocá **Empezar**, y que patee **al aire o contra un almohadón**. Nunca a una pelota de verdad con el reloj puesto.
- Vibra con cada patada detectada (más fuerte si es récord).
- Ajustes: largo de la pierna (para la estimación en km/h) y sensibilidad de detección.

### Cómo leer los números
- **°/s**: qué tan rápido gira. Es el número para el récord.
- **km/h (aprox.)**: giro × largo de la pierna. Sirve para comparar entre patadas, no es un radar.
- **Carga atrás**: cuánto lleva la pierna (o la cadera) hacia atrás antes de patear.
- **Seguimiento**: cuánto sigue adelante después. Si es chico, está frenando en el impacto.
- **Recorrido total**: de lo más atrás a lo más adelante. Más recorrido = más palanca.
