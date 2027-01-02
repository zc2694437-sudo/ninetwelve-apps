import SwiftUI

/// 一段大運的十二個方面。
///
/// 以該大運最後一年的年運為第一宮，往下接滿十二宮；
/// 第 N 宮就用第 N 宮的含義去讀。
struct LuckAspectsView: View {
    let period: LuckPeriod
    let aspects: [LuckAspect]
    let lang: Lang

    @Environment(\.dismiss) private var dismiss

    private var t: T { T(lang) }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 14) {
                ForEach(aspects) { item in
                    AspectRow(item: item, period: period, allAspects: aspects, lang: lang)
                }
            }
            .padding(16)
        }
        .scrollIndicators(.hidden)
        .background(PageBackground())
        .navigationTitle(t("大運十二方面", "Twelve aspects",
                           "Los doce aspectos", "I dodici aspetti"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(t("完成", "Done", "Listo", "Fatto")) { dismiss() }
            }
        }
    }
}

/// 十二方面裡的一列。左邊是第幾宮，右邊是那一宮的盤與判讀。
private struct AspectRow: View {
    let item: LuckAspect
    let period: LuckPeriod
    let allAspects: [LuckAspect]
    let lang: Lang

    @State private var showing = false

    private var t: T { T(lang) }

    private var internalTriggers: TriggerList {
        let matched = allAspects
            .filter { $0.row.reading.result == item.aspect || $0.row.reading.cause == item.aspect }
            .map { (palace: $0.aspect, row: $0.row) }
        return TriggerList(kind: .luckAspects, span: period.span, items: matched)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                // 這裡的數字是「第幾個方面」，也就是要用哪一宮的含義去讀
                PalaceChip(palace: item.aspect, lang: lang)

                VStack(alignment: .leading, spacing: 2) {
                    Text(t.palaceNamed(item.aspect))
                        .font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(t.triple(item.row.triple))
                        .font(.system(.caption, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 6)

                VerdictBadge(reading: item.row.reading, lang: lang, compact: true)
            }

            Text(Palace.brief(item.aspect, lang: lang))
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(CardBackground())
        .contentShape(Rectangle())
        .onTapGesture { showing = true }
        .sheet(isPresented: $showing) {
            NavigationStack {
                RowDetailView(row: item.row, lang: lang, displayPalace: item.aspect, triggers: internalTriggers)
            }
            .presentationDetents([.medium, .large])
        }
    }
}
