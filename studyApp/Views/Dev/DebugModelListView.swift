//  DebugModelListView.swift
//  studyApp
//
//  DEV ONLY — see CLAUDE.md "Developer-Only Views". Generic entry list for a
//  single SwiftData model: view every record, delete one, or delete all.

import SwiftUI
import SwiftData

struct DebugModelListView<Model: PersistentModel, RowContent: View, Detail: View>: View {
    let title: String
    private let allowsDeletion: Bool
    @ViewBuilder private var rowContent: (Model) -> RowContent
    @ViewBuilder private var detail: (Model) -> Detail

    @Query private var items: [Model]
    @Environment(\.modelContext) private var modelContext
    @State private var isShowingDeleteAllConfirmation = false

    init(
        title: String,
        allowsDeletion: Bool = true,
        @ViewBuilder rowContent: @escaping (Model) -> RowContent,
        @ViewBuilder detail: @escaping (Model) -> Detail
    ) {
        self.title = title
        self.allowsDeletion = allowsDeletion
        self.rowContent = rowContent
        self.detail = detail
    }

    var body: some View {
        List {
            if items.isEmpty {
                ContentUnavailableView("No \(title)", systemImage: "tray")
            } else {
                ForEach(items, id: \.persistentModelID) { item in
                    NavigationLink {
                        detail(item)
                    } label: {
                        rowContent(item)
                    }
                    .swipeActions {
                        if allowsDeletion {
                            Button(role: .destructive) {
                                modelContext.delete(item)
                                try? modelContext.save()
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(title)
        .toolbar {
            if allowsDeletion {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(role: .destructive) {
                        isShowingDeleteAllConfirmation = true
                    } label: {
                        Label("Delete All", systemImage: "trash")
                    }
                    .disabled(items.isEmpty)
                }
            }
        }
        .confirmationDialog(
            "Delete all \(items.count) \(title)?",
            isPresented: $isShowingDeleteAllConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All \(title)", role: .destructive) {
                try? modelContext.delete(model: Model.self)
                try? modelContext.save()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This can't be undone, and may cascade-delete related records depending on this model's relationships.")
        }
    }
}
