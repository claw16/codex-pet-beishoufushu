import AppKit
import Foundation

private let quoteInterval: TimeInterval = 60
private let minimumTextWidth: CGFloat = 86
private let maximumTextWidth: CGFloat = 270
private let defaultQuotes = [
    "没事，我背着手看着呢。",
    "今天的事，今天再说。",
    "先别急，负鼠正在思考。",
    "看起来很忙，其实是在发呆。",
    "我不说话，但我都知道。",
    "这点小事，交给明天的你。",
    "背手不是高冷，是在憋笑。",
    "事情会过去，负鼠会一直背手。",
    "不用解释，我大概懂了。",
    "歇一会儿，代码也不会跑掉。"
]

private struct QuoteFile: Decodable {
    let quotes: [String]
}

private func quoteFileURL() -> URL {
    let arguments = CommandLine.arguments
    if let index = arguments.firstIndex(of: "--quotes"), arguments.indices.contains(index + 1) {
        return URL(fileURLWithPath: arguments[index + 1])
    }
    return URL(fileURLWithPath: (NSHomeDirectory() as NSString)
        .appendingPathComponent(".codex/beishoufushu-dialogue/dialogue-quotes.json"))
}

private func loadQuotes() -> [String] {
    guard let data = try? Data(contentsOf: quoteFileURL()),
          let parsed = try? JSONDecoder().decode(QuoteFile.self, from: data) else {
        return defaultQuotes
    }
    let cleaned = parsed.quotes.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
    return cleaned.isEmpty ? defaultQuotes : cleaned
}

final class DialogueView: NSView {
    let quoteLabel = NSTextField(wrappingLabelWithString: "")
    private let closeButton = NSButton(title: "x", target: nil, action: nil)

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
        layer?.cornerRadius = 12
        layer?.backgroundColor = NSColor(calibratedWhite: 1, alpha: 0.96).cgColor
        layer?.shadowColor = NSColor.black.cgColor
        layer?.shadowOpacity = 0.18
        layer?.shadowRadius = 12
        layer?.shadowOffset = CGSize(width: 0, height: -3)

        quoteLabel.font = .systemFont(ofSize: 15, weight: .medium)
        quoteLabel.textColor = NSColor(calibratedRed: 0.16, green: 0.17, blue: 0.18, alpha: 1)
        quoteLabel.alignment = .right
        quoteLabel.lineBreakMode = .byWordWrapping
        quoteLabel.maximumNumberOfLines = 3
        quoteLabel.translatesAutoresizingMaskIntoConstraints = false
        addSubview(quoteLabel)

        closeButton.bezelStyle = .inline
        closeButton.isBordered = false
        closeButton.font = .systemFont(ofSize: 18, weight: .regular)
        closeButton.contentTintColor = NSColor(calibratedWhite: 0.4, alpha: 1)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.target = self
        closeButton.action = #selector(close)
        addSubview(closeButton)

        NSLayoutConstraint.activate([
            quoteLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 18),
            quoteLabel.trailingAnchor.constraint(equalTo: closeButton.leadingAnchor, constant: -8),
            quoteLabel.topAnchor.constraint(equalTo: topAnchor, constant: 18),
            quoteLabel.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -18),
            closeButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -8),
            closeButton.topAnchor.constraint(equalTo: topAnchor, constant: 5),
            closeButton.widthAnchor.constraint(equalToConstant: 24),
            closeButton.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    required init?(coder: NSCoder) { nil }

    @objc private func close() { NSApplication.shared.terminate(nil) }

    override func mouseDown(with event: NSEvent) { window?.performDrag(with: event) }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var panel: NSPanel!
    private var quotes = loadQuotes()
    private var quoteIndex = 0
    private var timer: Timer?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let screen = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let size = NSSize(width: 180, height: 64)
        let origin = NSPoint(x: screen.maxX - size.width - 36, y: screen.minY + 132)
        panel = NSPanel(contentRect: NSRect(origin: origin, size: size),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.isMovableByWindowBackground = true
        panel.contentView = DialogueView(frame: NSRect(origin: .zero, size: size))
        showNextQuote()
        panel.orderFrontRegardless()
        timer = Timer.scheduledTimer(withTimeInterval: quoteInterval, repeats: true) { [weak self] _ in
            self?.reloadAndShowNextQuote()
        }
    }

    private func reloadAndShowNextQuote() {
        quotes = loadQuotes()
        quoteIndex = quoteIndex % quotes.count
        showNextQuote()
    }

    private func showNextQuote() {
        guard !quotes.isEmpty, let view = panel.contentView as? DialogueView else { return }
        let quote = quotes[quoteIndex]
        view.quoteLabel.stringValue = quote
        resizePanel(for: quote)
        quoteIndex = (quoteIndex + 1) % quotes.count
    }

    private func resizePanel(for quote: String) {
        let font = NSFont.systemFont(ofSize: 15, weight: .medium)
        let textBounds = (quote as NSString).boundingRect(
            with: NSSize(width: maximumTextWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: font]
        )
        let textWidth = min(maximumTextWidth, max(minimumTextWidth, ceil(textBounds.width)))
        let textHeight = max(20, ceil(textBounds.height))
        let size = NSSize(width: textWidth + 58, height: max(64, textHeight + 36))
        let frame = panel.frame
        panel.setFrame(
            NSRect(x: frame.maxX - size.width, y: frame.minY, width: size.width, height: size.height),
            display: true,
            animate: true
        )
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.setActivationPolicy(.accessory)
app.delegate = delegate
app.run()
