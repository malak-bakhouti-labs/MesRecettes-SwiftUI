import SwiftUI

struct Recipe: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let imageName: String
    let ingredients: [String]
    var isFavorite: Bool = false
}

struct ContentView: View {
    @State private var searchText = ""
    @State private var recipes: [Recipe] = [
        Recipe(
            name: "Pancakes moelleux",
            description: "De délicieux pancakes légers pour le petit-déjeuner.",
            imageName: "pancakes",
            ingredients: ["200 g de farine", "2 œufs", "250 ml de lait", "1 sachet de levure"]
        ),
        Recipe(
            name: "Salade méditerranéenne",
            description: "Une salade fraîche, colorée et savoureuse.",
            imageName: "salade",
            ingredients: ["2 tomates", "1 concombre", "100 g de feta", "Huile d’olive"],
            isFavorite: true
        ),
        Recipe(
            name: "Pâtes au pesto",
            description: "Des pâtes au basilic frais et au parmesan.",
            imageName: "pesto",
            ingredients: ["250 g de pâtes", "100 g de pesto", "50 g de parmesan", "Huile d’olive"]
        ),
        Recipe(
            name: "Tacos au poulet",
            description: "Des tacos gourmands au poulet et aux légumes.",
            imageName: "tacos",
            ingredients: ["4 tortillas", "200 g de poulet", "1 avocat", "1 tomate"]
        ),
        Recipe(
            name: "Soupe de légumes",
            description: "Une soupe maison chaleureuse et réconfortante.",
            imageName: "soupe",
            ingredients: ["3 carottes", "2 pommes de terre", "1 oignon", "1 litre de bouillon"]
        ),
        Recipe(
            name: "Smoothie fraise-banane",
            description: "Une boisson fruitée, fraîche et onctueuse.",
            imageName: "smoothie",
            ingredients: ["150 g de fraises", "1 banane", "200 ml de lait", "1 cuillère de miel"],
            isFavorite: true
        )
    ]

    private var filteredRecipes: [Recipe] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return recipes }
        return recipes.filter {
            $0.name.localizedStandardContains(query) ||
            $0.description.localizedStandardContains(query)
        }
    }

    private func toggleFavorite(id: UUID) {
        guard let index = recipes.firstIndex(where: { $0.id == id }) else { return }
        recipes[index].isFavorite.toggle()
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredRecipes) { recipe in
                    RecipeRowView(recipe: recipe) {
                        toggleFavorite(id: recipe.id)
                    }
                }
            }
            .listStyle(.plain)
            .overlay {
                if filteredRecipes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Aucune recette trouvée")
                            .font(.headline)
                        Text("Essayez une autre recherche.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .allowsHitTesting(false)
                }
            }
            .navigationTitle("Mes Recettes")
            .searchable(text: $searchText,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: "Rechercher une recette")
            .navigationDestination(for: UUID.self) { recipeID in
                if let index = recipes.firstIndex(where: { $0.id == recipeID }) {
                    RecipeDetailView(recipe: $recipes[index]) {
                        toggleFavorite(id: recipeID)
                    }
                }
            }
        }
        .tint(.orange)
    }
}
