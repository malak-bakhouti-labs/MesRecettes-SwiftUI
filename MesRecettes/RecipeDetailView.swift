import SwiftUI
import UIKit

struct RecipeDetailView: View {
    @Binding var recipe: Recipe
    let onToggleFavorite: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                GeometryReader { geometry in
                    Group {
                        if let uiImage = UIImage(named: recipe.imageName) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "fork.knife")
                                .resizable()
                                .scaledToFit()
                                .padding(45)
                                .foregroundColor(.orange)
                                .background(Color.orange.opacity(0.1))
                        }
                    }
                    .frame(width: geometry.size.width, height: 205)
                    .clipShape(RoundedRectangle(cornerRadius: 18))
                    .accessibilityLabel(Text("Photo de \(recipe.name)"))
                }
                .frame(height: 205)

                Text(recipe.name)
                    .font(.title2.bold())

                Label(recipe.isFavorite ? "Recette favorite" : "Non favorite",
                      systemImage: recipe.isFavorite ? "heart.fill" : "heart")
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(recipe.isFavorite ? .red : .secondary)
                    .accessibilityLabel(recipe.isFavorite ? "Recette favorite" : "Non favorite")
                    .accessibilityIdentifier("favorite-status")

                VStack(alignment: .leading, spacing: 7) {
                    Text("Description")
                        .font(.headline)
                    Text(recipe.description)
                        .foregroundColor(.secondary)
                }

                Divider()

                VStack(alignment: .leading, spacing: 8) {
                    Text("Ingrédients")
                        .font(.title3.weight(.semibold))

                    ForEach(recipe.ingredients, id: \.self) { ingredient in
                        HStack(spacing: 10) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.orange)
                                .accessibilityHidden(true)
                            Text(ingredient)
                                .font(.body)
                        }
                    }
                }

                Button {
                    withAnimation(.easeInOut) {
                        onToggleFavorite()
                    }
                } label: {
                    Label(recipe.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris",
                          systemImage: recipe.isFavorite ? "heart.fill" : "heart")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(14)
                        .foregroundColor(.white)
                        .background(recipe.isFavorite ? Color.red : Color.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(recipe.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris")
                .accessibilityIdentifier("detail-favorite-button")
            }
            .padding(16)
        }
        .navigationTitle("Détail de la recette")
        .navigationBarTitleDisplayMode(.inline)
    }
}
