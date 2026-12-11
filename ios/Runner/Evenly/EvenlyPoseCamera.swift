import AVFoundation
import Flutter
import MLKitPoseDetection
import MLKitPoseDetectionAccurate
import MLKitVision
import UIKit

/// Evenly AI koçu için iOS kamera + poz algılama köprüsü.
/// Android'deki EvenlyPoseCamera.kt'nin karşılığıdır; kanal adları ve veri
/// sözleşmesi aynıdır, değerlendirme mantığının tamamı Dart motorundadır.
///
/// Veri sözleşmesi (v1), Dart'taki PoseFrame.decode ile aynı:
///  [version, timestampMs, imageWidth, imageHeight, flags(bit0=ön kamera), poseFound,
///   x0, y0, z0, v0, ..., x32, y32, z32, v32]
/// x,y dik (portre) analiz görüntüsünde piksel cinsindendir ve AYNALANMAMIŞTIR.
/// Poz yoksa yalnızca 6 sayılık başlık gönderilir.
///
/// Görüntüler cihazdan çıkmaz ve kaydedilmez.
///
/// DURUM: Mac'te derlenip iPhone'a kuruldu (c1d1c5f). Kesinti/arka plan ve
/// paylaşım eklemeleri (2026-12-12) Windows'ta yazıldı, henüz derlenmedi.
/// Bkz. docs/coach/IOS_BRIDGE.md.
final class EvenlyPoseCamera: NSObject, FlutterStreamHandler, AVCaptureVideoDataOutputSampleBufferDelegate {
    static let methodChannel = "com.breathflow.app/evenly_pose"
    static let eventChannel = "com.breathflow.app/evenly_pose_frames"
    static let previewViewType = "com.breathflow.app/evenly_pose_preview"
    private static let protocolVersion = 1.0
    private static let header = 6

    /// ML Kit landmark sırası (Android'deki landmarkType 0...32 ile aynı).
    static let landmarkOrder: [PoseLandmarkType] = [
        .nose, .leftEyeInner, .leftEye, .leftEyeOuter, .rightEyeInner, .rightEye, .rightEyeOuter,
        .leftEar, .rightEar, .mouthLeft, .mouthRight,
        .leftShoulder, .rightShoulder, .leftElbow, .rightElbow, .leftWrist, .rightWrist,
        .leftPinkyFinger, .rightPinkyFinger, .leftIndexFinger, .rightIndexFinger, .leftThumb, .rightThumb,
        .leftHip, .rightHip, .leftKnee, .rightKnee, .leftAnkle, .rightAnkle,
        .leftHeel, .rightHeel, .leftToe, .rightToe,
    ]

