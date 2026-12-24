import SwiftUI

// Schlanker Wert statt ImageDocument, damit die Zelle vergleichbar ist und keine Vollbilder festhält (#114).
struct ThumbnailItem: Equatable {
    let id: UUID
    let filename: String
    let thumbnailImage: NSImage?
    let placeholderThumbnailImage: NSImage?
    let rating: Int
    let flagStatus: FlagStatus
    let colorLabel: ColorLabel
    let isHDR: Bool
    let hasPersistedAdjustments: Bool

    init(_ doc: ImageDocument) {
        id = doc.id
        filename = doc.filename
        thumbnailImage = doc.thumbnailImage
        placeholderThumbnailImage = doc.placeholderThumbnailImage
        rating = doc.rating
        flagStatus = doc.flagStatus
        colorLabel = doc.colorLabel
        isHDR = doc.exifHDR == true
        hasPersistedAdjustments = doc.hasPersistedAdjustments
    }
}

struct BadgeVisibility: Equatable {
    let forceSquare, rating, colorLabel, flag, blurry, under, over, eyes, bestInStack, adjustments, hdr: Bool
}

// Einmal im Eltern-View gelesen statt 11 UserDefaults-Observer je Zelle.
struct BadgeSettings: DynamicProperty {
    @AppStorage("grid.forceSquare")   private var forceSquare     = false
    @AppStorage("badge.rating")      private var rating          = true
    @AppStorage("badge.colorLabel")  private var colorLabel      = true
    @AppStorage("badge.flag")        private var flag            = true
    @AppStorage("badge.blurry")      private var blurry          = true
    @AppStorage("badge.under")       private var under           = true
    @AppStorage("badge.over")        private var over            = true
    @AppStorage("badge.eyes")        private var eyes            = true
    @AppStorage("badge.bestInStack") private var bestInStack     = true
    @AppStorage("badge.adjustments") private var adjustments     = true
    @AppStorage("badge.hdr")         private var hdr             = true

    var visibility: BadgeVisibility {
        BadgeVisibility(forceSquare: forceSquare, rating: rating, colorLabel: colorLabel, flag: flag,
                        blurry: blurry, under: under, over: over, eyes: eyes,
                        bestInStack: bestInStack, adjustments: adjustments, hdr: hdr)
    }
}

struct ThumbnailCell: View, Equatable {
    let item: ThumbnailItem
    let badges: BadgeVisibility
    let isSelected: Bool
    var thumbnailWidth: CGFloat = 148
    var stackCount: Int = 0
    var isStackExpanded: Bool = false
    var isStackMember: Bool = false
    var onStackToggle: (() -> Void)? = nil
    var isBlurry: Bool = false
    var isUnder:  Bool = false
    var isOver:   Bool = false
    var isEyesClosed: Bool = false
    var isBestInStack: Bool = false
    var onOpen: (() -> Void)? = nil

    // onStackToggle/onOpen fehlen bewusst: hängen nur am Dokument.
    static func == (a: ThumbnailCell, b: ThumbnailCell) -> Bool {
        a.item == b.item && a.badges == b.badges && a.isSelected == b.isSelected
            && a.thumbnailWidth == b.thumbnailWidth && a.stackCount == b.stackCount
            && a.isStackExpanded == b.isStackExpanded && a.isStackMember == b.isStackMember
            && a.isBlurry == b.isBlurry && a.isUnder == b.isUnder && a.isOver == b.isOver
            && a.isEyesClosed == b.isEyesClosed && a.isBestInStack == b.isBestInStack
    }

    private var thumbH: CGFloat { (thumbnailWidth * 2 / 3).rounded() }
    private var showDetails: Bool { !badges.forceSquare && thumbnailWidth >= 50 }
    private var cornerR: CGFloat { showDetails ? 4 : 0 }

    var body: some View {
        if stackCount > 1 {
            accessibleCell
                .accessibilityAction(named: Text(isStackExpanded ? "Stapel zuklappen" : "Stapel aufklappen")) { onStackToggle?() }
        } else {
            accessibleCell
        }
    }

