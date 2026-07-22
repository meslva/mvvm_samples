//
//  Car.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation

struct CarModel: Codable, Identifiable, Hashable {
    let id: String
    var name: String
    
    var description: String
    var isHybrid: Bool
    
    var imageName: String
}





