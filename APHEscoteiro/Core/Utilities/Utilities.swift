import Foundation
import UIKit

// MARK: - Estado de carregamento usado pelos ViewControllers

enum LoadState<Value> {
    case idle
    case loading
    case loaded(Value)
    case failed(ErrorDisplay)

    var value: Value? {
        if case .loaded(let value) = self { return value }
        return nil
    }

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }
}

// MARK: - Erros para exibição

struct ErrorDisplay: Equatable {
    let icon: String
    let title: String
    let message: String
    let canRetry: Bool
}

enum ErrorPresentation {
    static func message(for error: Error) -> String { display(for: error).message }

    static func display(for error: Error) -> ErrorDisplay {
        guard let apiError = error as? APIError else {
            return ErrorDisplay(icon: "exclamationmark.triangle", title: "Algo deu errado",
                                message: "Tente novamente em instantes.", canRetry: true)
        }
        switch apiError {
        case .offline:
            return ErrorDisplay(icon: "wifi.slash", title: "Sem conexão",
                                message: "Verifique sua internet e tente novamente.", canRetry: true)
        case .timeout:
            return ErrorDisplay(icon: "clock.badge.exclamationmark", title: "Tempo esgotado",
                                message: "O servidor demorou para responder. Tente novamente.", canRetry: true)
        case .invalidCredentials:
            return ErrorDisplay(icon: "lock.fill", title: "Não foi possível entrar",
                                message: "E-mail ou senha incorretos.", canRetry: false)
        case .unauthorized, .sessionExpired:
            return ErrorDisplay(icon: "lock.fill", title: "Sessão expirada",
                                message: "Entre novamente para continuar.", canRetry: false)
        case .forbidden(let detail):
            return ErrorDisplay(icon: "hand.raised.fill", title: "Acesso não autorizado",
                                message: detail ?? "Você só pode consultar jovens das atividades em que está aprovado na equipe de APH.",
                                canRetry: false)
        case .notFound:
            return ErrorDisplay(icon: "magnifyingglass", title: "Não encontrado",
                                message: "O registro solicitado não foi encontrado.", canRetry: false)
        case .medicalRecordUnavailable:
            return ErrorDisplay(icon: "doc.text.magnifyingglass", title: "Ficha médica indisponível",
                                message: "Este jovem ainda não tem ficha médica disponível no PAXTU. Procure a chefia ou os responsáveis.",
                                canRetry: false)
        case .paxtuUnavailable:
            return ErrorDisplay(icon: "icloud.slash", title: "PAXTU indisponível",
                                message: "Não foi possível consultar o PAXTU agora. Tente novamente em alguns minutos.",
                                canRetry: true)
        case .validation(let message):
            return ErrorDisplay(icon: "exclamationmark.circle", title: "Verifique os dados", message: message, canRetry: false)
        case .server:
            return ErrorDisplay(icon: "server.rack", title: "Erro no servidor",
                                message: "Tente novamente em instantes.", canRetry: true)
        case .decoding, .unknown:
            return ErrorDisplay(icon: "exclamationmark.triangle", title: "Algo deu errado",
                                message: "Tente novamente em instantes.", canRetry: true)
        }
    }
}

// MARK: - Datas

enum DateText {
    static let locale = Locale(identifier: "pt_BR")

    static func date(_ date: Date) -> String {
        date.formatted(.dateTime.day(.twoDigits).month(.twoDigits).year().locale(locale))
    }

    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour(.twoDigits(amPM: .omitted)).minute(.twoDigits).locale(locale))
    }

    static func dateTime(_ date: Date) -> String { "\(self.date(date)) às \(time(date))" }

    static func longDay(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(locale)).capitalizedFirst
    }

    static func range(_ start: Date, _ end: Date) -> String {
        Calendar.current.isDate(start, inSameDayAs: end)
            ? "\(date(start)), \(time(start)) – \(time(end))"
            : "\(date(start)) a \(date(end))"
    }

    /// "Hoje", "Ontem" ou a data.
    static func relativeDay(_ value: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(value) { return "Hoje" }
        if calendar.isDateInYesterday(value) { return "Ontem" }
        return longDay(value)
    }

    static func age(from birthDate: Date) -> Int {
        Calendar.current.dateComponents([.year], from: birthDate, to: .now).year ?? 0
    }
}

// MARK: - Validação

enum Validators {
    static func isValidEmail(_ value: String) -> Bool {
        value.trimmed.wholeMatch(of: #/[^\s@]+@[^\s@]+\.[^\s@]{2,}/#) != nil
    }
}

// MARK: - Extensões

extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }

    var nilIfBlank: String? { trimmed.isEmpty ? nil : trimmed }

    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }

    var initials: String {
        let words = split(separator: " ")
        guard let first = words.first?.first else { return "" }
        let last = words.count > 1 ? words.last?.first : nil
        return (String(first) + (last.map { String($0) } ?? "")).uppercased()
    }
}

@MainActor
func hideKeyboard() {
    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
}
