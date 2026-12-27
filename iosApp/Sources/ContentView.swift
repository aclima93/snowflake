import Shared
import SwiftUI

struct ContentView: View {
    private let capacity = models.Capacity.Companion.shared.fromValue(value: nil)

    var body: some View {
        Text("People to help at the same time: \(capacity.value)")
            .padding()
    }
}