    private var accessibleCell: some View {
        cell
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(ThumbnailDescription.label(
                filename: item.filename, rating: item.rating, flag: item.flagStatus, color: item.colorLabel,
                isHDR: item.isHDR, edited: item.hasPersistedAdjustments, stackCount: stackCount,
                blurry: isBlurry, under: isUnder, over: isOver,
                eyesClosed: isEyesClosed, bestInStack: isBestInStack)))
            .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { onOpen?() }
    }

    @ViewBuilder
    private var cell: some View {
        if showDetails {
            detailedCell
        } else {
            compactCell
        }
    }

    // Full cell: thumbnail + filename + stars + badges
    private var detailedCell: some View {
        VStack(spacing: 2) {
            ZStack {
                RoundedRectangle(cornerRadius: cornerR)
                    .fill(Color(NSColor.quaternaryLabelColor))
                    .frame(width: thumbnailWidth, height: thumbH)

                if let thumb = item.thumbnailImage ?? item.placeholderThumbnailImage {
                    Image(nsImage: thumb)
                        .resizable()
                        .scaledToFit()
                        .frame(width: thumbnailWidth, height: thumbH)
                        .clipShape(RoundedRectangle(cornerRadius: cornerR))
                        .animation(.easeIn(duration: 0.15), value: item.thumbnailImage != nil)
                } else {
                    ProgressView().scaleEffect(0.6)
                }

                if badges.colorLabel && item.colorLabel != .none {
                    VStack { Spacer()
                        HStack { Circle().fill(Color(item.colorLabel.displayColor))
                            .frame(width: 8, height: 8).padding([.leading, .bottom], 4); Spacer() }
                    }.frame(width: thumbnailWidth, height: thumbH)
                }

                if badges.hdr && item.isHDR {
                    VStack { Spacer()
                        HStack { Spacer()
                            Text("HDR").font(.system(size: 7, weight: .bold)).foregroundColor(.white)
                                .padding(.horizontal, 4).padding(.vertical, 2)
                                .background(Color.orange).cornerRadius(3)
                                .padding([.bottom, .trailing], 4) }
                    }.frame(width: thumbnailWidth, height: thumbH)
                }

                if stackCount > 1 {
                    VStack {
                        HStack {
                            HStack(spacing: 2) {
                                Image(systemName: isStackExpanded ? "chevron.down" : "photo.on.rectangle")
                                    .font(.system(size: 8, weight: .bold))
                                Text("\(stackCount)").font(.system(size: 9, weight: .bold))
                            }
                            .foregroundColor(.white).padding(.horizontal, 5).padding(.vertical, 2)
                            .background(Color.black.opacity(0.65)).cornerRadius(4)
                            .padding([.top, .leading], 4)
                            .contentShape(Rectangle()).onTapGesture { onStackToggle?() }
                            Spacer()
                        }
                        Spacer()
                    }.frame(width: thumbnailWidth, height: thumbH)
                }

                flagAndQualityOverlay
            }

            Text(item.filename)
                .font(.caption2).lineLimit(1).frame(width: thumbnailWidth)
                .foregroundColor(isSelected ? .primary : .secondary)

            if badges.rating && item.rating > 0 {
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { star in
                        Image(systemName: star <= item.rating ? "star.fill" : "star")
                            .font(.system(size: 7))
                            .foregroundColor(star <= item.rating ? .yellow : Color(NSColor.tertiaryLabelColor))
                    }
                }.fixedSize()
            }
        }
        .background(RoundedRectangle(cornerRadius: 4).fill(isSelected ? Color.accentColor.opacity(0.25) : Color.clear))
        .overlay(RoundedRectangle(cornerRadius: 4)
            .strokeBorder(isSelected ? Color.accentColor : (isStackMember ? Color.accentColor.opacity(0.35) : Color.clear),
                          lineWidth: isSelected ? 1.5 : 1))
    }

    // Compact cell: pure square thumbnail, no metadata
    private var compactCell: some View {
        ZStack {
            Color(NSColor.quaternaryLabelColor)

            if let thumb = item.thumbnailImage ?? item.placeholderThumbnailImage {
                Image(nsImage: thumb)
                    .resizable()
                    .scaledToFill()
                    .frame(width: thumbnailWidth, height: thumbnailWidth)
                    .clipped()
                    .animation(.easeIn(duration: 0.15), value: item.thumbnailImage != nil)
            }

            if isSelected {
                RoundedRectangle(cornerRadius: cornerR)
                    .strokeBorder(Color.accentColor, lineWidth: 1.5)
            }
        }
        .frame(width: thumbnailWidth, height: thumbnailWidth)
        .clipShape(RoundedRectangle(cornerRadius: cornerR))
    }

    private func qualityBadge(system: String, color: Color) -> some View {
        Image(systemName: system)
            .font(.system(size: 9, weight: .semibold))
            .foregroundColor(.white)
            .padding(2)
            .background(Circle().fill(color.opacity(0.85)))
    }

    // Separates VStack, damit der SwiftUI-Type-Checker die geschachtelte body nicht
    // aufgibt ("unable to type-check this expression in reasonable time").
    @ViewBuilder
    private var flagAndQualityOverlay: some View {
        let hasAny = (badges.flag && item.flagStatus != .none)
                     || (badges.blurry && isBlurry) || (badges.under && isUnder) || (badges.over && isOver)
                     || (badges.eyes && isEyesClosed) || (badges.bestInStack && isBestInStack)
                     || (badges.adjustments && item.hasPersistedAdjustments)
        if hasAny {
            VStack {
                HStack(spacing: 3) {
                    Spacer()
                    if badges.bestInStack && isBestInStack {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.yellow)
                            .padding(3)
                            .background(Color.black.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 3))
                    }
                    if badges.flag && item.flagStatus != .none {
                        Image(systemName: item.flagStatus == .pick ? "flag.fill" : "xmark.circle.fill")
                            .font(.system(size: 10))
                            .foregroundColor(item.flagStatus == .pick ? .green : .red)
                    }
                    if badges.blurry     && isBlurry     { qualityBadge(system: "drop.triangle.fill", color: .purple) }
                    if badges.under      && isUnder       { qualityBadge(system: "moon.fill",          color: .blue) }
                    if badges.over       && isOver        { qualityBadge(system: "sun.max.fill",       color: .yellow) }
                    if badges.eyes       && isEyesClosed  { qualityBadge(system: "eye.slash.fill",     color: .pink) }
                    if badges.adjustments && item.hasPersistedAdjustments {
                        qualityBadge(system: "triangle.fill", color: .purple)
                    }
                }
                .padding([.top, .trailing], 4)
                Spacer()
            }
            .frame(width: thumbnailWidth, height: thumbH)
        }
    }
}
