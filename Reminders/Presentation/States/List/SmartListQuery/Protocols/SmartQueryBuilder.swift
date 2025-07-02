//
//  QueryProtocol.swift
//  Reminders
//
//  Created by Максим Грищенков on 30.09.2025.
//
import SwiftUI

protocol SmartQueryBuilder  {
    func buildQuery() -> FilterQuery
}
