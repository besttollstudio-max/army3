import SwiftUI
import CoreGraphics

// MARK: - Modular Equipment Slot IDs (Mở rộng đồ mới chỉ cần thêm case + đăng ký trong ArmyEquipmentCatalog.swift)

enum ArmyHairID: String, Equatable, CaseIterable {
    case greenBandana
}

enum ArmyBodyID: String, Equatable, CaseIterable {
    case khakiSoldier
}

enum ArmyLegsID: String, Equatable, CaseIterable {
    case khakiBoots
}

enum ArmyBackpackID: String, Equatable, CaseIterable {
    case khakiPack
}

enum ArmyWeaponID: String, Equatable, CaseIterable {
    case boxRifle
}

/// Bộ trang bị tách rời từng slot (Tóc • Thân • Chân • Balo • Súng).
/// Về sau thêm trang phục, tóc hoặc vũ khí mới chỉ cần đổi đúng ID của slot đó.
struct ArmyCharacterLoadout: Equatable {
    var hair: ArmyHairID = .greenBandana
    var body: ArmyBodyID = .khakiSoldier
    var legs: ArmyLegsID = .khakiBoots
    var backpack: ArmyBackpackID? = .khakiPack
    var weapon: ArmyWeaponID = .boxRifle

    static let defaultGreenSoldier = ArmyCharacterLoadout()
}

// MARK: - Sprite Slice & Per-Part Local Pivot

struct ArmySpriteSlice: Hashable {
    let assetName: String
    let atlasRect: CGRect
    /// Điểm khớp neo cục bộ (theo pixel gốc 1x) để mọi món đồ mới tự bám khít khớp xương.
    let pivot: CGPoint

    var nativeSize: CGSize {
        CGSize(
            width: atlasRect.width / ArmyCharacterRig.atlasScale,
            height: atlasRect.height / ArmyCharacterRig.atlasScale
        )
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(assetName)
        hasher.combine(Int(atlasRect.origin.x))
        hasher.combine(Int(atlasRect.origin.y))
        hasher.combine(Int(atlasRect.size.width))
        hasher.combine(Int(atlasRect.size.height))
    }
}

// MARK: - 17-Pose Skeleton & Layer Ordering (Chuẩn Army 3)

enum ArmyHeadAngle: Int, CaseIterable {
    case angle1 = 1 // Thẳng (0°)
    case angle2 = 2 // Ngẩng nhẹ (+22°)
    case angle3 = 3 // Ngẩng cao (+45°)
    case angle4 = 4 // Ngẩng tối đa (+68° / +90°)
}

enum ArmyArmPose: Int, CaseIterable {
    case a1 = 1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11
}

enum ArmyLegPose: Int, CaseIterable {
    case l1 = 1, l2, l3, l4, l5, l6, l7
}

enum ArmyWeaponAngle: Int, CaseIterable {
    case m45 = 0, m22, deg0, p22, p45, p68, p90
}

enum ArmyPoseZOrder {
    /// Đứng thở / Cất 3–4 / Chạy 1–4: Súng sau Balo -> Balo -> Chân -> Thân/Tay -> Tóc/Đầu
    case gunBehindBalo
    /// Ngắm -45°..+90° & Cất 1: Balo -> Chân -> Lót bụng -> Súng (SAU ĐẦU, không che mặt) -> Tóc/Đầu -> Tay cầm
    case aimGunBehindHead
    /// Cất 2 (Vắt vai): Súng sau Balo -> Balo -> Chân -> Lót bụng -> Tóc/Đầu -> Tay vắt vai
    case holsterArmFront
}

struct ArmyPoseSkeleton {
    let headAngle: ArmyHeadAngle
    let armPose: ArmyArmPose
    let legPose: ArmyLegPose
    let weaponAngle: ArmyWeaponAngle
    let zOrder: ArmyPoseZOrder

    let neckJoint: CGPoint
    let backJoint: CGPoint
    let groundJoint: CGPoint
    let shoulderJoint: CGPoint
    let torsoJoint: CGPoint?
    let weaponJoint: CGPoint
}