    let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "evenly.pose.session")
    private let videoQueue = DispatchQueue(label: "evenly.pose.video")
    private var sink: FlutterEventSink?
    private var detector: PoseDetector?
    private var frontCamera = true
    private var running = false
    private var busy = false
    /// Oturumun açık olması gerekiyor mu (Dart "start" dedi, "stop" demedi)?
    /// Kesinti/çalışma hatası sonrası yeniden başlatma buna bakar.
    private var wanted = false
    private var accurateModel = false
    private var restartAttempts = 0

    /// Ekrandaki önizleme (platform görünümü); iskelet de burada çizilir.
    weak var preview: EvenlyPosePreviewView?
    /// Son açılan kameranın ön kamera olup olmadığı (ana iş parçacığında güncellenir).
    private(set) var usingFront = true

    // basit ölçümler (Dart'a durum olarak gönderilir)
    private var framesProcessed = 0
    private var inferenceSumMs = 0.0
    private var lastStats = CACurrentMediaTime()

    init(messenger: FlutterBinaryMessenger) {
        super.init()
        FlutterMethodChannel(name: Self.methodChannel, binaryMessenger: messenger).setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
        FlutterEventChannel(name: Self.eventChannel, binaryMessenger: messenger).setStreamHandler(self)
        observeSession()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Kesintiler (arama, Siri, çoklu görev, arka plan) ve hatalar

    private func observeSession() {
        let nc = NotificationCenter.default
        nc.addObserver(self, selector: #selector(sessionInterrupted(_:)), name: .AVCaptureSessionWasInterrupted, object: session)
        nc.addObserver(self, selector: #selector(sessionInterruptionEnded(_:)), name: .AVCaptureSessionInterruptionEnded, object: session)
        nc.addObserver(self, selector: #selector(sessionRuntimeError(_:)), name: .AVCaptureSessionRuntimeError, object: session)
    }

    private func sendCamera(_ state: String, reason: String? = nil) {
        var m: [String: Any] = ["type": "camera", "state": state]
        if let r = reason { m["reason"] = r }
        DispatchQueue.main.async { [weak self] in self?.sink?(m) }
    }

    @objc private func sessionInterrupted(_ n: Notification) {
        var reason = "unknown"
        if let raw = n.userInfo?[AVCaptureSessionInterruptionReasonKey] as? Int,
           let r = AVCaptureSession.InterruptionReason(rawValue: raw) {
            switch r {
            case .videoDeviceNotAvailableInBackground: reason = "background"
            case .audioDeviceInUseByAnotherClient, .videoDeviceInUseByAnotherClient: reason = "inUseByAnotherClient"
            case .videoDeviceNotAvailableWithMultipleForegroundApps: reason = "multipleForegroundApps"
            case .videoDeviceNotAvailableDueToSystemPressure: reason = "systemPressure"
            @unknown default: reason = "other"
            }
        }
        videoQueue.async { [weak self] in self?.busy = false }
        sendCamera("interrupted", reason: reason)
    }

    @objc private func sessionInterruptionEnded(_ n: Notification) {
        // AVCaptureSession kesinti bitince kendiliğinden devam eder.
        sendCamera("resumed")
    }

    @objc private func sessionRuntimeError(_ n: Notification) {
        let err = n.userInfo?[AVCaptureSessionErrorKey] as? AVError
        NSLog("[EvenlyPoseCamera] runtime error: \(String(describing: err))")
        sendCamera("error", reason: err.map { "\($0.code.rawValue)" })
        // Medya servisleri sıfırlandıysa (ya da başka bir hata) bir kez yeniden dene.
        sessionQueue.async { [weak self] in
            guard let self = self, self.wanted, self.restartAttempts < 2 else { return }
            self.restartAttempts += 1
            if !self.session.isRunning { self.session.startRunning() }
            if self.session.isRunning {
                self.sendCamera("restarted")
            }
        }
    }

    // MARK: - Kanallar

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        sink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        sink = nil
        return nil
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "start":
            let args = call.arguments as? [String: Any]
            let front = (args?["lens"] as? String ?? "front") == "front"
            let accurate = args?["accurate"] as? Bool ?? false
            start(front: front, accurate: accurate, result: result)
        case "stop":
            stop()
            result(true)
        case "isSupported":
            result(true)
        case "shareFile":
            let args = call.arguments as? [String: Any]
            guard let path = args?["path"] as? String, FileManager.default.fileExists(atPath: path) else {
                result(false)
                return
            }
            shareFile(URL(fileURLWithPath: path), result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Kamera

    /// Geliştirici landmark kaydını iOS paylaşım sayfasıyla dışa aktarır.
    private func shareFile(_ url: URL, result: @escaping FlutterResult) {
        DispatchQueue.main.async {
            guard let root = UIApplication.shared.connectedScenes
                .compactMap({ ($0 as? UIWindowScene)?.keyWindow?.rootViewController }).first else {
                result(false)
                return
            }
            var top = root
            while let p = top.presentedViewController { top = p }
            let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            if let pop = vc.popoverPresentationController {
                pop.sourceView = top.view
                pop.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 1, height: 1)
            }
            top.present(vc, animated: true)
            result(true)
        }
    }

    private func start(front: Bool, accurate: Bool, result: @escaping FlutterResult) {
        wanted = true
        restartAttempts = 0
        accurateModel = accurate
        let options: CommonPoseDetectorOptions
        if accurate {
            let o = AccuratePoseDetectorOptions()
            o.detectorMode = .stream
            options = o
        } else {
            let o = PoseDetectorOptions()
            o.detectorMode = .stream
            options = o
        }
        detector = PoseDetector.poseDetector(options: options)

        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            do {
                let usedFront = try self.configure(front: front)
                self.session.startRunning()
                self.videoQueue.async {
                    self.frontCamera = usedFront
                    self.running = true
                    self.busy = false
                    self.framesProcessed = 0
                    self.inferenceSumMs = 0
                    self.lastStats = CACurrentMediaTime()
                }
                DispatchQueue.main.async {
                    self.usingFront = usedFront
                    self.preview?.attach(session: self.session, front: usedFront)
                    // textureId sözleşmesi korunur (0 = native görünüm).
                    result(["textureId": 0, "front": usedFront, "accurate": accurate])
                }
            } catch {
                NSLog("[EvenlyPoseCamera] start failed: \(error)")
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
        for output in session.outputs { session.removeOutput(output) }
        if session.canSetSessionPreset(.vga640x480) { session.sessionPreset = .vga640x480 }

        let wanted: AVCaptureDevice.Position = front ? .front : .back
        let other: AVCaptureDevice.Position = front ? .back : .front
        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: wanted)
            ?? AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: other)
            ?? AVCaptureDevice.default(for: .video)
        else {
            throw NSError(domain: "EvenlyPoseCamera", code: 1, userInfo: [NSLocalizedDescriptionKey: "no camera"])
        }
        let input = try AVCaptureDeviceInput(device: device)
        guard session.canAddInput(input) else {
            throw NSError(domain: "EvenlyPoseCamera", code: 2, userInfo: [NSLocalizedDescriptionKey: "cannot add input"])
        }
        session.addInput(input)

        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.alwaysDiscardsLateVideoFrames = true
        output.setSampleBufferDelegate(self, queue: videoQueue)
        guard session.canAddOutput(output) else {
            throw NSError(domain: "EvenlyPoseCamera", code: 3, userInfo: [NSLocalizedDescriptionKey: "cannot add output"])
        }
        session.addOutput(output)

        // Analiz görüntüsü dik (portre) ve aynasız gelsin: koordinatlar anatomik kalır.
        if let conn = output.connection(with: .video) {
            if conn.isVideoOrientationSupported { conn.videoOrientation = .portrait }
            if conn.isVideoMirroringSupported {
                conn.automaticallyAdjustsVideoMirroring = false
                conn.isVideoMirrored = false
            }
        }
        return device.position == .front
    }

    func stop() {
        wanted = false
        videoQueue.async { [weak self] in
            self?.running = false
            self?.busy = false
        }
        sessionQueue.async { [weak self] in
            guard let self = self else { return }
            if self.session.isRunning { self.session.stopRunning() }
        }
        DispatchQueue.main.async { [weak self] in
            self?.preview?.clearSkeleton()
        }
    }

    // MARK: - Analiz

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard running, !busy, let detector = detector, let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        busy = true
        defer { busy = false }
        let w = CVPixelBufferGetWidth(pixels)
        let h = CVPixelBufferGetHeight(pixels)
        let tMs = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer)) * 1000
        let image = VisionImage(buffer: sampleBuffer)
        image.orientation = .up // bağlantı görüntüyü zaten dik veriyor
        let started = CACurrentMediaTime()
        let poses: [Pose]
        do {
            poses = try detector.results(in: image)
        } catch {
            NSLog("[EvenlyPoseCamera] pose failed: \(error)")
            return
        }
        inferenceSumMs += (CACurrentMediaTime() - started) * 1000
        framesProcessed += 1
        let pose = poses.first
        emit(pack(pose, tMs: tMs, w: w, h: h))
        draw(pose, w: w, h: h)
        maybeSendStats()
    }

    private func pack(_ pose: Pose?, tMs: Double, w: Int, h: Int) -> [Double] {
        var out = [Self.protocolVersion, tMs.rounded(), Double(w), Double(h), frontCamera ? 1 : 0, pose == nil ? 0 : 1]
        guard let pose = pose else { return out }
        out.reserveCapacity(Self.header + Self.landmarkOrder.count * 4)
        for type in Self.landmarkOrder {
            let lm = pose.landmark(ofType: type)
            out.append(Double(lm.position.x))
            out.append(Double(lm.position.y))
            out.append(Double(lm.position.z))
            out.append(Double(lm.inFrameLikelihood))
        }
        return out
    }

    private func draw(_ pose: Pose?, w: Int, h: Int) {
        var pts = [CGPoint?](repeating: nil, count: Self.landmarkOrder.count)
        if let pose = pose {
            for (i, type) in Self.landmarkOrder.enumerated() {
                let lm = pose.landmark(ofType: type)
                if lm.inFrameLikelihood >= 0.5 { pts[i] = CGPoint(x: lm.position.x, y: lm.position.y) }
            }
        }
        let front = frontCamera
        DispatchQueue.main.async { [weak self] in
            self?.preview?.drawSkeleton(pts, imageSize: CGSize(width: w, height: h), mirrored: front)
        }
    }

    private func emit(_ data: [Double]) {
        let bytes = data.withUnsafeBufferPointer { Data(buffer: $0) }
        let typed = FlutterStandardTypedData(float64: bytes)
        DispatchQueue.main.async { [weak self] in self?.sink?(typed) }
    }

    private func maybeSendStats() {
        let now = CACurrentMediaTime()
        let dt = now - lastStats
        guard dt >= 2, framesProcessed > 0 else { return }
        let fps = Double(framesProcessed) / dt
        let inf = inferenceSumMs / Double(framesProcessed)
        framesProcessed = 0
        inferenceSumMs = 0
        lastStats = now
        DispatchQueue.main.async { [weak self] in
            self?.sink?(["type": "stats", "fps": fps, "inferenceMs": inf])
        }
    }
}

