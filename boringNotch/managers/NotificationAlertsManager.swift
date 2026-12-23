// Développement en collaboration avec Mohamed Akkour
import EventKit
import Foundation

/// Alertes dans l'encoche : réunions et rappels à venir.
/// macOS ne permet pas de lire les notifications des autres apps ;
/// Plinco affiche donc ses propres alertes calendrier/rappels.
@MainActor
final class NotificationAlertsManager {
    static let shared = NotificationAlertsManager()
    private let store = EKEventStore()
    private var timer: Timer?
    private var dejaAlerte: Set<String> = []

    func demarrer() {
        guard timer == nil else { return }
        verifier()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.verifier() }
        }
    }

    private func verifier() {
        guard UserDefaults.standard.object(forKey: "notificationsEncoche") as? Bool ?? true else { return }
        let maintenant = Date()
        if EKEventStore.authorizationStatus(for: .event) == .fullAccess {
            let fin = maintenant.addingTimeInterval(11 * 60)
            let pred = store.predicateForEvents(withStart: maintenant, end: fin, calendars: nil)
            for evenement in store.events(matching: pred) where !evenement.isAllDay {
                let minutes = Int(evenement.startDate.timeIntervalSince(maintenant) / 60)
                alerter(cle: "evt-\(evenement.eventIdentifier ?? "")-\(minutes <= 1 ? 1 : 10)",
                        titre: evenement.title ?? "Réunion",
                        sousTitre: minutes <= 1 ? "Commence maintenant" : "Dans \(minutes) min",
                        icone: "calendar")
            }
        }
        if EKEventStore.authorizationStatus(for: .reminder) == .fullAccess {
            let pred = store.predicateForIncompleteReminders(
                withDueDateStarting: maintenant.addingTimeInterval(-60),
                ending: maintenant.addingTimeInterval(11 * 60), calendars: nil)
            store.fetchReminders(matching: pred) { [weak self] rappels in
                guard let self else { return }
                Task { @MainActor in
                    for rappel in rappels ?? [] {
                        guard let echeance = rappel.dueDateComponents?.date else { continue }
                        let minutes = Int(echeance.timeIntervalSince(maintenant) / 60)
                        self.alerter(cle: "rap-\(rappel.calendarItemIdentifier)-\(minutes <= 1 ? 1 : 10)",
                                     titre: rappel.title ?? "Rappel",
                                     sousTitre: minutes <= 1 ? "Maintenant" : "Dans \(minutes) min",
                                     icone: "bell.fill")
                    }
                }
            }
        }
    }

    private func alerter(cle: String, titre: String, sousTitre: String, icone: String) {
        guard !dejaAlerte.contains(cle) else { return }
        dejaAlerte.insert(cle)
        BoringViewCoordinator.shared.showNotification(titre: titre, sousTitre: sousTitre, icone: icone)
    }
}
