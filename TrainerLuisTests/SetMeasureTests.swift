import Testing
@testable import TrainerLuis

@Suite("SetMeasure")
struct SetMeasureTests {
    @Test("Normalizing clamps zero and negative values to 1")
    func normalizedClamps() {
        #expect(SetMeasure.reps(0).normalized == .reps(1))
        #expect(SetMeasure.time(seconds: -5).normalized == .time(seconds: 1))
        #expect(SetMeasure.reps(8).normalized == .reps(8))
        #expect(SetMeasure.untracked.normalized == .untracked)
    }

    @Test("Each measure exposes only its own value")
    func componentAccessors() {
        #expect(SetMeasure.reps(8).repCount == 8)
        #expect(SetMeasure.reps(8).seconds == nil)
        #expect(SetMeasure.time(seconds: 15).seconds == 15)
        #expect(SetMeasure.time(seconds: 15).repCount == nil)
        #expect(SetMeasure.time(seconds: 15).isTimed)
        #expect(!SetMeasure.untracked.isTimed)
    }

    @Test("A blank Sets field falls back to a per-type default")
    func kindDefaultSets() {
        #expect(SetMeasure.Kind.reps.defaultSets == SetMeasure.defaultSets)
        #expect(SetMeasure.Kind.time.defaultSets == 1)
        #expect(SetMeasure.Kind.untracked.defaultSets == nil)
    }

    @Test(
        "Durations with units spelled out",
        arguments: [
            (0, "0m:00s"),
            (15, "0m:15s"),
            (900, "15m:00s"),
            (3900, "1h:05m:00s"),
            (-10, "0m:00s"),
        ]
    )
    func unitTimeText(seconds: Int, expected: String) {
        #expect(SetMeasure.unitTimeText(seconds) == expected)
    }

    @Test(
        "Prescriptions combine sets and measure",
        arguments: [
            (4, SetMeasure.reps(8), "4 sets × 8 reps"),
            (3, .time(seconds: 15), "3 sets × 0m:15s"),
            (nil, .time(seconds: 900), "15m:00s"),
            (1, .reps(1), "1 rep"),
            (3, .untracked, "3 sets"),
        ] as [(Int?, SetMeasure, String)]
    )
    func prescription(sets: Int?, measure: SetMeasure, expected: String) {
        #expect(SetPrescription.text(sets: sets, measure: measure) == expected)
    }

    @Test("Nothing to print for a single untracked effort")
    func emptyPrescription() {
        #expect(SetPrescription.text(sets: nil, measure: .untracked) == nil)
    }
}
