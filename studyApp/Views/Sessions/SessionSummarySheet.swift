import SwiftUI
import SwiftData

// The session is already saved when this appears, so dismissing it any way loses nothing.
struct SessionSummarySheet: View {
    @State private var vm: SessionSummaryViewModel

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(filter: #Predicate<StudyLocation> { $0.showsInPicker }, sort: \StudyLocation.createdAt)
    private var places: [StudyLocation]

    init(session: StudySession, tracking: StudyTrackingViewModel) {
        _vm = State(initialValue: SessionSummaryViewModel(session: session, tracking: tracking))
    }

    var body: some View {
        NavigationStack {
            Form {
                timeSection
                placeSection
            }
            .navigationTitle(vm.subjectName ?? "Session complete")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("sessionSummaryDoneButton")
                }
            }
        }
    }

    private var timeSection: some View {
        Section {
            LabeledContent("Started", value: vm.startedAt.formatted(date: .omitted, time: .shortened))
            LabeledContent("Ended", value: vm.endedAt.formatted(date: .omitted, time: .shortened))
            LabeledContent("Study time", value: Duration.seconds(vm.studyDuration).formatted(.time(pattern: .hourMinuteSecond)))
            if vm.endedAt > vm.startedAt {
                SessionStudyBar(spans: vm.spans, range: vm.startedAt...vm.endedAt)
                    .padding(.vertical, 4)
            }
        }
    }

    private var placeSection: some View {
        Section("Where did you study?") {
            Picker("Place", selection: placeSelection) {
                Text("No place").tag(String?.none)
                ForEach(places) { place in
                    Label(place.name, systemImage: place.systemImage)
                        .tag(Optional(place.name))
                }
                // A hidden or deleted place stays listed while it's still the selection.
                if let name = vm.placeName, !places.contains(where: { $0.name == name }) {
                    Label(name, systemImage: "mappin.and.ellipse").tag(Optional(name))
                }
            }
            .pickerStyle(.inline)
            .labelsHidden()
        }
    }

    private var placeSelection: Binding<String?> {
        Binding(
            get: { vm.placeName },
            set: { name in
                guard name != vm.placeName else { return }
                vm.selectPlace(places.first { $0.name == name }, context: modelContext)
            }
        )
    }
}

#Preview {
    // swiftlint:disable:next force_try
    let container = try! ModelContainer(
        for: Schema(AppSchema.models),
        configurations: ModelConfiguration(isStoredInMemoryOnly: true)
    )
    container.mainContext.insert(StudyLocation(name: "Library", systemImage: "books.vertical"))
    let session = StudySession(
        startedAt: .now.addingTimeInterval(-3600),
        endedAt: .now,
        sections: [StudySection(startedAt: .now.addingTimeInterval(-3600), endedAt: .now)]
    )
    container.mainContext.insert(session)

    return SessionSummarySheet(session: session, tracking: StudyTrackingViewModel())
        .modelContainer(container)
}
