import SwiftUI

// MARK: - Active Session Tab
struct ActiveSessionTabView: View {
    @ObservedObject var viewModel: VitaStudyViewModel
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                if let tree = viewModel.activeTree, let task = viewModel.currentTask {
                    FocusSessionView(tree: tree, task: task, viewModel: viewModel)
                } else {
                    FocusHomeView(viewModel: viewModel)
                }
            }
            .padding(16)
        }
    }
}
