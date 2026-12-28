import SwiftUI

private enum BrowserTab: String, CaseIterable, Identifiable {
    case images = "ẢNH PNG"
    case sequences = "CHUỖI"
    case maps = "MAP GỐC"
    case parts = "PART GỐC"
    var id: String { rawValue }
}

private struct AsyncAssetThumb: View {
    let entry: AssetEntry
    let store: ExternalAssetStore
    @State private var thumb: UIImage? = nil

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 4)
                .fill(StudioTheme.bg)
            if let img = thumb {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.none)
                    .aspectRatio(contentMode: .fit)
                    .padding(3)
            } else {
                ProgressView()
                    .scaleEffect(0.55)
            }
        }
        .frame(width: 48, height: 42)
        .onAppear {
            if thumb == nil {
                thumb = store.thumbnail(for: entry, maxSide: 72)
            }
        }
    }
}

private struct AnimatedGroupThumb: View {
    let group: AssetSequenceGroup
    let store: ExternalAssetStore

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.22)) { context in
            let tick = Int(context.date.timeIntervalSinceReferenceDate / 0.22)
            let idx = group.entries.isEmpty ? 0 : (abs(tick) % group.entries.count)
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(StudioTheme.bg)
                if idx < group.entries.count,
                   let img = store.thumbnail(for: group.entries[idx], maxSide: 72) {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.none)
                        .aspectRatio(contentMode: .fit)
                        .padding(3)
                }
                Text("\(group.frameCount)F")
                    .font(.system(size: 7.5, weight: .black, design: .monospaced))
                    .foregroundColor(StudioTheme.bg)
                    .padding(.horizontal, 3)
                    .padding(.vertical, 1)
                    .background(RoundedRectangle(cornerRadius: 2).fill(StudioTheme.green))
                    .padding(2)
            }
            .frame(width: 54, height: 42)
        }
    }
}

struct AssetBrowserDrawer: View {
    @ObservedObject var controller: StudioController
    @ObservedObject var store: ExternalAssetStore
    var onTapImportFolder: () -> Void

    @State private var activeTab: BrowserTab = .images
    @State private var selectedCategory: AssetCategory = .all
    @State private var searchText: String = ""

    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(StudioTheme.border).frame(height: 1)

            // Header bar: Tabs + Category filters + Search
            HStack(spacing: 6) {
                ForEach(BrowserTab.allCases) { tab in
                    let active = activeTab == tab
                    Button {
                        activeTab = tab
                    } label: {
                        Text(tabTitle(tab))
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(active ? StudioTheme.bg : StudioTheme.textMuted)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 4)
                            .background(RoundedRectangle(cornerRadius: 4).fill(active ? tabAccent(tab) : StudioTheme.bg))
                    }
                    .buttonStyle(.plain)
                }

