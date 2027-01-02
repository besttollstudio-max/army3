import Foundation
import SwiftUI
import UIKit
import CoreGraphics

// MARK: - Authentic Mobi Army 3 Fixed-Point Math ($q::$LQ, $q::$PD, $q::$qD, M[944..959])

enum Army3FixedMath {
    /// Bảng sin[0..90] chuẩn gốc nhân 1024 (<< 10) trích trực tiếp từ GameLogic.dll
    static let sinTable: [Int] = [
        0, 18, 36, 54, 71, 89, 107, 125, 143, 160, 178, 195, 213, 230, 248, 265,
        282, 299, 316, 333, 350, 367, 384, 400, 416, 433, 449, 465, 481, 496, 512, 527,
        543, 558, 573, 587, 602, 616, 630, 644, 658, 672, 685, 698, 711, 724, 737, 749,
        761, 773, 784, 796, 807, 818, 828, 839, 849, 859, 868, 878, 887, 896, 904, 912,
        920, 928, 935, 943, 949, 956, 962, 968, 974, 979, 984, 989, 994, 998, 1002, 1005,
        1008, 1011, 1014, 1016, 1018, 1020, 1022, 1023, 1023, 1024, 1024
    ]

    static let tanTable: [Int] = {
        var arr = [Int](repeating: 0, count: 91)
        for i in 0...90 {
            let c = sinTable[90 - i]
            arr[i] = (c != 0) ? ((sinTable[i] << 10) / c) : Int.max
        }
        return arr
    }()

    static func fixAngle(_ a: Int) -> Int {
        var r = a % 360
        if r < 0 { r += 360 }
        return r
    }

    static func sinFixed(_ angle: Int) -> Int {
        let a = fixAngle(angle)
        if a < 90 { return sinTable[a] }
        if a < 180 { return sinTable[180 - a] }
        if a < 270 { return -sinTable[a - 180] }
        return -sinTable[360 - a]
    }

    static func cosFixed(_ angle: Int) -> Int {
        let a = fixAngle(angle)
        if a < 90 { return sinTable[90 - a] }
        if a < 180 { return -sinTable[a - 90] }
        if a < 270 { return -sinTable[270 - a] }
        return sinTable[a - 270]
    }

    /// Căn bậc hai số nguyên chuẩn M[959] trong GameLogic.dll
    static func isqrt(_ n: Int) -> Int {
        if n <= 0 { return 0 }
        var x = n
        var y = (x + 1) >> 1
        while y < x {
            x = y
            y = (x + n / x) >> 1
        }
        return x
    }

    /// Chuẩn 100% M[948] trong GameLogic.dll:
    /// 0° = Phải (dx>0, dy=0), 90° = Lên (dx=0, dy>0), 180° = Trái (dx<0, dy=0), 270° = Xuống (dx=0, dy<0)
    static func atan2Fixed(dx: Int, dy: Int) -> Int {
        if dx == 0 {
            if dy == 0 { return 0 }
            return dy > 0 ? 90 : 270
        }
        let ratio = abs((dy << 10) / dx)
        var ang = 90
        for i in 0...90 {
            if tanTable[i] >= ratio {
                ang = i
                break
            }
        }
        if dy >= 0 && dx < 0 { ang = 180 - ang }
        else if dy < 0 && dx < 0 { ang = 180 + ang }
        else if dy < 0 && dx >= 0 { ang = 360 - ang }
        return fixAngle(ang)
    }

    /// Góc bắn thế giới [0..359] chuẩn gốc: quay phải = localAngle (-45..90 -> 315..90), quay trái = 180 - localAngle
    static func worldAngle(localAngle: Int, facingRight: Bool) -> Int {
        return fixAngle(facingRight ? localAngle : (180 - localAngle))
    }

    /// Tọa độ đầu nòng súng chuẩn $Cb::$op
    static func muzzlePoint(footX: Int, footY: Int, worldAngle: Int, isLaserPow: Bool = false) -> (x: Int, y: Int) {
        if isLaserPow {
            let rad = Double(worldAngle) * Double.pi / 180.0
            let mx = footX - 3 + Int((20.0 * Foundation.cos(rad)).rounded())
            let my = footY - 12 - Int((20.0 * Foundation.sin(rad)).rounded())
            return (mx, my)
        }
        let mx = footX + ((20 * cosFixed(worldAngle)) >> 10)
        let my = footY - 12 - ((20 * sinFixed(worldAngle)) >> 10)
        return (mx, my)
    }
}

// MARK: - Battle Mode & Configuration

enum BattleModeKind: String, Equatable {
    case training      // Khu luyện tập Cầu Băng (HD Ice Bridge + Trainer 3)
    case duel1v1       // Chiến đấu 1v1
    case team2v2       // Đấu đội 2v2

    var title: String {
        switch self {
        case .training: return "Luyện tập"
        case .duel1v1: return "Chiến đấu 1v1"
        case .team2v2: return "Đấu đội 2v2"
        }
    }
}

enum BattleDifficulty: Int, CaseIterable, Identifiable, Equatable {
    case easy = 0
    case normal = 1
    case hard = 2

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .easy: return "Tập sự"
        case .normal: return "Tinh nhuệ"
        case .hard: return "Ác mộng"
        }
    }

    var statMultiplier: Double {
        switch self {
        case .easy: return 0.78
        case .normal: return 1.02
        case .hard: return 1.38
        }
    }

    var aiForceJitter: Int {
        switch self {
        case .easy: return 3
        case .normal: return 1
        case .hard: return 0
        }
    }

    var aiAngleJitter: Int {
        switch self {
        case .easy: return 5
        case .normal: return 2
        case .hard: return 0
        }
    }
}

struct BattleLaunchRequest: Equatable {
    let mode: BattleModeKind
    let mapId: Int?
    let difficulty: BattleDifficulty
}

// MARK: - Weapon Ballistics & Visual Spec (Chuẩn 100% $i::$hF, $p::$jM, $Cb::$op, $g::$JA)

enum BattleBulletStyle: Equatable {
    case rocket          // 0: AT / M72 / RPG / Javelin / Stinger (bulletType=0)
    case rifle           // 1: K98 / Garand / Carbine / Dragunov / MG36 (bulletType=1)
    case machineGun      // 2: MG42 / MG60 / M134 / M61 / XM196 (bulletType=2)
    case banana          // 3: Súng chuối (bulletType=9)
    case shotgun         // 4: Hoa cải / RM-870 / Leone / GP-30 / M1216 (bulletType=10)
    case mortar          // 5: Súng cối / Rocket (bulletType=11)
    case chicken         // 6: Súng Gà / Chiến Giáp Đen Cam (bulletType=19)
    case boomerang       // 7: Boomerang (bulletType=21)
    case captainShield   // Captain America (bulletType=21, Boomerang xuyên đa mục tiêu)
    case axe             // 8: Rìu / Apache (bulletType=17)
    case laser           // 9: Lazer (bulletType=49)
    case goldenMonkey    // Khỉ Vàng v2 (chuối sét tím)
    case itemBomb        // Bom phá đất (6) / Lựu đạn (7) / B52 (4) / Đạn trái phá (16)
    case itemTeleport    // Dịch chuyển (5)
    case itemLaser       // Đạn Laze vật phẩm (14)
    case itemMeteor      // Mưa sao băng (23) / Mưa đạn (28)
    case itemMissile4    // Tên lửa x4 (26)
    case itemFreeze      // Đóng băng (55)
    case itemWeb         // Tơ nhện (8 / 56)
    case itemPoison      // Bom độc (51)
    case itemDrill       // Khoan đất (30) / Xuyên đất (25)
    case itemVortex      // Vòi rồng (13)
}

struct BattleWeaponBallistics {
    let gunIndex: Int               // 0..9 chuẩn $i::$hF
    let bulletType: Int             // 0,1,2,9,10,11,19,21,17,49 chuẩn $Cb::$Fp
    let minAngleDeg: Int            // chuẩn $p::$jM: [-45,-45,-45,30,20,0,-45,-45,1,20]
    let maxAngleDeg: Int            // 90
    let windScale: Int              // % ảnh hưởng gió (0..80)
    let gravity: Int                // % trọng lực mỗi tick (30..120)
    let powWindScale: Int
    let powGravity: Int
    let spreadAngles: [Int]         // góc tách chùm mỗi loạt (MG: [-5,0,5], Chuối: [-6,-2,2,6])
    let bulletsPerShot: Int         // số đạn thường
    let powBulletsPerShot: Int      // số đạn khi POW
    let shotDelayTicks: Int         // số tick cách nhau giữa các viên liên thanh (0 nếu bắn chùm)
    let usesForce2: Bool            // Gà (19) thả trứng · Rìu (17) tách 3
    let isBoomerang: Bool           // Boomerang (21) quay đầu sau đỉnh
    let isLaser: Bool               // Lazer (49) lên đỉnh rồi bắn tia thẳng / POW bắn thẳng
    let style: BattleBulletStyle
    let spriteName: String
    var spriteFrames: Int = 1
    var smokeSpriteName: String = "eff_smoke2.png"
    var smokeFrames: Int = 7
    let explosionName: String
    let explosionFrames: Int
    let craterRadius: Int
    let spinsInFlight: Bool
    let isDarkOrangeChicken: Bool
    var isCaptainShield: Bool = false
    var k98VfxTier: Int = 0
    var mgVfxTier: Int = 0
    var vxDragPermille: Int = 0

    var aimCircleSpriteName: String {
        let span = maxAngleDeg - minAngleDeg
        if span >= 120 { return "hud_circle_135.png" }
        if span >= 85 { return "hud_circle_90.png" }
        if span >= 68 { return "hud_circle_70.png" }
        return "hud_circle_60.png"
    }

    /// Bảng ánh xạ cứng 1-1 giữa itemId gốc (`dataItem`) -> nhánh `sub` (0..10) chuẩn GameLogic.dll (M[792] / M[195] / M[718] / M[2820])
    static func canonicalSubBranch(forItemId wid: Int, fallbackName: String) -> Int {
        switch wid {
        // sub = 0: AT / Rocket (bulletType = 0 · 1 viên · gió 80% · trọng lực 100% · góc -45..90)
        case 110...119, 392, 393, 413, 414, 417...421, 575, 635, 648, 694, 706:
            return 0
        // sub = 1: Súng trường K98 / Garand / Carbine / Dragunov / MG36 (bulletType = 1 · 2 viên · POW 6 viên xuyên đất)
        case 120...129, 391, 394, 396, 415, 464, 465, 490, 636, 695:
            return 1
        // sub = 2: Súng Hoa cải / Shotgun (bulletType = 2 · 3 viên tỏa chùm [-5,0,5] · POW 7 viên [-9..+9] · gió 80% · trọng lực 60% · góc -45..90)
        case 150...159, 637, 696:
            return 2
        // sub = 3: Súng chuối & Khỉ / Hawk Eyes (bulletType = 9 · 4 viên tỏa [-6,-2,2,6] · gió 40% · trọng lực 90% · góc 30..90)
        case 140...149, 397, 400, 401, 462, 493, 504, 638, 693, 697, 9504:
            return 3
        // sub = 4: Súng cối / Rocket cối (bulletType = 10 · 3 viên liên thanh · gió 50% · trọng lực 80% · góc 20..90)
        case 160...169, 639, 698:
            return 4
        // sub = 5: Tiểu liên MG42 / MG60 / M134 / Vulcan / XM196 (bulletType = 11 · 5 viên liên thanh · POW 10 viên · gió 30% · trọng lực 90% · góc 0..90)
        case 130...139, 427...431, 576, 640, 699:
            return 5
        // sub = 6: Súng Gà / Chiến Giáp Đen Cam (bulletType = 19 · 1 viên · Lực 2 thả trứng · gió 20% · trọng lực 50% · góc -45..90)
        case 170...179, 491, 641, 700, 9600:
            return 6
        // sub = 7: Boomerang & Captain (bulletType = 21 · 1 viên quay đầu sau đỉnh · gió 10% · trọng lực 50% · góc 1..90)
        case 190...199, 395, 422...426, 435, 436, 586, 642, 701:
            return 7
        // sub = 8: Rìu / Apache (bulletType = 17 · 1 viên · Lực 2 tách 3 · gió 30% · trọng lực 100% · góc -45..90)
        case 180...189, 643, 702:
            return 8
        // sub = 9: Lazer & Ultron / Mark 50 (bulletType = 49 · 1 viên · đỉnh bắn tia thẳng · gió 40% · trọng lực 70% · góc 20..90)
        case 200...209, 398, 416, 463, 644, 671, 703:
            return 9
        // sub = 10: Bom Boss (295)
        case 295:
            return 10
        default:
            let lower = fallbackName.lowercased()
            if lower.contains("k98") || lower.contains("garand") || lower.contains("carbine") || lower.contains("dragunov") || lower.contains("mg36") { return 1 }
            if lower.contains("flint") || lower.contains("rm-870") || lower.contains("leone") || lower.contains("gp-30") || lower.contains("m1216") { return 2 }
            if lower.contains("chuối") || lower.contains("khỉ") { return 3 }
            if lower.contains("cối") || lower.contains("rocket") { return 4 }
            if lower.contains("mg42") || lower.contains("mg60") || lower.contains("m134") || lower.contains("vulcan") || lower.contains("xm196") || lower.contains("m61") { return 5 }
            if lower.contains("gà") { return 6 }
            if lower.contains("boomerang") || lower.contains("captain") { return 7 }
            if lower.contains("rìu") || lower.contains("apache") { return 8 }
            if lower.contains("lazer") || lower.contains("ultron") { return 9 }
            return 0
        }
    }

    static func resolve(weaponItem: ShopItemDef?, equippedSkinId: Int?) -> BattleWeaponBallistics {
        let wid = equippedSkinId ?? weaponItem?.id ?? 110
        if wid == 395 || weaponItem?.id == 395 {
            return BattleWeaponBallistics(
                gunIndex: 7, bulletType: 21, minAngleDeg: 1, maxAngleDeg: 90,
                windScale: 10, gravity: 50, powWindScale: 10, powGravity: 50,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 2, shotDelayTicks: 10,
                usesForce2: false, isBoomerang: true, isLaser: false,
                style: .captainShield, spriteName: "bull_khien.png", explosionName: "eff_no.png", explosionFrames: 5,
                craterRadius: 20, spinsInFlight: true, isDarkOrangeChicken: false, isCaptainShield: true
            )
        }
        if wid == 9600 || weaponItem?.id == 9600 {
            return BattleWeaponBallistics(
                gunIndex: 6, bulletType: 19, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 20, gravity: 50, powWindScale: 20, powGravity: 50,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: true, isBoomerang: false, isLaser: false,
                style: .chicken, spriteName: "bull_chicken.png", explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 22, spinsInFlight: false, isDarkOrangeChicken: true
            )
        }
        if wid == 9504 || weaponItem?.id == 9504 {
            return BattleWeaponBallistics(
                gunIndex: 3, bulletType: 9, minAngleDeg: 30, maxAngleDeg: 90,
                windScale: 40, gravity: 90, powWindScale: 40, powGravity: 90,
                spreadAngles: [-6, -2, 2, 6], bulletsPerShot: 4, powBulletsPerShot: 4, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .goldenMonkey, spriteName: "bull_chuoi.png", spriteFrames: 1, explosionName: "eff_electric.png", explosionFrames: 4,
                craterRadius: 22, spinsInFlight: true, isDarkOrangeChicken: false
            )
        }

        let sub = canonicalSubBranch(forItemId: weaponItem?.id ?? wid, fallbackName: weaponItem?.name ?? "AT4")
        let actualId = weaponItem?.id ?? wid

        switch sub {
        case 1:
            // Súng trường K98..Kim cương (sub=1 -> bulletType=1 · 2 viên · POW 6 viên liên thanh, KHÔNG xuyên đất chuẩn M[195]+M[2820] · gió 50% · trọng lực 50% · góc -45..90)
            let k98Tier: Int
            let k98Sprite: String
            switch actualId {
            case 120: k98Tier = 1; k98Sprite = "bull_k98_1.png"
            case 121: k98Tier = 2; k98Sprite = "bull_k98_2.png"
            case 122: k98Tier = 3; k98Sprite = "bull_k98_3.png"
            default:  k98Tier = 4; k98Sprite = "bull_k98_4.png"
            }
            return BattleWeaponBallistics(
                gunIndex: 1, bulletType: 1, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 50, gravity: 50, powWindScale: 50, powGravity: 50,
                spreadAngles: [0], bulletsPerShot: 2, powBulletsPerShot: 6, shotDelayTicks: 10,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .rifle, spriteName: k98Sprite, spriteFrames: 1,
                explosionName: "eff_k98_hit\(k98Tier).png",
                explosionFrames: 11,
                craterRadius: 15, spinsInFlight: false, isDarkOrangeChicken: false,
                k98VfxTier: k98Tier
            )

        case 2:
            // Hoa cải / Shotgun (sub=2 -> bulletType=2 · 3 viên tỏa chùm [-5,0,5] · POW 7 viên · gió 80% · trọng lực 60% · góc -45..90)
            return BattleWeaponBallistics(
                gunIndex: 2, bulletType: 2, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 80, gravity: 60, powWindScale: 80, powGravity: 60,
                spreadAngles: [-5, 0, 5], bulletsPerShot: 3, powBulletsPerShot: 7, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .shotgun, spriteName: "bull_cannon.png", spriteFrames: 2,
                explosionName: "eff_no.png", explosionFrames: 5,
                craterRadius: 14, spinsInFlight: false, isDarkOrangeChicken: false
            )

        case 3:
            // Súng chuối & Khỉ (sub=3 -> bulletType=9 · 4 viên tỏa [-6,-2,2,6] · gió 40% · trọng lực 90% · góc 30..90)
            return BattleWeaponBallistics(
                gunIndex: 3, bulletType: 9, minAngleDeg: 30, maxAngleDeg: 90,
                windScale: 40, gravity: 90, powWindScale: 40, powGravity: 90,
                spreadAngles: [-6, -2, 2, 6], bulletsPerShot: 4, powBulletsPerShot: 4, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .banana, spriteName: "bull_chuoi.png", spriteFrames: 1,
                explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 18, spinsInFlight: true, isDarkOrangeChicken: false
            )

        case 4:
            // Súng cối / Rocket (sub=4 -> bulletType=10 · 3 viên liên thanh · gió 50% · trọng lực 80% · góc 20..90)
            return BattleWeaponBallistics(
                gunIndex: 4, bulletType: 10, minAngleDeg: 20, maxAngleDeg: 90,
                windScale: 50, gravity: 80, powWindScale: 50, powGravity: 80,
                spreadAngles: [0], bulletsPerShot: 3, powBulletsPerShot: 3, shotDelayTicks: 10,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .mortar, spriteName: "bull_bomb.png", spriteFrames: 2,
                explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 17, spinsInFlight: true, isDarkOrangeChicken: false
            )

        case 5:
            // Tiểu liên MG42..M61/XM196 (sub=5 -> bulletType=11 · 5 viên liên thanh · POW 10 viên · gió 30% · trọng lực 90% · góc 0..90)
            let mgTier: Int
            let mgSprite: String
            switch actualId {
            case 130: mgTier = 1; mgSprite = "bull_mg_1.png"
            case 131: mgTier = 2; mgSprite = "bull_mg_2.png"
            case 132: mgTier = 3; mgSprite = "bull_mg_3.png"
            default:  mgTier = 4; mgSprite = "bull_mg_4.png"
            }
            return BattleWeaponBallistics(
                gunIndex: 5, bulletType: 11, minAngleDeg: 0, maxAngleDeg: 90,
                windScale: 30, gravity: 90, powWindScale: 30, powGravity: 90,
                spreadAngles: [0], bulletsPerShot: 5, powBulletsPerShot: 10, shotDelayTicks: 10,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .machineGun, spriteName: mgSprite, spriteFrames: 1,
                explosionName: "eff_mg_hit\(mgTier).png",
                explosionFrames: 11,
                craterRadius: 12, spinsInFlight: false, isDarkOrangeChicken: false,
                mgVfxTier: mgTier
            )

        case 6:
            // Súng Gà (sub=6 -> bulletType=19 · 1 viên · Lực 2 thả trứng · gió 20% · trọng lực 50% · góc -45..90)
            return BattleWeaponBallistics(
                gunIndex: 6, bulletType: 19, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 20, gravity: 50, powWindScale: 20, powGravity: 50,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: true, isBoomerang: false, isLaser: false,
                style: .chicken, spriteName: "bull_chicken.png", spriteFrames: 1,
                explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 20, spinsInFlight: false, isDarkOrangeChicken: false
            )

        case 7:
            // Boomerang (sub=7 -> bulletType=21 · 1 viên quay đầu sau đỉnh cả thường & POW chuẩn M[2820] · gió 10% · trọng lực 50% · góc 1..90)
            return BattleWeaponBallistics(
                gunIndex: 7, bulletType: 21, minAngleDeg: 1, maxAngleDeg: 90,
                windScale: 10, gravity: 50, powWindScale: 10, powGravity: 50,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: true, isLaser: false,
                style: .boomerang, spriteName: "bull_boomerang.png", spriteFrames: 1,
                explosionName: "eff_no.png", explosionFrames: 5,
                craterRadius: 19, spinsInFlight: true, isDarkOrangeChicken: false
            )

        case 8:
            // Rìu / Apache (sub=8 -> bulletType=17 · 1 viên · Lực 2 tách 3 · gió 30% · trọng lực 100% · góc -45..90)
            return BattleWeaponBallistics(
                gunIndex: 8, bulletType: 17, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 30, gravity: 100, powWindScale: 30, powGravity: 100,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: true, isBoomerang: false, isLaser: false,
                style: .axe, spriteName: "bull_axe.png", spriteFrames: 1,
                explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 20, spinsInFlight: true, isDarkOrangeChicken: false
            )

        case 9:
            // Lazer (sub=9 -> bulletType=49 · 1 viên · lên đỉnh bắn tia thẳng chuẩn M[2806]+M[2823] · gió 40% · trọng lực 70% · góc 20..90)
            return BattleWeaponBallistics(
                gunIndex: 9, bulletType: 49, minAngleDeg: 20, maxAngleDeg: 90,
                windScale: 40, gravity: 70, powWindScale: 40, powGravity: 70,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: true,
                style: .laser, spriteName: "bull_laser.png", spriteFrames: 8,
                explosionName: "eff_electric.png", explosionFrames: 4,
                craterRadius: 22, spinsInFlight: false, isDarkOrangeChicken: false
            )

        case 10:
            // Bom Boss (295)
            return BattleWeaponBallistics(
                gunIndex: 0, bulletType: 6, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 70, gravity: 90, powWindScale: 70, powGravity: 90,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .itemBomb, spriteName: "bull_bomb.png", spriteFrames: 2,
                explosionName: "eff_nuke.png", explosionFrames: 4,
                craterRadius: 34, spinsInFlight: true, isDarkOrangeChicken: false
            )

        default:
            // AT4..Javelin/Stinger/Kim cương (sub=0 -> bulletType=0 · 1 viên · gió 80% · trọng lực 100% cả thường & POW chuẩn M[2820] · góc -45..90)
            let atSprite: String
            let atSmoke: String
            switch actualId {
            case 110: atSprite = "bull_at1.png"; atSmoke = "eff_smoke_at1.png"
            case 111: atSprite = "bull_at2.png"; atSmoke = "eff_smoke_at2.png"
            case 112: atSprite = "bull_at3.png"; atSmoke = "eff_smoke_at3.png"
            default:  atSprite = "bull_at4.png"; atSmoke = "eff_smoke_at4.png"
            }
            return BattleWeaponBallistics(
                gunIndex: 0, bulletType: 0, minAngleDeg: -45, maxAngleDeg: 90,
                windScale: 80, gravity: 100, powWindScale: 80, powGravity: 100,
                spreadAngles: [0], bulletsPerShot: 1, powBulletsPerShot: 1, shotDelayTicks: 0,
                usesForce2: false, isBoomerang: false, isLaser: false,
                style: .rocket, spriteName: atSprite, spriteFrames: 1,
                smokeSpriteName: atSmoke, smokeFrames: 6,
                explosionName: "eff_ex3.png", explosionFrames: 4,
                craterRadius: 18, spinsInFlight: false, isDarkOrangeChicken: false
            )
        }
    }
}

