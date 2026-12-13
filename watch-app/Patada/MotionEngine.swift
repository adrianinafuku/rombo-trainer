import Foundation
import simd
import CoreMotion
import WatchKit
import Combine

// MARK: - Modelo

enum Mode: String, CaseIterable, Identifiable, Codable {
    case pierna, cadera
    var id: String { rawValue }
    var title: String { self == .pierna ? "Pierna" : "Cadera" }
}

struct Kick: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let mode: Mode
    let peakDps: Double      // pico de velocidad de giro, en °/s
    let back: Double         // ° de carga (hacia atrás) antes del pico
    let follow: Double       // ° que sigue después, respecto de la posición inicial
    let arc: Double          // ° de recorrido total (de lo más atrás a lo más adelante)
}

// MARK: - Motor de medición

/// Lee el giroscopio a 100 Hz, detecta cada patada (o giro de cadera) y calcula:
/// - pico de velocidad de giro (°/s)
/// - carga, seguimiento y arco total (°), integrando el giro alrededor del eje principal del movimiento.
final class MotionEngine: NSObject, ObservableObject, WKExtendedRuntimeSessionDelegate {

    @Published var running = false
    @Published var status = "Tocá Empezar"
    @Published var last: Kick?
    @Published var lastWasRecord = false
    @Published private(set) var kicks: [Kick] = []

    @Published var mode: Mode = .pierna {
        didSet { UserDefaults.standard.set(mode.rawValue, forKey: "mode"); last = nil }
    }
    /// Largo de la pierna (cadera → tobillo), para estimar la velocidad del pie.
    @Published var legLength: Double = 0.70 {
        didSet { UserDefaults.standard.set(legLength, forKey: "legLength") }
    }
    /// 1 (poco sensible) … 5 (muy sensible)
    @Published var sensitivity: Int = 3 {
        didSet { UserDefaults.standard.set(sensitivity, forKey: "sensitivity") }
    }

    private let motion = CMMotionManager()
    private let queue: OperationQueue = {
        let q = OperationQueue()
        q.maxConcurrentOperationCount = 1
        q.qualityOfService = .userInteractive
        return q
    }()
    private var session: WKExtendedRuntimeSession?

    private struct Sample {
        let t: Double
        let w: SIMD3<Double>   // rad/s
        let g: SIMD3<Double>   // gravedad (en g)
    }
    private var buffer: [Sample] = []
    private var triggerT: Double?
    private var cooldownUntil: Double = 0

    // Ventana de análisis alrededor del pico
    private let preWindow = 1.0
    private let postWindow = 0.6

    override init() {
        super.init()
        let d = UserDefaults.standard
        if let m = d.string(forKey: "mode"), let mm = Mode(rawValue: m) { mode = mm }
        if d.object(forKey: "legLength") != nil { legLength = d.double(forKey: "legLength") }
        if d.object(forKey: "sensitivity") != nil { sensitivity = d.integer(forKey: "sensitivity") }
        loadKicks()
    }

    // MARK: Récords

    func history(for m: Mode) -> [Kick] { kicks.filter { $0.mode == m } }
    func record(for m: Mode) -> Kick? { history(for: m).max { $0.peakDps < $1.peakDps } }
    func todayBest(for m: Mode) -> Kick? {
        history(for: m).filter { Calendar.current.isDateInToday($0.date) }.max { $0.peakDps < $1.peakDps }
    }
    func todayCount(for m: Mode) -> Int {
        history(for: m).filter { Calendar.current.isDateInToday($0.date) }.count
    }
    /// Velocidad estimada del pie (km/h): velocidad angular × largo de la pierna. Es una aproximación.
    func footKmh(_ k: Kick) -> Double { k.peakDps * .pi / 180 * legLength * 3.6 }

    func deleteLast() {
        guard let idx = kicks.lastIndex(where: { $0.mode == mode }) else { return }
        kicks.remove(at: idx)
        saveKicks()
        last = nil
        lastWasRecord = false
    }

    func resetAll() {
        kicks.removeAll { $0.mode == mode }
        saveKicks()
        last = nil
    }

    // MARK: Inicio / fin

    func toggle() { running ? stop() : start() }

    func start() {
        guard motion.isDeviceMotionAvailable else { status = "Sin sensores de movimiento"; return }
        // Sesión extendida (tipo "fisioterapia") para seguir midiendo aunque se apague la pantalla.
        let s = WKExtendedRuntimeSession()
        s.delegate = self
        s.start()
        session = s

        buffer.removeAll()
        triggerT = nil
        cooldownUntil = 0
        motion.deviceMotionUpdateInterval = 1.0 / 100.0
        motion.startDeviceMotionUpdates(to: queue) { [weak self] dm, _ in
            guard let self = self, let dm = dm else { return }
            let r = dm.rotationRate, g = dm.gravity
            self.process(Sample(t: dm.timestamp,
                                w: SIMD3(r.x, r.y, r.z),
                                g: SIMD3(g.x, g.y, g.z)))
        }
        running = true
        status = "Listo: ¡patea!"
        cooldownUntil = ProcessInfo.processInfo.systemUptime + 0.8
    }