                if activeTab == .images {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(AssetCategory.allCases) { cat in
                                let cnt = store.categoryCounts[cat] ?? 0
                                if cat == .all || cnt > 0 {
                                    let sel = selectedCategory == cat
                                    Button {
                                        selectedCategory = cat
                                    } label: {
                                        Text("\(cat.rawValue) (\(cnt))")
                                            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                            .foregroundColor(sel ? StudioTheme.amber : StudioTheme.textMuted)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .studioCard(border: sel ? StudioTheme.amber.opacity(0.8) : StudioTheme.border, fill: StudioTheme.bg, radius: 4)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                } else {
                    Spacer()
                }

                if activeTab == .images || activeTab == .sequences {
                    HStack(spacing: 4) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 9.5))
                            .foregroundColor(StudioTheme.textMuted)
                        TextField("Tìm...", text: $searchText)
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(StudioTheme.textPrimary)
                        if !searchText.isEmpty {
                            Button {
                                searchText = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 10))
                                    .foregroundColor(StudioTheme.textMuted)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .frame(width: 112)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 4)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
            .background(StudioTheme.cardElevated)

            Rectangle().fill(StudioTheme.border).frame(height: 1)

            if !store.isConnected {
                HStack(spacing: 10) {
                    Text(store.statusLine)
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                    Button(action: onTapImportFolder) {
                        Text("CHỌN Mobi Army 3 / out_army")
                            .font(.system(size: 10.5, weight: .black, design: .monospaced))
                            .foregroundColor(StudioTheme.bg)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 5).fill(StudioTheme.cyan))
                    }
                    .buttonStyle(.plain)
                }
                .frame(maxWidth: .infinity, minHeight: 74, maxHeight: 74)
                .background(StudioTheme.card)
            } else if activeTab == .images {
                imagesStrip
            } else if activeTab == .sequences {
                sequencesStrip
            } else if activeTab == .maps {
                mapsStrip
            } else {
                partsStrip
            }
        }
        .background(StudioTheme.card)
    }

    private func tabTitle(_ tab: BrowserTab) -> String {
        switch tab {
        case .images: return "ẢNH (\(store.allAssets.count))"
        case .sequences: return "CHUỖI (\(store.sequenceGroups.count))"
        case .maps: return "MAP (\(store.maps.count))"
        case .parts: return "PART (\(store.parts.count))"
        }
    }

    private func tabAccent(_ tab: BrowserTab) -> Color {
        switch tab {
        case .sequences: return StudioTheme.green
        case .maps: return StudioTheme.amber
        default: return StudioTheme.cyan
        }
    }

    private var imagesStrip: some View {
        let items = store.filteredAssets(category: selectedCategory, search: searchText)
        return ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 6) {
                ForEach(items) { entry in
                    Button {
                        controller.spawnAsset(entry)
                    } label: {
                        VStack(spacing: 2) {
                            AsyncAssetThumb(entry: entry, store: store)
                            Text(entry.name)
                                .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
                                .foregroundColor(StudioTheme.textPrimary)
                                .lineLimit(1)
                                .frame(width: 56)
                        }
                        .padding(4)
                        .studioCard(border: StudioTheme.border, fill: StudioTheme.cardElevated, radius: 5)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
        }
        .frame(height: 76)
    }

    private var sequencesStrip: some View {
        let groups = store.filteredSequenceGroups(search: searchText)
        return Group {
            if groups.isEmpty {
                HStack {
                    Text("Chưa có chuỗi ảnh cùng tên đánh số (ví dụ car31f0..4, busy0..4) trong thư mục hiện tại.")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                }
                .frame(maxWidth: .infinity, minHeight: 76, maxHeight: 76)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 6) {
                        ForEach(groups) { group in
                            Button {
                                controller.spawnSequenceGroup(group)
                            } label: {
                                VStack(spacing: 2) {
                                    AnimatedGroupThumb(group: group, store: store)
                                    Text(group.displayName)
                                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                                        .foregroundColor(StudioTheme.green)
                                        .lineLimit(1)
                                        .frame(width: 62)
                                }
                                .padding(4)
                                .studioCard(border: StudioTheme.green.opacity(0.45), fill: StudioTheme.cardElevated, radius: 5)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 5)
                }
                .frame(height: 76)
            }
        }
    }

    private var mapsStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 6) {
                ForEach(store.maps) { mp in
                    let cov = store.mapBrickCoverage(mp)
                    let full = cov.total > 0 && cov.matched == cov.total
                    Button {
                        controller.loadOriginalMap(mp)
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 4) {
                                Text(mp.name)
                                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                                    .foregroundColor(full ? StudioTheme.green : StudioTheme.textPrimary)
                                    .lineLimit(1)
                                Spacer()
                                Text("#\(mp.id)")
                                    .font(.system(size: 8.5, design: .monospaced))
                                    .foregroundColor(StudioTheme.textMuted)
                            }
                            Text("\(mp.w)x\(mp.h) · \(mp.bricks.count) gạch")
                                .font(.system(size: 8.5, design: .monospaced))
                                .foregroundColor(StudioTheme.textMuted)
                            Text(full ? "100% GẠCH GỐC" : "Khớp \(cov.matched)/\(cov.total)")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                                .foregroundColor(full ? StudioTheme.green : StudioTheme.amber)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .frame(width: 144, height: 62, alignment: .leading)
                        .studioCard(border: full ? StudioTheme.green.opacity(0.6) : StudioTheme.border, fill: StudioTheme.cardElevated, radius: 5)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
        }
        .frame(height: 76)
    }

    private var partsStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            LazyHStack(spacing: 6) {
                ForEach(Array(store.parts.enumerated()), id: \.offset) { idx, p in
                    if let first = p.frames.first(where: { $0.id > 0 }) {
                        Button {
                            controller.spawnPartSprite(partIndex: idx)
                        } label: {
                            VStack(spacing: 2) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 4).fill(StudioTheme.bg)
                                    if let cg = store.spriteImage(id: first.id) {
                                        Image(uiImage: UIImage(cgImage: cg))
                                            .resizable()
                                            .interpolation(.none)
                                            .aspectRatio(contentMode: .fit)
                                            .padding(3)
                                    } else {
                                        Text("#\(first.id)")
                                            .font(.system(size: 8, design: .monospaced))
                                            .foregroundColor(StudioTheme.textMuted)
                                    }
                                }
                                .frame(width: 48, height: 42)
                                Text("P\(idx)·T\(p.type)")
                                    .font(.system(size: 8, weight: .semibold, design: .monospaced))
                                    .foregroundColor(StudioTheme.cyan)
                            }
                            .padding(4)
                            .studioCard(border: StudioTheme.border, fill: StudioTheme.cardElevated, radius: 5)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 5)
        }
        .frame(height: 76)
    }
}