// MARK: - Destructible Terrain Buffer (2x HD Ice Bridge + Real Hole Crater Masks)

private struct HoleMaskBitmap {
    let width: Int
    let height: Int
    let carveFlags: [Bool]
}

final class BattleTerrainBuffer {
    let mapDef: BattleMapDef
    let width: Int
    let height: Int
    private let renderScale: Int = 2
    private var pixelW: Int { width * renderScale }
    private var pixelH: Int { height * renderScale }
    private var pixels: [UInt8]
    private var holeMaskCache: [String: HoleMaskBitmap] = [:]
    private(set) var renderedImage: UIImage?

    init(map: BattleMapDef) {
        self.mapDef = map
        self.width = max(320, map.width)
        self.height = max(300, map.height)
        self.pixels = [UInt8](repeating: 0, count: (self.width * 2) * (self.height * 2) * 4)
        buildInitialTerrain(map: map)
    }

    func reset() {
        pixels = [UInt8](repeating: 0, count: pixelW * pixelH * 4)
        buildInitialTerrain(map: mapDef)
    }

    private func buildInitialTerrain(map: BattleMapDef) {
        let store = Army3AssetStore.shared
        let cs = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let pw = pixelW
        let ph = pixelH
        let rs = CGFloat(renderScale)

        pixels.withUnsafeMutableBytes { rawBuf in
            guard let basePtr = rawBuf.baseAddress,
                  let ctx = CGContext(
                      data: basePtr,
                      width: pw,
                      height: ph,
                      bitsPerComponent: 8,
                      bytesPerRow: pw * 4,
                      space: cs,
                      bitmapInfo: bitmapInfo.rawValue
                  ) else { return }

            ctx.interpolationQuality = .high
            ctx.translateBy(x: 0.0, y: CGFloat(ph))
            ctx.scaleBy(x: 1.0, y: -1.0)

            // Map 0 (Cầu Băng Luyện Tập): dùng nguyên tấm cầu băng 3 vòm HD trong suốt (ice_bridge_transparent.png @ 2x)
            if map.id == 0,
               let bridgeImg = store.battleImage(named: "map_ice_bridge.png"),
               let cg = bridgeImg.cgImage {
                let bx: CGFloat = 42.0 * rs
                let by: CGFloat = 350.0 * rs
                let bw = CGFloat(cg.width)
                let bh = CGFloat(cg.height)
                ctx.saveGState()
                ctx.translateBy(x: bx, y: by + bh)
                ctx.scaleBy(x: 1.0, y: -1.0)
                ctx.draw(cg, in: CGRect(x: 0.0, y: 0.0, width: bw, height: bh))
                ctx.restoreGState()
                return
            }

            ctx.interpolationQuality = .none
            for entry in map.bricks where entry.count >= 3 {
                let bid = entry[0]
                let bx = CGFloat(entry[1]) * rs
                let by = CGFloat(entry[2]) * rs
                guard let img = store.battleImage(named: "brick_\(bid).png"),
                      let cg = img.cgImage else { continue }
                let bw = CGFloat(cg.width)
                let bh = CGFloat(cg.height)
                ctx.saveGState()
                ctx.translateBy(x: bx, y: by + bh)
                ctx.scaleBy(x: 1.0, y: -1.0)
                ctx.draw(cg, in: CGRect(x: 0.0, y: 0.0, width: bw, height: bh))
                ctx.restoreGState()
            }
        }
        rebuildImage()
    }

    func isSolid(x: Int, y: Int) -> Bool {
        guard x >= 0 && x < width && y >= 0 && y < height else { return false }
        let px = x * renderScale
        let py = y * renderScale
        let idx = (py * pixelW + px) * 4 + 3
        return pixels[idx] > 42
    }

    enum WalkStepResult {
        case surface(Int)
        case blockedWall
        case openAir
    }

    /// Dò mặt đất chuyên dụng cho bước đi bộ: leo dốc từ đúng chân nhân vật (tối đa maxClimb px),
    /// tuyệt đối không bắt nhầm lên mái vòm/gờ băng phía trên đầu sau khi cầu bị bắn khoét hố.
    func walkStep(nearX x: Int, footY: Int, maxClimb: Int = 6, maxDrop: Int = 6) -> WalkStepResult {
        let cx = max(0, min(width - 1, x))
        let fy = max(0, min(height - 1, footY))

        let candidateY: Int
        if isSolid(x: cx, y: fy) {
            if fy == 0 || !isSolid(x: cx, y: fy - 1) {
                candidateY = fy
            } else {
                var found: Int? = nil
                for step in 1...maxClimb {
                    let testY = fy - step
                    if testY < 0 { return .blockedWall }
                    if !isSolid(x: cx, y: testY) {
                        found = testY + 1
                        break
                    }
                }
                guard let validY = found else { return .blockedWall }
                candidateY = validY
            }
        } else {
            var found: Int? = nil
            for drop in 1...maxDrop {
                let testY = fy + drop
                if testY >= height { return .openAir }
                if isSolid(x: cx, y: testY) {
                    found = testY
                    break
                }
            }
            guard let validY = found else { return .openAir }
            candidateY = validY
        }

        // Kiểm tra vách chắn phần thân (trên bàn chân 6..22 px) để kẹt đúng trong hố sâu, không trèo xuyên tường
        for bodyOff in stride(from: 6, through: 22, by: 4) {
            let checkY = candidateY - bodyOff
            if checkY >= 0 && isSolid(x: cx, y: checkY) {
                return .blockedWall
            }
        }
        return .surface(candidateY)
    }

    func groundY(nearX x: Int, startY: Int) -> Int? {
        let cx = max(0, min(width - 1, x))
        let sy = max(0, min(height - 1, startY))
        if isSolid(x: cx, y: sy) {
            var y = sy
            var steps = 0
            while y > 0 && isSolid(x: cx, y: y - 1) && steps < 32 {
                y -= 1
                steps += 1
            }
            return y
        }
        for y in sy..<height {
            if isSolid(x: cx, y: y) {
                return y
            }
        }
        return nil
    }

    private func loadHoleMask(named filename: String) -> HoleMaskBitmap? {
        if let cached = holeMaskCache[filename] { return cached }
        guard let ui = Army3AssetStore.shared.battleImage(named: filename),
              let cg = ui.cgImage else { return nil }
        let mw = cg.width
        let mh = cg.height
        guard mw > 0, mh > 0 else { return nil }
        var raw = [UInt8](repeating: 0, count: mw * mh * 4)
        let cs = CGColorSpaceCreateDeviceRGB()
        let info = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        raw.withUnsafeMutableBytes { ptr in
            guard let base = ptr.baseAddress,
                  let ctx = CGContext(
                      data: base,
                      width: mw,
                      height: mh,
                      bitsPerComponent: 8,
                      bytesPerRow: mw * 4,
                      space: cs,
                      bitmapInfo: info.rawValue
                  ) else { return }
            ctx.translateBy(x: 0.0, y: CGFloat(mh))
            ctx.scaleBy(x: 1.0, y: -1.0)
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: mw, height: mh))
        }
        var flags = [Bool](repeating: false, count: mw * mh)
        for i in 0..<(mw * mh) {
            let r = raw[i * 4]
            let g = raw[i * 4 + 1]
            let b = raw[i * 4 + 2]
            let a = raw[i * 4 + 3]
            flags[i] = (a > 128 && r < 95 && g < 95 && b < 95)
        }
        let bmp = HoleMaskBitmap(width: mw, height: mh, carveFlags: flags)
        holeMaskCache[filename] = bmp
        return bmp
    }

    /// Bảng khuôn hố chuẩn 100% gốc GameLogic.dll ($Pqq + $Lfr):
    /// 0:h32x26 · 1/2:smallhole(22x21) · 3:h36x30 · 4:rocket(25x33) · 5:rangehole(32x17) · 6:hrangcua(40x35) · 7:hgrenade(55x50) · 8:h14x12 · 9:h55x50
    private func holeMaskFilename(forRadius radius: Int, bulletType: Int, isPow: Bool, itemId: Int?) -> String {
        if let iid = itemId {
            switch iid {
            case 226: return "hole_hrangcua.png"         // Bom phá đất (bt=6 -> hole[6] chuẩn M[542])
            case 227: return "hole_h14x12.png"           // Lựu đạn (bt=7 -> hole[8] chuẩn M[542])
            case 228, 258: return "hole_h55x50.png"      // Bom B52 (bt=3 -> hole[9]), Bom tự sát
            case 231: return "hole_h32x26.png"           // Đạn trái phá (bt=16 -> hole[0] chuẩn M[542])
            case 237, 250: return "hole_hgrenade.png"    // Chuột gắn bom (bt=22), Bom hẹn giờ (bt=57) -> hole[7]
            case 235: return "hole_h32x26.png"           // Đạn Laze (bt=14/49 -> hole[0])
            case 239, 240, 242, 245, 246: return "hole_h36x30.png" // Xuyên đất, Sao băng (bt=24), Khoan (bt=52), UFO (bt=48) -> hole[3]
            case 238: return "hole_h32x26.png"           // Tên lửa x4 (bt=26 -> hole[0])
            case 241, 243: return "hole_h14x12.png"      // Mưa đạn (bt=25 -> hole[8]), Bom độc
            default: break
            }
        }
        switch bulletType {
        case 0:  return isPow ? "hole_h44x39.png" : "hole_h36x30.png"   // AT (M[542]=3 -> h36x30)
        case 1:  return isPow ? "hole_h32x26.png" : "hole_smallhole.png"// K98 / Sniper (M[542]=1 -> smallhole)
        case 2:  return "hole_h32x26.png"                               // Hoa Cải / Shotgun (M[542]=0 -> h32x26)
        case 3:  return "hole_h55x50.png"                               // Bom B52 rơi (M[542]=9 -> h55x50)
        case 6:  return "hole_hrangcua.png"                             // Bom phá đất (M[542]=6 -> hrangcua)
        case 7, 25: return "hole_h14x12.png"                            // Lựu đạn, Mưa đạn (M[542]=8 -> h14x12)
        case 9:  return isPow ? "hole_h36x30.png" : "hole_rangehole.png"// Súng Chuối (M[542]=5 -> rangehole)
        case 10: return isPow ? "hole_h36x30.png" : "hole_rocket.png"   // Súng Cối (M[542]=4 -> rocket)
        case 11: return isPow ? "hole_h32x26.png" : "hole_smallhole.png"// Tiểu liên MG (M[542]=2 -> smallhole)
        case 17, 18: return isPow ? "hole_h32x26.png" : "hole_smallhole.png" // Rìu / Apache (M[542]=2 -> smallhole)
        case 19: return "hole_smallhole.png"                            // Gà mẹ (M[542]=2 -> smallhole)
        case 20: return isPow ? "hole_h40x35.png" : "hole_h32x26.png"   // Trứng Gà (M[542]=0 -> h32x26)
        case 21: return isPow ? "hole_h32x26.png" : "hole_smallhole.png"// Boomerang (M[542]=2 -> smallhole)
        case 22, 57: return "hole_hgrenade.png"                         // Chuột gắn bom, Bom hẹn giờ (M[542]=7 -> hgrenade)
        case 24, 48, 52: return "hole_h36x30.png"                       // Sao băng, UFO, Khoan đất (M[542]=3 -> h36x30)
        case 49: return isPow ? "hole_h36x30.png" : "hole_h32x26.png"   // Lazer (M[542]=0 -> h32x26)
        default: break
        }
        if radius <= 14 { return "hole_h14x12.png" }
        if radius <= 19 { return "hole_smallhole.png" }
        if radius <= 23 { return "hole_h32x26.png" }
        if radius <= 32 { return "hole_h36x30.png" }
        if radius <= 40 { return "hole_h44x39.png" }
        return "hole_h55x50.png"
    }

    func carveCrater(centerX: Int, centerY: Int, radius: Int, bulletType: Int = -1, isPow: Bool = false, itemId: Int? = nil) {
        let maskName = holeMaskFilename(forRadius: radius, bulletType: bulletType, isPow: isPow, itemId: itemId)
        if let mask = loadHoleMask(named: maskName) {
            carveWithMask(mask, centerX: centerX, centerY: centerY)
            return
        }
        carveCircleFallback(centerX: centerX, centerY: centerY, radius: radius)
    }

    private func carveWithMask(_ mask: HoleMaskBitmap, centerX: Int, centerY: Int) {
        let pw = pixelW
        let ph = pixelH
        let rs = renderScale
        let halfW = mask.width / 2
        let halfH = mask.height / 2
        let cx2 = centerX * rs
        let cy2 = centerY * rs
        let mw2 = mask.width * rs
        let mh2 = mask.height * rs
        let startX = cx2 - halfW * rs
        let startY = cy2 - halfH * rs

        let minX = max(0, startX - 4)
        let maxX = min(pw - 1, startX + mw2 + 3)
        let minY = max(0, startY - 4)
        let maxY = min(ph - 1, startY + mh2 + 3)
        guard minX <= maxX && minY <= maxY else { return }

        var dirty = false
        for py in minY...maxY {
            let my = (py - startY) / rs
            let inY = (py >= startY && my >= 0 && my < mask.height)
            let rowBase = py * pw
            for px in minX...maxX {
                let mx = (px - startX) / rs
                let idx = (rowBase + px) * 4
                guard pixels[idx + 3] > 0 else { continue }

                let carved = inY && px >= startX && mx >= 0 && mx < mask.width && mask.carveFlags[my * mask.width + mx]
                if carved {
                    pixels[idx] = 0
                    pixels[idx + 1] = 0
                    pixels[idx + 2] = 0
                    pixels[idx + 3] = 0
                    dirty = true
                } else {
                    var nearHole = false
                    for dy in stride(from: -3, through: 3, by: 2) {
                        let ny = (py + dy - startY) / rs
                        if py + dy < startY || ny < 0 || ny >= mask.height { continue }
                        for dx in stride(from: -3, through: 3, by: 2) {
                            let nx = (px + dx - startX) / rs
                            if px + dx < startX || nx < 0 || nx >= mask.width { continue }
                            if mask.carveFlags[ny * mask.width + nx] {
                                nearHole = true
                                break
                            }
                        }
                        if nearHole { break }
                    }
                    if nearHole && pixels[idx + 3] > 50 {
                        pixels[idx] = 10
                        pixels[idx + 1] = 12
                        pixels[idx + 2] = 16
                        dirty = true
                    }
                }
            }
        }
        if dirty { rebuildImage() }
    }

    private func carveCircleFallback(centerX: Int, centerY: Int, radius: Int) {
        let cx = centerX * renderScale
        let cy = centerY * renderScale
        let r = max(6, radius) * renderScale
        let rRim = r + 3 * renderScale
        let rSq = r * r
        let rRimSq = rRim * rRim
        let pw = pixelW
        let ph = pixelH

        let minX = max(0, cx - rRim)
        let maxX = min(pw - 1, cx + rRim)
        let minY = max(0, cy - rRim)
        let maxY = min(ph - 1, cy + rRim)
        guard minX <= maxX && minY <= maxY else { return }

        var dirty = false
        for y in minY...maxY {
            let dy = y - cy
            let dySq = dy * dy
            let rowBase = y * pw
            for x in minX...maxX {
                let dx = x - cx
                let dSq = dx * dx + dySq
                let idx = (rowBase + x) * 4
                if dSq <= rSq {
                    if pixels[idx + 3] != 0 {
                        pixels[idx] = 0
                        pixels[idx + 1] = 0
                        pixels[idx + 2] = 0
                        pixels[idx + 3] = 0
                        dirty = true
                    }
                } else if dSq <= rRimSq && pixels[idx + 3] > 50 {
                    pixels[idx] = 10
                    pixels[idx + 1] = 12
                    pixels[idx + 2] = 16
                    dirty = true
                }
            }
        }
        if dirty { rebuildImage() }
    }

    private func rebuildImage() {
        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData) else { return }
        let cs = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let pw = pixelW
        let ph = pixelH
        if let cg = CGImage(
            width: pw,
            height: ph,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: pw * 4,
            space: cs,
            bitmapInfo: bitmapInfo,
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        ) {
            self.renderedImage = UIImage(cgImage: cg)
        }
    }
}

// MARK: - Battle Entities & Aim Preview

struct BattleAimPath: Identifiable {
    let id: Int
    let points: [CGPoint]
    let hitPoint: CGPoint?
    let hitFighterName: String?
    let isSecondary: Bool
}

struct BattleFighter: Identifiable {
    let id: Int
    let name: String
    let isPlayer: Bool
    let team: Int
    var loadout: ArmyClassicLoadout
    let rankIconId: Int
    var ballistics: BattleWeaponBallistics

    var x: CGFloat
    var y: CGFloat
    var vy: CGFloat = 0.0
    var facingRight: Bool
    var aimAngleDeg: CGFloat = 45.0

    var maxHP: Int
    var hp: Int
    var damage: Int
    var defReductionPct: Double
    var luckPct: Double
    var reloadTime: Int
    var reloadClock: Int
    var maxMovePx: CGFloat
    var moveLeftPx: CGFloat
    var piercePct: Int
    var lifestealPct: Int
    var regenPct: Int
    var teamStat: Int

    var powMeter: Double = 0.0
    var powArmed: Bool = false
    var isAlive: Bool = true
    var lastShotForceInt: Int = 0
    var lastShotPower: CGFloat { CGFloat(lastShotForceInt) / 30.0 }

    var pendingItemId: Int? = nil
    var doubleShotActive: Bool = false
    var invisibleTurns: Int = 0
    var ghostTurns: Int = 0
    var vampireTurns: Int = 0
    var pierceBuffShots: Int = 0
    var terrainPierceShots: Int = 0
    var reloadBoostShots: Int = 0
    var blindTurns: Int = 0
    var deflectTurns: Int = 0
    var gauntletStoneCount: Int = 0
    var frozenTurns: Int = 0
    var webbedTurns: Int = 0
    var defuseBoostTurns: Int = 0
    var poisonTurns: Int = 0
    var damageTakenLastTurn: Int = 0
    var reloadReducePct: Int = 0
    var speedReloadReduce: Double = 0.0
    var baseMoveNoWeaponPx: CGFloat = 45.0

    var animState: ClassicLobbyAnimState = .idle
    var animTimer: Double = 0.0
    var animCf: Int = 0
    var recoilTimer: Double = 0.0
    var skinRow: Int = 0
    var skinCol: Int = 0
    var skinFrameTimer: Double = 0.0
    var equippedWeaponId: Int? = nil
    var displayHpRatio: Double = 1.0
    var hitFlashTimer: Double = 0.0
    var hitShakeTimer: Double = 0.0

    // Hoạt ảnh đổi súng chuẩn GameLogic.dll (M[761] cất [10,9,8,7] -> tráo súng -> M[738] rút [7,8,9,10])
    var weaponSwapPhase: Int = 0
    var weaponSwapTimer: Double = 0.0
    var weaponSwapCf: Int = 10
    var pendingSwapSlotId: UUID? = nil
    var pendingSwapGunId: Int? = nil

    var hpRatio: Double {
        max(0.0, min(1.0, Double(hp) / Double(max(1, maxHP))))
    }

    var worldAimAngleInt: Int {
        Army3FixedMath.worldAngle(localAngle: Int(aimAngleDeg.rounded()), facingRight: facingRight)
    }

    var displayCf: Int {
        if weaponSwapPhase != 0 { return weaponSwapCf }
        if animState == .running { return animCf }
        if recoilTimer > 0.0 {
            return angleToAimCf(firing: true)
        }
        return angleToAimCf(firing: false)
    }

    /// Chuẩn 100% bảng ngưỡng góc ngắm M[742] trong GameLogic.dll:
    /// <=-40 -> 17 · -40..-10 -> 16 · -10..10 -> 11 · 10..30 -> 12 · 30..60 -> 13 · 60..70 -> 14 · >70 -> 15
    private func angleToAimCf(firing: Bool) -> Int {
        let a = aimAngleDeg
        let idx: Int
        if a <= -40.0 { idx = 6 }
        else if a <= -10.0 { idx = 5 }
        else if a <= 10.0 { idx = 0 }
        else if a <= 30.0 { idx = 1 }
        else if a <= 60.0 { idx = 2 }
        else if a <= 70.0 { idx = 3 }
        else { idx = 4 }
        return (firing ? 23 : 11) + idx
    }
}

struct BattleProjectile: Identifiable {
    let id: UUID = UUID()
    let ownerId: Int
    let team: Int
    let style: BattleBulletStyle
    let bulletType: Int
    let spriteName: String
    var spriteFrames: Int = 1
    var smokeSpriteName: String = "eff_smoke2.png"
    var smokeFrames: Int = 7
    let explosionName: String
    let explosionFrames: Int
    let craterRadius: Int
    let damage: Int
    let windScale: Int
    let gravity: Int
    let spinsInFlight: Bool
    let isDarkOrangeChicken: Bool
    var isCaptainShield: Bool = false
    var k98VfxTier: Int = 0
    var mgVfxTier: Int = 0
    let isPow: Bool
    let itemId: Int?
    let ignoreFighters: Bool
    let passTerrain: Bool
    let initFacingRight: Bool
    let isBoomerang: Bool
    let isLaserBeam: Bool
    let isLaserPrimary: Bool
    let isChickenPrimary: Bool
    let isAxePrimary: Bool
    let originX: Int
    let originY: Int
    let launchAngleWorld: Int
    let launchForce: Int
    let force2Tick: Int

    var ix: Int
    var iy: Int
    var prevX: Int
    var prevY: Int
    var vx: Int
    var vy: Int
    var accX: Int = 0
    var accY: Int = 0
    var accG: Int = 0
    var tickCount: Int = 0
    var pastApex: Bool = false
    var boomerangStage: Int = -1
    var vxDragPermille: Int = 0
    var vx1000: Int = 0
    var laserBeamStepX: Int = 0
    var laserBeamStepY: Int = 0
    var laserBeamSteps: Int = 0
    var laserInBeamPhase: Bool = false
    var spawnedSecondary: Bool = false
    var pierceArmor: Bool = false
    var isGroundCrawler: Bool = false
    var isCrawling: Bool = false
    var crawlDir: Int = 1
    var crawlTicksLeft: Int = 0
    var isTunnelDrill: Bool = false
    var isDrilling: Bool = false
    var drillTicksLeft: Int = 0
    var piercedFighterIds: Set<Int> = []

    var x: CGFloat
    var y: CGFloat
    var age: Double = 0.0
    var trail: [CGPoint] = []
}

struct BattleExplosionVFX: Identifiable {
    let id: UUID = UUID()
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
    let spriteName: String
    let frameCount: Int
    var age: Double = 0.0
    let duration: Double
    let isFeatherBurst: Bool
    let isOrangeElectric: Bool
    var isCaptainShockwave: Bool = false
    var visualScale: CGFloat = 1.0
    var isAdditive: Bool = false
    var isPowBurst: Bool = false
    var accentTier: Int = 0
}

