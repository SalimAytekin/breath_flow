import AVFoundation
import Flutter
import ImageIO
import UIKit

/// Gelişim fotoğrafı kamerası. Koç kamerasından (EvenlyPoseCamera) ayrıdır:
/// poz algılama ve iskelet yoktur, tek işi önizleme göstermek ve istenince bir
/// kare kaydetmektir. Android karşılığı: EvenlyPhotoCamera.kt (aynı kanal).
///
/// Fotoğraf, Dart'ın verdiği yola (yalnız cihazda kalan, yedeğe girmeyen
/// klasör, bkz. device_only_store.dart) yazılır; Fotoğraflar uygulamasına
/// eklenmez, hiçbir yere gönderilmez. Kare yeniden sıkıştırıldığı için dosyada
/// çekim bilgisi (EXIF) bulunmaz; telefon kilitliyken dosya şifrelidir.
///
/// Kanal: start{lens} → {front}, capture{path} → true, stop.
///
/// DURUM (2026-12-25): Linux'ta yazıldı, henüz derlenmedi ve iPhone'da denenmedi.
final class EvenlyPhotoCamera: NSObject, AVCapturePhotoCaptureDelegate {
    static let methodChannel = "com.breathflow.app/evenly_photo"
    static let previewViewType = "com.breathflow.app/evenly_photo_preview"
    /// Kaydedilen fotoğrafın yüksekliği; genişliği 3:4 oranındadır.
    private static let height = 1600
    private static let quality: CGFloat = 0.88

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "evenly.photo.session")

    /// Süren çekim (yalnız ana iş parçacığında okunur ve yazılır).
    private var pending: (path: String, result: FlutterResult)?
    weak var preview: EvenlyPhotoPreviewView?

    init(messenger: FlutterBinaryMessenger) {
        super.init()
        FlutterMethodChannel(name: Self.methodChannel, binaryMessenger: messenger).setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any]
        switch call.method {
        case "start":
            // Ekran kapanırken yarım kalmış bir çekim yenisini engellemesin.
            pending?.result(FlutterError(code: "STOPPED", message: "restarted", details: nil))
            pending = nil
            start(front: (args?["lens"] as? String ?? "front") == "front", result: result)
        case "capture":
            guard let path = args?["path"] as? String else {
                result(FlutterError(code: "NO_PATH", message: "path missing", details: nil))
                return
            }
            capture(path, result: result)
        case "stop":
            stop()
            result(true)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func start(front: Bool, result: @escaping FlutterResult) {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            do {
                let usedFront = try self.configure(front: front)
                if !self.session.isRunning { self.session.startRunning() }
                DispatchQueue.main.async {
                    self.preview?.attach(session: self.session)
                    result(["front": usedFront])
                }
            } catch {
                NSLog("[EvenlyPhotoCamera] start failed: \(error)")
                DispatchQueue.main.async {
                    result(FlutterError(code: "CAMERA_START", message: error.localizedDescription, details: nil))
                }
            }
        }
    }

    /// Oturumu kurar. İstenen kamera yoksa diğerine geçer; kullanılan kameranın
    /// ön kamera olup olmadığını döndürür.
    private func configure(front: Bool) throws -> Bool {
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        for input in session.inputs { session.removeInput(input) }
        for o in session.outputs { session.removeOutput(o) }
        if session.canSetSessionPreset(.photo) { session.sessionPreset = .photo }

        let wanted: AVCaptureDevice.Position = front ? .front : .back
        let other: AVCaptureDevice.Position = front ? .back : .front
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: wanted)
            ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: other)
        else { throw Self.failure(1, "no camera") }
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else { throw Self.failure(2, "cannot add input") }
        session.addInput(input)
        guard session.canAddOutput(output) else { throw Self.failure(3, "cannot add output") }
        session.addOutput(output)

        // Dik ve aynasız kaydedilir: ön ve arka kamerayla çekilenler karşılaştırılabilsin.
        if let conn = output.connection(with: .video) {
            if conn.isVideoOrientationSupported { conn.videoOrientation = .portrait }
            if conn.isVideoMirroringSupported {
                conn.automaticallyAdjustsVideoMirroring = false
                conn.isVideoMirrored = false
            }
        }
        return device.position == .front
    }

    private static func failure(_ code: Int, _ text: String) -> NSError {
        NSError(domain: "EvenlyPhotoCamera", code: code, userInfo: [NSLocalizedDescriptionKey: text])
    }

    private func capture(_ path: String, result: @escaping FlutterResult) {
        guard pending == nil else {
            result(FlutterError(code: "BUSY", message: "capture in progress", details: nil))
            return
        }
        pending = (path, result)
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            // Oturum kesildiyse (arama, arka plan) çekim istenmez: AVFoundation istisna atar.
            guard self.session.isRunning, let conn = self.output.connection(with: .video), conn.isActive, conn.isEnabled else {
                self.finish(Self.failure(4, "session not running"))
                return
            }
            let settings = self.output.availablePhotoCodecTypes.contains(.jpeg)
                ? AVCapturePhotoSettings(format: [AVVideoCodecKey: AVVideoCodecType.jpeg])
                : AVCapturePhotoSettings()
            self.output.capturePhoto(with: settings, delegate: self)
        }
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        if let error = error {
            finish(error)
            return
        }
        guard let data = photo.fileDataRepresentation() else {
            finish(Self.failure(5, "no photo data"))
            return
        }
        DispatchQueue.main.async { [weak self] in
            guard let self = self, let path = self.pending?.path else { return }
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    try Self.save(data, to: URL(fileURLWithPath: path))
                    self.finish(nil)
                } catch {
                    self.finish(error)
                }
            }
        }
    }

    /// Dik, aynasız, 3:4 ve en çok `height` yüksekliğinde JPEG.
    private static func save(_ data: Data, to url: URL) throws {
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: height,
        ]
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let full = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
        else { throw failure(6, "cannot read photo") }
        let w = CGFloat(full.width), h = CGFloat(full.height)
        let cw = min(w, (h * 3 / 4).rounded()), ch = min(h, (w * 4 / 3).rounded())
        let rect = CGRect(x: ((w - cw) / 2).rounded(), y: ((h - ch) / 2).rounded(), width: cw, height: ch)
        guard let cropped = full.cropping(to: rect),
              let jpeg = UIImage(cgImage: cropped).jpegData(compressionQuality: quality)
        else { throw failure(7, "cannot encode photo") }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try jpeg.write(to: url, options: [.atomic, .completeFileProtection])
    }

    private func finish(_ error: Error?) {
        DispatchQueue.main.async { [weak self] in
            guard let p = self?.pending else { return }
            self?.pending = nil
            if let error = error {
                NSLog("[EvenlyPhotoCamera] capture failed: \(error)")
                p.result(FlutterError(code: "CAPTURE", message: error.localizedDescription, details: nil))
            } else {
                p.result(true)
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.session.isRunning { self.session.stopRunning() }
        }
    }
}

