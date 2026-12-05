//
//  Button.swift
//  Day05
//
//  Created by Maarten Engels on 05/12/2026.
//

enum Button: Equatable, Hashable {
    case number(Int)
    case multiply(Int)
    case divide(Int)
    case oct
    case replace(Int, Int)
    case bksp

    static func make(_ string: String) -> Button? {
        var string = string
        string.replace("[", with: "")
        string.replace("]", with: "")


        if string == "oct" {
            return .oct
        }

        if string == "bksp" {
            return .bksp
        }


        if string.contains("->") {
            if let firstCharacter = string.first, let lastCharacter = string.last,
            let firstNumber = Int(String(firstCharacter)), let lastNumber = Int(String(lastCharacter)) {
                return .replace(firstNumber, lastNumber)
            }
        }

        if string.contains("/") {
            if let lastCharacter = string.last,
               let number = Int(String(lastCharacter)) {
                return .divide(number)
            }
        }

        if string.contains("*") {
            if let lastCharacter = string.last,
               let number = Int(String(lastCharacter)) {
                return .multiply(number)
            }
        }

        if string.count == 1, let number = Int(string) {
            return .number(number)
        }

        return nil
    }
}
