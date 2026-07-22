//
//  AddCarView.swift
//  DemoProject
//
//  Created by meslva on 7/22/26.
//

import SwiftUI

struct AddCarView: View {
    
    @State private var viewModel: AddCarViewModel
    @Environment(\.dismiss) private var dismiss
    
    init() {
        _viewModel = State(initialValue: AddCarViewModel(repository: CarRepository()))
    }
    
    var body: some View {
        
        @Bindable var viewModel = viewModel
        
        Form {
            Section(header: Text("Car Details")) {
                Image(systemName: "car.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .padding()
                
                DataInput(title: "Model", userInput: $viewModel.name)
                DataInput(title: "Description", userInput: $viewModel.description)
                
                Toggle(isOn: $viewModel.isHybrid) {
                    Text("Hybrid")
                        .font(.headline)
                }
                .padding()
            }
            
            Section {
                submitContent
            }
            
        }
    }
    
    @ViewBuilder
    private var submitContent: some View {
        switch viewModel.state {
        case .submitting:
            ProgressView()
        case .failed(let error):
            Text("[Error] : \(error.localizedDescription)")
        case .idle, .success:
            Button("Add Car") {
                Task {
                    await viewModel.addCar()
                    if case .success = viewModel.state {
                        dismiss()
                    }
                }
            }
        }
    }

}


struct DataInput: View {
    var title: String
    @Binding var userInput: String
    
    var body: some View {
        VStack(alignment: .leading)  {
            Text(title)
                .font(.headline)
            TextField("Enter \(title)", text: $userInput)
                .textFieldStyle(RoundedBorderTextFieldStyle())
        }
        .padding()
    }
}

#Preview {
    AddCarView()
}
