//
//  Date+Extensions.swift
//  sistema_uchta
//

import Foundation

extension Date {
    var shortDateString: String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .none
        f.locale = Locale(identifier: "ru_RU")
        return f.string(from: self)
    }
    var dateTimeString: String {
        let f = DateFormatter()
        f.dateStyle = .short
        f.timeStyle = .short
        f.locale = Locale(identifier: "ru_RU")
        return f.string(from: self)
    }
}