enum BattleFloatingStyle: Equatable {
    case damage
    case crit
    case pierce
    case lucky
    case heal
    case status
}

struct BattleFloatingText: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat = 0.0
    var vy: CGFloat = -34.0
    let text: String
    let subTag: String?
    let color: Color
    let style: BattleFloatingStyle
    var age: Double = 0.0
    let duration: Double
}

struct BattleOverheadIconVFX: Identifiable {
    let id: UUID = UUID()
    let fighterId: Int
    let x: CGFloat
    let y: CGFloat
    let battleSpriteName: String?
    let shopIconId: Int?
    let isPow: Bool
    var age: Double = 0.0
    let duration: Double = 1.15
}

/// Đám khói tĩnh lơ lửng tại vị trí đạn bay qua, giữ dày ~0.48s rồi tan dần thành chấm bụi trong ~0.75s (chuẩn gốc Smoke.$IjK)
struct BattleSmokePuff: Identifiable {
    let id: UUID = UUID()
    let x: CGFloat
    let y: CGFloat
    let spriteName: String
    let frameCount: Int
    let startFrame: Int
    let holdDuration: Double
    let fadeDuration: Double
    let sizePx: CGFloat
    let isAdditive: Bool
    var age: Double = 0.0

    var totalDuration: Double { holdDuration + fadeDuration }
}

struct BattleQueuedShot {
    var delayTicks: Int
    let ownerId: Int
    let worldAngle: Int
    let force: Int
    let force2Tick: Int
    let isPow: Bool
    let itemId: Int?
    let perBulletDmgScale: Double
    var pierceArmor: Bool = false
    var pierceTerrain: Bool = false
}

struct BattleItemSlotState: Identifiable {
    let id: UUID
    var itemId: Int
    var name: String
    var iconId: Int
    var isGun: Bool = false
    var used: Bool
}

struct BattleResultSummary {
    let victory: Bool
    let isTraining: Bool
    let mapName: String
    let turnsPlayed: Int
    let kills: Int
    let deaths: Int
    let damageDealt: Int
    let rewardXu: Int
    let rewardNgoc: Int
    let rewardExp: Int
    let leveledUp: Bool
    let newLevel: Int
}

// MARK: - Battle Engine (100% Authentic Wind M[1314]/M[1297], Fixed-Point Physics, Auto-Fire Force 30)

final class ArmyBattleEngine: ObservableObject {
    static let tickDuration: Double = 0.020
    static let maxForceInt: Int = 30
    static let turnTimeMax: Double = 30.0

    let mode: BattleModeKind
    let difficulty: BattleDifficulty
    let mapDef: BattleMapDef
    let terrain: BattleTerrainBuffer

    @Published var frameTick: UInt64 = 0
    var elapsedTime: Double = 0.0
    var fighters: [BattleFighter] = []
    var projectiles: [BattleProjectile] = []
    var explosions: [BattleExplosionVFX] = []
    var timeBombs: [(id: UUID, ownerId: Int, team: Int, x: CGFloat, y: CGFloat, damage: Int, turnsLeft: Int)] = []
    var poisonZones: [(id: UUID, ownerId: Int, team: Int, x: CGFloat, y: CGFloat, radius: CGFloat, turnsLeft: Int)] = []
    var vortexTurnsLeft: Int = 0
    var vortexCenterX: CGFloat = 0.0
    var floatingTexts: [BattleFloatingText] = []
    var overheadIcons: [BattleOverheadIconVFX] = []
    var smokePuffs: [BattleSmokePuff] = []
    @Published var itemSlots: [BattleItemSlotState] = []
    @Published var maxBaloSlots: Int = 2
    @Published var usedItemThisTurn: Bool = false
    @Published var powLockedThisTurn: Bool = false
    @Published var gauntletReuseAvailable: Bool = false
    @Published var gauntletSnapUsed: Bool = false

    @Published var activeFighterIndex: Int = 0
    var windX: Int = 0
    var windY: Int = 0
    var windAngleDeg: Int = 0
    var windPower: Int = 0
    var windDotOffsetX: CGFloat = 0.0
    var windDotOffsetY: CGFloat = 0.0
    var windFreezeTurns: Int = 0

    var turnNumber: Int = 1
    @Published var turnTimeLeft: Int = 30
    var turnBannerText: String = ""
    @Published var showTurnFlagBanner: Bool = false

    @Published var isChargingShot: Bool = false
    var chargePower: CGFloat = 0.0
    var currentForceInt: Int = 0
    /// Nạp Lực 2 hai nhịp chuẩn gốc GameLogic.dll (M[770]+M[771]+M[877]: kéo Lực 1 0..30 -> thả khóa -> kéo Lực 2 0..30)
    @Published var isAwaitingForce2: Bool = false
    @Published var isChargingForce2: Bool = false
    @Published var lockedForce1Int: Int = 0
    var chargeForce2Power: CGFloat = 0.0
    var currentForce2Int: Int = 0
    /// Mốc canh Lực 2 (Mod - L2 + từ 0..30 chuẩn M[2758], 0 = không tách tự động)
    @Published var force2TickValue: Int = 15

    var isDualForceActiveForCurrentFighter: Bool {
        guard let cur = activeFighter, cur.isPlayer else { return false }
        return cur.ballistics.usesForce2 && cur.pendingItemId == nil
    }

    var isAnyChargeInProgress: Bool {
        isChargingShot || isAwaitingForce2 || isChargingForce2
    }
    @Published var showAimGuide: Bool = true
    var aimPaths: [BattleAimPath] = []
    var aimHitLabel: String = ""
    @Published var cameraZoomedOut: Bool = false
    @Published var isFreeCameraMode: Bool = false
    var cameraX: CGFloat = 420.0
    var cameraY: CGFloat = 330.0
    var cameraPanOffsetX: CGFloat = 0.0
    var cameraPanOffsetY: CGFloat = 0.0
    private var isUserPanningCamera: Bool = false
    private var cameraReturnDelay: Double = 0.0
    var screenShakeTimer: Double = 0.0
    var screenShakePower: CGFloat = 0.0
    private var turnPowGainedByAttacker: Double = 0.0
    private var turnUsedPow: Bool = false
    @Published var trainingBotPassive: Bool = true
    @Published var battleResult: BattleResultSummary? = nil

    var moveInputDir: Int = 0
    var angleInputDir: Int = 0
    private var suppressChargeUntilRelease: Bool = false
    private var angleRepeatAccum: Double = 0.0
    private var simTickAccum: Double = 0.0
    private var turnCountdownAccum: Double = ArmyBattleEngine.turnTimeMax
    private var queuedShots: [BattleQueuedShot] = []
    private var awaitingTurnAdvance: Bool = false
    private var turnAdvanceDelay: Double = 0.0
    private var pendingTurnReloadCost: Int? = nil
    private var turnItemReloadPenalty: Int = 0
    private var turnFlagTimer: Double = 0.0
    private var aiThinkTimer: Double = 0.0
    private var aiHasFiredThisTurn: Bool = false
    private var lastAimCacheKey: Int = 0

    private var playerKills: Int = 0
    private var playerDeaths: Int = 0
    private var playerDamageDealt: Int = 0

    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0.0
    private weak var inventoryRef: PlayerInventoryStore?

    /// Mực nước chuẩn 100% gốc GameLogic.dll ($Yxd: mapHeight - 160)
    var waterY: CGFloat {
        return CGFloat(max(120, mapDef.height - 160))
    }

    var activeFighter: BattleFighter? {
        guard activeFighterIndex >= 0 && activeFighterIndex < fighters.count else { return nil }
        return fighters[activeFighterIndex]
    }

    var isPlayerTurnInteractive: Bool {
        guard battleResult == nil,
              !awaitingTurnAdvance,
              projectiles.isEmpty,
              queuedShots.isEmpty,
              let cur = activeFighter else { return false }
        return cur.isPlayer && cur.isAlive && cur.weaponSwapPhase == 0
    }

    var canGauntletReuseItem: Bool {
        guard isPlayerTurnInteractive,
              !isAnyChargeInProgress,
              !usedItemThisTurn,
              gauntletReuseAvailable,
              let cur = activeFighter,
              cur.isPlayer,
              !cur.powArmed,
              cur.gauntletStoneCount >= 4 else { return false }
        return itemSlots.contains(where: { $0.used && !$0.isGun })
    }

    var canTriggerGauntletSnap: Bool {
        guard isPlayerTurnInteractive,
              !gauntletSnapUsed,
              turnNumber >= 4,
              let cur = activeFighter,
              cur.isPlayer,
              cur.gauntletStoneCount >= 6 else { return false }
        return true
    }

    init(
        request: BattleLaunchRequest,
        playerName: String,
        inventory: PlayerInventoryStore
    ) {
        self.mode = request.mode
        self.difficulty = request.difficulty
        self.inventoryRef = inventory

        let maps = Army3AssetStore.shared.battleMaps
        let fallbackMap = BattleMapDef(
            id: 0,
            name: "Cầu băng",
            bgId: 6,
            width: 1050,
            height: 700,
            bricks: [],
            spawns: [[220, 378], [849, 381], [151, 381], [772, 374], [341, 381], [657, 380], [435, 381], [564, 381]]
        )
        if request.mode == .training {
            self.mapDef = maps.first(where: { $0.id == 0 }) ?? fallbackMap
        } else if let mid = request.mapId, let found = maps.first(where: { $0.id == mid }) {
            self.mapDef = found
        } else {
            self.mapDef = maps.randomElement() ?? fallbackMap
        }
        self.terrain = BattleTerrainBuffer(map: self.mapDef)

        setupFighters(playerName: playerName, inventory: inventory)
        setupBaloItems(inventory: inventory)
        beginNextTurn(isFirstTurn: true)
    }

    deinit {
        stop()
    }

