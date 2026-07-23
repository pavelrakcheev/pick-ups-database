import SwiftUI

struct EmptySelectionView: View {
    var body: some View {
        ContentUnavailableView(
            "Выберите ПВЗ",
            systemImage: "shippingbox",
            description: Text("Данные выбранного пункта появятся здесь")
        )
    }
}
