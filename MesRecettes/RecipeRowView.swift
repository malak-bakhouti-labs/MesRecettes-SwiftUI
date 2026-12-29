import SwiftUI
import UIKit

struct RecipeRowView: View {
    let recipe: Recipe
    let onToggleFavorite: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            NavigationLink(value: recipe.id) {
                HStack(spacing: 12) {
                    Group {
                        if let uiImage = UIImage(named: recipe.imageName) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                        } else {
                            Image(systemName: "fork.knife")
                                .resizable()
                                .scaledToFit()
                                .padding(16)
                                .foregroundColor(.orange)
                                .background(Color.orange.opacity(0.1))
                        }
                    }
                    .frame(width: 68, height: 68)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 5) {
                        Text(recipe.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text(recipe.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(2)
                    }
                }
            }
            .accessibilityIdentifier("recipe-link-\(recipe.imageName)")

            Button(action: onToggleFavorite) {
                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                    .font(.system(size: 23))
                    .foregroundColor(recipe.isFavorite ? .red : .secondary)
                    .frame(minWidth: 40, minHeight: 44)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(recipe.isFavorite ? "Retirer des favoris" : "Ajouter aux favoris")
            .accessibilityIdentifier("favorite-\(recipe.imageName)")
        }
        .padding(.vertical, 5)
    }
}
