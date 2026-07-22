//
//  SubmitState.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import Foundation

enum SubmitState {
    case idle
    case submitting
    case success
    case failed(Error)
}
