//
//  CarDetailViewModel.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation


@Observable
class CarDetailViewModel {
    var state: LoadState<CarModel> = .idle
    
    private let index: Int
    private let repository: CarRepository
    
    init(repository: CarRepository, atIndex: Int) {
        self.index = atIndex
        self.repository = repository
    }
    
    func load() async {
        state = .loading
        do {
            let car = try await repository.fetchCars(at: index)
            state = .loaded(car)
        } catch {
            state = .failed(error)
        }
        
    }
    
}