    func start() {
        guard displayLink == nil else { return }
        lastTimestamp = 0.0
        let link = CADisplayLink(target: self, selector: #selector(onTick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    private func spawnPoint(index: Int) -> (CGFloat, CGFloat) {
        if index < mapDef.spawns.count && mapDef.spawns[index].count >= 2 {
            let sx = max(48, min(mapDef.width - 48, mapDef.spawns[index][0]))
            let sy = max(30, min(mapDef.height - 40, mapDef.spawns[index][1]))
            let gy = terrain.groundY(nearX: sx, startY: max(0, sy - 42)) ?? sy
            return (CGFloat(sx), CGFloat(gy))
        }
        let frac: CGFloat = (index % 2 == 0) ? 0.36 : 0.64
        let sx = Int(CGFloat(mapDef.width) * frac)
        let gy = terrain.groundY(nearX: sx, startY: 30) ?? (mapDef.height - 150)
        return (CGFloat(sx), CGFloat(gy))
    }

    private func setupFighters(playerName: String, inventory: PlayerInventoryStore) {
        let sum = inventory.computedCombatSummary()
        let weaponDef = inventory.equippedByType[5].flatMap { inventory.itemDef(forId: $0) }
        let pBallistics = BattleWeaponBallistics.resolve(weaponItem: weaponDef, equippedSkinId: inventory.loadout.equippedSkinItemId)
        let pName = playerName.isEmpty ? "Chiến Binh" : playerName
        let sp0 = spawnPoint(index: 0)
        let startAngle = CGFloat(max(0, pBallistics.minAngleDeg))

        let moveCap = max(35, sum.movePx)
        var playerFighter = BattleFighter(
            id: 0,
            name: pName,
            isPlayer: true,
            team: 0,
            loadout: inventory.loadout,
            rankIconId: sum.rankIconId,
            ballistics: pBallistics,
            x: sp0.0,
            y: sp0.1,
            facingRight: true,
            aimAngleDeg: startAngle,
            maxHP: max(1000, sum.maxHP),
            hp: max(1000, sum.maxHP),
            damage: max(100, sum.damage),
            defReductionPct: sum.defReductionPct,
            luckPct: sum.luckPct,
            reloadTime: max(100, sum.reloadTime),
            reloadClock: 0,
            maxMovePx: CGFloat(moveCap),
            moveLeftPx: CGFloat(moveCap),
            piercePct: sum.piercePct,
            lifestealPct: sum.lifestealPct,
            regenPct: sum.regenPct,
            teamStat: sum.teamStat
        )
        let totalSpeed = sum.rows.first(where: { $0.id == 5 })?.totalValue ?? 0
        playerFighter.equippedWeaponId = weaponDef?.id
        playerFighter.reloadReducePct = sum.reloadReducePct
        playerFighter.speedReloadReduce = min(0.40, Double(totalSpeed) * 0.0025)
        playerFighter.baseMoveNoWeaponPx = CGFloat(max(35, 45 + totalSpeed))
        if sum.gauntletEquipped {
            playerFighter.gauntletStoneCount = sum.gauntletStoneCount
            if sum.gauntletStoneCount >= 4 {
                playerFighter.powMeter = 50.0
                self.gauntletReuseAvailable = true
            }
        }

        var list: [BattleFighter] = [playerFighter]

        let sp1 = spawnPoint(index: 1)
        var botLoadout = ArmyClassicLoadout(hairIndex: 1, outfitIndex: 1, weaponIndex: 0)
        if mode != .training {
            botLoadout.hairRemoved = true
            botLoadout.overrideHatPartId = 159
            botLoadout.overrideLegPartId = 177
            botLoadout.overrideBodyPartId = 178
            botLoadout.overrideBagPartId = 180
            botLoadout.overrideGunPartId = 57
        }

        let mult = difficulty.statMultiplier
        let botHP = (mode == .training) ? max(5000, sum.maxHP) : max(1000, Int(Double(sum.maxHP) * 0.85 * mult))
        let botDmg = (mode == .training) ? max(60, Int(Double(sum.damage) * 0.25)) : max(95, Int(Double(sum.damage) * 0.65 * mult))
        var bot = BattleFighter(
            id: 1,
            name: (mode == .training) ? "Trainer 3" : "Phiến quân",
            isPlayer: false,
            team: 1,
            loadout: botLoadout,
            rankIconId: 1300,
            ballistics: BattleWeaponBallistics.resolve(weaponItem: inventory.itemDef(forId: 110), equippedSkinId: nil),
            x: sp1.0,
            y: sp1.1,
            facingRight: sp1.0 < sp0.0,
            aimAngleDeg: 55.0,
            maxHP: botHP,
            hp: botHP,
            damage: botDmg,
            defReductionPct: (mode == .training) ? 5.0 : (8.0 * mult),
            luckPct: 6.0,
            reloadTime: (mode == .training) ? 280 : 300,
            reloadClock: 0,
            maxMovePx: 55.0,
            moveLeftPx: 55.0,
            piercePct: 0,
            lifestealPct: 0,
            regenPct: 0,
            teamStat: 0
        )
        if playerFighter.gauntletStoneCount >= 2 {
            bot.maxHP = max(500, Int((Double(bot.maxHP) * 0.90).rounded()))
            bot.hp = bot.maxHP
            bot.damage = max(60, Int((Double(bot.damage) * 0.90).rounded()))
            bot.defReductionPct = max(0.0, bot.defReductionPct * 0.90)
            bot.luckPct = max(0.0, bot.luckPct * 0.90)
            bot.maxMovePx = max(30.0, (bot.maxMovePx * 0.90).rounded())
            bot.moveLeftPx = bot.maxMovePx
        }
        list.append(bot)

        self.fighters = list
        self.cameraX = sp0.0
        self.cameraY = sp0.1 - 32.0
    }

    private func setupBaloItems(inventory: PlayerInventoryStore) {
        let cap = max(2, min(5, inventory.maxCombatBaloSlots))
        self.maxBaloSlots = cap
        var slots: [BattleItemSlotState] = []
        var usedQtyByEntry: [UUID: Int] = [:]
        var usedQtyByItem: [Int: Int] = [:]
        for s in inventory.combatBaloSlots {
            guard slots.count < cap else { break }
            guard let def = inventory.itemDef(forId: s.itemId) else { continue }
            let isGun = (def.itype == 5 && !def.isFullBodySkin)
            guard def.isPackableBattleItem || isGun else { continue }
            if let eid = s.bagEntryId {
                guard let entry = inventory.bagEntries.first(where: { $0.id == eid && $0.quantity > 0 }) else { continue }
                let already = usedQtyByEntry[eid] ?? 0
                guard already < entry.quantity else { continue }
                usedQtyByEntry[eid] = already + 1
            } else {
                let owned = inventory.quantityOfItemInBag(def.id)
                let already = usedQtyByItem[def.id] ?? 0
                guard already < owned else { continue }
                usedQtyByItem[def.id] = already + 1
            }
            slots.append(BattleItemSlotState(id: s.id, itemId: def.id, name: def.name, iconId: def.iconId, isGun: isGun, used: false))
        }
        self.itemSlots = slots
    }

    // MARK: - Training Utilities

    func rerollWindNow() {
        windFreezeTurns = 0
        timeBombs = []
        vortexTurnsLeft = 0
        let mag = Int.random(in: 10...95)
        let ang = Int.random(in: 0..<360)
        let wx = (mag * Army3FixedMath.cosFixed(ang)) >> 10
        let wy = -((mag * Army3FixedMath.sinFixed(ang)) >> 10)
        setWind(wx: wx, wy: wy)
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    func resetTrainingBridge() {
        terrain.reset()
        usedItemThisTurn = false
        for i in itemSlots.indices { itemSlots[i].used = false }
        for i in fighters.indices {
            let sp = spawnPoint(index: i)
            fighters[i].x = sp.0
            fighters[i].y = sp.1
            fighters[i].vy = 0.0
            fighters[i].hp = fighters[i].maxHP
            fighters[i].isAlive = true
            fighters[i].moveLeftPx = fighters[i].maxMovePx
        }
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    func fillTrainingPow() {
        guard let pIdx = fighters.firstIndex(where: { $0.isPlayer }) else { return }
        fighters[pIdx].powMeter = 100.0
        fighters[pIdx].powArmed = false
        powLockedThisTurn = false
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    func toggleTrainingBotMode() {
        trainingBotPassive.toggle()
    }

    // MARK: - Player Controls (Giữ nút bắn lên max 30 tự động nhả bắn ngay!)

    func beginChargeShot() {
        if !projectiles.isEmpty {
            triggerMidFlightForce2()
            return
        }
        guard isPlayerTurnInteractive, !suppressChargeUntilRelease else { return }
        // Nhịp 2 (chuẩn M[770]+M[771] cho Gà & Rìu): nhấn giữ lần 2 để kéo Lực 2 từ 0..30
        if isAwaitingForce2 {
            guard !isChargingForce2 else { return }
            isChargingForce2 = true
            chargeForce2Power = 0.0
            currentForce2Int = 0
            return
        }
        guard !isChargingShot else { return }
        isChargingShot = true
        chargePower = 0.0
        currentForceInt = 1
        recomputeAimPreview(forceOverride: Self.maxForceInt)
    }

    func releaseChargeShot() {
        if suppressChargeUntilRelease {
            suppressChargeUntilRelease = false
            return
        }
        // Kết thúc nhịp 2: thả tay để bắn với (lockedForce1Int, actualF2 0..30)
        if isChargingForce2 {
            isChargingForce2 = false
            isAwaitingForce2 = false
            let f1 = max(1, min(Self.maxForceInt, lockedForce1Int))
            let f2 = max(0, min(Self.maxForceInt, currentForce2Int))
            lockedForce1Int = 0
            chargeForce2Power = 0.0
            currentForce2Int = 0
            fireActiveFighter(force: f1, force2Tick: f2)
            return
        }
        guard isChargingShot else { return }
        isChargingShot = false
        let forceInt = max(1, min(Self.maxForceInt, currentForceInt))
        if isDualForceActiveForCurrentFighter {
            // Khóa Lực 1, chuyển sang chờ nhịp 2 kéo Lực 2 (0..30) chuẩn M[771]
            lockedForce1Int = forceInt
            isAwaitingForce2 = true
            isChargingForce2 = false
            chargeForce2Power = 0.0
            currentForce2Int = 0
            return
        }
        fireActiveFighter(force: forceInt, force2Tick: 0)
    }

    func triggerMidFlightForce2() {
        guard !projectiles.isEmpty else { return }
        var spawned: [BattleProjectile] = []
        for i in projectiles.indices {
            if projectiles[i].isChickenPrimary && !projectiles[i].spawnedSecondary {
                projectiles[i].spawnedSecondary = true
                spawned.append(makeChickenEgg(from: projectiles[i]))
            } else if projectiles[i].isAxePrimary && !projectiles[i].spawnedSecondary {
                projectiles[i].spawnedSecondary = true
                spawned.append(contentsOf: makeAxeSplit(from: projectiles[i]))
            }
        }
        if !spawned.isEmpty {
            projectiles.append(contentsOf: spawned)
        }
    }

    func skipCurrentTurn() {
        guard isPlayerTurnInteractive else { return }
        let fIdx = activeFighterIndex
        let f = fighters[fIdx]
        isChargingShot = false
        isAwaitingForce2 = false
        isChargingForce2 = false
        lockedForce1Int = 0
        chargeForce2Power = 0.0
        currentForce2Int = 0
        suppressChargeUntilRelease = false
        chargePower = 0.0
        currentForceInt = 0
        moveInputDir = 0
        angleInputDir = 0
        fighters[fIdx].animState = .idle
        addFloatingText(x: f.x, y: f.y - 54.0, text: "Bỏ lượt", color: Color.white)
        let moveUsedRatio = max(0.0, min(1.0, Double(f.maxMovePx - f.moveLeftPx) / Double(max(1.0, f.maxMovePx))))
        let movePenalty = Int((moveUsedRatio * 40.0).rounded())
        let skipBase = min(120, max(60, Int((Double(f.reloadTime) * 0.45).rounded())))
        completeCurrentFighterAction(explicitReloadCost: skipBase + movePenalty + turnItemReloadPenalty, delay: 0.36)
    }

    func togglePow() {
        guard isPlayerTurnInteractive, !isAnyChargeInProgress else { return }
        guard !usedItemThisTurn else {
            addFloatingText(x: fighters[activeFighterIndex].x, y: fighters[activeFighterIndex].y - 54.0, text: "Đã dùng item lượt này!", color: Color.orange, style: .status)
            return
        }
        guard !powLockedThisTurn else {
            addFloatingText(x: fighters[activeFighterIndex].x, y: fighters[activeFighterIndex].y - 54.0, text: "Lượt sau mới dùng được POW!", color: Color.orange, style: .status)
            return
        }
        guard fighters[activeFighterIndex].powMeter >= 100.0 else { return }
        // Chuẩn gốc Mobi Army 3 (M[794]): bật POW sẽ khóa dùng Item chiến đấu trong cùng lượt (và bấm thêm không tự tắt ngược)
        guard !fighters[activeFighterIndex].powArmed else { return }
        fighters[activeFighterIndex].powArmed = true
        spawnOverheadIcon(for: activeFighterIndex, battleSpriteName: "hud_skill2.png", isPow: true)
        let h = UIImpactFeedbackGenerator(style: .medium)
        h.impactOccurred()
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    /// Sinh 1 cụm khói tĩnh gọn mỗi tick bay, tan nhanh đúng nhịp bản gốc GameLogic.dll (M[4033]/M[4034]: ~0.35s–0.50s)
    private func spawnStaticSmokeTrail(for p: BattleProjectile, fromX: Int, fromY: Int, toX: Int, toY: Int) {
        if p.isLaserBeam || p.laserInBeamPhase || p.isCaptainShield || p.mgVfxTier > 0 { return }
        if p.itemId == 221 || p.itemId == 235 || p.itemId == 247 { return }

        let midX = CGFloat(fromX + toX) * 0.5 + CGFloat.random(in: -2.0...2.0)
        let midY = CGFloat(fromY + toY) * 0.5 + CGFloat.random(in: -2.0...2.0)

        if p.isPow && p.k98VfxTier > 0 {
            smokePuffs.append(BattleSmokePuff(
                x: midX, y: midY,
                spriteName: "eff_smoke2.png",
                frameCount: 7,
                startFrame: 1,
                holdDuration: Double.random(in: 0.08...0.12),
                fadeDuration: Double.random(in: 0.22...0.30),
                sizePx: CGFloat.random(in: 9.5...12.0),
                isAdditive: false
            ))
        } else if p.isPow {
            smokePuffs.append(BattleSmokePuff(
                x: midX, y: midY,
                spriteName: "eff_smokeFire.png",
                frameCount: 7,
                startFrame: 0,
                holdDuration: Double.random(in: 0.12...0.18),
                fadeDuration: Double.random(in: 0.28...0.38),
                sizePx: CGFloat.random(in: 13.0...16.5),
                isAdditive: false
            ))
            if p.tickCount % 2 == 0 {
                smokePuffs.append(BattleSmokePuff(
                    x: midX + CGFloat.random(in: -1.8...1.8),
                    y: midY + CGFloat.random(in: -1.8...1.8),
                    spriteName: "eff_redSmoke.png",
                    frameCount: 5,
                    startFrame: 0,
                    holdDuration: 0.10,
                    fadeDuration: 0.24,
                    sizePx: CGFloat.random(in: 10.5...13.5),
                    isAdditive: true
                ))
            }
        } else {
            let isCustomATSmoke = p.smokeSpriteName.hasPrefix("eff_smoke_at")
            let fCount = max(1, p.smokeFrames)
            smokePuffs.append(BattleSmokePuff(
                x: midX, y: midY,
                spriteName: p.smokeSpriteName,
                frameCount: fCount,
                startFrame: 0,
                holdDuration: isCustomATSmoke ? Double.random(in: 0.12...0.18) : Double.random(in: 0.08...0.13),
                fadeDuration: isCustomATSmoke ? Double.random(in: 0.28...0.38) : Double.random(in: 0.24...0.34),
                sizePx: isCustomATSmoke ? CGFloat.random(in: 13.5...17.0) : CGFloat.random(in: 10.5...13.5),
                isAdditive: false
            ))
        }
        if smokePuffs.count > 120 {
            smokePuffs.removeFirst(smokePuffs.count - 120)
        }
    }

    func spawnOverheadIcon(for fighterIndex: Int, battleSpriteName: String? = nil, shopIconId: Int? = nil, isPow: Bool = false) {
        guard fighterIndex >= 0 && fighterIndex < fighters.count else { return }
        let f = fighters[fighterIndex]
        overheadIcons.append(BattleOverheadIconVFX(
            fighterId: f.id,
            x: f.x,
            y: f.y,
            battleSpriteName: battleSpriteName,
            shopIconId: shopIconId,
            isPow: isPow
        ))
    }

    /// Găng vô cực 6 đá: Kỹ năng chủ động Búng tay từ lượt 4 trở đi (kết liễu đối thủ còn < 15% HP)
    func triggerGauntletSnap() {
        guard canTriggerGauntletSnap else { return }
        let idx = activeFighterIndex
        let victims = fighters.indices.filter {
            fighters[$0].isAlive && fighters[$0].team != fighters[idx].team && fighters[$0].hpRatio < 0.15
        }
        guard !victims.isEmpty else {
            addFloatingText(x: fighters[idx].x, y: fighters[idx].y - 54.0, text: "Chưa có địch < 15% HP!", color: Color.yellow, style: .status)
            return
        }
        gauntletSnapUsed = true
        for vi in victims {
            addFloatingText(x: fighters[vi].x, y: fighters[vi].y - 46.0, text: "BÚNG TAY VÔ CỰC!", color: Color.yellow, style: .crit)
            explosions.append(BattleExplosionVFX(
                x: fighters[vi].x, y: fighters[vi].y - 18.0, radius: 44.0,
                spriteName: "eff_electric.png", frameCount: 4, duration: 0.48,
                isFeatherBurst: false, isOrangeElectric: false, isCaptainShockwave: true
            ))
            if mode == .training {
                fighters[vi].hp = fighters[vi].maxHP
            } else {
                fighters[vi].hp = 0
                fighters[vi].isAlive = false
                if fighters[vi].team == 1 { playerKills += 1 }
            }
        }
        checkBattleVictoryOrDefeat()
    }

    func toggleAimGuide() {
        showAimGuide.toggle()
        if showAimGuide {
            lastAimCacheKey = 0
            recomputeAimPreview()
        } else {
            aimPaths = []
            aimHitLabel = ""
        }
    }

    func toggleCameraZoom() {
        cameraZoomedOut.toggle()
    }

    func toggleFreeCameraMode() {
        isFreeCameraMode.toggle()
        if !isFreeCameraMode {
            isUserPanningCamera = false
            cameraReturnDelay = 0.0
            cameraPanOffsetX = 0.0
            cameraPanOffsetY = 0.0
        }
    }

    func panCameraBy(dx: CGFloat, dy: CGFloat) {
        isUserPanningCamera = true
        cameraReturnDelay = 1.25
        let maxPanX = CGFloat(mapDef.width) * 0.65
        let maxPanY = CGFloat(mapDef.height) * 0.55
        cameraPanOffsetX = min(maxPanX, max(-maxPanX, cameraPanOffsetX + dx))
        cameraPanOffsetY = min(maxPanY, max(-maxPanY, cameraPanOffsetY + dy))
    }

    func endCameraPan() {
        isUserPanningCamera = false
        if !isFreeCameraMode {
            cameraReturnDelay = 1.25
        }
    }

    func stepAngle(delta: Int) {
        guard isPlayerTurnInteractive else { return }
        let b = fighters[activeFighterIndex].ballistics
        let minA = CGFloat(b.minAngleDeg)
        let maxA = CGFloat(b.maxAngleDeg)
        let next = min(maxA, max(minA, fighters[activeFighterIndex].aimAngleDeg + CGFloat(delta)))
        if next != fighters[activeFighterIndex].aimAngleDeg {
            fighters[activeFighterIndex].aimAngleDeg = next
            recomputeAimPreview()
        }
    }

    private func commitPendingWeaponSwap(forFighterIndex fIdx: Int) {
        guard fIdx >= 0 && fIdx < fighters.count,
              let slotId = fighters[fIdx].pendingSwapSlotId,
              let gunId = fighters[fIdx].pendingSwapGunId,
              let sIdx = itemSlots.firstIndex(where: { $0.id == slotId }),
              let inv = inventoryRef,
              let newGun = inv.itemDef(forId: gunId) else {
            if fIdx >= 0 && fIdx < fighters.count {
                fighters[fIdx].pendingSwapSlotId = nil
                fighters[fIdx].pendingSwapGunId = nil
            }
            return
        }

        fighters[fIdx].pendingSwapSlotId = nil
        fighters[fIdx].pendingSwapGunId = nil

        let prevWeaponId = fighters[fIdx].equippedWeaponId
        let prevDef = prevWeaponId.flatMap { inv.itemDef(forId: $0) }
        let newBall = BattleWeaponBallistics.resolve(weaponItem: newGun, equippedSkinId: newGun.isFullBodySkin ? newGun.id : nil)
        fighters[fIdx].ballistics = newBall
        fighters[fIdx].equippedWeaponId = newGun.id
        fighters[fIdx].loadout.overrideGunPartId = newGun.partId
        fighters[fIdx].loadout.fullBodySkinId = newGun.fullBodySkinKey
        fighters[fIdx].loadout.skinPartsOverride = newGun.skinPartsOverride
        fighters[fIdx].loadout.equippedSkinItemId = newGun.isFullBodySkin ? newGun.id : nil
        let clampedA = max(CGFloat(newBall.minAngleDeg), min(CGFloat(newBall.maxAngleDeg), fighters[fIdx].aimAngleDeg))
        fighters[fIdx].aimAngleDeg = clampedA

        let oldAtk = prevDef?.flatStatBonuses().atk ?? 0
        let newFb = newGun.flatStatBonuses()
        fighters[fIdx].damage = max(100, fighters[fIdx].damage - oldAtk + newFb.atk)
        let baseGunReload = newFb.reload > 0 ? newFb.reload : 280
        let afterSpeed = Double(baseGunReload) * (1.0 - fighters[fIdx].speedReloadReduce)
        let finalReload = max(100, Int((afterSpeed * (1.0 - Double(fighters[fIdx].reloadReducePct) / 100.0)).rounded()))
        fighters[fIdx].reloadTime = finalReload
        let moveBonusPct = newGun.statOptions.first(where: { $0.optId == 26 })?.value ?? 0
        let newMaxMove = max(35.0, (fighters[fIdx].baseMoveNoWeaponPx * CGFloat(1.0 + Double(moveBonusPct) / 100.0)).rounded())
        let moveFrac = fighters[fIdx].moveLeftPx / max(1.0, fighters[fIdx].maxMovePx)
        fighters[fIdx].maxMovePx = newMaxMove
        fighters[fIdx].moveLeftPx = newMaxMove * min(1.0, max(0.0, moveFrac))

        if let oldDef = prevDef {
            itemSlots[sIdx].itemId = oldDef.id
            itemSlots[sIdx].name = oldDef.name
            itemSlots[sIdx].iconId = oldDef.iconId
        }
        addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: newGun.name, color: Color(red: 1.0, green: 0.90, blue: 0.30), style: .status)
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    func useBaloItem(slotId: UUID) {
        guard isPlayerTurnInteractive,
              let sIdx = itemSlots.firstIndex(where: { $0.id == slotId }) else { return }

        let itemId = itemSlots[sIdx].itemId
        let fIdx = activeFighterIndex

        // Đổi súng phụ chuẩn gốc M[917] -> M[761] (cất [10,9,8,7]) -> tráo súng tại khung 7 -> M[738] (rút [7,8,9,10])!
        if itemSlots[sIdx].isGun {
            guard !isAnyChargeInProgress, let inv = inventoryRef, let newGun = inv.itemDef(forId: itemId) else { return }
            moveInputDir = 0
            angleInputDir = 0
            fighters[fIdx].animState = .idle
            fighters[fIdx].pendingSwapSlotId = slotId
            fighters[fIdx].pendingSwapGunId = itemId

            // Nếu đang mặc Skin biến hình toàn thân (vd Captain/Khỉ Vàng v2): bỏ qua pha cất khung 10 để không nhá động tác ném khiên
            let curIsSpecialSkin = (fighters[fIdx].loadout.fullBodySkinId != nil || fighters[fIdx].loadout.skinPartsOverride != nil)
            if curIsSpecialSkin {
                commitPendingWeaponSwap(forFighterIndex: fIdx)
                if !newGun.isFullBodySkin {
                    fighters[fIdx].weaponSwapPhase = 2
                    fighters[fIdx].weaponSwapTimer = 0.0
                    fighters[fIdx].weaponSwapCf = 7
                }
            } else {
                fighters[fIdx].weaponSwapPhase = 1
                fighters[fIdx].weaponSwapTimer = 0.0
                fighters[fIdx].weaponSwapCf = 10
            }
            return
        }

        guard !isAnyChargeInProgress, !usedItemThisTurn, !fighters[fIdx].powArmed else { return }
        let isGauntletReuse: Bool
        if itemSlots[sIdx].used {
            guard canGauntletReuseItem else { return }
            gauntletReuseAvailable = false
            isGauntletReuse = true
        } else {
            isGauntletReuse = false
        }

        itemSlots[sIdx].used = true
        usedItemThisTurn = true
        let heavyItemIds: Set<Int> = [226, 228, 235, 240, 241, 242, 245, 246, 250, 258]
        turnItemReloadPenalty += heavyItemIds.contains(itemId) ? 120 : 80
        spawnOverheadIcon(for: fIdx, shopIconId: itemSlots[sIdx].iconId, isPow: false)
        if !isGauntletReuse && mode != .training {
            inventoryRef?.consumeBattleItem(itemId: itemId)
        }
        if isGauntletReuse {
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 68.0, text: "GĂNG 4 ĐÁ · TÁI DÙNG!", color: Color.yellow, style: .status)
        }

        switch itemId {
        case 220:
            let heal = min(350, fighters[fIdx].maxHP - fighters[fIdx].hp)
            fighters[fIdx].hp += heal
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "+\(heal) HP", color: Color.green)
        case 230:
            let teamBonusMult = 1.0 + Double(max(0, fighters[fIdx].teamStat)) / 100.0
            let baseTeamHeal = Int((250.0 * teamBonusMult).rounded())
            for i in fighters.indices where fighters[i].isAlive && fighters[i].team == fighters[fIdx].team {
                let heal = min(baseTeamHeal, fighters[i].maxHP - fighters[i].hp)
                fighters[i].hp += heal
                addFloatingText(x: fighters[i].x, y: fighters[i].y - 54.0, text: "+\(heal) HP", color: Color.green)
            }
        case 251:
            let heal = min(fighters[fIdx].maxHP / 2, fighters[fIdx].maxHP - fighters[fIdx].hp)
            fighters[fIdx].hp += heal
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "+\(heal) HP", color: Color.green)
        case 252:
            let heal = fighters[fIdx].maxHP - fighters[fIdx].hp
            fighters[fIdx].hp += heal
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "+100% HP", color: Color.green)
        case 222:
            fighters[fIdx].doubleShotActive = true
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Bắn x2!", color: Color.yellow)
        case 223:
            fighters[fIdx].moveLeftPx += fighters[fIdx].maxMovePx
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Chạy x2!", color: Color.cyan)
        case 224:
            fighters[fIdx].invisibleTurns = 3
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Tàng hình", color: Color.cyan)
        case 225:
            windFreezeTurns = 5
            setWind(wx: 0, wy: 0)
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Ngưng gió!", color: Color.cyan)
        case 253:
            fighters[fIdx].ghostTurns = 2
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Vô hình!", color: Color.purple)
        case 254:
            fighters[fIdx].vampireTurns = 2
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Ma cà rồng!", color: Color.red)
        case 296:
            fighters[fIdx].powMeter = 100.0
            fighters[fIdx].powArmed = false
            powLockedThisTurn = true
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Đầy Nộ (lượt sau POW)!", color: Color.orange, style: .status)
        case 297:
            fighters[fIdx].reloadBoostShots = 3
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Nạp nhanh -20% (3 phát)!", color: Color.green, style: .status)
        case 298:
            fighters[fIdx].pierceBuffShots = 3
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Xuyên giáp!", color: Color.orange)
        case 388:
            for i in fighters.indices where fighters[i].isAlive && fighters[i].team != fighters[fIdx].team {
                fighters[i].deflectTurns = 3
            }
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Lệch đạn 3 lượt!", color: Color.cyan)
        case 389:
            fighters[fIdx].terrainPierceShots = 3
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: "Xuyên thấu x3!", color: Color.orange)
        case 390:
            fighters[fIdx].defuseBoostTurns = 3
            let px = fighters[fIdx].x
            let py = fighters[fIdx].y
            let before = timeBombs.count
            timeBombs.removeAll(where: { Foundation.hypot(Double($0.x - px), Double($0.y - py)) <= 105.0 })
            let removed = before - timeBombs.count
            addFloatingText(
                x: px, y: py - 54.0,
                text: removed > 0 ? "Gỡ \(removed) bom gần bạn!" : "Gỡ bom x2 (3 lượt)!",
                color: Color.green, style: .status
            )
        case 258:
            let dmg = fighters[fIdx].hp
            triggerExplosion(x: fighters[fIdx].x, y: fighters[fIdx].y - 12.0, radius: 56, baseDamage: dmg, ownerId: fighters[fIdx].id, team: fighters[fIdx].team, spriteName: "eff_nuke.png", frameCount: 4, isFeather: false, isOrangeElec: false, includeSelf: true, itemId: 258)
            if mode != .training {
                fighters[fIdx].hp = 0
                fighters[fIdx].isAlive = false
            }
            completeCurrentFighterAction(reloadFactor: 1.0)
            return
        default:
            fighters[fIdx].pendingItemId = itemId
            addFloatingText(x: fighters[fIdx].x, y: fighters[fIdx].y - 54.0, text: itemSlots[sIdx].name, color: Color.yellow)
        }
        lastAimCacheKey = 0
        recomputeAimPreview()
    }

    // MARK: - Authentic Fixed-Point Item Specs ($Cb::$SHA -> $Cb::$tHA)

    private func itemProjectileSpec(itemId: Int) -> (bulletType: Int, style: BattleBulletStyle, windScale: Int, gravity: Int, spread: [Int], sprite: String, spriteFrames: Int, eff: String, effFrames: Int, crater: Int, spins: Bool, ignoreFighters: Bool, passTerrain: Bool) {
        switch itemId {
        case 221: return (5,  .itemTeleport, 0,  80,  [0],         "bull_special.png",  2, "eff_teleport.png",   4, 0,  true,  true,  false)
        case 226: return (6,  .itemBomb,     70, 90,  [0],         "bull_bomb.png",     2, "eff_nuke.png",       4, 42, true,  false, false)
        case 227: return (7,  .itemBomb,     70, 80,  [0],         "bull_grenade.png",  1, "eff_no.png",         5, 32, true,  false, false)
        case 228: return (4,  .itemBomb,     0,  80,  [0],         "bull_rocket.png",   1, "eff_nuke.png",       4, 30, false, false, false)
        case 229: return (8,  .itemWeb,      70, 70,  [0],         "bull_web.png",      2, "eff_khoi.png",       4, 0,  true,  false, false)
        case 249: return (56, .itemWeb,      70, 70,  [-5, 0, 5],  "bull_web.png",      2, "eff_khoi.png",       4, 0,  true,  false, false)
        case 231: return (16, .itemBomb,     0,  100, [-6, 0, 6],  "bull_bomb.png",     2, "eff_no.png",         5, 24, true,  false, false)
        case 235: return (14, .itemLaser,    10, 50,  [0],         "bull_laser.png",    8, "eff_electric.png",   4, 24, false, false, false)
        case 236: return (13, .itemVortex,   50, 120, [0],         "bull_special.png",  2, "eff_locxoay.png",    3, 0,  true,  false, false)
        case 237: return (22, .itemBomb,     0,  100, [0],         "bull_mouse.png",    1, "eff_ex3.png",        4, 24, false, false, false)
        case 238: return (26, .itemMissile4, 30, 60,  [-6,-2,2,6], "bull_missile.png",  2, "eff_ex3.png",        4, 18, false, false, false)
        case 239: return (52, .itemDrill,    10, 100, [0],         "bull_drill.png",    3, "eff_no.png",         5, 26, true,  false, true)
        case 242: return (52, .itemDrill,    10, 100, [0],         "bull_khoang.png",   3, "eff_no.png",         5, 34, false, false, false)
        case 245: return (52, .itemDrill,    10, 100, [0],         "bull_drill2.png",   2, "eff_ex3.png",        4, 32, true,  false, true)
        case 240: return (23, .itemMeteor,   20, 100, [0],         "bull_meteor.png",   2, "eff_lua.png",        4, 24, true,  false, false)
        case 241: return (28, .itemMeteor,   0,  20,  [0],         "bull_rocket.png",   1, "eff_lua.png",        4, 22, false, false, false)
        case 243: return (55, .itemPoison,   6,  60,  [0],         "bull_axit.png",    16, "eff_khoidoc.png",    5, 18, false, false, false)
        case 248: return (55, .itemPoison,   6,  60,  [0],         "bull_gas.png",      4, "eff_khoidoc.png",    5, 0,  false, false, false)
        case 244: return (51, .itemBomb,     5,  60,  [0],         "bull_grenade.png",  1, "eff_blacksmoke.png", 4, 0,  true,  false, false)
        case 246: return (53, .itemLaser,    10, 60,  [0],         "bull_special.png",  2, "eff_electric.png",   4, 26, true,  false, false)
        case 247: return (54, .itemFreeze,   0,  80,  [0],         "bull_freeze.png",   2, "eff_electric.png",   4, 0,  false, false, false)
        case 250: return (57, .itemBomb,     0,  120, [0],         "bull_bomb.png",     2, "eff_nuke.png",       4, 38, true,  false, false)
        default:  return (7,  .itemBomb,     70, 80,  [0],         "bull_bomb.png",     2, "eff_no.png",         5, 26, true,  false, false)
        }
    }

    // MARK: - 60 FPS DisplayLink + 50 Hz FixedUpdate (0.020s chuẩn Main.$Bgl)

    @objc private func onTick(_ sender: CADisplayLink) {
        let now = sender.timestamp
        let rawDt = lastTimestamp > 0.0 ? (now - lastTimestamp) : (1.0 / 60.0)
        lastTimestamp = now
        let dt = min(max(rawDt, 0.001), 0.05)

        elapsedTime += dt
        if turnFlagTimer > 0.0 {
            turnFlagTimer = max(0.0, turnFlagTimer - dt)
            if turnFlagTimer == 0.0 {
                showTurnFlagBanner = false
            }
        }

        if battleResult == nil {
            updateTurnTimer(dt: dt)
            updatePlayerInput(dt: dt)
            updateFightersPhysics(dt: dt)
            updateFixedPointProjectiles(dt: dt)
            updateAI(dt: dt)
            updateTurnAdvance(dt: dt)
            updateCamera(dt: dt)
        }

        updateVisualEffects(dt: dt)
        if showAimGuide && isPlayerTurnInteractive {
            recomputeAimPreview(forceOverride: Self.maxForceInt)
        }
        frameTick &+= 1
    }

    private func updateTurnTimer(dt: Double) {
        guard isPlayerTurnInteractive, !isChargingShot, !isChargingForce2 else { return }
        turnCountdownAccum = max(0.0, turnCountdownAccum - dt)
        let sec = max(0, Int(ceil(turnCountdownAccum)))
        if sec != turnTimeLeft {
            turnTimeLeft = sec
        }
        if turnCountdownAccum <= 0.0 {
            skipCurrentTurn()
        }
    }

