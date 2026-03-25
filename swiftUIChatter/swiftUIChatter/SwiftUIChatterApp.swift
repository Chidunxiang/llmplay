//
//  swiftUIChatterApp.swift
//  swiftUIChatter
//
//  Created by Stephen Lol on 1/14/26.
//

import SwiftUI

@Observable
final class ChattViewModel {
    let appID = Bundle.main.bundleIdentifier

    let onTrailingEnd = "qwen3:0.6b"
    let sysmsg = "Start every assistant reply with GO BLUE!!!"

    let instruction = "Type a message…"
    var message = ""
    
    var hints = ""
    var errMsg = ""
    var showError = false
}

@main
struct swiftUIChatterApp: App {
    let viewModel = ChattViewModel()

    init() {
        LocManager.shared.startUpdates()
        // disable interaction until llmPrep is done
        Task { [self] in
            if let appID = viewModel.appID, !viewModel.sysmsg.isEmpty {
                await ChattStore.shared.llmPrep(
                    appID: appID,
                    chatt: Chatt(name: viewModel.onTrailingEnd, message: viewModel.sysmsg),
                    errMsg: Bindable(viewModel).errMsg)
                viewModel.showError = !viewModel.errMsg.isEmpty
            }
            if let appID = viewModel.appID {
                await ChattStore.shared.llmPlay(
                    appID: appID,
                    chatt: Chatt(name: viewModel.onTrailingEnd, message: "Yes"),
                    hints: Bindable(viewModel).hints,
                    winner: nil,
                    errMsg: Bindable(viewModel).errMsg)
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                ContentView()
                    .onAppear {
                        let scenes = UIApplication.shared.connectedScenes
                        let windowScene = scenes.first as? UIWindowScene
                        
                        if let wnd = windowScene?.windows.first {
                            let lagFreeField = UITextField()
                            
                            wnd.addSubview(lagFreeField)
                            lagFreeField.becomeFirstResponder()
                            lagFreeField.resignFirstResponder()
                            lagFreeField.removeFromSuperview()
                        }
                    }
            }
            .environment(viewModel)
        }
    }
}
