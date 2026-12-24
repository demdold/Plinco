// Développement en collaboration avec Mohamed Akkour
import AppKit
import SwiftUI

@MainActor
final class PlusManager: ObservableObject {
    static let shared = PlusManager()
    @Published var minuteurRestant = 0
    @Published var minuteurActif = false
    @Published var chrono = 0
    @Published var chronoActif = false
    @Published var pressePapiers: [String] = []
    @Published var cpu = 0.0
    @Published var ram = 0.0
    @Published var cafeine = false
    private var timer: Timer?
    private var dernierCopie = ""
    private var cafeineProcess: Process?

    func demarrer() {
        guard timer == nil else { return }
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }
    private func tick() {
        if minuteurActif && minuteurRestant > 0 {
            minuteurRestant -= 1
            if minuteurRestant == 0 {
                minuteurActif = false
                NSSound(named: "Glass")?.play()
                BoringViewCoordinator.shared.showNotification(
                    titre: "Minuteur terminé", sousTitre: "C'est l'heure !", icone: "timer")
            }
        }
        if chronoActif { chrono += 1 }
        if let texte = NSPasteboard.general.string(forType: .string),
           !texte.isEmpty, texte != dernierCopie {
            dernierCopie = texte
            pressePapiers.insert(texte, at: 0)
            pressePapiers = Array(pressePapiers.prefix(20))
        }
        stats()
    }
    func lancerMinuteur(minutes: Int) {
        minuteurRestant = minutes * 60
        minuteurActif = true
    }
    func basculerCafeine() {
        cafeine.toggle()
        if cafeine {
            let p = Process()
            p.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
            p.arguments = ["-dims"]
            try? p.run()
            cafeineProcess = p
        } else {
            cafeineProcess?.terminate()
            cafeineProcess = nil
        }
    }
    private func stats() {
        var info = host_cpu_load_info()
        var count = mach_msg_type_number_t(MemoryLayout<host_cpu_load_info>.stride / MemoryLayout<integer_t>.stride)
        let ok = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                host_statistics(mach_host_self(), HOST_CPU_LOAD_INFO, $0, &count)
            }
        }
        if ok == KERN_SUCCESS {
            let user = Double(info.cpu_ticks.0), system = Double(info.cpu_ticks.1)
            let idle = Double(info.cpu_ticks.2), nice = Double(info.cpu_ticks.3)
            let total = user + system + idle + nice
            if total > 0 { cpu = (user + system + nice) / total * 100 }
        }
        let physique = Double(ProcessInfo.processInfo.physicalMemory)
        var vm = vm_statistics64()
        var vmCount = mach_msg_type_number_t(MemoryLayout<vm_statistics64>.stride / MemoryLayout<integer_t>.stride)
        let vmOk = withUnsafeMutablePointer(to: &vm) {
            $0.withMemoryRebound(to: integer_t.self, capacity: Int(vmCount)) {
                host_statistics64(mach_host_self(), HOST_VM_INFO64, $0, &vmCount)
            }
        }
        if vmOk == KERN_SUCCESS && physique > 0 {
            let page = Double(vm_page_size)
            let utilise = (Double(vm.active_count) + Double(vm.wire_count)) * page
            ram = utilise / physique * 100
        }
    }
}

struct PlusView: View {
    @ObservedObject var manager = PlusManager.shared
    @AppStorage("plincoNotesRapides") private var notes = ""
    @AppStorage("plincoAppsEpinglees") private var appsEpinglees = "Safari,Messages,Musique,Réglages"

