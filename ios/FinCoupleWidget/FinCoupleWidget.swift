import SwiftUI
import WidgetKit

// MARK: - Palette pastello coerenti con l'app Flutter (Light & Soft Dark)

private struct WidgetTheme {
  let bg: Color
  let card: Color
  let accent: Color
  let onAccent: Color
  let textPrimary: Color
  let textSecondary: Color
  let track: Color

  static func resolve(palette: String, scheme: ColorScheme) -> WidgetTheme {
    let dark = scheme == .dark
    switch palette {
    case "lavenderMist":
      return dark
        ? WidgetTheme(
            bg: Color(hex: 0x1D1B22), card: Color(hex: 0x282530),
            accent: Color(hex: 0xB59DD4), onAccent: Color(hex: 0x1D1528),
            textPrimary: Color(hex: 0xF3F0F7), textSecondary: Color(hex: 0xAEA7B8),
            track: Color(hex: 0x393444))
        : WidgetTheme(
            bg: Color(hex: 0xF7F4FB), card: Color(hex: 0xECE6F4),
            accent: Color(hex: 0x674D8A), onAccent: .white,
            textPrimary: Color(hex: 0x221C2B), textSecondary: Color(hex: 0x5E556B),
            track: Color(hex: 0xDDD4EA))
    case "peachBlossom":
      return dark
        ? WidgetTheme(
            bg: Color(hex: 0x221B1A), card: Color(hex: 0x2E2523),
            accent: Color(hex: 0xE19D8A), onAccent: Color(hex: 0x2B1611),
            textPrimary: Color(hex: 0xF7F1EE), textSecondary: Color(hex: 0xB9A8A3),
            track: Color(hex: 0x423532))
        : WidgetTheme(
            bg: Color(hex: 0xFBF5F2), card: Color(hex: 0xF3E7E1),
            accent: Color(hex: 0x9F4E3B), onAccent: .white,
            textPrimary: Color(hex: 0x2B1E1B), textSecondary: Color(hex: 0x6B5853),
            track: Color(hex: 0xE7D5CC))
    case "skySerene":
      return dark
        ? WidgetTheme(
            bg: Color(hex: 0x191F24), card: Color(hex: 0x232B32),
            accent: Color(hex: 0x8CB8D6), onAccent: Color(hex: 0x11202B),
            textPrimary: Color(hex: 0xEFF4F8), textSecondary: Color(hex: 0x9EADB8),
            track: Color(hex: 0x323D47))
        : WidgetTheme(
            bg: Color(hex: 0xF3F7FA), card: Color(hex: 0xE5EEF4),
            accent: Color(hex: 0x3D6A8A), onAccent: .white,
            textPrimary: Color(hex: 0x1B252D), textSecondary: Color(hex: 0x536370),
            track: Color(hex: 0xD2E1EC))
    case "buttercreamSand":
      return dark
        ? WidgetTheme(
            bg: Color(hex: 0x211F19), card: Color(hex: 0x2C2921),
            accent: Color(hex: 0xD8B979), onAccent: Color(hex: 0x261E0E),
            textPrimary: Color(hex: 0xF6F3EB), textSecondary: Color(hex: 0xB4AC9B),
            track: Color(hex: 0x3E3A2F))
        : WidgetTheme(
            bg: Color(hex: 0xFAF7EE), card: Color(hex: 0xEFEADB),
            accent: Color(hex: 0x84672A), onAccent: .white,
            textPrimary: Color(hex: 0x29241A), textSecondary: Color(hex: 0x686050),
            track: Color(hex: 0xE2DAC6))
    default: // matchaSage
      return dark
        ? WidgetTheme(
            bg: Color(hex: 0x1B201C), card: Color(hex: 0x252C27),
            accent: Color(hex: 0x8FB89A), onAccent: Color(hex: 0x142117),
            textPrimary: Color(hex: 0xF2F3EE), textSecondary: Color(hex: 0xA6B1A9),
            track: Color(hex: 0x343E37))
        : WidgetTheme(
            bg: Color(hex: 0xF7F5EE), card: Color(hex: 0xEDEADD),
            accent: Color(hex: 0x486E50), onAccent: .white,
            textPrimary: Color(hex: 0x1F2921), textSecondary: Color(hex: 0x56635A),
            track: Color(hex: 0xDCD8C8))
    }
  }

