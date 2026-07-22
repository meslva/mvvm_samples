//
//  CarDetailView.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import SwiftUI

struct CarDetailView: View {
    
    @State private var viewModel: CarDetailViewModel
    
    init(index: Int) {
        _viewModel = State(initialValue: CarDetailViewModel(repository: CarRepository(), atIndex:index))
    }
    
    var body: some View {
        Form{
            content
        }
        .task {
            await viewModel.load()
        }
    }
    
    @ViewBuilder
    var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
        case .failed(let error):
            Text("[Error] : \(error.localizedDescription)")
        case .loaded(let car):
            Image(car.imageName)
                .resizable()
                .cornerRadius(12.0)
                .aspectRatio(contentMode: .fit)
                .padding()
            
            Text(car.name)
                .font(.headline)
            
            Text(car.description)
                .font(.body)
            
            HStack {
                Text("Hybrid").font(.headline)
                Spacer()
                Image(systemName: car.isHybrid ? "checkmark.circle" : "xmark.circle")
            }
        }
    }
    
}

#Preview {
    CarDetailView(index: 0)
}