    private func updatePlayerInput(dt: Double) {
        guard isPlayerTurnInteractive else { return }
        let idx = activeFighterIndex

        if angleInputDir != 0 && !isAnyChargeInProgress {
            angleRepeatAccum += dt
            let stepInterval = 0.032
            while angleRepeatAccum >= stepInterval {
                angleRepeatAccum -= stepInterval
                let b = fighters[idx].ballistics
                let next = fighters[idx].aimAngleDeg + CGFloat(angleInputDir)
                fighters[idx].aimAngleDeg = min(CGFloat(b.maxAngleDeg), max(CGFloat(b.minAngleDeg), next))
            }
        } else {
            angleRepeatAccum = 0.0
        }

        if moveInputDir != 0 && !isAnyChargeInProgress {
            fighters[idx].facingRight = (moveInputDir > 0)
            let isRooted = fighters[idx].frozenTurns > 0 || fighters[idx].webbedTurns > 0
            let curFx = Int(fighters[idx].x.rounded())
            let curFy = Int(fighters[idx].y.rounded())
            let isGrounded = terrain.isSolid(x: curFx, y: curFy) || terrain.isSolid(x: curFx, y: curFy + 1)

            // Đóng băng / Tơ nhện chỉ khóa chân di chuyển (vẫn quay mặt, căn góc & bắn bình thường chuẩn gốc!)
            if !isRooted && isGrounded && fighters[idx].moveLeftPx > 0.2 {
                let speed: CGFloat = 66.0
                let step = CGFloat(moveInputDir) * speed * CGFloat(dt)
                let targetX = min(CGFloat(mapDef.width - 18), max(18.0, fighters[idx].x + step))
                let newX = Int(targetX.rounded())

                if newX != curFx {
                    let dir = newX > curFx ? 1 : -1
                    var cx = curFx
                    var cy = curFy
                    var blocked = false
                    var steppedOffLedge = false
                    while cx != newX {
                        let nextX = cx + dir
                        switch terrain.walkStep(nearX: nextX, footY: cy, maxClimb: 6, maxDrop: 6) {
                        case .surface(let nextGy):
                            cx = nextX
                            cy = nextGy
                        case .openAir:
                            cx = nextX
                            steppedOffLedge = true
                        case .blockedWall:
                            blocked = true
                        }
                        if blocked || steppedOffLedge { break }
                    }

                    if blocked && cx == curFx {
                        fighters[idx].animState = .idle
                    } else {
                        let finalX = (blocked || steppedOffLedge) ? CGFloat(cx) : targetX
                        let moved = abs(finalX - fighters[idx].x)
                        fighters[idx].x = finalX
                        if steppedOffLedge {
                            fighters[idx].y = CGFloat(cy + 2)
                            fighters[idx].vy = max(fighters[idx].vy, 45.0)
                            fighters[idx].animState = .idle
                        } else {
                            fighters[idx].y = CGFloat(cy)
                            fighters[idx].vy = 0.0
                            fighters[idx].animState = .running
                        }
                        fighters[idx].moveLeftPx = max(0.0, fighters[idx].moveLeftPx - moved)
                    }
                } else {
                    let moved = abs(targetX - fighters[idx].x)
                    fighters[idx].x = targetX
                    fighters[idx].moveLeftPx = max(0.0, fighters[idx].moveLeftPx - moved)
                    fighters[idx].animState = .running
                }
            } else {
                fighters[idx].animState = .idle
            }
        } else {
            fighters[idx].animState = .idle
        }

        // Nạp lực thanh 0..30 chuẩn gốc M[770] (0.25 lực/frame @ 60fps = 2.00s đầy 30)
        // Súng thường: chạm max 30 tự bắn ngay. Gà/Rìu: nhịp 1 chạm 30 khóa L1=30 -> nhịp 2 kéo L2 0..30 chạm 30 tự bắn!
        if isChargingShot {
            let speed: CGFloat = 0.50
            chargePower += speed * CGFloat(dt)
            if chargePower >= 1.0 {
                chargePower = 1.0
                currentForceInt = Self.maxForceInt
                isChargingShot = false
                suppressChargeUntilRelease = true
                if isDualForceActiveForCurrentFighter {
                    lockedForce1Int = Self.maxForceInt
                    isAwaitingForce2 = true
                    isChargingForce2 = false
                    chargeForce2Power = 0.0
                    currentForce2Int = 0
                } else {
                    fireActiveFighter(force: Self.maxForceInt, force2Tick: 0)
                }
            } else {
                currentForceInt = max(1, min(Self.maxForceInt - 1, Int((chargePower * CGFloat(Self.maxForceInt)).rounded())))
            }
        } else if isChargingForce2 {
            let speed: CGFloat = 0.50
            chargeForce2Power += speed * CGFloat(dt)
            if chargeForce2Power >= 1.0 {
                chargeForce2Power = 1.0
                currentForce2Int = Self.maxForceInt
                isChargingForce2 = false
                isAwaitingForce2 = false
                suppressChargeUntilRelease = true
                let f1 = max(1, min(Self.maxForceInt, lockedForce1Int))
                lockedForce1Int = 0
                chargeForce2Power = 0.0
                fireActiveFighter(force: f1, force2Tick: Self.maxForceInt)
            } else {
                currentForce2Int = max(0, min(Self.maxForceInt - 1, Int((chargeForce2Power * CGFloat(Self.maxForceInt)).rounded())))
            }
        }
    }

    private func updateFightersPhysics(dt: Double) {
        // Chuẩn gốc M[720] (0x040008bb): 8 khung bước đi ping-pong mượt mà
        let walkFrames = [18, 19, 20, 21, 22, 21, 20, 19]
        let holsterSeq = [10, 9, 8, 7]
        let unholsterSeq = [7, 8, 9, 10]
        let swapFrameDur: Double = 0.095 // Chuẩn gốc 6 tick @ 60fps (~0.10s/khung) trong M[761]/M[738]

        for i in fighters.indices where fighters[i].isAlive {
            if fighters[i].recoilTimer > 0.0 {
                fighters[i].recoilTimer = max(0.0, fighters[i].recoilTimer - dt)
            }

            if fighters[i].weaponSwapPhase != 0 {
                fighters[i].weaponSwapTimer += dt
                let stepIdx = Int(fighters[i].weaponSwapTimer / swapFrameDur)
                if fighters[i].weaponSwapPhase == 1 {
                    if stepIdx >= holsterSeq.count {
                        commitPendingWeaponSwap(forFighterIndex: i)
                        let newIsSpecialSkin = (fighters[i].loadout.fullBodySkinId != nil || fighters[i].loadout.skinPartsOverride != nil)
                        if newIsSpecialSkin {
                            fighters[i].weaponSwapPhase = 0
                            fighters[i].weaponSwapTimer = 0.0
                        } else {
                            fighters[i].weaponSwapPhase = 2
                            fighters[i].weaponSwapTimer = 0.0
                            fighters[i].weaponSwapCf = unholsterSeq[0]
                        }
                    } else {
                        fighters[i].weaponSwapCf = holsterSeq[stepIdx]
                    }
                } else if fighters[i].weaponSwapPhase == 2 {
                    if stepIdx >= unholsterSeq.count {
                        fighters[i].weaponSwapPhase = 0
                        fighters[i].weaponSwapTimer = 0.0
                        lastAimCacheKey = 0
                        recomputeAimPreview()
                    } else {
                        fighters[i].weaponSwapCf = unholsterSeq[stepIdx]
                    }
                }
            }

            if fighters[i].animState == .running {
                fighters[i].animTimer += dt
                let fIdx = Int(fighters[i].animTimer / 0.075) % walkFrames.count
                fighters[i].animCf = walkFrames[fIdx]
                fighters[i].skinRow = 1
                fighters[i].skinCol = Int(fighters[i].animTimer * 9.0) % 8
            } else {
                fighters[i].animTimer += dt
                fighters[i].animCf = Int(fighters[i].animTimer / 0.55) % 2
                fighters[i].skinRow = fighters[i].recoilTimer > 0.0 ? 2 : 0
                fighters[i].skinCol = Int(fighters[i].animTimer * 8.0) % 8
            }

            let fx = Int(fighters[i].x.rounded())
            let fy = Int(fighters[i].y.rounded())
            if !terrain.isSolid(x: fx, y: fy) && !terrain.isSolid(x: fx, y: fy + 1) {
                fighters[i].vy = min(460.0, fighters[i].vy + 680.0 * CGFloat(dt))
                let nextY = fighters[i].y + fighters[i].vy * CGFloat(dt)
                let startY = max(0, fy)
                let endY = min(mapDef.height - 1, Int(ceil(nextY)))
                var landed = false
                if startY <= endY {
                    for sy in startY...endY {
                        if terrain.isSolid(x: fx, y: sy) {
                            fighters[i].y = CGFloat(sy)
                            fighters[i].vy = 0.0
                            landed = true
                            break
                        }
                    }
                }
                if !landed {
                    fighters[i].y = nextY
                }
            } else {
                fighters[i].vy = 0.0
            }

            if fighters[i].y >= waterY {
                explosions.append(BattleExplosionVFX(
                    x: fighters[i].x,
                    y: waterY - 8.0,
                    radius: 34.0,
                    spriteName: "eff_waterBum.png",
                    frameCount: 6,
                    duration: 0.45,
                    isFeatherBurst: false,
                    isOrangeElectric: false
                ))
                if mode == .training {
                    let sp = spawnPoint(index: fighters[i].isPlayer ? 0 : 1)
                    fighters[i].x = sp.0
                    fighters[i].y = sp.1
                    fighters[i].vy = 0.0
                    fighters[i].hp = fighters[i].maxHP
                    fighters[i].moveLeftPx = fighters[i].maxMovePx
                    fighters[i].animState = .idle
                    let msg = fighters[i].isPlayer ? "Hồi sinh trên cầu" : "\(fighters[i].name) hồi sinh"
                    addFloatingText(x: sp.0, y: sp.1 - 36.0, text: msg, color: Color.cyan)
                } else {
                    fighters[i].hp = 0
                    fighters[i].isAlive = false
                    addFloatingText(x: fighters[i].x, y: waterY - 34.0, text: "Rơi nước!", color: Color.cyan)
                    if fighters[i].team == 1 { playerKills += 1 }
                    else if fighters[i].isPlayer { playerDeaths += 1 }
                    checkBattleVictoryOrDefeat()
                }
            }
        }
    }

    // MARK: - Firing & Fixed-Point Projectile Simulation

    private func fireActiveFighter(force: Int, force2Tick: Int) {
        guard activeFighterIndex >= 0 && activeFighterIndex < fighters.count else { return }
        let fIdx = activeFighterIndex
        let f = fighters[fIdx]
        let clampedForce = max(1, min(Self.maxForceInt, force))
        let itemId = f.pendingItemId
        let usePow = (itemId == nil) && f.powArmed && f.powMeter >= 100.0

        fighters[fIdx].lastShotForceInt = clampedForce
        fighters[fIdx].pendingItemId = nil
        fighters[fIdx].recoilTimer = 0.36
        turnPowGainedByAttacker = 0.0
        turnUsedPow = usePow
        if usePow {
            fighters[fIdx].powMeter = 0.0
            fighters[fIdx].powArmed = false
        } else if itemId != nil && f.powArmed {
            // Bắn vật phẩm không được nuốt oan 100% nộ POW: giữ nguyên thanh nộ cho lượt bắn súng sau
            fighters[fIdx].powArmed = false
        }

        let waves = f.doubleShotActive ? 2 : 1
        fighters[fIdx].doubleShotActive = false

        // Tính trọn gói tốc độ nạp đạn của lượt bắn (chuẩn CTB: súng + Nạp nhanh -20% + x2 + POW + Item + Di chuyển)
        var shotReload = f.reloadTime
        if fighters[fIdx].reloadBoostShots > 0 {
            fighters[fIdx].reloadBoostShots -= 1
            shotReload = max(80, Int((Double(shotReload) * 0.80).rounded()))
        }
        if waves >= 2 {
            shotReload += Int((Double(f.reloadTime) * 0.35).rounded())
        }
        if usePow {
            shotReload += Int((Double(f.reloadTime) * 0.25).rounded())
        }
        let moveUsedRatio = max(0.0, min(1.0, Double(f.maxMovePx - f.moveLeftPx) / Double(max(1.0, f.maxMovePx))))
        shotReload += Int((moveUsedRatio * 40.0).rounded())
        shotReload += turnItemReloadPenalty
        pendingTurnReloadCost = max(60, shotReload)

        let worldAng = f.worldAimAngleInt
        let b = f.ballistics

        let shotPierceArmor: Bool
        let shotPierceTerrain: Bool
        if itemId == nil {
            shotPierceArmor = f.pierceBuffShots > 0
            if shotPierceArmor { fighters[fIdx].pierceBuffShots -= 1 }
            shotPierceTerrain = f.terrainPierceShots > 0
            if shotPierceTerrain { fighters[fIdx].terrainPierceShots -= 1 }
        } else {
            shotPierceArmor = false
            shotPierceTerrain = false
        }

        for wave in 0..<waves {
            let waveDelay = wave * 14
            if let iid = itemId {
                let ispec = itemProjectileSpec(itemId: iid)
                let perScale = ispec.spread.count > 1 ? (1.0 / Double(ispec.spread.count)) : 1.0
                for offDeg in ispec.spread {
                    queuedShots.append(BattleQueuedShot(
                        delayTicks: waveDelay,
                        ownerId: f.id,
                        worldAngle: Army3FixedMath.fixAngle(worldAng + offDeg),
                        force: clampedForce,
                        force2Tick: force2Tick,
                        isPow: false,
                        itemId: iid,
                        perBulletDmgScale: perScale
                    ))
                }
            } else {
                let totalCount = usePow ? b.powBulletsPerShot : b.bulletsPerShot
                if b.spreadAngles.count > 1 && b.shotDelayTicks == 0 {
                    let perScale = (totalCount <= 3) ? 0.44 : 0.34
                    let spreads: [Int]
                    if usePow && b.bulletType == 2 {
                        spreads = [-9, -6, -3, 0, 3, 6, 9]
                    } else {
                        spreads = b.spreadAngles
                    }
                    for offDeg in spreads {
                        queuedShots.append(BattleQueuedShot(
                            delayTicks: waveDelay,
                            ownerId: f.id,
                            worldAngle: Army3FixedMath.fixAngle(worldAng + offDeg),
                            force: clampedForce,
                            force2Tick: force2Tick,
                            isPow: usePow,
                            itemId: nil,
                            perBulletDmgScale: perScale,
                            pierceArmor: shotPierceArmor,
                            pierceTerrain: shotPierceTerrain
                        ))
                    }
                } else {
                    let perScale: Double
                    switch totalCount {
                    case 1: perScale = 1.0
                    case 2: perScale = 0.62
                    case 3: perScale = 0.44
                    case 4...5: perScale = 0.30
                    default: perScale = 0.22
                    }
                    for n in 0..<totalCount {
                        queuedShots.append(BattleQueuedShot(
                            delayTicks: waveDelay + n * max(1, b.shotDelayTicks),
                            ownerId: f.id,
                            worldAngle: worldAng,
                            force: clampedForce,
                            force2Tick: force2Tick,
                            isPow: usePow,
                            itemId: nil,
                            perBulletDmgScale: perScale,
                            pierceArmor: shotPierceArmor,
                            pierceTerrain: shotPierceTerrain
                        ))
                    }
                }
            }
        }

        flushQueuedShots()
        awaitingTurnAdvance = true
        turnAdvanceDelay = 0.55
    }

    private func flushQueuedShots() {
        var remaining: [BattleQueuedShot] = []
        for var q in queuedShots {
            if q.delayTicks <= 0 {
                spawnProjectile(from: q)
            } else {
                q.delayTicks -= 1
                remaining.append(q)
            }
        }
        queuedShots = remaining
    }

    private func spawnProjectile(from shot: BattleQueuedShot) {
        guard let f = fighters.first(where: { $0.id == shot.ownerId }) else { return }
        let b = f.ballistics
        let powMult = shot.isPow ? 1.48 : 1.0
        let fx = Int(f.x.rounded())
        let fy = Int(f.y.rounded())

        if let iid = shot.itemId {
            let ispec = itemProjectileSpec(itemId: iid)
            let muzzle = Army3FixedMath.muzzlePoint(footX: fx, footY: fy, worldAngle: shot.worldAngle)
            let vx = (shot.force * Army3FixedMath.cosFixed(shot.worldAngle)) >> 10
            let vy = -((shot.force * Army3FixedMath.sinFixed(shot.worldAngle)) >> 10)
            let dmg = max(85, Int(Double(f.damage) * 1.15 * shot.perBulletDmgScale))

            var itemProj = BattleProjectile(
                ownerId: f.id, team: f.team, style: ispec.style, bulletType: ispec.bulletType,
                spriteName: ispec.sprite, spriteFrames: ispec.spriteFrames, explosionName: ispec.eff, explosionFrames: ispec.effFrames,
                craterRadius: ispec.crater, damage: dmg,
                windScale: ispec.windScale, gravity: ispec.gravity,
                spinsInFlight: ispec.spins, isDarkOrangeChicken: false, isCaptainShield: false, isPow: false,
                itemId: iid, ignoreFighters: ispec.ignoreFighters, passTerrain: ispec.passTerrain,
                initFacingRight: vx > 0, isBoomerang: false,
                isLaserBeam: false, isLaserPrimary: false, isChickenPrimary: false, isAxePrimary: false,
                originX: muzzle.x, originY: muzzle.y, launchAngleWorld: shot.worldAngle, launchForce: shot.force, force2Tick: shot.force2Tick,
                ix: muzzle.x, iy: muzzle.y, prevX: muzzle.x, prevY: muzzle.y, vx: vx, vy: vy,
                x: CGFloat(muzzle.x), y: CGFloat(muzzle.y)
            )
            itemProj.isGroundCrawler = (iid == 237)
            itemProj.isTunnelDrill = (iid == 242)
            projectiles.append(itemProj)
            return
        }

        let deflectOffset = (f.deflectTurns > 0) ? Int.random(in: -14...14) : 0
        let actualWorldAngle = Army3FixedMath.fixAngle(shot.worldAngle + deflectOffset)
        // Chuẩn gốc M[2806]: chỉ Ultron/Mark 50 mới bắn tia thẳng từ nòng; dòng Lazer thường (kể cả POW) đều bay lên đỉnh rồi bắn tia thẳng
        let isLaserStraightBeam = false
        let launchForce = b.isLaser ? (shot.force + 5) : shot.force
        let muzzle = Army3FixedMath.muzzlePoint(footX: fx, footY: fy, worldAngle: actualWorldAngle, isLaserPow: isLaserStraightBeam)
        let vx = (launchForce * Army3FixedMath.cosFixed(actualWorldAngle)) >> 10
        let vy = -((launchForce * Army3FixedMath.sinFixed(actualWorldAngle)) >> 10)

        let ws = shot.isPow ? b.powWindScale : b.windScale
        let gv = shot.isPow ? b.powGravity : b.gravity
        let dmg = max(45, Int(Double(f.damage) * shot.perBulletDmgScale * powMult))
        // Chuẩn gốc M[2820]: Boomerang luôn quay đầu sau đỉnh cả thường lẫn POW; K98 POW KHÔNG xuyên đất (chỉ xuyên khi có item Đạn Xuyên Thấu 389)
        let isBoomerangActive = b.isBoomerang
        let hasTerrainPierce = shot.pierceTerrain

        var proj = BattleProjectile(
            ownerId: f.id, team: f.team, style: b.style, bulletType: b.bulletType,
            spriteName: b.spriteName, spriteFrames: b.spriteFrames,
            smokeSpriteName: b.smokeSpriteName, smokeFrames: b.smokeFrames,
            explosionName: b.explosionName, explosionFrames: b.explosionFrames,
            craterRadius: shot.isPow ? (b.craterRadius + 6) : b.craterRadius,
            damage: dmg, windScale: ws, gravity: gv,
            spinsInFlight: b.spinsInFlight, isDarkOrangeChicken: b.isDarkOrangeChicken, isCaptainShield: b.isCaptainShield, k98VfxTier: b.k98VfxTier, mgVfxTier: b.mgVfxTier, isPow: shot.isPow,
            itemId: nil, ignoreFighters: false, passTerrain: hasTerrainPierce,
            initFacingRight: vx > 0, isBoomerang: isBoomerangActive,
            isLaserBeam: isLaserStraightBeam, isLaserPrimary: b.isLaser,
            isChickenPrimary: (b.bulletType == 19), isAxePrimary: (b.bulletType == 17),
            originX: muzzle.x, originY: muzzle.y, launchAngleWorld: shot.worldAngle, launchForce: shot.force, force2Tick: shot.force2Tick,
            ix: muzzle.x, iy: muzzle.y, prevX: muzzle.x, prevY: muzzle.y, vx: vx, vy: vy,
            x: CGFloat(muzzle.x), y: CGFloat(muzzle.y)
        )
        proj.pierceArmor = shot.pierceArmor
        proj.vxDragPermille = b.vxDragPermille
        proj.vx1000 = vx * 1000
        projectiles.append(proj)
    }

    private func makeChickenEgg(from parent: BattleProjectile) -> BattleProjectile {
        let sx = parent.ix
        let sy = parent.iy + 8
        return BattleProjectile(
            ownerId: parent.ownerId, team: parent.team, style: .chicken, bulletType: 20,
            spriteName: "bull_egg.png", spriteFrames: 2, explosionName: parent.explosionName, explosionFrames: parent.explosionFrames,
            craterRadius: parent.craterRadius + (parent.isPow ? 10 : 4), damage: Int(Double(parent.damage) * (parent.isPow ? 1.28 : 1.15)),
            windScale: 10, gravity: 30,
            spinsInFlight: false, isDarkOrangeChicken: parent.isDarkOrangeChicken, isCaptainShield: false, isPow: parent.isPow,
            itemId: nil, ignoreFighters: false, passTerrain: false,
            initFacingRight: parent.initFacingRight, isBoomerang: false,
            isLaserBeam: false, isLaserPrimary: false, isChickenPrimary: false, isAxePrimary: false,
            originX: sx, originY: sy, launchAngleWorld: 270, launchForce: 0, force2Tick: 0,
            ix: sx, iy: sy, prevX: sx, prevY: sy, vx: 0, vy: 0,
            x: CGFloat(sx), y: CGFloat(sy)
        )
    }

    private func makeAxeSplit(from parent: BattleProjectile) -> [BattleProjectile] {
        let f = fighters.first(where: { $0.id == parent.ownerId })
        let fx = Int((f?.x ?? CGFloat(parent.originX)).rounded())
        let fy = Int((f?.y ?? CGFloat(parent.originY)).rounded())
        let baseAng: Int
        if parent.launchAngleWorld < 90 {
            let delta = Army3FixedMath.atan2Fixed(dx: fx - parent.ix, dy: fy - parent.iy)
            baseAng = 180 - (parent.launchAngleWorld + delta)
        } else {
            let delta = Army3FixedMath.atan2Fixed(dx: parent.ix - fx, dy: fy - parent.iy)
            baseAng = 180 - (180 - ((180 - parent.launchAngleWorld) + delta))
        }
        var out: [BattleProjectile] = []
        for off in [-15, 0, 15] {
            let a = Army3FixedMath.fixAngle(baseAng + off)
            let sx = parent.ix + ((20 * Army3FixedMath.cosFixed(a)) >> 10)
            let sy = parent.iy - 12 - ((20 * Army3FixedMath.sinFixed(a)) >> 10)
            let vx = (parent.launchForce * Army3FixedMath.cosFixed(a)) >> 11
            let vy = -((parent.launchForce * Army3FixedMath.sinFixed(a)) >> 11)
            out.append(BattleProjectile(
                ownerId: parent.ownerId, team: parent.team, style: .axe, bulletType: 17,
                spriteName: "bull_axe.png", spriteFrames: 1, explosionName: parent.explosionName, explosionFrames: parent.explosionFrames,
                craterRadius: max(14, parent.craterRadius - 3), damage: max(45, Int(Double(parent.damage) * 0.58)),
                windScale: 30, gravity: 100,
                spinsInFlight: true, isDarkOrangeChicken: false, isCaptainShield: false, isPow: parent.isPow,
                itemId: nil, ignoreFighters: false, passTerrain: false,
                initFacingRight: vx > 0, isBoomerang: false,
                isLaserBeam: false, isLaserPrimary: false, isChickenPrimary: false, isAxePrimary: false,
                originX: sx, originY: sy, launchAngleWorld: a, launchForce: parent.launchForce, force2Tick: 0,
                ix: sx, iy: sy, prevX: sx, prevY: sy, vx: vx, vy: vy,
                x: CGFloat(sx), y: CGFloat(sy)
            ))
        }
        return out
    }

