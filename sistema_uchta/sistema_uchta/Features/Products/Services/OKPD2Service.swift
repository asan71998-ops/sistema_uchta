//
//  OKPD2Service.swift
//  sistema_uchta
//
//  Загрузка справочника ОКПД2 и поиск кодов по названию.
//

import Foundation

struct OKPD2Entry: Identifiable, Equatable {
    let id = UUID()
    let code: String
    let name: String
}

final class OKPD2Service {

    static let shared = OKPD2Service()

    private var entries: [OKPD2Entry] = []
    private let queue = DispatchQueue(label: "okpd2.load")
    private var loaded = false

    /// Загружает справочник из okpd2.csv в бандле (один раз).
    func loadIfNeeded() {
        queue.sync {
            guard !loaded else { return }
            loaded = true
            guard let url = Bundle.main.url(forResource: "okpd2", withExtension: "csv"),
                  let data = try? Data(contentsOf: url),
                  let text = String(data: data, encoding: .utf8) else { return }
            let lines = text.components(separatedBy: .newlines)
            var list: [OKPD2Entry] = []
            for (idx, line) in lines.enumerated() {
                if idx == 0 && line.hasPrefix("code") { continue } // header
                let parts = parseCSVLine(line)
                guard parts.count >= 2 else { continue }
                let code = parts[0].trimmingCharacters(in: .whitespaces)
                let name = parts[1].trimmingCharacters(in: .whitespaces)
                if code.isEmpty && name.isEmpty { continue }
                list.append(OKPD2Entry(code: code, name: name))
            }
            entries = list
        }
    }

    /// Ищет записи ОКПД2, у которых название содержит заданную строку (без учёта регистра). Лимит результатов.
    func search(byName namePart: String, limit: Int = 15) -> [OKPD2Entry] {
        loadIfNeeded()
        let part = namePart.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard part.count >= 2 else { return [] }
        return queue.sync { () -> [OKPD2Entry] in
            entries.filter { $0.name.lowercased().contains(part) }
                .prefix(limit)
                .map { $0 }
        }
    }

    /// Парсит строку CSV с учётом кавычек (название может содержать запятые).
    private func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false
        for ch in line {
            if ch == "\"" {
                inQuotes.toggle()
                continue
            }
            if ch == "," && !inQuotes {
                result.append(current)
                current = ""
                continue
            }
            current.append(ch)
        }
        result.append(current)
        return result
    }
}
