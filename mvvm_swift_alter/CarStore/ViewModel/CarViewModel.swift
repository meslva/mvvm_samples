//
//  CarStore.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import SwiftUI
import Combine


@Observable
class CarViewModel {
    var state: LoadState<[CarModel]> = .idle
    
    private let repository: CarRepository
    
    init(repository: CarRepository) {
        self.repository = repository
    }
    
    func load() async {
        if !state.isLoaded {
            state = .loading
        }
        do {
            let cars = try await repository.fetchCars()
            state = .loaded(cars)
        } catch {
            state = .failed(error)
        }
    }
}