// MARK: - Önizleme (platform görünümü)

/// Kırpılmayan önizleme: Flutter bu görünüme zaten 3:4 bir yer ayırır. Ön kamera
/// ayna gibi gösterilir (AVCaptureVideoPreviewLayer'ın kendi davranışı).
final class EvenlyPhotoPreviewView: UIView {
    private let previewLayer = AVCaptureVideoPreviewLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        clipsToBounds = true
        previewLayer.videoGravity = .resizeAspectFill
        layer.addSublayer(previewLayer)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmaz") }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewLayer.frame = bounds
        CATransaction.commit()
    }

    func attach(session: AVCaptureSession) {
        previewLayer.session = session
        if let conn = previewLayer.connection, conn.isVideoOrientationSupported { conn.videoOrientation = .portrait }
    }
}

final class EvenlyPhotoPreviewFactory: NSObject, FlutterPlatformViewFactory {
    private let camera: EvenlyPhotoCamera
    init(camera: EvenlyPhotoCamera) {
        self.camera = camera
        super.init()
    }

    func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
        let v = EvenlyPhotoPreviewView(frame: frame)
        camera.preview = v
        return EvenlyPhotoPlatformView(v)
    }
}

final class EvenlyPhotoPlatformView: NSObject, FlutterPlatformView {
    private let content: EvenlyPhotoPreviewView
    init(_ content: EvenlyPhotoPreviewView) {
        self.content = content
        super.init()
    }

    func view() -> UIView { content }
}
