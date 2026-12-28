import SwiftUI

struct HierarchyPanelView: View {
    @ObservedObject var controller: StudioController

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Text("CÂY LỚP (\(controller.scene.nodes.count))")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.cyan)
                Spacer()
                Button {
                    controller.spawnCharacter()
                } label: {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(StudioTheme.green)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(StudioTheme.cardElevated)

            Rectangle().fill(StudioTheme.border).frame(height: 1)

            if controller.scene.nodes.isEmpty {
                VStack(spacing: 6) {
                    Text("Cảnh đang trống")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                    Text("Chọn ảnh ở thanh dưới hoặc bấm + NV")
                        .font(.system(size: 9, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted.opacity(0.75))
                        .multilineTextAlignment(.center)
                }
                .padding(10)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    LazyVStack(spacing: 3) {
                        ForEach(controller.sortedHierarchyNodes) { node in
                            hierarchyRow(node: node)
                        }
                    }
                    .padding(5)
                }
            }
        }
        .frame(width: 158)
        .background(StudioTheme.card)
        .overlay(
            Rectangle()
                .fill(StudioTheme.border)
                .frame(width: 1),
            alignment: .trailing
        )
    }

    private func hierarchyRow(node: SceneNode) -> some View {
        let selected = controller.selectedNodeId == node.id
        let badgeColor: Color
        switch node.kind {
        case .character: badgeColor = StudioTheme.green
        case .brick: badgeColor = StudioTheme.amber
        case .sprite: badgeColor = StudioTheme.cyan
        }

        return HStack(spacing: 4) {
            Text(node.kind.badge)
                .font(.system(size: 7.5, weight: .black, design: .monospaced))
                .foregroundColor(StudioTheme.bg)
                .padding(.horizontal, 3)
                .padding(.vertical, 1.5)
                .background(RoundedRectangle(cornerRadius: 2).fill(badgeColor))

            VStack(alignment: .leading, spacing: 0) {
                Text(node.name)
                    .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
                    .foregroundColor(selected ? StudioTheme.cyan : StudioTheme.textPrimary)
                    .lineLimit(1)
                Text("Z:\(node.zIndex)")
                    .font(.system(size: 7.5, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
            }

            Spacer(minLength: 2)

            Button {
                controller.toggleVisibility(id: node.id)
            } label: {
                Image(systemName: node.visible ? "eye" : "eye.slash")
                    .font(.system(size: 9.5))
                    .foregroundColor(node.visible ? StudioTheme.textMuted : StudioTheme.red)
            }
            .buttonStyle(.plain)

            Button {
                controller.toggleLock(id: node.id)
            } label: {
                Image(systemName: node.locked ? "lock.fill" : "lock.open")
                    .font(.system(size: 9.5))
                    .foregroundColor(node.locked ? StudioTheme.amber : StudioTheme.textMuted.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 5)
        .padding(.vertical, 4)
        .background(
            RoundedRectangle(cornerRadius: 4)
                .fill(selected ? StudioTheme.cardElevated : Color.clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(selected ? StudioTheme.cyan.opacity(0.8) : Color.clear, lineWidth: 1)
        )
        .contentShape(Rectangle())
        .onTapGesture {
            controller.selectedNodeId = node.id
        }
    }
}
