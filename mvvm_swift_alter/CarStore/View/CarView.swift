//
//  CarView.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import SwiftUI

struct CarView: View {
    
    @State private var viewModel = CarViewModel(repository: CarRepository())
    
    var body: some View {
        content
            .navigationTitle(Text("Car Store"))
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(value: "Add Car") {
                        Text("Add")
                            .foregroundStyle(.blue)
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
            .navigationDestination(for: Int.self) { index in
                CarDetailView(index: index)
            }
            .navigationDestination(for: String.self) { _ in
                AddCarView()
            }
            .task {
                await viewModel.load()
            }
            .refreshable {
                await viewModel.load()
            }
    }
    
    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
        case .failed(let error):
            Text("[Error] : \(error.localizedDescription)")
        case .loaded(let cars):
            List {
                ForEach(0..<cars.count, id: \.self) { index in
                    NavigationLink(value: index) {
                        ListCell(car: cars[index])
                    }
                }
            }
        }
    }
}

struct ListCell: View {
    var car: CarModel
    
    var body: some View {
        HStack {
            Image(car.imageName)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 100, height: 60)
            Text(car.name)
        }
    }
}

#Preview {
    CarView()
}