enum ArmyCharacterPose: Int, CaseIterable {
    case idle1 = 0
    case idle2 = 1
    case aimM45 = 2
    case aimM22 = 3
    case aim0 = 4
    case aimP22 = 5
    case aimP45 = 6
    case aimP68 = 7
    case aimP90 = 8
    case holster1 = 9
    case holster2 = 10
    case holster3 = 11
    case holster4 = 12
    case run1 = 13
    case run2 = 14
    case run3 = 15
    case run4 = 16

    var skeleton: ArmyPoseSkeleton {
        switch self {
        case .idle1:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a1,
                legPose: .l1,
                weaponAngle: .m22,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 94.0, y: 125.0),
                backJoint: CGPoint(x: 70.0, y: 135.0),
                groundJoint: CGPoint(x: 85.5, y: 189.0),
                shoulderJoint: CGPoint(x: 76.8, y: 140.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 97.6, y: 141.0)
            )
        case .idle2:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a1,
                legPose: .l1,
                weaponAngle: .m22,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 94.0, y: 129.0),
                backJoint: CGPoint(x: 70.0, y: 139.0),
                groundJoint: CGPoint(x: 85.5, y: 189.0),
                shoulderJoint: CGPoint(x: 76.8, y: 144.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 97.6, y: 145.0)
            )
        case .aimM45:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a2,
                legPose: .l2,
                weaponAngle: .m45,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 102.0, y: 125.0),
                backJoint: CGPoint(x: 66.0, y: 127.0),
                groundJoint: CGPoint(x: 87.5, y: 190.0),
                shoulderJoint: CGPoint(x: 90.0, y: 142.3),
                torsoJoint: CGPoint(x: 88.0, y: 142.0),
                weaponJoint: CGPoint(x: 104.1, y: 120.5)
            )
        case .aimM22:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a2,
                legPose: .l2,
                weaponAngle: .m22,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 102.0, y: 125.0),
                backJoint: CGPoint(x: 70.0, y: 127.0),
                groundJoint: CGPoint(x: 87.5, y: 190.0),
                shoulderJoint: CGPoint(x: 87.0, y: 130.3),
                torsoJoint: CGPoint(x: 88.0, y: 135.0),
                weaponJoint: CGPoint(x: 100.6, y: 125.0)
            )
        case .aim0:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a3,
                legPose: .l2,
                weaponAngle: .deg0,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 106.0, y: 129.0),
                backJoint: CGPoint(x: 70.0, y: 135.0),
                groundJoint: CGPoint(x: 87.5, y: 190.0),
                shoulderJoint: CGPoint(x: 91.0, y: 137.6),
                torsoJoint: CGPoint(x: 87.0, y: 136.0),
                weaponJoint: CGPoint(x: 116.2, y: 129.0)
            )
        case .aimP22:
            return ArmyPoseSkeleton(
                headAngle: .angle2,
                armPose: .a4,
                legPose: .l2,
                weaponAngle: .p22,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 91.0, y: 124.0),
                backJoint: CGPoint(x: 74.0, y: 139.0),
                groundJoint: CGPoint(x: 87.5, y: 190.0),
                shoulderJoint: CGPoint(x: 97.6, y: 127.4),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 126.3, y: 117.0)
            )
        case .aimP45:
            return ArmyPoseSkeleton(
                headAngle: .angle3,
                armPose: .a5,
                legPose: .l3,
                weaponAngle: .p45,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 80.0, y: 128.0),
                backJoint: CGPoint(x: 74.0, y: 144.0),
                groundJoint: CGPoint(x: 88.0, y: 189.0),
                shoulderJoint: CGPoint(x: 94.8, y: 129.8),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 110.7, y: 113.5)
            )
        case .aimP68:
            return ArmyPoseSkeleton(
                headAngle: .angle4,
                armPose: .a6,
                legPose: .l3,
                weaponAngle: .p68,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 76.0, y: 126.0),
                backJoint: CGPoint(x: 78.0, y: 144.0),
                groundJoint: CGPoint(x: 88.0, y: 189.0),
                shoulderJoint: CGPoint(x: 96.9, y: 117.4),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 104.6, y: 97.5)
            )
        case .aimP90:
            return ArmyPoseSkeleton(
                headAngle: .angle4,
                armPose: .a6,
                legPose: .l3,
                weaponAngle: .p90,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 76.0, y: 122.0),
                backJoint: CGPoint(x: 82.0, y: 144.0),
                groundJoint: CGPoint(x: 88.0, y: 189.0),
                shoulderJoint: CGPoint(x: 88.9, y: 113.4),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 112.4, y: 71.5)
            )
        case .holster1:
            return ArmyPoseSkeleton(
                headAngle: .angle2,
                armPose: .a4,
                legPose: .l1,
                weaponAngle: .p22,
                zOrder: .aimGunBehindHead,
                neckJoint: CGPoint(x: 75.0, y: 124.0),
                backJoint: CGPoint(x: 74.0, y: 136.0),
                groundJoint: CGPoint(x: 81.5, y: 189.0),
                shoulderJoint: CGPoint(x: 86.6, y: 123.4),
                torsoJoint: CGPoint(x: 84.0, y: 138.0),
                weaponJoint: CGPoint(x: 98.3, y: 105.0)
            )
        case .holster2:
            return ArmyPoseSkeleton(
                headAngle: .angle2,
                armPose: .a2,
                legPose: .l1,
                weaponAngle: .p68,
                zOrder: .holsterArmFront,
                neckJoint: CGPoint(x: 75.0, y: 124.0),
                backJoint: CGPoint(x: 74.0, y: 136.0),
                groundJoint: CGPoint(x: 81.5, y: 189.0),
                shoulderJoint: CGPoint(x: 79.0, y: 130.3),
                torsoJoint: CGPoint(x: 84.0, y: 138.0),
                weaponJoint: CGPoint(x: 48.6, y: 78.5)
            )
        case .holster3:
            return ArmyPoseSkeleton(
                headAngle: .angle2,
                armPose: .a1,
                legPose: .l1,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 75.0, y: 124.0),
                backJoint: CGPoint(x: 74.0, y: 136.0),
                groundJoint: CGPoint(x: 81.5, y: 189.0),
                shoulderJoint: CGPoint(x: 72.8, y: 133.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 36.6, y: 94.5)
            )
        case .holster4:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a1,
                legPose: .l1,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 90.0, y: 125.0),
                backJoint: CGPoint(x: 66.0, y: 135.0),
                groundJoint: CGPoint(x: 81.5, y: 189.0),
                shoulderJoint: CGPoint(x: 72.8, y: 140.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 36.6, y: 102.5)
            )
        case .run1:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a8,
                legPose: .l4,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 114.0, y: 125.0),
                backJoint: CGPoint(x: 82.0, y: 131.0),
                groundJoint: CGPoint(x: 94.0, y: 190.0),
                shoulderJoint: CGPoint(x: 90.6, y: 134.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 56.6, y: 94.5)
            )
        case .run2:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a9,
                legPose: .l5,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 106.0, y: 129.0),
                backJoint: CGPoint(x: 74.0, y: 127.0),
                groundJoint: CGPoint(x: 92.0, y: 189.0),
                shoulderJoint: CGPoint(x: 83.7, y: 132.6),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 48.6, y: 94.5)
            )
        case .run3:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a10,
                legPose: .l6,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 110.0, y: 129.0),
                backJoint: CGPoint(x: 82.0, y: 127.0),
                groundJoint: CGPoint(x: 88.0, y: 189.0),
                shoulderJoint: CGPoint(x: 86.6, y: 137.0),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 60.6, y: 94.5)
            )
        case .run4:
            return ArmyPoseSkeleton(
                headAngle: .angle1,
                armPose: .a11,
                legPose: .l7,
                weaponAngle: .p68,
                zOrder: .gunBehindBalo,
                neckJoint: CGPoint(x: 106.0, y: 125.0),
                backJoint: CGPoint(x: 70.0, y: 123.0),
                groundJoint: CGPoint(x: 91.0, y: 185.0),
                shoulderJoint: CGPoint(x: 80.2, y: 135.9),
                torsoJoint: nil,
                weaponJoint: CGPoint(x: 52.6, y: 86.5)
            )
        }
    }
}
