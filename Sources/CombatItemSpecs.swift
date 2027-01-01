import Foundation

/// Phân loại hình thái & cơ chế chiến đấu chuẩn Mobi Army 3 cho toàn bộ 40 vật phẩm (itype == 10).
enum CombatItemDeliveryKind: String, Codable {
    case instantSelfBuff      // Kích hoạt tức thì lên bản thân (Cứu thương, Bắn x2, Tàng hình, Vô hình, Ma cà rồng, Nộ khí, Xuyên giáp...)
    case instantTeamBuff      // Kích hoạt lên toàn đội (Cứu thương đồng đội)
    case parabolicProjectile  // Đạn bay parabol đơn (Dịch chuyển, Bom phá đất, Lựu đạn, Tơ nhện, Bom độc, Bom mù, Đóng băng)
    case multiProjectile      // Đạn bay tỏa nhiều viên (Đạn trái phá, Tên lửa x4, Tơ nhện x3)
    case groundCrawler        // Thả sinh vật / thiết bị chạy bám mặt đất (Chuột gắn bom)
    case undergroundDrill     // Xuyên chui qua lớp đất rồi nổ (Khoan đất, Đạn xuyên đất, Chong chóng khoan đất)
    case skyStrike            // Gọi oanh tạc từ trên trời (Bom B52, Đạn Laze, Mưa sao băng, Mưa đạn, Gọi UFO)
    case environmentZone      // Tạo vùng hiệu ứng kéo dài nhiều lượt trên map (Đạn vòi rồng, Khí độc, Ngưng gió, Lệch đường đạn)
    case deployableTrap       // Gài bẫy hẹn giờ trên địa hình (Bom hẹn giờ)
    case suicideNova          // Hi sinh phát nổ tâm người (Bom tự sát)
    case lobbyConsumable      // Vật phẩm dùng ngoài sảnh (Thuốc tẩy điểm, x2 kinh nghiệm)
}

/// Hồ sơ đầy đủ hình thái, hiệu ứng, gói mua và giới hạn trận đấu của từng vật phẩm chiến đấu gốc.
struct CombatItemBattleSpec {
    let itemId: Int
    let deliveryKind: CombatItemDeliveryKind
    let visualFormLabel: String       // Hình thái khi vào trận (hiển thị trong shop/hành trang & dùng cho Battle Engine)
    let bundleBuyCount: Int           // Số lượng thực nhận mỗi lượt mua (Mua 1 được 1 / 2 / 3 / 5)
    let maxPerMatch: Int              // Tối đa được mang vào 1 ngăn balo cho 1 trận
    let projectileCount: Int          // Số đầu đạn / đợt rơi khi kích hoạt
    let turnDuration: Int             // Số lượt hiệu lực (0 nếu tức thì)
    let craterRadiusX1: Int           // Bán kính khoét đất (x1 px; 0 nếu không phá đất)
    let projectileAssetKey: String    // Tên tài nguyên đạn gốc (x4/item/*)
    let effectAssetKey: String        // Tên tài nguyên hiệu ứng gốc (x4/eff/*)
    let holeMaskKey: String           // Mặt nạ khoét đất gốc (x4/hole/*)
    let statusBadge: String           // Nhãn trạng thái ngắn khi đang kích hoạt
}