    private func updateFixedPointProjectiles(dt: Double) {
        if projectiles.isEmpty && queuedShots.isEmpty {
            simTickAccum = 0.0
            return
        }

        simTickAccum += dt
        while simTickAccum >= Self.tickDuration {
            simTickAccum -= Self.tickDuration
            flushQueuedShots()
            stepAllProjectilesOneTick()
        }

        let frac = CGFloat(min(1.0, max(0.0, simTickAccum / Self.tickDuration)))
        for i in projectiles.indices {
            let p = projectiles[i]
            projectiles[i].x = CGFloat(p.prevX) + CGFloat(p.ix - p.prevX) * frac
            projectiles[i].y = CGFloat(p.prevY) + CGFloat(p.iy - p.prevY) * frac
            projectiles[i].age += dt
        }
    }

    private func stepAllProjectilesOneTick() {
        var survivors: [BattleProjectile] = []
        var extraSpawns: [BattleProjectile] = []

        for var p in projectiles {
            p.prevX = p.ix
            p.prevY = p.iy
            p.tickCount += 1

            if p.isChickenPrimary && !p.spawnedSecondary && p.force2Tick > 0 && p.tickCount == p.force2Tick {
                p.spawnedSecondary = true
                extraSpawns.append(makeChickenEgg(from: p))
            }

            if p.isAxePrimary && !p.spawnedSecondary && p.force2Tick > 0 && p.tickCount == p.force2Tick {
                p.spawnedSecondary = true
                extraSpawns.append(contentsOf: makeAxeSplit(from: p))
                continue
            }

            // Cơ chế Chuột gắn bom (237): chạm đất chuyển sang chạy bám mặt cầu lao tới mục tiêu rồi phát nổ!
            if p.isCrawling {
                p.crawlTicksLeft -= 1
                var cx = p.ix
                var cy = p.iy
                var hitEnemy = false
                var exploded = false
                for _ in 0..<3 {
                    let nextX = cx + p.crawlDir
                    if nextX < 10 || nextX > mapDef.width - 10 {
                        exploded = true; break
                    }
                    switch terrain.walkStep(nearX: nextX, footY: cy, maxClimb: 10, maxDrop: 12) {
                    case .surface(let ny):
                        cx = nextX; cy = ny
                    case .openAir:
                        cx = nextX; cy += 4
                        if CGFloat(cy) >= waterY { exploded = true }
                    case .blockedWall:
                        exploded = true
                    }
                    for fi in fighters.indices where fighters[fi].isAlive && fighters[fi].ghostTurns <= 0 {
                        if fighters[fi].id == p.ownerId && p.tickCount < 10 { continue }
                        let fx = Int(fighters[fi].x.rounded())
                        let fy = Int(fighters[fi].y.rounded())
                        if abs(cx - fx) <= 15 && abs(cy - fy) <= 28 {
                            hitEnemy = true; break
                        }
                    }
                    if hitEnemy || exploded { break }
                }
                p.ix = cx; p.iy = cy
                p.vx = p.crawlDir * 3; p.vy = 0
                if hitEnemy || exploded || p.crawlTicksLeft <= 0 {
                    p.x = CGFloat(cx); p.y = CGFloat(cy)
                    handleProjectileImpact(p, impactX: CGFloat(cx), impactY: CGFloat(cy), extraSpawns: &extraSpawns)
                    continue
                }
                survivors.append(p)
                continue
            }

            // Cơ chế Khoan đất (242): khoan đào đường hầm xuyên xuống lòng cầu băng rồi nổ!
            if p.isDrilling {
                p.drillTicksLeft -= 1
                let nx = p.ix + p.vx
                let ny = p.iy + p.vy
                terrain.carveCrater(centerX: nx, centerY: ny, radius: 13, itemId: 242)
                p.ix = nx; p.iy = ny
                p.trail.append(CGPoint(x: CGFloat(nx), y: CGFloat(ny)))
                if p.trail.count > 16 { p.trail.removeFirst() }

                var hitTarget = false
                for fi in fighters.indices where fighters[fi].isAlive && fighters[fi].ghostTurns <= 0 {
                    if fighters[fi].id == p.ownerId && p.tickCount < 8 { continue }
                    let fx = Int(fighters[fi].x.rounded())
                    let fy = Int(fighters[fi].y.rounded())
                    if abs(nx - fx) <= 14 && ny >= (fy - 34) && ny <= fy {
                        hitTarget = true; break
                    }
                }
                if hitTarget || p.drillTicksLeft <= 0 || CGFloat(ny) >= waterY || nx < 0 || nx > mapDef.width {
                    p.x = CGFloat(nx); p.y = CGFloat(ny)
                    if CGFloat(ny) < waterY {
                        handleProjectileImpact(p, impactX: CGFloat(nx), impactY: CGFloat(ny), extraSpawns: &extraSpawns)
                    }
                    continue
                }
                survivors.append(p)
                continue
            }

            let stepX: Int
            let stepY: Int
            if p.laserInBeamPhase {
                p.laserBeamSteps += 1
                stepX = p.laserBeamStepX
                stepY = -p.laserBeamStepY
            } else {
                stepX = p.vx
                stepY = p.vy
            }

            let nx = p.ix + stepX
            let ny = p.iy + stepY

            let hit = bresenhamCollision(
                ownerId: p.ownerId,
                x0: p.ix, y0: p.iy,
                x1: nx, y1: ny,
                passTerrain: p.passTerrain,
                ignoreFighters: p.ignoreFighters || p.isCaptainShield,
                allowSelfHit: (p.tickCount > 4)
            )

            if p.isCaptainShield {
                let endX = hit.hit ? hit.x : nx
                let endY = hit.hit ? hit.y : ny
                checkCaptainShieldPassThrough(&p, x0: p.ix, y0: p.iy, x1: endX, y1: endY)
            }

            if hit.hit {
                p.ix = hit.x
                p.iy = hit.y
                p.x = CGFloat(hit.x)
                p.y = CGFloat(hit.y)
                // Chuột gắn bom (237) chạm đất (chưa trúng người) -> chuyển sang chạy tìm địch
                if p.isGroundCrawler && !p.isCrawling && hit.hitFighterIdx == nil {
                    p.isCrawling = true
                    p.crawlTicksLeft = 48
                    let enemies = fighters.filter { $0.isAlive && $0.team != p.team }
                    if let nearest = enemies.min(by: { abs($0.x - CGFloat(hit.x)) < abs($1.x - CGFloat(hit.x)) }) {
                        p.crawlDir = nearest.x >= CGFloat(hit.x) ? 1 : -1
                    } else {
                        p.crawlDir = p.initFacingRight ? 1 : -1
                    }
                    survivors.append(p)
                    continue
                }
                // Khoan đất (242) chạm đất -> khoan sâu thành đường hầm
                if p.isTunnelDrill && !p.isDrilling && hit.hitFighterIdx == nil {
                    p.isDrilling = true
                    p.drillTicksLeft = 14
                    let spd = max(1.0, Foundation.hypot(Double(p.vx), Double(p.vy)))
                    p.vx = Int((Double(p.vx) / spd * 5.0).rounded())
                    p.vy = max(3, Int((Double(p.vy) / spd * 5.0).rounded()))
                    terrain.carveCrater(centerX: hit.x, centerY: hit.y, radius: 14, itemId: 242)
                    survivors.append(p)
                    continue
                }
                handleProjectileImpact(p, impactX: CGFloat(hit.x), impactY: CGFloat(hit.y), extraSpawns: &extraSpawns)
                continue
            }

            let prevX = p.ix
            let prevY = p.iy
            p.ix = nx
            p.iy = ny
            p.trail.append(CGPoint(x: CGFloat(nx), y: CGFloat(ny)))
            if p.trail.count > 22 { p.trail.removeFirst() }
            spawnStaticSmokeTrail(for: p, fromX: prevX, fromY: prevY, toX: nx, toY: ny)

            let marginX = (p.bulletType == 19) ? 500 : 100
            let exceededLifetime = p.laserInBeamPhase ? (p.laserBeamSteps >= 400) : (p.tickCount >= 200)
            if p.ix < -marginX || p.ix > mapDef.width + marginX || p.iy > mapDef.height + 100 || p.iy < -2 * mapDef.height || exceededLifetime {
                continue
            }

            if CGFloat(p.iy) >= waterY {
                explosions.append(BattleExplosionVFX(
                    x: CGFloat(p.ix), y: waterY - 6.0, radius: 26.0,
                    spriteName: "eff_waterBum.png", frameCount: 6, duration: 0.40,
                    isFeatherBurst: false, isOrangeElectric: false
                ))
                continue
            }

            if !p.isLaserBeam && !p.laserInBeamPhase {
                let oldVx = p.vx
                let ax = (windX * p.windScale) / 100
                let ay = (windY * p.windScale) / 100
                p.accX += abs(ax)
                p.accY += abs(ay)
                p.accG += p.gravity

                if p.accX >= 100 {
                    if ax > 0 { p.vx += p.accX / 100 } else { p.vx -= p.accX / 100 }
                    p.accX %= 100
                }
                if p.accY >= 100 {
                    if ay > 0 { p.vy += p.accY / 100 } else { p.vy -= p.accY / 100 }
                    p.accY %= 100
                }
                if p.accG >= 100 {
                    p.vy += p.accG / 100
                    p.accG %= 100
                }
                if vortexTurnsLeft > 0 && abs(CGFloat(p.ix) - vortexCenterX) <= 46.0 {
                    p.vx += (p.vx >= 0 ? -1 : 1)
                    p.vy -= 1
                }

                p.vx = max(-120, min(120, p.vx))
                p.vy = max(-120, min(120, p.vy))

                if p.vxDragPermille > 0 {
                    let scaled = Int64(p.vx1000 + (p.vx - oldVx) * 1000) * Int64(p.vxDragPermille)
                    p.vx1000 = Int(scaled / 1000)
                    let rounded = (p.vx1000 + (p.vx1000 < 0 ? -500 : 500)) / 1000
                    p.vx = max(-120, min(120, rounded))
                }

                if p.vy > 0 {
                    p.pastApex = true
                    if p.isLaserPrimary {
                        let ddx = p.ix - p.originX
                        let ddy = p.iy - p.originY
                        if ddy <= -8 {
                            let dist = Foundation.sqrt(Double(ddx * ddx + ddy * ddy))
                            var sx = Int(Foundation.floor(16.0 * Double(ddx) / max(1.0, dist) + 0.5))
                            var sy = Int(Foundation.floor(16.0 * Double(ddy) / max(1.0, dist) + 0.5))
                            if abs(sx) < 2 { sx = ddx < 0 ? -2 : 2 }
                            if abs(sy) < 2 { sy = -2 }
                            p.laserBeamStepX = sx
                            p.laserBeamStepY = sy
                            p.laserInBeamPhase = true
                        }
                    }
                }

                if p.isBoomerang {
                    if p.boomerangStage == -1 {
                        if p.pastApex { p.boomerangStage = 0 }
                    } else if p.boomerangStage == 0 {
                        p.vx += p.initFacingRight ? -1 : 1
                        p.boomerangStage = 1
                    } else {
                        p.vx += p.initFacingRight ? -2 : 2
                    }
                    p.vx = max(-120, min(120, p.vx))
                }
            }

            survivors.append(p)
        }

        projectiles = survivors + extraSpawns
    }

    private func bresenhamCollision(
        ownerId: Int,
        x0: Int, y0: Int,
        x1: Int, y1: Int,
        passTerrain: Bool,
        ignoreFighters: Bool,
        allowSelfHit: Bool
    ) -> (hit: Bool, x: Int, y: Int, hitFighterIdx: Int?) {
        let dx = x1 - x0
        let dy = y1 - y0
        var dx1 = 0, dy1 = 0, dx2 = 0, dy2 = 0
        if dx < 0 { dx1 = -1; dx2 = -1 } else if dx > 0 { dx1 = 1; dx2 = 1 }
        if dy < 0 { dy1 = -1; dy2 = -1 } else if dy > 0 { dy1 = 1; dy2 = 1 }

        var longest = abs(dx)
        var shortest = abs(dy)
        if longest <= shortest {
            longest = abs(dy)
            shortest = abs(dx)
            dx2 = 0
        } else {
            dy2 = 0
        }

        var numerator = longest >> 1
        var cx = x0
        var cy = y0

        for _ in 0...longest {
            if !ignoreFighters {
                for fi in fighters.indices {
                    let f = fighters[fi]
                    guard f.isAlive, f.ghostTurns <= 0 else { continue }
                    if !allowSelfHit && f.id == ownerId { continue }
                    let fx = Int(f.x.rounded())
                    let fy = Int(f.y.rounded())
                    if abs(cx - fx) <= 12 && cy >= (fy - 32) && cy <= fy {
                        return (true, cx, cy, fi)
                    }
                }
            }
            if !passTerrain && terrain.isSolid(x: cx, y: cy) {
                return (true, cx, cy, nil)
            }

            numerator += shortest
            if numerator >= longest {
                numerator -= longest
                cx += dx1
                cy += dy1
            } else {
                cx += dx2
                cy += dy2
            }
        }
        return (false, x1, y1, nil)
    }

    private func handleProjectileImpact(_ p: BattleProjectile, impactX: CGFloat, impactY: CGFloat, extraSpawns: inout [BattleProjectile]) {
        if p.style == .itemTeleport {
            if let oIdx = fighters.firstIndex(where: { $0.id == p.ownerId && $0.isAlive }) {
                let tx = max(24.0, min(CGFloat(mapDef.width - 24), impactX))
                let gy = terrain.groundY(nearX: Int(tx), startY: max(0, Int(impactY) - 20)) ?? Int(impactY)
                fighters[oIdx].x = tx
                fighters[oIdx].y = CGFloat(gy)
                explosions.append(BattleExplosionVFX(
                    x: tx, y: CGFloat(gy) - 18.0, radius: 34.0,
                    spriteName: "eff_teleport.png", frameCount: 4, duration: 0.42,
                    isFeatherBurst: false, isOrangeElectric: false
                ))
            }
            return
        }

        if p.itemId == 236 {
            vortexTurnsLeft = 3
            vortexCenterX = impactX
            explosions.append(BattleExplosionVFX(
                x: impactX, y: impactY - 18.0, radius: 42.0,
                spriteName: "eff_locxoay.png", frameCount: 3, duration: 0.55,
                isFeatherBurst: false, isOrangeElectric: false
            ))
            addFloatingText(x: impactX, y: impactY - 36.0, text: "Vòi rồng (3 lượt)!", color: Color.cyan, style: .status)
            return
        }
        if p.itemId == 248 {
            poisonZones.append((id: UUID(), ownerId: p.ownerId, team: p.team, x: impactX, y: impactY - 12.0, radius: 54.0, turnsLeft: 4))
            explosions.append(BattleExplosionVFX(
                x: impactX, y: impactY - 14.0, radius: 44.0,
                spriteName: "eff_khoidoc.png", frameCount: 5, duration: 0.55,
                isFeatherBurst: false, isOrangeElectric: false
            ))
            addFloatingText(x: impactX, y: impactY - 36.0, text: "Khí độc (4 lượt)!", color: Color.green, style: .status)
            return
        }
        if p.itemId == 250 {
            timeBombs.append((id: UUID(), ownerId: p.ownerId, team: p.team, x: impactX, y: impactY, damage: max(180, Int(Double(p.damage) * 1.65)), turnsLeft: 3))
            addFloatingText(x: impactX, y: impactY - 24.0, text: "Bom hẹn giờ (3 lượt)!", color: Color.orange)
            return
        }
        if let iid = p.itemId, [228, 235, 240, 241, 246].contains(iid) {
            let isBeamDrop = (iid == 235 || iid == 246)
            let count = isBeamDrop ? (iid == 246 ? 2 : 1) : 5
            let spacing: Int = isBeamDrop ? (iid == 246 ? 18 : 0) : 24
            for k in 0..<count {
                let sx = Int(impactX.rounded()) + (k - count / 2) * spacing
                let sy = max(4, Int(impactY.rounded()) - 260 - k * 22)
                let dropBulletType: Int = (iid == 228) ? 3 : (iid == 235 ? 49 : (iid == 240 ? 24 : (iid == 241 ? 25 : 48)))
                extraSpawns.append(BattleProjectile(
                    ownerId: p.ownerId, team: p.team, style: .itemBomb, bulletType: dropBulletType,
                    spriteName: isBeamDrop ? "bull_laser.png" : (iid == 240 ? "bull_meteor.png" : "bull_bomb.png"),
                    spriteFrames: isBeamDrop ? 8 : 2,
                    explosionName: isBeamDrop ? "eff_electric.png" : "eff_lua.png",
                    explosionFrames: 4, craterRadius: isBeamDrop ? 26 : 22,
                    damage: max(85, Int(Double(p.damage) * (isBeamDrop ? 1.35 : 0.55))),
                    windScale: 0, gravity: 40,
                    spinsInFlight: (iid != 235), isDarkOrangeChicken: false, isCaptainShield: false, isPow: false,
                    itemId: nil, ignoreFighters: false, passTerrain: false,
                    initFacingRight: true, isBoomerang: false,
                    isLaserBeam: (iid == 235), isLaserPrimary: false, isChickenPrimary: false, isAxePrimary: false,
                    originX: sx, originY: sy, launchAngleWorld: 270, launchForce: 20, force2Tick: 0,
                    ix: sx, iy: sy, prevX: sx, prevY: sy, vx: 0, vy: (iid == 235) ? 28 : 14,
                    x: CGFloat(sx), y: CGFloat(sy)
                ))
            }
            return
        }

        triggerExplosion(
            x: impactX, y: impactY,
            radius: p.craterRadius, baseDamage: p.damage,
            ownerId: p.ownerId, team: p.team,
            spriteName: p.explosionName, frameCount: p.explosionFrames,
            isFeather: (p.style == .chicken), isOrangeElec: p.isDarkOrangeChicken,
            isCaptainShockwave: p.isCaptainShield,
            pierceArmor: p.pierceArmor,
            includeSelf: !p.isCaptainShield, itemId: p.itemId,
            bulletType: p.bulletType, isPow: p.isPow,
            excludeFighterIds: p.isCaptainShield ? p.piercedFighterIds : []
        )
    }

    /// Chuẩn gốc $ipL.$MVg + $RWG(case 8): khiên Captain America bay xuyên nhiều mục tiêu trên cả lượt đi lẫn lượt vòng về,
    /// mỗi mục tiêu bị chém qua đều nhận sát thương trực tiếp + hiệu ứng nổ điện eff_electric.png (4 frame) + vòng xung kích Vibranium.
    private func checkCaptainShieldPassThrough(_ p: inout BattleProjectile, x0: Int, y0: Int, x1: Int, y1: Int) {
        let dx = x1 - x0
        let dy = y1 - y0
        var dx1 = 0, dy1 = 0, dx2 = 0, dy2 = 0
        if dx < 0 { dx1 = -1; dx2 = -1 } else if dx > 0 { dx1 = 1; dx2 = 1 }
        if dy < 0 { dy1 = -1; dy2 = -1 } else if dy > 0 { dy1 = 1; dy2 = 1 }

        var longest = abs(dx)
        var shortest = abs(dy)
        if longest <= shortest {
            longest = abs(dy)
            shortest = abs(dx)
            dx2 = 0
        } else {
            dy2 = 0
        }

        var numerator = longest >> 1
        var cx = x0
        var cy = y0

        let ownerIdx = fighters.firstIndex(where: { $0.id == p.ownerId })
        let ownerLuck = ownerIdx.map { fighters[$0].luckPct } ?? 10.0
        let ownerPierce = (ownerIdx.map { fighters[$0].piercePct } ?? 0) + (p.pierceArmor ? 100 : 0)
        let ownerLifesteal = ownerIdx.map { fighters[$0].lifestealPct + (fighters[$0].vampireTurns > 0 ? 40 : 0) } ?? 0
        var totalHealed = 0

        for _ in 0...longest {
            for i in fighters.indices {
                guard fighters[i].isAlive, fighters[i].ghostTurns <= 0 else { continue }
                let fid = fighters[i].id
                if fid == p.ownerId { continue }
                if p.piercedFighterIds.contains(fid) { continue }

                let fx = Int(fighters[i].x.rounded())
                let fy = Int(fighters[i].y.rounded())
                if abs(cx - fx) <= 13 && cy >= (fy - 36) && cy <= (fy + 4) {
                    p.piercedFighterIds.insert(fid)

                    let hitX = fighters[i].x
                    let hitY = fighters[i].y - 17.0
                    explosions.append(BattleExplosionVFX(
                        x: hitX, y: hitY, radius: CGFloat(max(22, p.craterRadius)),
                        spriteName: "eff_electric.png", frameCount: 4, duration: 0.42,
                        isFeatherBurst: false, isOrangeElectric: false, isCaptainShockwave: true
                    ))

                    let critChance = min(45.0, ownerLuck * 0.55)
                    let isCrit = Double.random(in: 0.0..<100.0) < critChance
                    let critMult = isCrit ? 1.45 : 1.0
                    let rawDefPct = fighters[i].defReductionPct
                    let effDefPct = max(0.0, rawDefPct * (1.0 - min(1.0, Double(ownerPierce) / 100.0)))
                    let isLucky = Double.random(in: 0.0..<100.0) < fighters[i].luckPct
                    let luckyMult = isLucky ? 0.50 : 1.0
                    let finalDmg = max(18, Int((Double(p.damage) * critMult * (1.0 - effDefPct / 100.0) * luckyMult).rounded()))

                    fighters[i].hp = max(0, fighters[i].hp - finalDmg)
                    fighters[i].hitFlashTimer = 0.24
                    fighters[i].hitShakeTimer = 0.22
                    fighters[i].damageTakenLastTurn += finalDmg
                    let defPowGain = max(6.0, Double(finalDmg) / Double(max(1, fighters[i].maxHP)) * 100.0)
                    fighters[i].powMeter = min(100.0, fighters[i].powMeter + defPowGain)
                    if let oi = ownerIdx, oi != i {
                        if !p.isPow {
                            let remainCap = max(0.0, 24.0 - turnPowGainedByAttacker)
                            let rawAtkGain = max(8.0, Double(finalDmg) / Double(max(1, fighters[i].maxHP)) * 45.0)
                            let atkGain = min(remainCap, rawAtkGain)
                            if atkGain > 0.0 {
                                turnPowGainedByAttacker += atkGain
                                fighters[oi].powMeter = min(100.0, fighters[oi].powMeter + atkGain)
                            }
                        }
                        if fighters[oi].isPlayer { playerDamageDealt += finalDmg }
                        if ownerLifesteal > 0 {
                            totalHealed += max(1, finalDmg * ownerLifesteal / 100)
                        }
                    }

                    addFloatingText(
                        x: hitX,
                        y: hitY - 26.0,
                        text: "-\(finalDmg)",
                        color: isCrit ? Color(red: 1.0, green: 0.92, blue: 0.22) : (isLucky ? Color(red: 0.48, green: 0.96, blue: 1.0) : Color(red: 0.42, green: 0.88, blue: 1.0)),
                        style: isCrit ? .crit : (isLucky ? .lucky : .pierce),
                        subTag: isCrit ? "XUYÊN CHÍ MẠNG!" : (isLucky ? "LUCKY" : "XUYÊN")
                    )

                    if fighters[i].hp <= 0 {
                        if mode == .training {
                            fighters[i].hp = fighters[i].maxHP
                            let sp = spawnPoint(index: fighters[i].isPlayer ? 0 : 1)
                            fighters[i].x = sp.0
                            fighters[i].y = sp.1
                            fighters[i].vy = 0.0
                            addFloatingText(x: sp.0, y: sp.1 - 40.0, text: "\(fighters[i].name) hồi đầy máu", color: Color.cyan)
                        } else {
                            fighters[i].isAlive = false
                            if fighters[i].team == 1 { playerKills += 1 }
                            else if fighters[i].isPlayer { playerDeaths += 1 }
                        }
                    }
                }
            }

            numerator += shortest
            if numerator >= longest {
                numerator -= longest
                cx += dx1
                cy += dy1
            } else {
                cx += dx2
                cy += dy2
            }
        }

        if totalHealed > 0, let oi = ownerIdx, fighters[oi].isAlive {
            let gain = min(totalHealed, fighters[oi].maxHP - fighters[oi].hp)
            if gain > 0 {
                fighters[oi].hp += gain
                addFloatingText(x: fighters[oi].x, y: fighters[oi].y - 54.0, text: "+\(gain) HP", color: Color.green)
            }
        }
        checkBattleVictoryOrDefeat()
    }

