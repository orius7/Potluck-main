//
//  RecipeDetailView.swift
//  Potluck
//
//  Created by Itea on 4/15/25.
//

import SwiftUI

struct RecipeDetail: Codable {
    let title: String
    let image: String?
    let summary: String?
    let instructions: String?
    let extendedIngredients: [Ingredient]?
}

struct Ingredient: Codable, Identifiable {
    let id: Int
    let original: String
}

@MainActor
class RecipeDetailViewModel: ObservableObject {
    @Published var recipeDetail: RecipeDetail?
    @Published var isLoading = false
    @Published var errorMessage: String?

    let apiKey = "0ab4fb5901c742ff998a554e9209f848" //hide when pushing to repo

    func fetchDetails(for id: Int) async {
        isLoading = true
        errorMessage = nil

        let urlString = "https://api.spoonacular.com/recipes/\(id)/information?apiKey=\(apiKey)"

        guard let url = URL(string: urlString) else {
            errorMessage = "Invalid URL."
            isLoading = false
            return
        }

        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoded = try JSONDecoder().decode(RecipeDetail.self, from: data)
            recipeDetail = decoded
        } catch {
            print("Fetch failed: \(error)")
            errorMessage = "Could not load recipe details."
        }

        isLoading = false
    }
}

struct RecipeDetailView: View {
    let recipe: Recipe
    @StateObject private var viewModel = RecipeDetailViewModel()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                if let detail = viewModel.recipeDetail {
                    //image of meal
                    if let imageUrl = detail.image,
                       let url = URL(string: imageUrl) {
                        AsyncImage(url: url) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable()
                                    .scaledToFit()
                            case .failure(_):
                                Image(systemName: "photo")
                            default:
                                ProgressView()
                            }
                        }
                        .frame(height: 200)
                    }

                    //title food
                    Text(detail.title)
                        .font(.title).bold()

                    //ingredients
                    if let ingredients = detail.extendedIngredients {
                        Text("Ingredients:")
                            .font(.headline)
                        ForEach(ingredients) { ingredient in
                            Text("• \(ingredient.original)")
                                .font(.body)
                        }
                    }

                    //instructions
                    if let instructions = detail.instructions {
                        Text("Instructions:")
                            .font(.headline)
                            .padding(.top, 10)

                        Text(instructions)
                            .font(.body)
                    }
                } else if viewModel.isLoading {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity)
                } else if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                }
            }
            .padding()
        }
        .navigationTitle("Recipe Details")
        .task {
            await viewModel.fetchDetails(for: recipe.id)
        }
    }
}