enum CombatItemRegistry {
    static let specsById: [Int: CombatItemBattleSpec] = {
        let list: [CombatItemBattleSpec] = [
            // --- Nhóm 1: Cứu thương & Hỗ trợ tức thì ---
            CombatItemBattleSpec(
                itemId: 220, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Hồi máu tại chỗ (+350 HP) · Tia sáng hồi phục",
                bundleBuyCount: 1, maxPerMatch: 2, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "+350 HP"
            ),
            CombatItemBattleSpec(
                itemId: 221, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Đạn dịch chuyển parabol · Loé vòng sáng dịch chuyển tới điểm rơi",
                bundleBuyCount: 1, maxPerMatch: 2, projectileCount: 1, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "specialbullet", effectAssetKey: "teleport_eff", holeMaskKey: "", statusBadge: "Dịch chuyển"
            ),
            CombatItemBattleSpec(
                itemId: 222, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Buff bắn liên tiếp 2 phát trong cùng 1 lượt",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 1, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Bắn x2"
            ),
            CombatItemBattleSpec(
                itemId: 223, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Buff nhân đôi thanh thể lực di chuyển trong lượt",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 1, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Chạy x2"
            ),
            CombatItemBattleSpec(
                itemId: 224, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Ẩn thân mờ khỏi tầm nhìn đối thủ (vẫn trúng đạn)",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "tangHinhEffect", holeMaskKey: "", statusBadge: "Tàng hình"
            ),
            CombatItemBattleSpec(
                itemId: 225, deliveryKind: .environmentZone,
                visualFormLabel: "Khóa lực gió toàn bản đồ về 0 trong 5 lượt bắn",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 0, turnDuration: 5, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Ngưng gió"
            ),
            // --- Nhóm 2: Phá địa hình & Bom nổ ---
            CombatItemBattleSpec(
                itemId: 226, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Bom phá địa hình hạng nặng · Khoét hố cực sâu rộng",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 55,
                projectileAssetKey: "bomb", effectAssetKey: "no", holeMaskKey: "h55x50", statusBadge: "Phá đất"
            ),
            CombatItemBattleSpec(
                itemId: 227, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Ném lựu đạn quay vòng · Nổ sát thương cao & khoét hố lớn",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 36,
                projectileAssetKey: "grenade", effectAssetKey: "no", holeMaskKey: "hgrenade", statusBadge: "Lựu đạn"
            ),
            CombatItemBattleSpec(
                itemId: 228, deliveryKind: .skyStrike,
                visualFormLabel: "Gọi máy bay B52 bay ngang bầu trời rải thảm bom diện rộng",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 5, turnDuration: 0, craterRadiusX1: 32,
                projectileAssetKey: "bomb", effectAssetKey: "bomnguyentu", holeMaskKey: "h32x26", statusBadge: "Bom B52"
            ),
            CombatItemBattleSpec(
                itemId: 229, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Bắn đạn tơ nhện bung lưới bám địa hình trói chân đối thủ",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 1, turnDuration: 2, craterRadiusX1: 0,
                projectileAssetKey: "web", effectAssetKey: "smoke", holeMaskKey: "mangnhen", statusBadge: "Tơ nhện"
            ),
            CombatItemBattleSpec(
                itemId: 230, deliveryKind: .instantTeamBuff,
                visualFormLabel: "Hồi phục HP đồng loạt cho toàn bộ đồng đội",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Hồi đội"
            ),
            CombatItemBattleSpec(
                itemId: 231, deliveryKind: .multiProjectile,
                visualFormLabel: "Chùm đạn trái phá tách mảnh khoét nát bề mặt đất",
                bundleBuyCount: 5, maxPerMatch: 1, projectileCount: 3, turnDuration: 0, craterRadiusX1: 28,
                projectileAssetKey: "bomb", effectAssetKey: "no", holeMaskKey: "hrangcua", statusBadge: "Trái phá"
            ),
            // --- Nhóm 3: Đạn đặc chủng & Kỹ năng địa hình ---
            CombatItemBattleSpec(
                itemId: 235, deliveryKind: .skyStrike,
                visualFormLabel: "Chiếu cột tia Laze thẳng đứng từ trời xuống xuyên địa hình",
                bundleBuyCount: 5, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 36,
                projectileAssetKey: "laser", effectAssetKey: "ex3", holeMaskKey: "h36x30", statusBadge: "Tia Laze"
            ),
            CombatItemBattleSpec(
                itemId: 236, deliveryKind: .environmentZone,
                visualFormLabel: "Dựng cột lốc xoáy hút & bẻ lệch đường đạn trong 3 lượt",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "specialbullet", effectAssetKey: "locxoay", holeMaskKey: "", statusBadge: "Vòi rồng"
            ),
            CombatItemBattleSpec(
                itemId: 237, deliveryKind: .groundCrawler,
                visualFormLabel: "Thả chuột gắn bom chạy bám dốc tới sát mục tiêu rồi phát nổ",
                bundleBuyCount: 5, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 32,
                projectileAssetKey: "chuotBull", effectAssetKey: "no", holeMaskKey: "h32x26", statusBadge: "Chuột bom"
            ),
            CombatItemBattleSpec(
                itemId: 238, deliveryKind: .multiProjectile,
                visualFormLabel: "Phóng loạt 4 tên lửa dẫn hướng hội tụ vào 1 điểm nổ",
                bundleBuyCount: 5, maxPerMatch: 1, projectileCount: 4, turnDuration: 0, craterRadiusX1: 26,
                projectileAssetKey: "13Missile", effectAssetKey: "smokeFire", holeMaskKey: "rocket", statusBadge: "Tên lửa x4"
            ),
            CombatItemBattleSpec(
                itemId: 239, deliveryKind: .undergroundDrill,
                visualFormLabel: "Đạn chui xuyên lòng đất không bị cản, phát nổ khi chạm địch",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 26,
                projectileAssetKey: "daodat", effectAssetKey: "no", holeMaskKey: "smallhole", statusBadge: "Xuyên đất"
            ),
            CombatItemBattleSpec(
                itemId: 240, deliveryKind: .skyStrike,
                visualFormLabel: "Triệu hồi mưa thiên thạch lửa rơi chéo diện rộng khắp vùng bắn",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 6, turnDuration: 0, craterRadiusX1: 28,
                projectileAssetKey: "thienthach", effectAssetKey: "lua", holeMaskKey: "h32x26", statusBadge: "Sao băng"
            ),
            CombatItemBattleSpec(
                itemId: 241, deliveryKind: .skyStrike,
                visualFormLabel: "Mưa đạn dày đặc rơi từ trên cao oanh tạc diện rộng",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 8, turnDuration: 0, craterRadiusX1: 18,
                projectileAssetKey: "rocket2", effectAssetKey: "no", holeMaskKey: "h14x12", statusBadge: "Mưa đạn"
            ),
            CombatItemBattleSpec(
                itemId: 242, deliveryKind: .undergroundDrill,
                visualFormLabel: "Mũi khoan đào thẳng xuống lòng đất tạo hầm hoặc đẩy địch rơi",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 36,
                projectileAssetKey: "khoang", effectAssetKey: "rock1", holeMaskKey: "rangehole", statusBadge: "Khoan đất"
            ),
            CombatItemBattleSpec(
                itemId: 243, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Bom độc nổ tạo vùng khói xanh rút máu đối phương mỗi lượt",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 3, craterRadiusX1: 22,
                projectileAssetKey: "axit", effectAssetKey: "poison-attack", holeMaskKey: "smallhole", statusBadge: "Bom độc"
            ),
            CombatItemBattleSpec(
                itemId: 244, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Bom khói đen che khuất tầm nhìn đối phương trong 5 lượt",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 5, craterRadiusX1: 0,
                projectileAssetKey: "bomb", effectAssetKey: "blacksmoke", holeMaskKey: "", statusBadge: "Bom mù"
            ),
            CombatItemBattleSpec(
                itemId: 245, deliveryKind: .undergroundDrill,
                visualFormLabel: "Chong chóng xoay chui xuyên đất, nổ sát thương cực cao khi trúng địch",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 36,
                projectileAssetKey: "daodat2", effectAssetKey: "ex3", holeMaskKey: "h36x30", statusBadge: "Chong chóng"
            ),
            CombatItemBattleSpec(
                itemId: 246, deliveryKind: .skyStrike,
                visualFormLabel: "Gọi đĩa bay UFO lơ lửng trên không chiếu tia công kích mục tiêu",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 36,
                projectileAssetKey: "laser", effectAssetKey: "electric", holeMaskKey: "h36x30", statusBadge: "UFO hỗ trợ"
            ),
            CombatItemBattleSpec(
                itemId: 247, deliveryKind: .parabolicProjectile,
                visualFormLabel: "Đóng khối băng cứng quanh đối phương, khóa hoàn toàn di chuyển",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 1, turnDuration: 2, craterRadiusX1: 0,
                projectileAssetKey: "bongbong", effectAssetKey: "dongbang", holeMaskKey: "", statusBadge: "Đóng băng"
            ),
            CombatItemBattleSpec(
                itemId: 248, deliveryKind: .environmentZone,
                visualFormLabel: "Thả đám mây khí độc tồn tại trên map trừ dần HP địch mỗi lượt",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 4, craterRadiusX1: 0,
                projectileAssetKey: "chatlong", effectAssetKey: "khoidoc", holeMaskKey: "", statusBadge: "Khí độc"
            ),
            CombatItemBattleSpec(
                itemId: 249, deliveryKind: .multiProjectile,
                visualFormLabel: "Bắn tỏa 3 lưới tơ nhện cùng lúc trói chân trên diện rộng",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 3, turnDuration: 2, craterRadiusX1: 0,
                projectileAssetKey: "web", effectAssetKey: "smoke", holeMaskKey: "mangnhen", statusBadge: "Tơ nhện x3"
            ),
            CombatItemBattleSpec(
                itemId: 250, deliveryKind: .deployableTrap,
                visualFormLabel: "Gài bom hẹn giờ bám địa hình, đếm ngược 3 lượt rồi nổ cực lớn",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 3, craterRadiusX1: 55,
                projectileAssetKey: "bomb", effectAssetKey: "thuocno", holeMaskKey: "h55x50", statusBadge: "Bom 3 lượt"
            ),
            CombatItemBattleSpec(
                itemId: 251, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Hồi ngay 50% HP tối đa kèm vòng sáng hồi sinh",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "+50% HP"
            ),
            CombatItemBattleSpec(
                itemId: 252, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Hồi đầy 100% HP tối đa kèm vòng sáng hồi sinh rực sáng",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "+100% HP"
            ),
            CombatItemBattleSpec(
                itemId: 253, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Tàng hình tuyệt đối, đạn địch bay xuyên người không gây sát thương",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 2, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "tangHinhEffect", holeMaskKey: "", statusBadge: "Vô hình"
            ),
            CombatItemBattleSpec(
                itemId: 254, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Hóa Ma cà rồng kèm dơi bay, hút HP đối thủ theo sát thương gây ra",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "bat", holeMaskKey: "", statusBadge: "Hút máu"
            ),
            // --- Nhóm 4: Vật phẩm dùng ngoài sảnh ---
            CombatItemBattleSpec(
                itemId: 256, deliveryKind: .lobbyConsumable,
                visualFormLabel: "Dùng ngoài sảnh · Hoàn trả toàn bộ điểm tiềm năng đã cộng",
                bundleBuyCount: 1, maxPerMatch: 0, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "", holeMaskKey: "", statusBadge: "Tẩy điểm"
            ),
            CombatItemBattleSpec(
                itemId: 257, deliveryKind: .lobbyConsumable,
                visualFormLabel: "Dùng ngoài sảnh · Kích hoạt nhân đôi kinh nghiệm trong 24 giờ",
                bundleBuyCount: 1, maxPerMatch: 0, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "", holeMaskKey: "", statusBadge: "x2 EXP"
            ),
            // --- Nhóm 5: Chiến thuật cao cấp ---
            CombatItemBattleSpec(
                itemId: 258, deliveryKind: .suicideNova,
                visualFormLabel: "Tự kích nổ hi sinh tại chỗ · Chuyển toàn bộ HP thành sát thương diện rộng",
                bundleBuyCount: 1, maxPerMatch: 1, projectileCount: 1, turnDuration: 0, craterRadiusX1: 55,
                projectileAssetKey: "", effectAssetKey: "bomnguyentu", holeMaskKey: "h55x50", statusBadge: "Tự sát"
            ),
            CombatItemBattleSpec(
                itemId: 296, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Làm đầy 100% thanh nộ khí ngay để tung đòn POW ở lượt kế tiếp",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 0, turnDuration: 1, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "sao", holeMaskKey: "", statusBadge: "Full POW"
            ),
            CombatItemBattleSpec(
                itemId: 297, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Giảm 20% thời gian nạp đạn trong 3 phát bắn kế tiếp",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Nạp -20%"
            ),
            CombatItemBattleSpec(
                itemId: 434, deliveryKind: .lobbyConsumable,
                visualFormLabel: "Dùng ngoài sảnh · Kích hoạt x5 EXP trong 24 giờ (cộng dồn x2 thành x7)",
                bundleBuyCount: 1, maxPerMatch: 0, projectileCount: 0, turnDuration: 0, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "", holeMaskKey: "", statusBadge: "x5 EXP"
            ),
            CombatItemBattleSpec(
                itemId: 298, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Đạn bỏ qua mọi lớp phòng thủ trong 3 phát bắn kế tiếp",
                bundleBuyCount: 2, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Xuyên giáp"
            ),
            CombatItemBattleSpec(
                itemId: 388, deliveryKind: .environmentZone,
                visualFormLabel: "Trường nhiễu bẻ lệch quỹ đạo đạn đối phương trong 3 lượt",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "locxoay2", holeMaskKey: "", statusBadge: "Lệch đạn"
            ),
            CombatItemBattleSpec(
                itemId: 389, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Đạn súng xuyên qua mọi vật cản địa hình trong 3 phát bắn",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "electric", holeMaskKey: "", statusBadge: "Xuyên thấu"
            ),
            CombatItemBattleSpec(
                itemId: 390, deliveryKind: .instantSelfBuff,
                visualFormLabel: "Tăng gấp đôi tốc độ gỡ bom hẹn giờ trên trận địa",
                bundleBuyCount: 3, maxPerMatch: 1, projectileCount: 0, turnDuration: 3, craterRadiusX1: 0,
                projectileAssetKey: "", effectAssetKey: "Eff", holeMaskKey: "", statusBadge: "Gỡ bom x2"
            )
        ]
        var dict: [Int: CombatItemBattleSpec] = [:]
        for spec in list {
            dict[spec.itemId] = spec
        }
        return dict
    }()

    static func spec(for itemId: Int) -> CombatItemBattleSpec? {
        specsById[itemId]
    }
}
