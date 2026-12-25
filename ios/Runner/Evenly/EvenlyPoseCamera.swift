import AVFoundation
import Flutter
import MLKitPoseDetection
import MLKitPoseDetectionAccurate
import MLKitVision
import UIKit
#if canImport(MediaPipeTasksVision)
import MediaPipeTasksVision
#endif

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
    /// Seçiliyse ML Kit yerine bu çalışır (yalnız videoQueue'da kullanılır).
    private var mediaPipe: MediaPipePose?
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

    // ekrandaki iskelet (videoQueue'da, sırayla)
    private static let holdAfterLoss = 0.4
    private let smoother = LandmarkSmoother(count: 33)
    private let visibility = SkeletonVisibility(count: 33)
    private var lastPoseAt = -1.0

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
            start(front: front, accurate: accurate, mediaPipeModel: args?["mediapipe"] as? String, result: result)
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

    /// `mediaPipeModel`: indirilmiş modelin yolu (geliştirici menüsü). Açılamazsa
    /// ML Kit Base ile sürer; hangisinin çalıştığı sonuçta bildirilir.
    private func start(front: Bool, accurate: Bool, mediaPipeModel: String?, result: @escaping FlutterResult) {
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
            // Model açılması yarım saniyeyi bulabilir: ana iş parçacığında yapılmaz.
            let mp = mediaPipeModel.flatMap { MediaPipePose(modelPath: $0) }
            do {
                let usedFront = try self.configure(front: front)
                self.session.startRunning()
                self.videoQueue.async {
                    self.mediaPipe = mp
                    self.frontCamera = usedFront
                    self.running = true
                    self.busy = false
                    self.framesProcessed = 0
                    self.inferenceSumMs = 0
                    self.lastStats = CACurrentMediaTime()
                    self.lastPoseAt = -1
                    self.smoother.reset()
                    self.visibility.reset()
                }
                DispatchQueue.main.async {
                    self.usingFront = usedFront
                    self.preview?.attach(session: self.session, front: usedFront)
                    // textureId sözleşmesi korunur (0 = native görünüm).
                    result(["textureId": 0, "front": usedFront, "accurate": accurate, "mediapipe": mp != nil])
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
            // Model hâlâ açılıyor olabilir: kuyrukta ondan sonra bırakılır.
            self.videoQueue.async { [weak self] in
                self?.running = false
                self?.mediaPipe = nil
            }
        }
        DispatchQueue.main.async { [weak self] in
            self?.preview?.clearSkeleton()
        }
    }

    // MARK: - Analiz

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard running, !busy, let pixels = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        busy = true
        defer { busy = false }
        let w = CVPixelBufferGetWidth(pixels)
        let h = CVPixelBufferGetHeight(pixels)
        let tMs = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer)) * 1000
        let started = CACurrentMediaTime()
        let points: [Double]?
        do {
            if let mp = mediaPipe {
                points = try mp.detect(sampleBuffer, tMs: tMs, w: w, h: h)
            } else if let detector = detector {
                let image = VisionImage(buffer: sampleBuffer)
                image.orientation = .up // bağlantı görüntüyü zaten dik veriyor
                points = try detector.results(in: image).first.map(Self.points)
            } else {
                return
            }
        } catch {
            NSLog("[EvenlyPoseCamera] pose failed: \(error)")
            return
        }
        inferenceSumMs += (CACurrentMediaTime() - started) * 1000
        framesProcessed += 1
        let head: [Double] = [Self.protocolVersion, tMs.rounded(), Double(w), Double(h), frontCamera ? 1 : 0, points == nil ? 0 : 1]
        emit(head + (points ?? []))
        draw(points, w: w, h: h, tSec: tMs / 1000)
        maybeSendStats()
    }

    /// 33 × (x, y, z, v), landmarkOrder sırasıyla.
    private static func points(_ pose: Pose) -> [Double] {
        var out: [Double] = []
        out.reserveCapacity(landmarkOrder.count * 4)
        for type in landmarkOrder {
            let lm = pose.landmark(ofType: type)
            out.append(Double(lm.position.x))
            out.append(Double(lm.position.y))
            out.append(Double(lm.position.z))
            out.append(Double(lm.inFrameLikelihood))
        }
        return out
    }

    /// Yalnızca ekrandaki iskelet içindir; Dart'a giden veri (pack) ham kalır.
    /// - Konumlar One Euro ile yumuşatılır (Android'deki LandmarkSmoother ile aynı ayar).
    /// - Görünürlük eşiği histerezisli: 0,5 çevresinde yanıp sönmez.
    /// - Kadraj dışına taşan uzuv (ML Kit'in tahmini konumu) kesik çizgiyle çizilir.
    /// - Tek tük boş karede iskelet hemen silinmez.
    private func draw(_ points: [Double]?, w: Int, h: Int, tSec: Double) {
        let now = CACurrentMediaTime()
        guard let points = points else {
            if lastPoseAt >= 0, now - lastPoseAt < Self.holdAfterLoss { return }
            if lastPoseAt >= 0 {
                lastPoseAt = -1
                smoother.reset()
                visibility.reset()
                DispatchQueue.main.async { [weak self] in self?.preview?.clearSkeleton() }
            }
            return
        }
        lastPoseAt = now
        let n = Self.landmarkOrder.count
        var pts = [CGPoint](repeating: .zero, count: n)
        var likelihood = [Float](repeating: 0, count: n)
        for i in 0..<n {
            pts[i] = CGPoint(x: smoother.x(i, points[i * 4], tSec), y: smoother.y(i, points[i * 4 + 1], tSec))
            likelihood[i] = Float(points[i * 4 + 3])
        }
        let states = visibility.update(likelihood)
        let front = frontCamera
        DispatchQueue.main.async { [weak self] in
            self?.preview?.drawSkeleton(pts, states: states, imageSize: CGSize(width: w, height: h), mirrored: front)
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

// MARK: - MediaPipe (deneysel, geliştirici menüsü)

/// MediaPipe Pose Landmarker; Android'deki MediaPipePose.kt'nin karşılığı.
/// ML Kit ile aynı 33 nokta ve aynı sıra (BlazePose). Model dosyasını Dart
/// tarafı indirir. Paket Podfile'dan çıkarılırsa `init?` nil döner.
final class MediaPipePose {
    #if canImport(MediaPipeTasksVision)
    private let landmarker: PoseLandmarker
    private var lastMs = -1

    init?(modelPath: String) {
        let options = PoseLandmarkerOptions()
        options.baseOptions.modelAssetPath = modelPath
        options.runningMode = .video
        options.numPoses = 1
        do {
            landmarker = try PoseLandmarker(options: options)
        } catch {
            NSLog("[EvenlyPoseCamera] mediapipe open failed: \(error)")
            return nil
        }
    }

    /// Dik ve aynasız görüntüdeki pikseller: 33 × (x, y, z, v); kimse yoksa nil.
    ///
    /// `v` için "visibility" DEĞİL "presence" kullanılır: visibility vücudun
    /// arkasında kalan kol ve dizde 0,1'e düşer; motorun beklediği ML Kit
    /// inFrameLikelihood "nokta kadrajda mı" demektir, karşılığı presence'tır.
    func detect(_ buffer: CMSampleBuffer, tMs: Double, w: Int, h: Int) throws -> [Double]? {
        // Zaman damgası her karede artmalı; aksi hâlde MediaPipe hata verir.
        let t = max(Int(tMs), lastMs + 1)
        lastMs = t
        let result = try landmarker.detect(videoFrame: MPImage(sampleBuffer: buffer), timestampInMilliseconds: t)
        guard let pose = result.landmarks.first, pose.count >= 33 else { return nil }
        var out: [Double] = []
        out.reserveCapacity(33 * 4)
        for lm in pose.prefix(33) {
            out.append(Double(lm.x) * Double(w))
            out.append(Double(lm.y) * Double(h))
            out.append(Double(lm.z) * Double(w))
            out.append((lm.presence ?? lm.visibility)?.doubleValue ?? 0)
        }
        return out
    }
    #else
    init?(modelPath: String) { return nil }
    func detect(_ buffer: CMSampleBuffer, tMs: Double, w: Int, h: Int) throws -> [Double]? { nil }
    #endif
}

// MARK: - Ekrandaki iskelet: yumuşatma ve görünürlük

/// One Euro filtresi (Casiez, Roussel, Vogel; CHI 2012). Android'deki
/// OneEuroFilter.kt ile aynı ayarlar: durgunken güçlü yumuşatır, hızlanınca
/// gecikmeyi azaltır. Yalnızca ekrandaki çizim için kullanılır.
final class OneEuroFilter {
    private let minCutoff: Double
    private let beta: Double
    private let dCutoff: Double
    private var xPrev = 0.0
    private var dxPrev = 0.0
    private var tPrev = -1.0

    init(minCutoff: Double = 0.5, beta: Double = 0.03, dCutoff: Double = 1.0) {
        self.minCutoff = minCutoff
        self.beta = beta
        self.dCutoff = dCutoff
    }

    private func alpha(_ cutoff: Double, _ dt: Double) -> Double {
        let tau = 1.0 / (2 * Double.pi * cutoff)
        return 1.0 / (1.0 + tau / dt)
    }

    func filter(_ x: Double, _ t: Double) -> Double {
        if tPrev < 0 {
            xPrev = x; dxPrev = 0; tPrev = t
            return x
        }
        let dt = min(max(t - tPrev, 1e-3), 0.5)
        tPrev = t
        let dx = (x - xPrev) / dt
        let dxHat = alpha(dCutoff, dt) * dx + (1 - alpha(dCutoff, dt)) * dxPrev
        let a = alpha(minCutoff + beta * abs(dxHat), dt)
        let xHat = a * x + (1 - a) * xPrev
        xPrev = xHat
        dxPrev = dxHat
        return xHat
    }
}

/// 33 landmark × (x, y) için filtre takımı.
final class LandmarkSmoother {
    private let count: Int
    private var fx: [OneEuroFilter]
    private var fy: [OneEuroFilter]

    init(count: Int) {
        self.count = count
        fx = (0..<count).map { _ in OneEuroFilter() }
        fy = (0..<count).map { _ in OneEuroFilter() }
    }

    func reset() {
        fx = (0..<count).map { _ in OneEuroFilter() }
        fy = (0..<count).map { _ in OneEuroFilter() }
    }

    func x(_ i: Int, _ v: Double, _ t: Double) -> Double { fx[i].filter(v, t) }
    func y(_ i: Int, _ v: Double, _ t: Double) -> Double { fy[i].filter(v, t) }
}

/// Eklem çizim durumu: görünür (düz), tahmini (kesik) ya da çizilmez.
enum JointState: UInt8 { case hidden = 0, estimated = 1, solid = 2 }

/// İskeletin kemikleri ve görünürlük kararı.
/// - inFrameLikelihood ("noktanın görüntü içinde olma olasılığı") önce yumuşatılır,
///   sonra histerezisle karar verilir: 0,5'te görünür olur, 0,3'ün altında kaybolur.
/// - Görünür bir eklemden en çok iki kemik uzaktaki görünmez eklemler "tahmini"
///   çizilir: ML Kit kadraj dışındaki noktanın konumunu da tahmin eder (yarısı
///   görünen kolun devamı). Görünür eklemle bağı olmayan uzak tahminler çizilmez.
final class SkeletonVisibility {
    static let showAt: Float = 0.5
    static let hideBelow: Float = 0.3
    static let smoothing: Float = 0.4
    static let maxEstimatedSteps = 2

    /// Kemik bağlantıları (ML Kit landmark indeksleri).
    static let bones: [(Int, Int)] = [
        (11, 12), (11, 23), (12, 24), (23, 24),
        (11, 13), (13, 15), (12, 14), (14, 16),
        (23, 25), (25, 27), (24, 26), (26, 28),
        (27, 29), (29, 31), (27, 31), (28, 30), (30, 32), (28, 32),
        (7, 2), (2, 0), (0, 5), (5, 8),
    ]

    private let count: Int
    private let neighbors: [[Int]]
    private var level: [Float]
    private var solid: [Bool]
    private var fresh = true

    init(count: Int) {
        self.count = count
        var nb = [[Int]](repeating: [], count: count)
        for (a, b) in Self.bones {
            nb[a].append(b)
            nb[b].append(a)
        }
        neighbors = nb
        level = [Float](repeating: 0, count: count)
        solid = [Bool](repeating: false, count: count)
    }

    func reset() {
        fresh = true
        level = [Float](repeating: 0, count: count)
        solid = [Bool](repeating: false, count: count)
    }

    func update(_ likelihood: [Float]) -> [JointState] {
        for i in 0..<count {
            let v = i < likelihood.count ? likelihood[i] : 0
            level[i] = fresh ? v : level[i] + (v - level[i]) * Self.smoothing
            if solid[i] {
                if level[i] < Self.hideBelow { solid[i] = false }
            } else if level[i] >= Self.showAt {
                solid[i] = true
            }
        }
        fresh = false
        var states = solid.map { $0 ? JointState.solid : JointState.hidden }
        // görünür eklemlerden kemik boyunca en çok iki adım "tahmini"
        var frontier = (0..<count).filter { solid[$0] }
        for _ in 0..<Self.maxEstimatedSteps {
            var next: [Int] = []
            for i in frontier {
                for j in neighbors[i] where states[j] == .hidden {
                    states[j] = .estimated
                    next.append(j)
                }
            }
            frontier = next
        }
        return states
    }
}

// MARK: - Önizleme (platform görünümü)

/// Kamera önizlemesi + iskelet. Android'deki EvenlyPosePreview karşılığı:
/// görüntü sığdırılır (kırpılmaz), ön kamerada ayna gibi gösterilir.
final class EvenlyPosePreviewView: UIView {
    private let previewLayer = AVCaptureVideoPreviewLayer()
    private let bones = CAShapeLayer()
    private let estimatedBones = CAShapeLayer()
    private let joints = CAShapeLayer()
    private let estimatedJoints = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .black
        clipsToBounds = true
        previewLayer.videoGravity = .resizeAspect
        layer.addSublayer(previewLayer)
        let color = UIColor(red: 0.74, green: 0.82, blue: 0.95, alpha: 1).cgColor
        for l in [estimatedBones, bones, estimatedJoints, joints] {
            l.strokeColor = color
            l.lineCap = .round
            l.lineJoin = .round
            layer.addSublayer(l)
        }
        bones.lineWidth = 3
        bones.fillColor = UIColor.clear.cgColor
        estimatedBones.lineWidth = 2.5
        estimatedBones.fillColor = UIColor.clear.cgColor
        estimatedBones.lineDashPattern = [6, 5]
        estimatedBones.opacity = 0.6
        joints.lineWidth = 0
        joints.fillColor = UIColor.white.cgColor
        estimatedJoints.lineWidth = 1.5
        estimatedJoints.strokeColor = UIColor.white.cgColor
        estimatedJoints.fillColor = UIColor.clear.cgColor
        estimatedJoints.opacity = 0.6
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) kullanılmaz") }

    private var shapeLayers: [CAShapeLayer] { [estimatedBones, bones, estimatedJoints, joints] }

    override func layoutSubviews() {
        super.layoutSubviews()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        previewLayer.frame = bounds
        for l in shapeLayers { l.frame = bounds }
        CATransaction.commit()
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
        clearSkeleton()
    }

    func clearSkeleton() {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for l in shapeLayers { l.path = nil }
        CATransaction.commit()
    }

    /// pts: yumuşatılmış görüntü pikselleri (dik, aynasız); states: eklem başına çizim durumu.
    func drawSkeleton(_ pts: [CGPoint], states: [JointState], imageSize: CGSize, mirrored: Bool) {
        guard imageSize.width > 0, imageSize.height > 0, pts.count == states.count else { return }
        // .resizeAspect ile aynı sığdırma dikdörtgeni
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let fit = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        let origin = CGPoint(x: (bounds.width - fit.width) / 2, y: (bounds.height - fit.height) / 2)
        let screen = pts.map { p in
            CGPoint(x: mirrored ? origin.x + fit.width - p.x * scale : origin.x + p.x * scale,
                    y: origin.y + p.y * scale)
        }
        let solidPath = UIBezierPath()
        let estimatedPath = UIBezierPath()
        for (a, c) in SkeletonVisibility.bones where a < screen.count && c < screen.count {
            let sa = states[a], sc = states[c]
            if sa == .hidden || sc == .hidden { continue }
            let path = (sa == .solid && sc == .solid) ? solidPath : estimatedPath
            path.move(to: screen[a])
            path.addLine(to: screen[c])
        }
        let solidJoints = UIBezierPath()
        let estJoints = UIBezierPath()
        for (i, p) in screen.enumerated() {
            switch states[i] {
            case .solid:
                solidJoints.move(to: CGPoint(x: p.x + 4, y: p.y))
                solidJoints.addArc(withCenter: p, radius: 4, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            case .estimated:
                estJoints.move(to: CGPoint(x: p.x + 3.5, y: p.y))
                estJoints.addArc(withCenter: p, radius: 3.5, startAngle: 0, endAngle: .pi * 2, clockwise: true)
            case .hidden:
                break
            }
        }
        // Örtük Core Animation geçişleri (0,25 sn) iskeleti vücudun arkasından
        // kaydırıyordu; her kare doğrudan çizilir.
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        bones.path = solidPath.cgPath
        estimatedBones.path = estimatedPath.cgPath
        joints.path = solidJoints.cgPath
        estimatedJoints.path = estJoints.cgPath
        CATransaction.commit()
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
