//
//  CarData.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation


struct CarRepository {
    func fetchCars() async throws -> [CarModel] {
        return LocalServer.shared.fetchCars()
    }
    
    func fetchCars(at index: Int) async throws -> CarModel {
        return LocalServer.shared.fetchCar(at: index)
    }
    
    @discardableResult
    func putCar(_ car: NewCarModel) async throws -> CarModel {
        return LocalServer.shared.createCar(car)
    }
}