  func toneColor(_ tone: String, scheme: ColorScheme) -> Color {
    switch tone {
    case "alert":
      return scheme == .dark ? Color(hex: 0xE58A82) : Color(hex: 0xB53E36)
    case "warning":
      return scheme == .dark ? Color(hex: 0xE4BA6C) : Color(hex: 0x9C6B14)
    default:
      return accent
    }
  }
}

private extension Color {
  init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255.0,
      green: Double((hex >> 8) & 0xFF) / 255.0,
      blue: Double(hex & 0xFF) / 255.0
    )
  }
}

// MARK: - Timeline Provider

private struct FinCoupleEntry: TimelineEntry {
  let date: Date
  let snapshot: WidgetSnapshot
  let hasLiveData: Bool
}

private struct FinCoupleProvider: TimelineProvider {
  func placeholder(in context: Context) -> FinCoupleEntry {
    FinCoupleEntry(date: Date(), snapshot: .placeholder, hasLiveData: true)
  }

  func getSnapshot(in context: Context, completion: @escaping (FinCoupleEntry) -> Void) {
    if let live = WidgetSharedStore.load() {
      completion(FinCoupleEntry(date: Date(), snapshot: live, hasLiveData: true))
    } else {
      completion(FinCoupleEntry(date: Date(), snapshot: .placeholder, hasLiveData: !context.isPreview))
    }
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<FinCoupleEntry>) -> Void) {
    let live = WidgetSharedStore.load()
    let entry = FinCoupleEntry(
      date: Date(),
      snapshot: live ?? .placeholder,
      hasLiveData: live != nil
    )
    let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
    completion(Timeline(entries: [entry], policy: .after(next)))
  }
}

// MARK: - Views

private struct FinCoupleWidgetView: View {
  @Environment(\.widgetFamily) private var family
  @Environment(\.colorScheme) private var colorScheme
  let entry: FinCoupleEntry

  private var theme: WidgetTheme {
    WidgetTheme.resolve(palette: entry.snapshot.paletteName, scheme: colorScheme)
  }

  private var barColor: Color {
    theme.toneColor(entry.snapshot.statusTone, scheme: colorScheme)
  }

  var body: some View {
    Group {
      switch family {
      case .systemMedium:
        mediumLayout
      default:
        smallLayout
      }
    }
    .widgetURL(URL(string: family == .systemSmall ? "fincouple://quick-add" : "fincouple://home"))
  }

  private var smallLayout: some View {
    VStack(alignment: .leading, spacing: 6) {
      HStack {
        Text("FinCouple")
          .font(.system(size: 11, weight: .bold, design: .rounded))
          .foregroundColor(theme.textSecondary)
        Spacer()
        if entry.snapshot.privacyMasked {
          Image(systemName: "eye.slash.fill")
            .font(.system(size: 10))
            .foregroundColor(theme.textSecondary)
        }
      }

      Spacer(minLength: 2)

      Text(entry.snapshot.titleToday)
        .font(.system(size: 11, weight: .medium))
        .foregroundColor(theme.textSecondary)
        .lineLimit(1)

      Text(entry.hasLiveData ? entry.snapshot.safeTodayText : "—")
        .font(.system(size: 24, weight: .heavy, design: .rounded))
        .foregroundColor(theme.textPrimary)
        .minimumScaleFactor(0.7)
        .lineLimit(1)

      progressBar

      HStack(spacing: 4) {
        Text(entry.snapshot.titleMonth)
          .font(.system(size: 10))
          .foregroundColor(theme.textSecondary)
          .lineLimit(1)
        Spacer(minLength: 2)
        Text(entry.hasLiveData ? entry.snapshot.safeMonthText : "—")
          .font(.system(size: 11, weight: .bold, design: .rounded))
          .foregroundColor(theme.textPrimary)
          .lineLimit(1)
      }

      HStack(spacing: 4) {
        Image(systemName: "plus")
          .font(.system(size: 10, weight: .bold))
        Text(entry.snapshot.quickAddLabel)
          .font(.system(size: 11, weight: .bold))
          .lineLimit(1)
      }
      .foregroundColor(theme.onAccent)
      .frame(maxWidth: .infinity)
      .padding(.vertical, 5)
      .background(theme.accent)
      .clipShape(Capsule())
    }
    .padding(14)
  }

