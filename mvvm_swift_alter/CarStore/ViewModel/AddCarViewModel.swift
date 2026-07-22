//
//  AddCarViewModel.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation

@Observable
class AddCarViewModel {
    
    var name: String = ""
    var description: String = ""
    var isHybrid: Bool = false
    var state: SubmitState = .idle
     
    let repository: CarRepository
    
    init(repository: CarRepository) {
        self.repository = repository
    }
    
    func addCar() async {
        state = .submitting
        let newCar = NewCarModel(name: name,
                                 description: description,
                                 isHybrid: isHybrid,
                                 imageName: "tesla_model_3")
        do {
            try await repository.putCar(newCar)
            state = .success
        } catch {
            state = .failed(error)
        }
        
    }
}