    private var progressionJour: Double {
        let cal = Calendar.current
        let debut = cal.startOfDay(for: Date())
        return Date().timeIntervalSince(debut) / 86400
    }
    private func format(_ secondes: Int) -> String {
        String(format: "%02d:%02d", secondes / 60, secondes % 60)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // Dashboard
                VStack(alignment: .leading, spacing: 4) {
                    Text("Aujourd'hui").font(.headline).foregroundStyle(.white)
                    ProgressView(value: progressionJour)
                    Text("\(Int(progressionJour * 100)) % de la journée")
                        .font(.caption).foregroundStyle(.gray)
                    HStack {
                        Text("CPU \(Int(manager.cpu)) %")
                        Text("RAM \(Int(manager.ram)) %")
                    }.font(.caption).foregroundStyle(.gray)
                }
                Divider()
                // Minuteurs
                VStack(alignment: .leading, spacing: 6) {
                    Text("Minuteurs").font(.headline).foregroundStyle(.white)
                    HStack {
                        ForEach([1, 5, 10, 25, 50], id: \.self) { m in
                            Button("\(m) min") { manager.lancerMinuteur(minutes: m) }
                        }
                    }
                    if manager.minuteurRestant > 0 || manager.minuteurActif {
                        HStack {
                            Text(format(manager.minuteurRestant))
                                .font(.title2.monospacedDigit()).foregroundStyle(.white)
                            Button(manager.minuteurActif ? "Pause" : "Reprendre") {
                                manager.minuteurActif.toggle()
                            }
                            Button("Annuler") {
                                manager.minuteurActif = false
                                manager.minuteurRestant = 0
                            }
                        }
                    }
                    HStack {
                        Text("Chrono \(format(manager.chrono))")
                            .font(.body.monospacedDigit()).foregroundStyle(.white)
                        Button(manager.chronoActif ? "Pause" : "Démarrer") {
                            manager.chronoActif.toggle()
                        }
                        Button("Remettre à zéro") { manager.chrono = 0 }
                    }
                }
                Divider()
                // Notes rapides
                VStack(alignment: .leading, spacing: 6) {
                    Text("Notes rapides").font(.headline).foregroundStyle(.white)
                    TextEditor(text: $notes)
                        .frame(height: 70)
                        .font(.body)
                }
                Divider()
                // Presse-papiers
                VStack(alignment: .leading, spacing: 6) {
                    Text("Presse-papiers").font(.headline).foregroundStyle(.white)
                    if manager.pressePapiers.isEmpty {
                        Text("Copie quelque chose, il apparaîtra ici.")
                            .font(.caption).foregroundStyle(.gray)
                    }
                    ForEach(manager.pressePapiers, id: \.self) { texte in
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(texte, forType: .string)
                        } label: {
                            Text(texte).lineLimit(1).frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
                Divider()
                // Raccourcis rapides
                VStack(alignment: .leading, spacing: 6) {
                    Text("Raccourcis rapides").font(.headline).foregroundStyle(.white)
                    HStack {
                        Button(manager.cafeine ? "Caffeine : oui" : "Caffeine : non") {
                            manager.basculerCafeine()
                        }
                        Button("Mode sombre") {
                            let script = "tell application \"System Events\" to tell appearance preferences to set dark mode to not dark mode"
                            NSAppleScript(source: script)?.executeAndReturnError(nil)
                        }
                        Button("Capture d'écran") {
                            let p = Process()
                            p.executableURL = URL(fileURLWithPath: "/usr/sbin/screencapture")
                            p.arguments = ["-i", "\(NSHomeDirectory())/Desktop/Capture-Plinco.png"]
                            try? p.run()
                        }
                        Button("Verrouiller") {
                            let p = Process()
                            p.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
                            p.arguments = ["displaysleepnow"]
                            try? p.run()
                        }
                    }
                }
                Divider()
                // Apps épinglées
                VStack(alignment: .leading, spacing: 6) {
                    Text("Apps épinglées").font(.headline).foregroundStyle(.white)
                    HStack {
                        ForEach(appsEpinglees.split(separator: ",").map(String.init), id: \.self) { nom in
                            Button(nom) {
                                NSWorkspace.shared.openApplication(
                                    at: URL(fileURLWithPath: "/Applications/\(nom).app"),
                                    configuration: NSWorkspace.OpenConfiguration())
                            }
                        }
                    }
                }
            }
            .padding(12)
        }
        .onAppear { manager.demarrer() }
    }
}
