//
//  Decimal+Extensions.swift
//  sistema_uchta
//

import Foundation

extension Decimal {
    var asNSDecimalNumber: NSDecimalNumber { self as NSDecimalNumber }
}

extension NSDecimalNumber {
    var asDecimal: Decimal { self as Decimal }
}
