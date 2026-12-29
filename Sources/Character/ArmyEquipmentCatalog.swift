import CoreGraphics

// MARK: - 1. Catalog Tóc / Đầu (Mỗi kiểu tóc 1 imageset riêng gồm 4 góc)

enum ArmyHairCatalog {
    static func slice(for id: ArmyHairID, angle: ArmyHeadAngle) -> ArmySpriteSlice {
        switch id {
        case .greenBandana:
            switch angle {
            case .angle1: return ArmySpriteSlice(assetName: "Hair_GreenBandana", atlasRect: CGRect(x: 675.0, y: 6.0, width: 230.0, height: 210.0), pivot: CGPoint(x: 48.0, y: 74.0))
            case .angle2: return ArmySpriteSlice(assetName: "Hair_GreenBandana", atlasRect: CGRect(x: 6.0, y: 6.0, width: 215.0, height: 235.0), pivot: CGPoint(x: 44.0, y: 78.0))
            case .angle3: return ArmySpriteSlice(assetName: "Hair_GreenBandana", atlasRect: CGRect(x: 451.0, y: 6.0, width: 218.0, height: 225.0), pivot: CGPoint(x: 46.0, y: 74.0))
            case .angle4: return ArmySpriteSlice(assetName: "Hair_GreenBandana", atlasRect: CGRect(x: 227.0, y: 6.0, width: 218.0, height: 230.0), pivot: CGPoint(x: 46.0, y: 74.0))
            }
        }
    }
}

// MARK: - 2. Catalog Thân / Áo + Tay (Mỗi bộ áo 1 imageset riêng gồm 11 dáng tay + 1 lõi thân)

enum ArmyBodyCatalog {
    static func armSlice(for id: ArmyBodyID, pose: ArmyArmPose) -> ArmySpriteSlice {
        switch id {
        case .khakiSoldier:
            switch pose {
            case .a1: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 548.0, y: 6.0, width: 129.0, height: 101.0), pivot: CGPoint(x: 17.8, y: 14.0))
            case .a2: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 106.0, y: 182.0, width: 152.0, height: 96.0), pivot: CGPoint(x: 21.0, y: 13.3))
            case .a3: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 264.0, y: 182.0, width: 152.0, height: 91.0), pivot: CGPoint(x: 21.0, y: 12.6))
            case .a4: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 342.0, y: 6.0, width: 200.0, height: 119.0), pivot: CGPoint(x: 27.6, y: 16.4))
            case .a5: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 156.0, y: 6.0, width: 180.0, height: 121.0), pivot: CGPoint(x: 24.8, y: 16.8))
            case .a6: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 6.0, y: 6.0, width: 144.0, height: 170.0), pivot: CGPoint(x: 19.9, y: 23.4))
            case .a7: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 831.0, y: 182.0, width: 104.0, height: 81.0), pivot: CGPoint(x: 14.3, y: 11.2))
            case .a8: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 838.0, y: 6.0, width: 149.0, height: 101.0), pivot: CGPoint(x: 20.6, y: 14.0))
            case .a9: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 422.0, y: 182.0, width: 207.0, height: 91.0), pivot: CGPoint(x: 28.7, y: 12.6))
            case .a10: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 683.0, y: 6.0, width: 149.0, height: 101.0), pivot: CGPoint(x: 20.6, y: 14.0))
            case .a11: return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 635.0, y: 182.0, width: 190.0, height: 86.0), pivot: CGPoint(x: 26.2, y: 11.9))
            }
        }
    }

    static func torsoSlice(for id: ArmyBodyID) -> ArmySpriteSlice {
        switch id {
        case .khakiSoldier:
            return ArmySpriteSlice(assetName: "Body_KhakiSoldier", atlasRect: CGRect(x: 6.0, y: 182.0, width: 94.0, height: 101.0), pivot: CGPoint(x: 18.0, y: 20.0))
        }
    }
}

// MARK: - 3. Catalog Chân / Quần + Giày (Mỗi bộ quần 1 imageset riêng gồm 7 dáng chân)

enum ArmyLegsCatalog {
    static func slice(for id: ArmyLegsID, pose: ArmyLegPose) -> ArmySpriteSlice {
        switch id {
        case .khakiBoots:
            switch pose {
            case .l1: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 219.0, y: 136.0, width: 104.0, height: 94.0), pivot: CGPoint(x: 20.5, y: 37.0))
            case .l2: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 149.0, y: 6.0, width: 170.0, height: 114.0), pivot: CGPoint(x: 33.5, y: 45.0))
            case .l3: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 468.0, y: 6.0, width: 167.0, height: 99.0), pivot: CGPoint(x: 33.0, y: 39.0))
            case .l4: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 6.0, y: 6.0, width: 137.0, height: 124.0), pivot: CGPoint(x: 27.0, y: 49.0))
            case .l5: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 641.0, y: 6.0, width: 197.0, height: 99.0), pivot: CGPoint(x: 39.0, y: 39.0))
            case .l6: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 325.0, y: 6.0, width: 137.0, height: 104.0), pivot: CGPoint(x: 27.0, y: 41.0))
            case .l7: return ArmySpriteSlice(assetName: "Legs_KhakiBoots", atlasRect: CGRect(x: 6.0, y: 136.0, width: 207.0, height: 99.0), pivot: CGPoint(x: 41.0, y: 39.0))
            }
        }
    }
}

// MARK: - 4. Catalog Balo (Mỗi balo 1 imageset riêng)

enum ArmyBackpackCatalog {
    static func slice(for id: ArmyBackpackID) -> ArmySpriteSlice {
        switch id {
        case .khakiPack:
            return ArmySpriteSlice(assetName: "Backpack_KhakiPack", atlasRect: CGRect(x: 6.0, y: 6.0, width: 129.0, height: 177.0), pivot: CGPoint(x: 42.0, y: 26.0))
        }
    }
}

// MARK: - 5. Catalog Vũ khí / Súng (Mỗi khẩu súng 1 imageset riêng gồm 7 góc xoay)

enum ArmyWeaponCatalog {
    static func slice(for id: ArmyWeaponID, angle: ArmyWeaponAngle) -> ArmySpriteSlice {
        switch id {
        case .boxRifle:
            switch angle {
            case .m45: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 271.0, y: 6.0, width: 271.0, height: 271.0), pivot: CGPoint(x: 48.1, y: 53.5))
            case .m22: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 351.0, y: 384.0, width: 324.0, height: 172.0), pivot: CGPoint(x: 57.6, y: 34.0))
            case .deg0: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 681.0, y: 384.0, width: 372.0, height: 81.0), pivot: CGPoint(x: 66.2, y: 16.0))
            case .p22: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 6.0, y: 384.0, width: 339.0, height: 177.0), pivot: CGPoint(x: 60.3, y: 35.0))
            case .p45: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 548.0, y: 6.0, width: 268.0, height: 266.0), pivot: CGPoint(x: 47.7, y: 52.5))
            case .p68: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 93.0, y: 6.0, width: 172.0, height: 326.0), pivot: CGPoint(x: 30.6, y: 64.5))
            case .p90: return ArmySpriteSlice(assetName: "Weapon_BoxRifle", atlasRect: CGRect(x: 6.0, y: 6.0, width: 81.0, height: 372.0), pivot: CGPoint(x: 14.4, y: 73.5))
            }
        }
    }
}