    func stop() {
        motion.stopDeviceMotionUpdates()
        session?.invalidate()
        session = nil
        running = false
        status = "En pausa"
    }

    // MARK: Procesamiento (en la cola de sensores)

    /// Umbral para disparar la detección, en °/s.
    private var threshold: Double {
        let s = Double(min(max(sensitivity, 1), 5))
        switch mode {
        case .pierna: return 900 - s * 120   // 780 … 300 °/s
        case .cadera: return 330 - s * 50    // 280 … 80 °/s
        }
    }

    /// Velocidad de giro relevante para el modo, en °/s.
    private func speed(_ s: Sample) -> Double {
        switch mode {
        case .pierna:
            return simd_length(s.w) * 180 / .pi
        case .cadera:
            // Giro alrededor del eje vertical (usa la gravedad para saber dónde está "arriba").
            let gl = simd_length(s.g)
            guard gl > 0.2 else { return 0 }
            return abs(simd_dot(s.w, s.g / gl)) * 180 / .pi
        }
    }

    private func process(_ s: Sample) {
        buffer.append(s)
        if let first = buffer.first, s.t - first.t > 3.0 {
            buffer.removeAll { s.t - $0.t > 3.0 }
        }
        if let tt = triggerT {
            if s.t - tt >= postWindow { analyze(around: tt) }
            return
        }
        if s.t >= cooldownUntil && speed(s) > threshold {
            triggerT = s.t
        }
    }

    private func analyze(around tt: Double) {
        triggerT = nil
        let win = buffer.filter { $0.t >= tt - preWindow && $0.t <= tt + postWindow }
        guard win.count > 5 else { return }
        let speeds = win.map(speed)
        guard let iPeak = speeds.indices.max(by: { speeds[$0] < speeds[$1] }) else { return }
        let peak = win[iPeak]

        // Eje del movimiento: dirección del giro en el pico (pierna) o la vertical (cadera).
        var axis: SIMD3<Double>
        switch mode {
        case .pierna:
            axis = simd_normalize(peak.w)
        case .cadera:
            let gl = simd_length(peak.g)
            guard gl > 0.2 else { return }
            axis = peak.g / gl
            if simd_dot(peak.w, axis) < 0 { axis = -axis }   // que el pico quede positivo
        }

        // Ángulo acumulado alrededor de ese eje (rad), arrancando en 0.
        var theta = [Double](repeating: 0, count: win.count)
        for i in 1..<win.count {
            let dt = win[i].t - win[i - 1].t
            let a: SIMD3<Double>
            if mode == .cadera {
                let gl = simd_length(win[i].g)
                a = gl > 0.2 ? (simd_dot(win[i].g / gl, axis) >= 0 ? win[i].g / gl : -win[i].g / gl) : axis
            } else {
                a = axis
            }
            theta[i] = theta[i - 1] + simd_dot(win[i].w, a) * dt
        }
        let minBefore = theta[0...iPeak].min() ?? 0
        let maxAfter = theta[iPeak...].max() ?? 0
        let deg = 180 / Double.pi
        let kick = Kick(date: Date(),
                        mode: mode,
                        peakDps: speeds[iPeak],
                        back: max(0, -minBefore) * deg,
                        follow: max(0, maxAfter) * deg,
                        arc: max(0, maxAfter - minBefore) * deg)

        cooldownUntil = (win.last?.t ?? tt) + 0.8
        DispatchQueue.main.async { self.register(kick) }
    }

    private func register(_ k: Kick) {
        let prev = record(for: k.mode)
        kicks.append(k)
        if kicks.count > 500 { kicks.removeFirst(kicks.count - 500) }
        saveKicks()
        last = k
        lastWasRecord = prev == nil || k.peakDps > prev!.peakDps
        WKInterfaceDevice.current().play(lastWasRecord ? .success : .click)
    }

    // MARK: Persistencia

    private let kicksKey = "kicks.v1"
    private func loadKicks() {
        guard let data = UserDefaults.standard.data(forKey: kicksKey),
              let arr = try? JSONDecoder().decode([Kick].self, from: data) else { return }
        kicks = arr
    }
    private func saveKicks() {
        if let data = try? JSONEncoder().encode(kicks) { UserDefaults.standard.set(data, forKey: kicksKey) }
    }

    // MARK: WKExtendedRuntimeSessionDelegate

    func extendedRuntimeSessionDidStart(_ extendedRuntimeSession: WKExtendedRuntimeSession) {}
    func extendedRuntimeSessionWillExpire(_ extendedRuntimeSession: WKExtendedRuntimeSession) {
        DispatchQueue.main.async { self.status = "La sesión está por terminar" }
    }
    func extendedRuntimeSession(_ extendedRuntimeSession: WKExtendedRuntimeSession,
                                didInvalidateWith reason: WKExtendedRuntimeSessionInvalidationReason,
                                error: Error?) {
        DispatchQueue.main.async {
            if self.running && reason != .none {
                // La app sigue midiendo mientras esté en primer plano.
                self.status = "Listo: ¡patea! (mantené la pantalla encendida)"
            }
        }
    }
}