    private func triggerExplosion(
        x: CGFloat, y: CGFloat,
        radius: Int, baseDamage: Int,
        ownerId: Int, team: Int,
        spriteName: String, frameCount: Int,
        isFeather: Bool, isOrangeElec: Bool,
        isCaptainShockwave: Bool = false,
        pierceArmor: Bool = false,
        includeSelf: Bool, itemId: Int?,
        bulletType: Int = -1, isPow: Bool = false,
        excludeFighterIds: Set<Int> = []
    ) {
        if radius > 0 {
            terrain.carveCrater(centerX: Int(x.rounded()), centerY: Int(y.rounded()), radius: radius, bulletType: bulletType, isPow: isPow, itemId: itemId)
        }
        let isCustomHitImpact = spriteName.hasPrefix("eff_k98_hit") || spriteName.hasPrefix("eff_mg_hit")
        let extractedTier: Int = {
            if let last = spriteName.dropLast(4).last, let d = Int(String(last)), (1...4).contains(d) {
                return d
            }
            return 0
        }()
        let hitDur: Double = isCustomHitImpact ? (isPow ? 0.50 : 0.34) : (isPow ? 0.48 : 0.38)
        let hitScale: CGFloat = isCustomHitImpact ? (isPow ? 2.15 : 1.24) : (isPow ? 1.48 : 1.05)
        explosions.append(BattleExplosionVFX(
            x: x, y: y, radius: CGFloat(max(20, radius)),
            spriteName: spriteName, frameCount: frameCount, duration: hitDur,
            isFeatherBurst: isFeather, isOrangeElectric: isOrangeElec, isCaptainShockwave: isCaptainShockwave,
            visualScale: hitScale, isAdditive: isCustomHitImpact,
            isPowBurst: isPow, accentTier: extractedTier
        ))
        if isPow {
            screenShakeTimer = max(screenShakeTimer, 0.30)
            screenShakePower = max(screenShakePower, isCustomHitImpact ? 6.2 : 7.0)
            let h = UIImpactFeedbackGenerator(style: .heavy)
            h.impactOccurred()
        } else if radius >= 26 {
            screenShakeTimer = max(screenShakeTimer, 0.16)
            screenShakePower = max(screenShakePower, 3.2)
        }

        let ownerIdx = fighters.firstIndex(where: { $0.id == ownerId })
        let ownerLuck = ownerIdx.map { fighters[$0].luckPct } ?? 10.0
        let ownerPierce = (ownerIdx.map { fighters[$0].piercePct } ?? 0) + (pierceArmor ? 100 : 0)
        let ownerLifesteal = ownerIdx.map { fighters[$0].lifestealPct + (fighters[$0].vampireTurns > 0 ? 40 : 0) } ?? 0
        let dmgRadius = CGFloat(max(28, radius + 16))
        var totalHealed = 0

        for i in fighters.indices where fighters[i].isAlive {
            if !includeSelf && fighters[i].id == ownerId { continue }
            if excludeFighterIds.contains(fighters[i].id) { continue }
            if fighters[i].ghostTurns > 0 { continue }

            let cx = fighters[i].x
            let cy = fighters[i].y - 17.0
            let dist = CGFloat(Foundation.hypot(Double(cx - x), Double(cy - y)))
            guard dist <= dmgRadius else { continue }

            if itemId == 247 {
                fighters[i].frozenTurns = 2
                addFloatingText(x: cx, y: cy - 30.0, text: "Đóng băng!", color: Color.cyan, style: .status)
            }
            if itemId == 229 || itemId == 249 {
                fighters[i].webbedTurns = 2
                addFloatingText(x: cx, y: cy - 30.0, text: "Mắc tơ!", color: Color.white, style: .status)
            }
            if itemId == 243 || itemId == 248 {
                fighters[i].poisonTurns = 3
                addFloatingText(x: cx, y: cy - 30.0, text: "Trúng độc!", color: Color.green)
            }
            if itemId == 244 {
                fighters[i].blindTurns = 5
                addFloatingText(x: cx, y: cy - 30.0, text: "Bị mù (5 lượt)!", color: Color.gray)
            }
            if let iid = itemId, [229, 244, 247, 249].contains(iid) {
                continue
            }

            let falloff = max(0.32, 1.0 - Double(dist / dmgRadius) * 0.65)
            let critChance = min(45.0, ownerLuck * 0.55)
            let isCrit = Double.random(in: 0.0..<100.0) < critChance
            let critMult = isCrit ? 1.45 : 1.0
            let rawDefPct = fighters[i].defReductionPct
            let effDefPct = max(0.0, rawDefPct * (1.0 - min(1.0, Double(ownerPierce) / 100.0)))
            let isLucky = Double.random(in: 0.0..<100.0) < fighters[i].luckPct
            let luckyMult = isLucky ? 0.50 : 1.0
            let finalDmg = max(12, Int((Double(baseDamage) * falloff * critMult * (1.0 - effDefPct / 100.0) * luckyMult).rounded()))

            fighters[i].hp = max(0, fighters[i].hp - finalDmg)
            fighters[i].hitFlashTimer = 0.24
            fighters[i].hitShakeTimer = 0.22
            fighters[i].damageTakenLastTurn += finalDmg
            let defPowGain = max(6.0, Double(finalDmg) / Double(max(1, fighters[i].maxHP)) * 100.0)
            fighters[i].powMeter = min(100.0, fighters[i].powMeter + defPowGain)
            if let oi = ownerIdx, oi != i {
                if !isPow {
                    let remainCap = max(0.0, 24.0 - turnPowGainedByAttacker)
                    let rawAtkGain = max(8.0, Double(finalDmg) / Double(max(1, fighters[i].maxHP)) * 45.0)
                    let atkGain = min(remainCap, rawAtkGain)
                    if atkGain > 0.0 {
                        turnPowGainedByAttacker += atkGain
                        fighters[oi].powMeter = min(100.0, fighters[oi].powMeter + atkGain)
                    }
                }
                if fighters[oi].isPlayer { playerDamageDealt += finalDmg }
                if ownerLifesteal > 0 {
                    totalHealed += max(1, finalDmg * ownerLifesteal / 100)
                }
            }

            addFloatingText(
                x: cx,
                y: cy - 26.0,
                text: "-\(finalDmg)",
                color: isCrit ? Color(red: 1.0, green: 0.90, blue: 0.18) : (isLucky ? Color(red: 0.45, green: 0.96, blue: 1.0) : Color(red: 1.0, green: 0.28, blue: 0.22)),
                style: isCrit ? .crit : (isLucky ? .lucky : .damage),
                subTag: isCrit ? "CHÍ MẠNG!" : (isLucky ? "LUCKY" : nil)
            )

            if fighters[i].hp <= 0 {
                if mode == .training {
                    fighters[i].hp = fighters[i].maxHP
                    let sp = spawnPoint(index: fighters[i].isPlayer ? 0 : 1)
                    fighters[i].x = sp.0
                    fighters[i].y = sp.1
                    fighters[i].vy = 0.0
                    addFloatingText(x: sp.0, y: sp.1 - 40.0, text: "\(fighters[i].name) hồi đầy máu", color: Color.cyan)
                } else {
                    fighters[i].isAlive = false
                    if fighters[i].team == 1 { playerKills += 1 }
                    else if fighters[i].isPlayer { playerDeaths += 1 }
                }
            }
        }

        if totalHealed > 0, let oi = ownerIdx, fighters[oi].isAlive {
            let gain = min(totalHealed, fighters[oi].maxHP - fighters[oi].hp)
            if gain > 0 {
                fighters[oi].hp += gain
                addFloatingText(x: fighters[oi].x, y: fighters[oi].y - 54.0, text: "+\(gain) HP", color: Color.green)
            }
        }
        checkBattleVictoryOrDefeat()
    }

    // MARK: - Live Golden Trajectory Preview (100% Exact Mirror of $Cb::$Op / $Pp / $qp)

    func recomputeAimPreview(forceOverride: Int? = nil) {
        guard showAimGuide, isPlayerTurnInteractive,
              activeFighterIndex >= 0 && activeFighterIndex < fighters.count else {
            if !aimPaths.isEmpty { aimPaths = []; aimHitLabel = "" }
            return
        }
        let f = fighters[activeFighterIndex]
        let previewForce = max(1, min(Self.maxForceInt, forceOverride ?? Self.maxForceInt))
        let worldAng = f.worldAimAngleInt
        let isPow = (f.pendingItemId == nil) && f.powArmed && f.powMeter >= 100.0
        let itemId = f.pendingItemId ?? -1
        let fx = Int(f.x.rounded())
        let fy = Int(f.y.rounded())
        let subX = Int((f.x * 4.0).rounded())
        let subY = Int((f.y * 4.0).rounded())

        let hasTerrainPierceBuff = (f.pendingItemId == nil) && (f.terrainPierceShots > 0)
        let cacheKey = subX &* 4099 &+ subY &* 1031 &+ worldAng &* 131 &+ previewForce &* 31 &+ windX &* 17 &+ windY &* 7 &+ (isPow ? 99991 : 0) &+ (hasTerrainPierceBuff ? 49999 : 0) &+ itemId &* 7919 &+ force2TickValue &* 19 &+ (f.ballistics.bulletType &* 53)
        if cacheKey == lastAimCacheKey && !aimPaths.isEmpty {
            return
        }
        lastAimCacheKey = cacheKey
        let subDx = f.x - CGFloat(fx)
        let subDy = f.y - CGFloat(fy)
        let arrowAnchor = CGPoint(x: f.x, y: f.y - 12.0)

        var paths: [BattleAimPath] = []
        var bestHitLabel = ""

        if let iid = f.pendingItemId {
            let ispec = itemProjectileSpec(itemId: iid)
            for (idx, off) in ispec.spread.enumerated() {
                let ang = Army3FixedMath.fixAngle(worldAng + off)
                let sim = simulateSingleBallisticPath(
                    ownerId: f.id, footX: fx, footY: fy, worldAngle: ang, force: previewForce,
                    windScale: ispec.windScale, gravity: ispec.gravity,
                    ignoreFighters: ispec.ignoreFighters, passTerrain: ispec.passTerrain,
                    isBoomerang: false, marginX: 100
                )
                paths.append(BattleAimPath(id: idx, points: sim.points, hitPoint: sim.hitPoint, hitFighterName: sim.hitName, isSecondary: false))
                if let hn = sim.hitName { bestHitLabel = "TRÚNG: \(hn)" }
            }
        } else {
            let b = f.ballistics
            if b.isLaser {
                let sim = simulateLaserNormalPath(ownerId: f.id, footX: fx, footY: fy, worldAngle: worldAng, force: previewForce + 5, passTerrain: hasTerrainPierceBuff)
                paths.append(BattleAimPath(id: 0, points: sim.points, hitPoint: sim.hitPoint, hitFighterName: sim.hitName, isSecondary: false))
                if let hn = sim.hitName { bestHitLabel = "TRÚNG: \(hn)" }
            } else {
                let ws = isPow ? b.powWindScale : b.windScale
                let gv = isPow ? b.powGravity : b.gravity
                let spreads = (isPow && b.bulletType == 2) ? [-9, -6, -3, 0, 3, 6, 9] : b.spreadAngles
                let marginX = (b.bulletType == 19) ? 500 : 100

                for (idx, off) in spreads.enumerated() {
                    let ang = Army3FixedMath.fixAngle(worldAng + off)
                    let sim = simulateSingleBallisticPath(
                        ownerId: f.id, footX: fx, footY: fy, worldAngle: ang, force: previewForce,
                        windScale: ws, gravity: gv,
                        ignoreFighters: false, passTerrain: hasTerrainPierceBuff,
                        isBoomerang: b.isBoomerang, marginX: marginX,
                        pierceFighters: b.isCaptainShield,
                        vxDragPermille: b.vxDragPermille
                    )
                    paths.append(BattleAimPath(id: idx, points: sim.points, hitPoint: sim.hitPoint, hitFighterName: sim.hitName, isSecondary: false))
                    if let hn = sim.hitName { bestHitLabel = "TRÚNG: \(hn)" }
                }

                if b.bulletType == 19, force2TickValue > 0, let mainPts = paths.first?.points, mainPts.count > force2TickValue {
                    let dropPt = mainPts[max(0, force2TickValue - 1)]
                    let eggSim = simulateFromState(
                        ownerId: f.id, startX: Int(dropPt.x), startY: Int(dropPt.y) + 8,
                        vx0: 0, vy0: 0, windScale: 10, gravity: 30,
                        ignoreFighters: false, passTerrain: false, isBoomerang: false, marginX: 100
                    )
                    paths.append(BattleAimPath(id: 100, points: eggSim.points, hitPoint: eggSim.hitPoint, hitFighterName: eggSim.hitName, isSecondary: true))
                    if let hn = eggSim.hitName { bestHitLabel = "TRÚNG: \(hn)" }
                }

                if b.bulletType == 17, force2TickValue > 0, let mainPts = paths.first?.points, mainPts.count > force2TickValue + 1 {
                    let splitPt = mainPts[force2TickValue]
                    let sx0 = Int(splitPt.x), sy0 = Int(splitPt.y)
                    let baseAng: Int
                    if worldAng < 90 {
                        baseAng = 180 - (worldAng + Army3FixedMath.atan2Fixed(dx: fx - sx0, dy: fy - sy0))
                    } else {
                        baseAng = 180 - (180 - ((180 - worldAng) + Army3FixedMath.atan2Fixed(dx: sx0 - fx, dy: fy - sy0)))
                    }
                    for (k, off) in [-15, 0, 15].enumerated() {
                        let a = Army3FixedMath.fixAngle(baseAng + off)
                        let sX = sx0 + ((20 * Army3FixedMath.cosFixed(a)) >> 10)
                        let sY = sy0 - 12 - ((20 * Army3FixedMath.sinFixed(a)) >> 10)
                        let vx = (previewForce * Army3FixedMath.cosFixed(a)) >> 11
                        let vy = -((previewForce * Army3FixedMath.sinFixed(a)) >> 11)
                        let sub = simulateFromState(
                            ownerId: f.id, startX: sX, startY: sY, vx0: vx, vy0: vy,
                            windScale: 30, gravity: 100, ignoreFighters: false, passTerrain: false, isBoomerang: false, marginX: 100
                        )
                        paths.append(BattleAimPath(id: 200 + k, points: sub.points, hitPoint: sub.hitPoint, hitFighterName: sub.hitName, isSecondary: true))
                        if let hn = sub.hitName { bestHitLabel = "TRÚNG: \(hn)" }
                    }
                }
            }
        }

        let alignedPaths: [BattleAimPath] = paths.map { path in
            var shifted: [CGPoint] = []
            shifted.reserveCapacity(path.points.count + 1)
            if !path.isSecondary {
                shifted.append(arrowAnchor)
            }
            for pt in path.points {
                shifted.append(CGPoint(x: pt.x + subDx, y: pt.y + subDy))
            }
            let shiftedHit = path.hitPoint.map { CGPoint(x: $0.x + subDx, y: $0.y + subDy) }
            return BattleAimPath(id: path.id, points: shifted, hitPoint: shiftedHit, hitFighterName: path.hitFighterName, isSecondary: path.isSecondary)
        }
        self.aimPaths = alignedPaths
        self.aimHitLabel = bestHitLabel
    }

    private func simulateSingleBallisticPath(
        ownerId: Int, footX: Int, footY: Int, worldAngle: Int, force: Int,
        windScale: Int, gravity: Int, ignoreFighters: Bool, passTerrain: Bool,
        isBoomerang: Bool, marginX: Int, pierceFighters: Bool = false,
        vxDragPermille: Int = 0
    ) -> (points: [CGPoint], hitPoint: CGPoint?, hitName: String?) {
        let muzzle = Army3FixedMath.muzzlePoint(footX: footX, footY: footY, worldAngle: worldAngle)
        let vx = (force * Army3FixedMath.cosFixed(worldAngle)) >> 10
        let vy = -((force * Army3FixedMath.sinFixed(worldAngle)) >> 10)
        return simulateFromState(
            ownerId: ownerId, startX: muzzle.x, startY: muzzle.y, vx0: vx, vy0: vy,
            windScale: windScale, gravity: gravity, ignoreFighters: ignoreFighters,
            passTerrain: passTerrain, isBoomerang: isBoomerang, marginX: marginX,
            pierceFighters: pierceFighters, vxDragPermille: vxDragPermille
        )
    }

    private func simulateFromState(
        ownerId: Int, startX: Int, startY: Int, vx0: Int, vy0: Int,
        windScale: Int, gravity: Int, ignoreFighters: Bool, passTerrain: Bool,
        isBoomerang: Bool, marginX: Int, pierceFighters: Bool = false,
        vxDragPermille: Int = 0
    ) -> (points: [CGPoint], hitPoint: CGPoint?, hitName: String?) {
        var pts: [CGPoint] = []
        pts.reserveCapacity(120)
        var x = startX
        var y = startY
        var vx = vx0
        var vy = vy0
        var vx1000 = vx0 * 1000
        let initRight = vx > 0
        var stage = -1
        var pastApex = false
        let ax = (windX * windScale) / 100
        let ay = (windY * windScale) / 100
        var accX = 0, accY = 0, accG = 0
        var piercedNames: [String] = []
        var lastPiercedPt: CGPoint? = nil

        for step in 1...200 {
            pts.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
            if x < -marginX || x > mapDef.width + marginX || y > mapDef.height + 100 || y < -2 * mapDef.height {
                let joined = piercedNames.isEmpty ? nil : piercedNames.joined(separator: ", ")
                return (pts, lastPiercedPt, joined)
            }
            let nx = x + vx
            let ny = y + vy
            if pierceFighters && !ignoreFighters {
                let fHit = bresenhamCollision(
                    ownerId: ownerId, x0: x, y0: y, x1: nx, y1: ny,
                    passTerrain: true, ignoreFighters: false, allowSelfHit: false
                )
                if let fIdx = fHit.hitFighterIdx {
                    let nm = fighters[fIdx].name
                    if !piercedNames.contains(nm) {
                        piercedNames.append(nm)
                    }
                    lastPiercedPt = CGPoint(x: CGFloat(fHit.x), y: CGFloat(fHit.y))
                }
            }
            let hit = bresenhamCollision(
                ownerId: ownerId, x0: x, y0: y, x1: nx, y1: ny,
                passTerrain: passTerrain, ignoreFighters: ignoreFighters || pierceFighters, allowSelfHit: (step > 4)
            )
            if hit.hit {
                let hp = CGPoint(x: CGFloat(hit.x), y: CGFloat(hit.y))
                pts.append(hp)
                let hName = pierceFighters
                    ? (piercedNames.isEmpty ? nil : piercedNames.joined(separator: ", "))
                    : hit.hitFighterIdx.map { fighters[$0].name }
                return (pts, hp, hName)
            }
            x = nx; y = ny
            let oldVx = vx
            accX += abs(ax); accY += abs(ay); accG += gravity
            if accX >= 100 {
                if ax > 0 { vx += accX / 100 } else { vx -= accX / 100 }
                accX %= 100
            }
            if accY >= 100 {
                if ay > 0 { vy += accY / 100 } else { vy -= accY / 100 }
                accY %= 100
            }
            if accG >= 100 {
                vy += accG / 100
                accG %= 100
            }
            vx = max(-120, min(120, vx))
            vy = max(-120, min(120, vy))
            if vxDragPermille > 0 {
                let scaled = Int64(vx1000 + (vx - oldVx) * 1000) * Int64(vxDragPermille)
                vx1000 = Int(scaled / 1000)
                let rounded = (vx1000 + (vx1000 < 0 ? -500 : 500)) / 1000
                vx = max(-120, min(120, rounded))
            }
            if vy > 0 { pastApex = true }
            if isBoomerang {
                if stage == -1 { if pastApex { stage = 0 } }
                else if stage == 0 { vx += initRight ? -1 : 1; stage = 1 }
                else { vx += initRight ? -2 : 2 }
                vx = max(-120, min(120, vx))
            }
        }
        return (pts, nil, nil)
    }

    private func simulateLaserNormalPath(ownerId: Int, footX: Int, footY: Int, worldAngle: Int, force: Int, passTerrain: Bool = false) -> (points: [CGPoint], hitPoint: CGPoint?, hitName: String?) {
        let muzzle = Army3FixedMath.muzzlePoint(footX: footX, footY: footY, worldAngle: worldAngle)
        var x = muzzle.x, y = muzzle.y
        var vx = (force * Army3FixedMath.cosFixed(worldAngle)) >> 10
        var vy = -((force * Army3FixedMath.sinFixed(worldAngle)) >> 10)
        let ax = (windX * 40) / 100, ay = (windY * 40) / 100
        var accX = 0, accY = 0, accG = 0
        var pts: [CGPoint] = []
        var reachedApex = false

        for step in 1...200 {
            pts.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
            if x < -100 || x > mapDef.width + 100 || y > mapDef.height + 100 || y < -2 * mapDef.height {
                return (pts, nil, nil)
            }
            let hit = bresenhamCollision(ownerId: ownerId, x0: x, y0: y, x1: x + vx, y1: y + vy, passTerrain: passTerrain, ignoreFighters: false, allowSelfHit: (step > 4))
            if hit.hit {
                let hp = CGPoint(x: CGFloat(hit.x), y: CGFloat(hit.y))
                pts.append(hp)
                return (pts, hp, hit.hitFighterIdx.map { fighters[$0].name })
            }
            x += vx; y += vy
            accX += abs(ax); accY += abs(ay); accG += 70
            if accX >= 100 { vx += (ax > 0 ? accX / 100 : -(accX / 100)); accX %= 100 }
            if accY >= 100 { vy += (ay > 0 ? accY / 100 : -(accY / 100)); accY %= 100 }
            if accG >= 100 { vy += accG / 100; accG %= 100 }
            vx = max(-120, min(120, vx)); vy = max(-120, min(120, vy))
            if vy > 0 { reachedApex = true; break }
        }
        guard reachedApex else { return (pts, nil, nil) }
        let ddx = x - muzzle.x, ddy = y - muzzle.y
        if ddy > -8 {
            return simulateSingleBallisticPath(ownerId: ownerId, footX: footX, footY: footY, worldAngle: worldAngle, force: force, windScale: 40, gravity: 70, ignoreFighters: false, passTerrain: passTerrain, isBoomerang: false, marginX: 100)
        }
        pts.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
        let dist = Foundation.sqrt(Double(ddx * ddx + ddy * ddy))
        var sx = Int(Foundation.floor(16.0 * Double(ddx) / max(1.0, dist) + 0.5))
        var sy = Int(Foundation.floor(16.0 * Double(ddy) / max(1.0, dist) + 0.5))
        if abs(sx) < 2 { sx = ddx < 0 ? -2 : 2 }
        if abs(sy) < 2 { sy = -2 }
        for _ in 0..<400 {
            let nx = x + sx, ny = y - sy
            let hit = bresenhamCollision(ownerId: ownerId, x0: x, y0: y, x1: nx, y1: ny, passTerrain: passTerrain, ignoreFighters: false, allowSelfHit: true)
            if hit.hit {
                let hp = CGPoint(x: CGFloat(hit.x), y: CGFloat(hit.y))
                pts.append(hp)
                return (pts, hp, hit.hitFighterIdx.map { fighters[$0].name })
            }
            x = nx; y = ny
            pts.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
            if x < -100 || x > mapDef.width + 100 || y > mapDef.height + 100 { break }
        }
        return (pts, nil, nil)
    }