// MARK: - Önizleme (platform görünümü)

/// Kamera önizlemesi + iskelet. Android'deki EvenlyPosePreview karşılığı:
/// görüntü sığdırılır (kırpılmaz), ön kamerada ayna gibi gösterilir.
final class EvenlyPosePreviewView: UIView {
    private let previewLayer = AVCaptureVideoPreviewLayer()
    private let bones = CAShapeLayer()
    private let joints = CAShapeLayer()
    private var smoothed = [CGPoint?](repeating: nil, count: 33)

    /// Kemik bağlantıları (ML Kit landmark indeksleri).
    private static let pairs: [(Int, Int)] = [
        (11, 12), (11, 23), (12, 24), (23, 24),
        (11, 13), (13, 15), (12, 14), (14, 16),
        (23, 25), (25, 27), (24, 26), (26, 28),
        (27, 29), (29, 31), (27, 31), (28, 30), (30, 32), (28, 32),
        (7, 2), (2, 0), (0, 5), (5, 8),
    ]

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        previewLayer.videoGravity = .resizeAspect
        layer.addSublayer(previewLayer)
        for l in [bones, joints] {
            l.strokeColor = UIColor(red: 0.74, green: 0.82, blue: 0.95, alpha: 1).cgColor
            l.lineCap = .round
            layer.addSublayer(l)
        }
        bones.lineWidth = 3
        bones.fillColor = UIColor.clear.cgColor
        joints.lineWidth = 0
        joints.fillColor = UIColor.white.cgColor
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmaz") }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
        bones.frame = bounds
        joints.frame = bounds
    }

    func attach(session: AVCaptureSession, front: Bool) {
        previewLayer.session = session
        if let conn = previewLayer.connection {
            if conn.isVideoOrientationSupported { conn.videoOrientation = .portrait }
            if conn.isVideoMirroringSupported {
                conn.automaticallyAdjustsVideoMirroring = false
                conn.isVideoMirrored = front
            }
        }
        smoothed = [CGPoint?](repeating: nil, count: 33)
    }

    func clearSkeleton() {
        bones.path = nil
        joints.path = nil
        smoothed = [CGPoint?](repeating: nil, count: 33)
    }

    func drawSkeleton(_ pts: [CGPoint?], imageSize: CGSize, mirrored: Bool) {
        guard imageSize.width > 0, imageSize.height > 0 else { return }
        // .resizeAspect ile aynı sığdırma dikdörtgeni
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let fit = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(x: (bounds.width - fit.width) / 2, y: (bounds.height - fit.height) / 2)
        var screen = [CGPoint?](repeating: nil, count: pts.count)
        for (i, p) in pts.enumerated() {
            guard let p = p else {
                smoothed[i] = nil
                continue
            }
            let x = mirrored ? origin.x + fit.width - p.x * scale : origin.x + p.x * scale
            let target = CGPoint(x: x, y: origin.y + p.y * scale)
            // ekrandaki titreşimi azaltan basit yumuşatma (analiz verisini etkilemez)
            if let s = smoothed[i] {
                smoothed[i] = CGPoint(x: s.x + (target.x - s.x) * 0.5, y: s.y + (target.y - s.y) * 0.5)
            } else {
                smoothed[i] = target
            }
            screen[i] = smoothed[i]
        }
        let b = UIBezierPath()
        for (a, c) in Self.pairs {
            guard a < screen.count, c < screen.count, let p = screen[a], let q = screen[c] else { continue }
            b.move(to: p)
            b.addLine(to: q)
        }
        let j = UIBezierPath()
        for p in screen.compactMap({ $0 }) {
            j.append(UIBezierPath(arcCenter: p, radius: 4, startAngle: 0, endAngle: .pi * 2, clockwise: true))
        }
        bones.path = b.cgPath
        joints.path = j.cgPath
    }
}

final class EvenlyPosePreview: NSObject, FlutterPlatformView {
    private let host = EvenlyPosePreviewView(frame: .zero)
    init(camera: EvenlyPoseCamera) {
        super.init()
        camera.preview = host
        // Kamera görünümden önce başlatıldıysa oturumu hemen bağla.
        if camera.session.isRunning { host.attach(session: camera.session, front: camera.usingFront) }
    }

    func view() -> UIView { host }
}

final class EvenlyPosePreviewFactory: NSObject, FlutterPlatformViewFactory {
    private let camera: EvenlyPoseCamera
    init(camera: EvenlyPoseCamera) {
        self.camera = camera
        super.init()
    }

    func create(withFrame frame: CGRect, viewIdentifier viewId: Int64, arguments args: Any?) -> FlutterPlatformView {
        EvenlyPosePreview(camera: camera)
    }

    func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
        FlutterStandardMessageCodec.sharedInstance()
    }
}
