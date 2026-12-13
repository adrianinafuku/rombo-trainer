import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            MainView()
            DetailView()
            HistoryView()
            SettingsView()
        }
        .tabViewStyle(.verticalPage)
    }
}

// MARK: - Pantalla principal

struct MainView: View {
    @EnvironmentObject var eng: MotionEngine

    var body: some View {
        VStack(spacing: 4) {
            Button {
                eng.mode = eng.mode == .pierna ? .cadera : .pierna
            } label: {
                Text(eng.mode == .pierna ? "🦵 Pierna" : "🔄 Cadera")
                    .font(.footnote.bold())
            }
            .buttonStyle(.bordered)
            .disabled(eng.running)

            if let k = eng.last {
                BigValue(kick: k)
                if eng.lastWasRecord {
                    Text("¡RÉCORD!")
                        .font(.caption.bold())
                        .foregroundStyle(.black)
                        .padding(.horizontal, 8)
                        .background(Capsule().fill(.yellow))
                }
            } else {
                Text("--").font(.system(size: 46, weight: .heavy, design: .rounded))
                Text(eng.status).font(.caption2).foregroundStyle(.secondary).multilineTextAlignment(.center)
            }

            if let r = eng.record(for: eng.mode) {
                Text("Récord: \(eng.mode == .pierna ? "\(Int(eng.footKmh(r))) km/h" : "\(Int(r.peakDps))°/s")")
                    .font(.caption2).foregroundStyle(.secondary)
            }

            Button(eng.running ? "Parar" : "Empezar") { eng.toggle() }
                .tint(eng.running ? .red : .green)
        }
        .padding(.horizontal, 4)
        .background(eng.lastWasRecord && eng.last != nil ? Color.green.opacity(0.25) : Color.clear)
    }
}

struct BigValue: View {
    @EnvironmentObject var eng: MotionEngine
    let kick: Kick

    var body: some View {
        VStack(spacing: 0) {
            if kick.mode == .pierna {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(Int(eng.footKmh(kick)))")
                        .font(.system(size: 46, weight: .heavy, design: .rounded))
                    Text("km/h").font(.caption2)
                }
                Text("\(Int(kick.peakDps))°/s · arco \(Int(kick.arc))°")
                    .font(.caption2).foregroundStyle(.secondary)
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text("\(Int(kick.peakDps))")
                        .font(.system(size: 46, weight: .heavy, design: .rounded))
                    Text("°/s").font(.caption2)
                }
                Text("giro \(Int(kick.arc))°")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Detalle del último

struct DetailView: View {
    @EnvironmentObject var eng: MotionEngine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                Text("Último").font(.headline)
                if let k = eng.last {
                    Row(label: "Pico de giro", value: "\(Int(k.peakDps))°/s")
                    if k.mode == .pierna {
                        Row(label: "Pie (aprox.)", value: "\(Int(eng.footKmh(k))) km/h")
                    }
                    Row(label: k.mode == .pierna ? "Carga atrás" : "Carga", value: "\(Int(k.back))°")
                    Row(label: "Seguimiento", value: "\(Int(k.follow))°")
                    Row(label: "Recorrido total", value: "\(Int(k.arc))°")
                    Button("✕ No vale") { eng.deleteLast() }
                        .tint(.orange)
                        .padding(.top, 4)
                } else {
                    Text("Todavía no hay tiros.").font(.caption).foregroundStyle(.secondary)
                }
                Text(eng.mode == .pierna
                     ? "Más carga atrás y más seguimiento = más palanca. Si el seguimiento es chico, está frenando la pierna en el impacto."
                     : "Más giro y más °/s = la cadera trabaja más. Si casi no gira, está pateando sólo con la pierna.")
                    .font(.caption2).foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }
}

struct Row: View {
    let label: String
    let value: String
    var body: some View {
        HStack {
            Text(label).font(.caption)
            Spacer()
            Text(value).font(.body.monospacedDigit().bold())
        }
    }
}

// MARK: - Historial

struct HistoryView: View {
    @EnvironmentObject var eng: MotionEngine
    @State private var confirmReset = false

    var body: some View {
        let list = Array(eng.history(for: eng.mode).suffix(30).reversed())
        List {
            Section {
                HStack {
                    VStack(alignment: .leading) {
                        Text("Mejor de hoy").font(.caption2).foregroundStyle(.secondary)
                        Text(eng.todayBest(for: eng.mode).map { value($0) } ?? "--").font(.headline)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text("Hoy").font(.caption2).foregroundStyle(.secondary)
                        Text("\(eng.todayCount(for: eng.mode))").font(.headline)
                    }
                }
            }
            Section(eng.mode.title) {
                if list.isEmpty {
                    Text("Sin tiros").foregroundStyle(.secondary)
                }
                ForEach(list) { k in
                    HStack {
                        Text(k.date, style: .time).font(.caption2).foregroundStyle(.secondary)
                        Spacer()
                        Text(value(k)).font(.body.monospacedDigit())
                    }
                }
            }
            Section {
                Button("Borrar historial", role: .destructive) { confirmReset = true }
            }
        }
        .confirmationDialog("¿Borrar todos los tiros de \(eng.mode.title)?", isPresented: $confirmReset) {
            Button("Borrar", role: .destructive) { eng.resetAll() }
        }
    }

    private func value(_ k: Kick) -> String {
        k.mode == .pierna ? "\(Int(eng.footKmh(k))) km/h" : "\(Int(k.peakDps))°/s"
    }
}

// MARK: - Ajustes

struct SettingsView: View {
    @EnvironmentObject var eng: MotionEngine

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Ajustes").font(.headline)

                Text("Largo de pierna (cadera → tobillo)").font(.caption2).foregroundStyle(.secondary)
                Stepper(value: $eng.legLength, in: 0.40...1.10, step: 0.05) {
                    Text(String(format: "%.2f m", eng.legLength)).font(.body.monospacedDigit())
                }

                Text("Sensibilidad").font(.caption2).foregroundStyle(.secondary)
                Stepper(value: $eng.sensitivity, in: 1...5) {
                    Text("\(eng.sensitivity)").font(.body.monospacedDigit())
                }
                Text("Si no detecta las patadas, subila. Si detecta cosas al caminar, bajala.")
                    .font(.caption2).foregroundStyle(.secondary)

                Text("Cómo ponerlo").font(.headline).padding(.top, 6)
                Text("Pierna: en el tobillo de la pierna que patea, del lado de afuera, bien firme.\nCadera: enganchado atrás en el elástico del pantalón o con un cinto, al medio de la espalda.\nPatear al aire o contra un almohadón. Nunca a una pelota de verdad.")
                    .font(.caption2).foregroundStyle(.secondary)
            }
        }
    }
}