    /// Chuẩn 100% gốc GameLogic.dll ($bvx): tia thẳng 45 px/tick (Ultron / Mark 50)
    private func simulateLaserPowPath(ownerId: Int, footX: Int, footY: Int, worldAngle: Int, force: Int) -> (points: [CGPoint], hitPoint: CGPoint?, hitName: String?) {
        let rad = Double(worldAngle) * Double.pi / 180.0
        let dx = 45.0 * Foundation.cos(rad)
        let dy = -45.0 * Foundation.sin(rad)
        let muzzle = Army3FixedMath.muzzlePoint(footX: footX, footY: footY, worldAngle: worldAngle, isLaserPow: true)
        let startX = muzzle.x, startY = muzzle.y
        var x = startX, y = startY
        var pts: [CGPoint] = []
        for step in 1...200 {
            pts.append(CGPoint(x: CGFloat(x), y: CGFloat(y)))
            if x < -100 || x > mapDef.width + 100 || y > mapDef.height + 100 || y < -100 { break }
            let nx = Int(Foundation.floor(Double(startX) + dx * Double(step) + 0.5))
            let ny = Int(Foundation.floor(Double(startY) + dy * Double(step) + 0.5))
            let hit = bresenhamCollision(ownerId: ownerId, x0: x, y0: y, x1: nx, y1: ny, passTerrain: false, ignoreFighters: false, allowSelfHit: false)
            if hit.hit {
                let hp = CGPoint(x: CGFloat(hit.x), y: CGFloat(hit.y))
                pts.append(hp)
                return (pts, hp, hit.hitFighterIdx.map { fighters[$0].name })
            }
            x = nx; y = ny
        }
        return (pts, nil, nil)
    }

    // MARK: - Bot AI

    private func updateAI(dt: Double) {
        guard battleResult == nil,
              !awaitingTurnAdvance,
              projectiles.isEmpty,
              queuedShots.isEmpty,
              activeFighterIndex >= 0 && activeFighterIndex < fighters.count else { return }

        let bot = fighters[activeFighterIndex]
        guard !bot.isPlayer && bot.isAlive && !aiHasFiredThisTurn else { return }

        if mode == .training && trainingBotPassive {
            aiHasFiredThisTurn = true
            completeCurrentFighterAction(explicitReloadCost: bot.reloadTime, delay: 0.22)
            return
        }

        // Đóng băng / Tơ nhện chỉ khóa di chuyển, không làm mất lượt bắn chuẩn gốc

        aiThinkTimer -= dt
        guard aiThinkTimer <= 0.0 else { return }
        aiHasFiredThisTurn = true

        let enemies = fighters.filter { $0.isAlive && $0.team != bot.team }
        guard let target = enemies.min(by: { Foundation.hypot(Double($0.x - bot.x), Double($0.y - bot.y)) < Foundation.hypot(Double($1.x - bot.x), Double($1.y - bot.y)) }) else {
            completeCurrentFighterAction(reloadFactor: 1.0)
            return
        }

        let faceRight = target.x >= bot.x
        fighters[activeFighterIndex].facingRight = faceRight
        let bx = Int(bot.x.rounded()), by = Int(bot.y.rounded())
        let tx = target.x, ty = target.y - 16.0

        var bestAngle = 55
        var bestForce = 18
        var bestDist: CGFloat = 99999.0

        for candAngle in stride(from: 25, through: 82, by: 5) {
            let wAng = Army3FixedMath.worldAngle(localAngle: candAngle, facingRight: faceRight)
            for candForce in stride(from: 8, through: 30, by: 2) {
                let sim = simulateSingleBallisticPath(
                    ownerId: bot.id, footX: bx, footY: by, worldAngle: wAng, force: candForce,
                    windScale: bot.ballistics.windScale, gravity: bot.ballistics.gravity,
                    ignoreFighters: false, passTerrain: false, isBoomerang: false, marginX: 100
                )
                if let hp = sim.hitPoint {
                    let d = CGFloat(Foundation.hypot(Double(hp.x - tx), Double(hp.y - ty)))
                    if d < bestDist {
                        bestDist = d
                        bestAngle = candAngle
                        bestForce = candForce
                    }
                }
            }
        }

        let blindExtraA = bot.blindTurns > 0 ? 12 : 0
        let blindExtraF = bot.blindTurns > 0 ? 5 : 0
        let totA = difficulty.aiAngleJitter + blindExtraA
        let totF = difficulty.aiForceJitter + blindExtraF
        let aJit = totA > 0 ? Int.random(in: -totA...totA) : 0
        let fJit = totF > 0 ? Int.random(in: -totF...totF) : 0
        let finalAngle = max(bot.ballistics.minAngleDeg, min(bot.ballistics.maxAngleDeg, bestAngle + aJit))
        let finalForce = max(4, min(Self.maxForceInt, bestForce + fJit))

        fighters[activeFighterIndex].aimAngleDeg = CGFloat(finalAngle)
        if fighters[activeFighterIndex].powMeter >= 100.0 && Int.random(in: 0...100) < 50 {
            fighters[activeFighterIndex].powArmed = true
            spawnOverheadIcon(for: activeFighterIndex, battleSpriteName: "hud_skill2.png", isPow: true)
        }
        fireActiveFighter(force: finalForce, force2Tick: 14)
    }

    // MARK: - Turn Order (CTB Reload Clock) & Authentic 2D Wind (M[1314] + M[1297])

    private func setWind(wx: Int, wy: Int) {
        self.windX = wx
        self.windY = wy
        self.windAngleDeg = (wx == 0 && wy == 0) ? 0 : Army3FixedMath.fixAngle(Army3FixedMath.atan2Fixed(dx: wx, dy: -wy))
        self.windPower = Army3FixedMath.isqrt(wx * wx + wy * wy)
        if wx == 0 && wy == 0 {
            self.windDotOffsetX = 0.0
            self.windDotOffsetY = 0.0
        } else {
            self.windDotOffsetX = CGFloat((12 * Army3FixedMath.cosFixed(self.windAngleDeg)) >> 10)
            self.windDotOffsetY = CGFloat(-((12 * Army3FixedMath.sinFixed(self.windAngleDeg)) >> 10))
        }
    }

    private func completeCurrentFighterAction(reloadFactor: Double = 1.0, explicitReloadCost: Int? = nil, delay: Double = 0.36) {
        let idx = activeFighterIndex
        if idx >= 0 && idx < fighters.count {
            if let explicit = explicitReloadCost {
                pendingTurnReloadCost = max(60, explicit)
            } else {
                pendingTurnReloadCost = max(60, Int((Double(fighters[idx].reloadTime) * reloadFactor).rounded()))
            }
        }
        awaitingTurnAdvance = true
        turnAdvanceDelay = delay
    }

    private func updateTurnAdvance(dt: Double) {
        guard awaitingTurnAdvance else { return }
        guard projectiles.isEmpty && queuedShots.isEmpty else { return }

        turnAdvanceDelay -= dt
        guard turnAdvanceDelay <= 0.0 else { return }
        awaitingTurnAdvance = false

        if checkBattleVictoryOrDefeat() { return }
        let idx = activeFighterIndex
        if idx >= 0 && idx < fighters.count {
            let addReload: Int
            if let pending = pendingTurnReloadCost {
                addReload = max(60, pending)
            } else {
                addReload = max(60, fighters[idx].reloadTime)
            }
            pendingTurnReloadCost = nil
            fighters[idx].reloadClock += addReload
            if !turnUsedPow && turnPowGainedByAttacker <= 0.1 {
                fighters[idx].powMeter = min(100.0, fighters[idx].powMeter + 5.0)
            }
        }
        beginNextTurn(isFirstTurn: false)
    }

    private func beginNextTurn(isFirstTurn: Bool) {
        if checkBattleVictoryOrDefeat() { return }
        let aliveIndices = fighters.indices.filter { fighters[$0].isAlive }
        guard !aliveIndices.isEmpty else { return }

        let minClock = aliveIndices.map { fighters[$0].reloadClock }.min() ?? 0
        for i in aliveIndices {
            fighters[i].reloadClock = max(0, fighters[i].reloadClock - minClock)
        }
        let nextIdx = aliveIndices.min(by: {
            if fighters[$0].reloadClock != fighters[$1].reloadClock {
                return fighters[$0].reloadClock < fighters[$1].reloadClock
            }
            return $0 < $1
        }) ?? aliveIndices[0]

        for idx in fighters.indices where fighters[idx].weaponSwapPhase != 0 {
            if fighters[idx].pendingSwapGunId != nil {
                commitPendingWeaponSwap(forFighterIndex: idx)
            }
            fighters[idx].weaponSwapPhase = 0
            fighters[idx].weaponSwapTimer = 0.0
        }
        activeFighterIndex = nextIdx
        if !isFirstTurn { turnNumber += 1 }
        turnCountdownAccum = Self.turnTimeMax
        turnTimeLeft = Int(Self.turnTimeMax)

        if windFreezeTurns > 0 {
            windFreezeTurns -= 1
            setWind(wx: 0, wy: 0)
        } else {
            let mag = (Int.random(in: 0..<10) == 0) ? Int.random(in: 0...10) : Int.random(in: 12...94)
            let ang = Int.random(in: 0..<360)
            let wx = (mag * Army3FixedMath.cosFixed(ang)) >> 10
            let wy = -((mag * Army3FixedMath.sinFixed(ang)) >> 10)
            setWind(wx: wx, wy: wy)
        }

        if fighters[nextIdx].regenPct > 0 && fighters[nextIdx].damageTakenLastTurn > 0 {
            let heal = min(fighters[nextIdx].maxHP - fighters[nextIdx].hp, fighters[nextIdx].damageTakenLastTurn * fighters[nextIdx].regenPct / 100)
            if heal > 0 {
                fighters[nextIdx].hp += heal
                addFloatingText(x: fighters[nextIdx].x, y: fighters[nextIdx].y - 54.0, text: "+\(heal) HP", color: Color.green)
            }
        }
        fighters[nextIdx].damageTakenLastTurn = 0

        if fighters[nextIdx].poisonTurns > 0 {
            fighters[nextIdx].poisonTurns -= 1
            let pDmg = max(35, fighters[nextIdx].maxHP / 14)
            fighters[nextIdx].hp = max(0, fighters[nextIdx].hp - pDmg)
            fighters[nextIdx].hitFlashTimer = 0.20
            addFloatingText(x: fighters[nextIdx].x, y: fighters[nextIdx].y - 46.0, text: "-\(pDmg)", color: Color(red: 0.50, green: 1.0, blue: 0.36), style: .damage, subTag: "ĐỘC")
            if fighters[nextIdx].hp <= 0 {
                if mode == .training {
                    fighters[nextIdx].hp = fighters[nextIdx].maxHP
                } else {
                    fighters[nextIdx].isAlive = false
                    if fighters[nextIdx].team == 1 { playerKills += 1 }
                    else if fighters[nextIdx].isPlayer { playerDeaths += 1 }
                    if checkBattleVictoryOrDefeat() { return }
                    beginNextTurn(isFirstTurn: false)
                    return
                }
            }
        }

        if !poisonZones.isEmpty {
            var nextZones: [(id: UUID, ownerId: Int, team: Int, x: CGFloat, y: CGFloat, radius: CGFloat, turnsLeft: Int)] = []
            for var pz in poisonZones {
                let d = CGFloat(Foundation.hypot(Double(fighters[nextIdx].x - pz.x), Double((fighters[nextIdx].y - 16.0) - pz.y)))
                if d <= pz.radius && fighters[nextIdx].isAlive && fighters[nextIdx].ghostTurns <= 0 {
                    let gasDmg = max(40, fighters[nextIdx].maxHP / 15)
                    fighters[nextIdx].hp = max(0, fighters[nextIdx].hp - gasDmg)
                    fighters[nextIdx].hitFlashTimer = 0.20
                    addFloatingText(x: fighters[nextIdx].x, y: fighters[nextIdx].y - 46.0, text: "-\(gasDmg)", color: Color(red: 0.45, green: 1.0, blue: 0.36), style: .damage, subTag: "KHÍ ĐỘC")
                    if fighters[nextIdx].hp <= 0 {
                        if mode == .training {
                            fighters[nextIdx].hp = fighters[nextIdx].maxHP
                        } else {
                            fighters[nextIdx].isAlive = false
                            if fighters[nextIdx].team == 1 { playerKills += 1 }
                            else if fighters[nextIdx].isPlayer { playerDeaths += 1 }
                            if checkBattleVictoryOrDefeat() { return }
                            beginNextTurn(isFirstTurn: false)
                            return
                        }
                    }
                }
                pz.turnsLeft -= 1
                if pz.turnsLeft > 0 { nextZones.append(pz) }
            }
            poisonZones = nextZones
        }

        if fighters[nextIdx].invisibleTurns > 0 { fighters[nextIdx].invisibleTurns -= 1 }
        if fighters[nextIdx].ghostTurns > 0 { fighters[nextIdx].ghostTurns -= 1 }
        if fighters[nextIdx].vampireTurns > 0 { fighters[nextIdx].vampireTurns -= 1 }
        if fighters[nextIdx].blindTurns > 0 { fighters[nextIdx].blindTurns -= 1 }
        if fighters[nextIdx].deflectTurns > 0 { fighters[nextIdx].deflectTurns -= 1 }
        if fighters[nextIdx].frozenTurns > 0 { fighters[nextIdx].frozenTurns -= 1 }
        if fighters[nextIdx].webbedTurns > 0 { fighters[nextIdx].webbedTurns -= 1 }
        if fighters[nextIdx].defuseBoostTurns > 0 { fighters[nextIdx].defuseBoostTurns -= 1 }
        if vortexTurnsLeft > 0 { vortexTurnsLeft -= 1 }

        if !timeBombs.isEmpty {
            var remainingBombs: [(id: UUID, ownerId: Int, team: Int, x: CGFloat, y: CGFloat, damage: Int, turnsLeft: Int)] = []
            var detonating: [(id: UUID, ownerId: Int, team: Int, x: CGFloat, y: CGFloat, damage: Int, turnsLeft: Int)] = []
            for var tb in timeBombs {
                tb.turnsLeft -= 1
                if tb.turnsLeft <= 0 { detonating.append(tb) } else { remainingBombs.append(tb) }
            }
            timeBombs = remainingBombs
            for tb in detonating {
                triggerExplosion(
                    x: tb.x, y: tb.y, radius: 40, baseDamage: tb.damage,
                    ownerId: tb.ownerId, team: tb.team,
                    spriteName: "eff_nuke.png", frameCount: 4,
                    isFeather: false, isOrangeElec: false, isCaptainShockwave: false,
                    includeSelf: true, itemId: 250
                )
            }
        }

        fighters[nextIdx].moveLeftPx = fighters[nextIdx].maxMovePx
        fighters[nextIdx].animState = .idle
        isChargingShot = false
        isAwaitingForce2 = false
        isChargingForce2 = false
        lockedForce1Int = 0
        chargeForce2Power = 0.0
        currentForce2Int = 0
        suppressChargeUntilRelease = false
        currentForceInt = 0
        chargePower = 0.0
        moveInputDir = 0
        angleInputDir = 0
        usedItemThisTurn = false
        turnItemReloadPenalty = 0
        pendingTurnReloadCost = nil
        turnPowGainedByAttacker = 0.0
        turnUsedPow = false
        powLockedThisTurn = false
        aiHasFiredThisTurn = false
        aiThinkTimer = 0.75
        lastAimCacheKey = 0

        let cur = fighters[nextIdx]

        if cur.isPlayer {
            turnBannerText = "Đến lượt bạn"
            showTurnFlagBanner = true
            turnFlagTimer = 1.8
            recomputeAimPreview()
        } else {
            turnBannerText = "Lượt \(cur.name)"
            showTurnFlagBanner = false
            aimPaths = []
            aimHitLabel = ""
        }
    }

    @discardableResult
    private func checkBattleVictoryOrDefeat() -> Bool {
        if mode == .training { return false }
        guard battleResult == nil else { return true }
        let team0Alive = fighters.contains(where: { $0.team == 0 && $0.isAlive })
        let team1Alive = fighters.contains(where: { $0.team == 1 && $0.isAlive })
        guard !team0Alive || !team1Alive else { return false }

        let victory = team0Alive && !team1Alive
        let mult = difficulty.statMultiplier
        let xuGain = victory ? Int(Double(12_000) * mult) : 2_000
        let ngocGain = victory ? (difficulty == .hard ? 15 : 8) : 0
        let expGain = victory ? Int(Double(450) * mult) : 100

        let (didLevelUp, nextLevel, finalExpGain): (Bool, Int, Int) = {
            if let inv = inventoryRef {
                let res = inv.recordBattleOutcome(
                    isTraining: false,
                    victory: victory,
                    kills: playerKills,
                    deaths: playerDeaths,
                    rewardXu: xuGain,
                    rewardNgoc: ngocGain,
                    rewardExp: expGain
                )
                return (res.leveledUp, res.newLevel, res.finalExp)
            }
            return (false, 1, expGain)
        }()

        battleResult = BattleResultSummary(
            victory: victory,
            isTraining: false,
            mapName: mapDef.name,
            turnsPlayed: turnNumber,
            kills: playerKills,
            deaths: playerDeaths,
            damageDealt: playerDamageDealt,
            rewardXu: xuGain,
            rewardNgoc: ngocGain,
            rewardExp: finalExpGain,
            leveledUp: didLevelUp,
            newLevel: nextLevel
        )
        return true
    }

    private func updateCamera(dt: Double) {
        if !isFreeCameraMode && !isUserPanningCamera {
            if !projectiles.isEmpty {
                cameraReturnDelay = 0.0
                let snapLerp = min(1.0, CGFloat(dt) * 9.0)
                cameraPanOffsetX *= max(0.0, 1.0 - snapLerp)
                cameraPanOffsetY *= max(0.0, 1.0 - snapLerp)
            } else if cameraReturnDelay > 0.0 {
                cameraReturnDelay = max(0.0, cameraReturnDelay - dt)
            } else if abs(cameraPanOffsetX) > 0.25 || abs(cameraPanOffsetY) > 0.25 {
                let retLerp = min(1.0, CGFloat(dt) * 5.2)
                cameraPanOffsetX += (0.0 - cameraPanOffsetX) * retLerp
                cameraPanOffsetY += (0.0 - cameraPanOffsetY) * retLerp
            } else {
                cameraPanOffsetX = 0.0
                cameraPanOffsetY = 0.0
            }
        }

        let baseTargetX: CGFloat
        let baseTargetY: CGFloat
        if let p = projectiles.first, !isFreeCameraMode {
            baseTargetX = p.x
            baseTargetY = p.y
        } else if let cur = activeFighter {
            baseTargetX = cur.x
            baseTargetY = cur.y - 26.0
        } else {
            baseTargetX = CGFloat(mapDef.width) * 0.5
            baseTargetY = CGFloat(mapDef.height) * 0.5
        }

        let targetX = baseTargetX + cameraPanOffsetX
        let targetY = baseTargetY + cameraPanOffsetY
        let lerp = isUserPanningCamera ? 0.55 : min(1.0, CGFloat(dt) * 7.5)
        cameraX += (targetX - cameraX) * lerp
        cameraY += (targetY - cameraY) * lerp
    }

    private func updateVisualEffects(dt: Double) {
        if screenShakeTimer > 0.0 {
            screenShakeTimer = max(0.0, screenShakeTimer - dt)
            if screenShakeTimer <= 0.0 { screenShakePower = 0.0 }
        }
        for i in explosions.indices { explosions[i].age += dt }
        explosions.removeAll(where: { $0.age >= $0.duration })

        for i in overheadIcons.indices { overheadIcons[i].age += dt }
        overheadIcons.removeAll(where: { $0.age >= $0.duration })

        for i in smokePuffs.indices { smokePuffs[i].age += dt }
        smokePuffs.removeAll(where: { $0.age >= $0.totalDuration })

        for i in fighters.indices {
            if fighters[i].hitFlashTimer > 0.0 {
                fighters[i].hitFlashTimer = max(0.0, fighters[i].hitFlashTimer - dt)
            }
            if fighters[i].hitShakeTimer > 0.0 {
                fighters[i].hitShakeTimer = max(0.0, fighters[i].hitShakeTimer - dt)
            }
            let targetHp = fighters[i].hpRatio
            if fighters[i].displayHpRatio > targetHp {
                let drainSpeed = max(0.32, (fighters[i].displayHpRatio - targetHp) * 2.2)
                fighters[i].displayHpRatio = max(targetHp, fighters[i].displayHpRatio - dt * drainSpeed)
            } else {
                fighters[i].displayHpRatio = targetHp
            }
        }

        for i in floatingTexts.indices {
            floatingTexts[i].age += dt
            floatingTexts[i].x += floatingTexts[i].vx * CGFloat(dt)
            floatingTexts[i].y += floatingTexts[i].vy * CGFloat(dt)
            let drag = max(0.0, 1.0 - CGFloat(dt) * 3.4)
            floatingTexts[i].vy *= drag
            floatingTexts[i].vx *= max(0.0, 1.0 - CGFloat(dt) * 2.5)
        }
        floatingTexts.removeAll(where: { $0.age >= $0.duration })
    }

    private func addFloatingText(
        x: CGFloat,
        y: CGFloat,
        text: String,
        color: Color,
        style: BattleFloatingStyle = .status,
        subTag: String? = nil
    ) {
        let inferredStyle: BattleFloatingStyle = (style == .status && text.hasPrefix("+") && text.contains("HP")) ? .heal : style
        let recentNear = floatingTexts.filter { $0.age < 0.45 && abs($0.x - x) < 28.0 }.count
        let staggerY = CGFloat(recentNear) * 14.0
        let spreadX: CGFloat = (inferredStyle == .damage || inferredStyle == .crit || inferredStyle == .pierce || inferredStyle == .lucky)
            ? CGFloat.random(in: -14.0...14.0)
            : 0.0
        let initVy: CGFloat = (inferredStyle == .crit) ? -58.0 : ((inferredStyle == .status) ? -34.0 : -48.0)
        let dur: Double = (inferredStyle == .crit || inferredStyle == .pierce) ? 1.45 : 1.25
        floatingTexts.append(BattleFloatingText(
            x: x + CGFloat.random(in: -4.0...4.0),
            y: y - staggerY,
            vx: spreadX,
            vy: initVy,
            text: text,
            subTag: subTag,
            color: color,
            style: inferredStyle,
            duration: dur
        ))
    }
}