  private var mediumLayout: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .center) {
        HStack(spacing: 5) {
          Circle()
            .fill(theme.accent)
            .frame(width: 7, height: 7)
          Text("FinCouple")
            .font(.system(size: 12, weight: .bold, design: .rounded))
            .foregroundColor(theme.textSecondary)
          if entry.snapshot.privacyMasked {
            Image(systemName: "eye.slash.fill")
              .font(.system(size: 10))
              .foregroundColor(theme.textSecondary)
          }
        }
        Spacer()
        Link(destination: URL(string: "fincouple://quick-add")!) {
          HStack(spacing: 4) {
            Image(systemName: "plus")
              .font(.system(size: 10, weight: .bold))
            Text(entry.snapshot.quickAddLabel)
              .font(.system(size: 12, weight: .bold))
          }
          .foregroundColor(theme.onAccent)
          .padding(.horizontal, 11)
          .padding(.vertical, 5)
          .background(theme.accent)
          .clipShape(Capsule())
        }
      }

      HStack(alignment: .bottom, spacing: 12) {
        VStack(alignment: .leading, spacing: 2) {
          Text(entry.snapshot.titleToday)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(theme.textSecondary)
            .lineLimit(1)
          Text(entry.hasLiveData ? entry.snapshot.safeTodayText : "—")
            .font(.system(size: 26, weight: .heavy, design: .rounded))
            .foregroundColor(theme.textPrimary)
            .minimumScaleFactor(0.75)
            .lineLimit(1)
        }
        Spacer()
        VStack(alignment: .trailing, spacing: 2) {
          Text(entry.snapshot.titleMonth)
            .font(.system(size: 11, weight: .medium))
            .foregroundColor(theme.textSecondary)
            .lineLimit(1)
          Text(entry.hasLiveData ? entry.snapshot.safeMonthText : "—")
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundColor(theme.textPrimary)
            .lineLimit(1)
        }
      }

      progressBar

      HStack(spacing: 10) {
        VStack(alignment: .leading, spacing: 1) {
          Text(entry.snapshot.coupleStatusLabel)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(theme.textSecondary)
            .lineLimit(1)
          Text(entry.hasLiveData ? entry.snapshot.coupleStatusAmount : "—")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(theme.textPrimary)
            .lineLimit(1)
        }
        Spacer(minLength: 4)
        VStack(alignment: .trailing, spacing: 1) {
          Text(entry.snapshot.jointLabel)
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(theme.textSecondary)
            .lineLimit(1)
          Text(entry.hasLiveData ? entry.snapshot.jointAmount : "—")
            .font(.system(size: 13, weight: .bold, design: .rounded))
            .foregroundColor(theme.textPrimary)
            .lineLimit(1)
        }
      }
      .padding(.horizontal, 10)
      .padding(.vertical, 7)
      .background(theme.card)
      .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
    .padding(14)
  }

  private var progressBar: some View {
    GeometryReader { geo in
      let ratio = CGFloat(min(max(entry.snapshot.safeRatio, 0), 1))
      ZStack(alignment: .leading) {
        Capsule().fill(theme.track)
        Capsule()
          .fill(barColor)
          .frame(width: max(6, geo.size.width * ratio))
      }
    }
    .frame(height: 6)
  }
}

// MARK: - Widget Definition

@main
struct FinCoupleWidget: Widget {
  let kind = "FinCoupleWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: FinCoupleProvider()) { entry in
      if #available(iOS 17.0, *) {
        FinCoupleWidgetContainerView(entry: entry)
      } else {
        FinCoupleWidgetLegacyView(entry: entry)
      }
    }
    .configurationDisplayName("FinCouple")
    .description("Budget libero di oggi, bilancio di coppia e spesa rapida.")
    .supportedFamilies([.systemSmall, .systemMedium])
    .contentMarginsDisabled()
  }
}

@available(iOS 17.0, *)
private struct FinCoupleWidgetContainerView: View {
  @Environment(\.colorScheme) private var colorScheme
  let entry: FinCoupleEntry

  var body: some View {
    let theme = WidgetTheme.resolve(palette: entry.snapshot.paletteName, scheme: colorScheme)
    FinCoupleWidgetView(entry: entry)
      .containerBackground(for: .widget) {
        theme.bg
      }
  }
}

private struct FinCoupleWidgetLegacyView: View {
  @Environment(\.colorScheme) private var colorScheme
  let entry: FinCoupleEntry

  var body: some View {
    let theme = WidgetTheme.resolve(palette: entry.snapshot.paletteName, scheme: colorScheme)
    ZStack {
      theme.bg
      FinCoupleWidgetView(entry: entry)
    }
  }
}
