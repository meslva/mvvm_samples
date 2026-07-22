//
//  LocalServer.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation

class LocalServer {
    static let shared = LocalServer()
    
    private var storage: [CarModel]
    
    
    private init() {
        storage = Self.loadJson("carData.json")
    }
    
    private static func loadJson<T: Decodable>(_ filename: String) -> T {
        let data: Data
        
        guard let file = Bundle.main.url(forResource: filename, withExtension: nil) else {
            fatalError("Couldn't find \(filename) in main bundle.")
        }
        
        do {
            data = try Data(contentsOf: file)
        } catch {
            fatalError("Count not loaf \(filename): \(error)")
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            fatalError("Unable to parse \(filename): \(error)")
        }
    }
    
    func fetchCars() -> [CarModel] {
        return storage
    }
    
    
    func fetchCar(at index: Int) -> CarModel {
        return storage[index]
    }
    
    @discardableResult
    func createCar(_ newCar: NewCarModel) -> CarModel {
        let car = CarModel(id: UUID().uuidString,
                           name: newCar.name,
                           description: newCar.description,
                           isHybrid: newCar.isHybrid,
                           imageName: newCar.imageName)
        storage.append(car)
        return car
    }
}
