import Flutter
import PDFKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var pdfPages: PdfPages?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    pdfPages = PdfPages(messenger: engineBridge.applicationRegistrar.messenger())
  }
}

/// Draws PDF pages with iOS's own PDFKit, for lib/core/files/pdf_screen.dart. PdfPages.kt is the
/// Android side.
class PdfPages {
  private var open: [Int: PDFDocument] = [:]
  private var lastId = 0
  private let worker = DispatchQueue(label: "lamaerp.pdf")

  init(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: "lamaerp/pdf", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else { return }
      self.worker.async {
        let answer = self.handle(call)
        DispatchQueue.main.async { result(answer) }
      }
    }
  }

  private func handle(_ call: FlutterMethodCall) -> Any? {
    let failed = FlutterError(code: "pdf", message: "The file could not be read.", details: nil)
    switch call.method {
    case "open":
      guard let data = (call.arguments as? FlutterStandardTypedData)?.data,
        let document = PDFDocument(data: data), !document.isLocked
      else { return failed }
      let shapes = (0..<document.pageCount).map { index -> Double in
        guard let size = document.page(at: index).map(Self.size), size.width > 0 else { return 1.414 }
        return Double(size.height / size.width)
      }
      lastId += 1
      open[lastId] = document
      return ["id": lastId, "shapes": shapes] as [String: Any]
    case "draw":
      guard let arguments = call.arguments as? [String: Any],
        let id = arguments["id"] as? Int, let index = arguments["page"] as? Int, let width = arguments["width"] as? Int,
        let page = open[id]?.page(at: index)
      else { return failed }
      let size = Self.size(page)
      guard size.width > 0 else { return failed }
      let height = min(CGFloat(width) * size.height / size.width, 6000)
      guard let png = page.thumbnail(of: CGSize(width: CGFloat(width), height: height), for: .cropBox).pngData()
      else { return failed }
      return FlutterStandardTypedData(bytes: png)
    case "close":
      if let id = call.arguments as? Int { open[id] = nil }
      return nil
    default:
      return FlutterMethodNotImplemented
    }
  }

  /// As it is seen: a page can be stored sideways.
  private static func size(_ page: PDFPage) -> CGSize {
    let box = page.bounds(for: .cropBox).size
    return page.rotation % 180 == 0 ? box : CGSize(width: box.height, height: box.width)
  }
}
