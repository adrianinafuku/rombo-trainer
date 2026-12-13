# ⌚ Patada — app para Apple Watch

Mide cada patada con el giroscopio del reloj (100 veces por segundo):

- **Modo Pierna** (reloj en el tobillo): velocidad de giro de la pierna (°/s), velocidad aproximada del pie (km/h), **carga atrás**, **seguimiento** y **recorrido total** en grados.
- **Modo Cadera** (reloj en la cintura, atrás): velocidad de rotación de la cadera (°/s) y cuántos grados gira.
- Récord, mejor del día, historial y botón “No vale”.

Pantallas (deslizar hacia arriba/abajo o con la corona): principal → detalle del último → historial → ajustes.

## Instalarlo (una vez)

Requisitos: Mac con **Xcode** (App Store, con la plataforma watchOS instalada en *Settings → Components*), el iPhone emparejado con el reloj y tu Apple ID (alcanza la cuenta gratis).

### Opción rápida (XcodeGen)

```bash
brew install xcodegen
git clone https://github.com/adrianinafuku/rombo-trainer
cd rombo-trainer/watch-app
xcodegen
open Patada.xcodeproj
```

En Xcode: target **Patada → Signing & Capabilities → Team**: tu Apple ID (Personal Team). Si el bundle id da conflicto, cambialo (por ej. `com.tunombre.patada`). Después seguí desde el paso **Modo desarrollador**.

### Opción manual (sin XcodeGen)

1. **File → New → Project… → watchOS → App**, nombre `Patada`, Team tu Apple ID, SwiftUI, sin tests (Watch-only App).
2. Borrá los `ContentView.swift` y `PatadaApp.swift` que genera y arrastrá los 3 archivos de `watch-app/Patada/` (Copy items if needed, target marcado).
3. **Signing & Capabilities → + Capability → Background Modes** → *Session Type*: **Physical therapy**.
4. **General → Minimum Deployments**: watchOS 10.0.

### Modo desarrollador y primera instalación

1. En el iPhone: *Ajustes → Privacidad y seguridad → Modo de desarrollador* → activar (reinicia).
2. En el reloj: *Configuración → Privacidad y seguridad → Modo de desarrollador* → activar (reinicia). Si no aparece, aparece después del primer intento de correr la app desde Xcode.
3. En Xcode elegí como destino tu **Apple Watch** y ▶︎ (Run). La primera vez tarda. Reloj desbloqueado y cerca.
4. Si dice que el desarrollador no es confiable: en el iPhone, *Ajustes → General → VPN y gestión de dispositivos* → tu Apple ID → *Confiar*.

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
