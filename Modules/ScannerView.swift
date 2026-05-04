import SwiftUI
import AVFoundation

// MARK: - Scanner View
struct ScannerView: View {
    @State private var cameraPermission: AVAuthorizationStatus = AVCaptureDevice.authorizationStatus(for: .video)
    @State private var showManualEntry = false
    @State private var manualCode = ""
    @State private var showResult = false
    @State private var resultMessage = ""
    @State private var isTorchOn = false
    @State private var scannerKey = UUID()

    var body: some View {
        ZStack {
            // Camera background
            if cameraPermission == .authorized {
                QRCameraView(
                    isTorchOn: isTorchOn,
                    onCodeScanned: { code in
                        handleScannedCode(code)
                    }
                )
                .ignoresSafeArea()
            } else {
                Color.black.ignoresSafeArea()

                if cameraPermission == .denied || cameraPermission == .restricted {
                    VStack(spacing: 20) {
                        Spacer()

                        Image(systemName: "camera.fill")
                            .font(.system(size: 56))
                            .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.00).opacity(0.6))

                        Text("Camera Access Required")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.white)

                        Text("Please allow camera access to scan QR codes")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.55))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)

                        Button(action: {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                UIApplication.shared.open(url)
                            }
                        }) {
                            Text("Open Settings")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 32)
                                .padding(.vertical, 14)
                                .background(
                                    Capsule()
                                        .fill(LinearGradient(
                                            colors: [Color(red: 0.25, green: 0.55, blue: 1.00), Color(red: 0.15, green: 0.40, blue: 0.90)],
                                            startPoint: .leading, endPoint: .trailing
                                        ))
                                )
                        }
                        Spacer()
                    }
                }
            }

            // Overlay UI
            VStack(spacing: 0) {
                // Nav bar
                HStack {
                    Spacer()
                    Image(.moroLogo)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 32)
                    Spacer()
                    torchButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 56)
                .padding(.bottom, 12)

                Spacer()

                if cameraPermission == .authorized {
                    // Hint
                    Text("Point the camera at the QR-code")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.bottom, 24)

                    Spacer()

                    // Scan frame
                    ScanFrame()
                        .frame(width: 260, height: 260)

                    Spacer()
                }

                // Manual entry button — always visible when permission granted
                if cameraPermission == .authorized {
                    Button(action: { showManualEntry = true }) {
                        HStack(spacing: 10) {
                            Image(systemName: "qrcode.viewfinder")
                                .font(.system(size: 18))
                                .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.00))
                            Text("Enter the code manually")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13))
                                .foregroundColor(.white.opacity(0.6))
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 16)
                        .background(
                            Capsule()
                                .fill(Color(red: 0.10, green: 0.18, blue: 0.40).opacity(0.85))
                                .overlay(Capsule().strokeBorder(Color(red: 0.30, green: 0.60, blue: 1.00).opacity(0.4), lineWidth: 1))
                        )
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, UIScreen.isIphoneSEClassic ? 140.fitH : 120.fitH)
                }
            }

            // Manual entry overlay
            if showManualEntry {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .onTapGesture { showManualEntry = false }

                VStack(spacing: 14) {
                    // Field
                    HStack(spacing: 12) {
                        Image(systemName: "qrcode.viewfinder")
                            .font(.system(size: 20))
                            .foregroundColor(Color(red: 0.35, green: 0.65, blue: 1.00))
                        TextField("", text: $manualCode)
                            .font(.system(size: 17))
                            .foregroundColor(.white)
                            .keyboardType(.numberPad)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(red: 0.08, green: 0.13, blue: 0.30))
                    )

                    // Enter button
                    Button(action: {
                        showManualEntry = false
                        handleScannedCode(manualCode)
                        manualCode = ""
                    }) {
                        Text("Enter")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                Capsule()
                                    .fill(LinearGradient(
                                        colors: [Color(red: 0.25, green: 0.55, blue: 1.00), Color(red: 0.15, green: 0.40, blue: 0.90)],
                                        startPoint: .leading, endPoint: .trailing
                                    ))
                            )
                    }
                    .disabled(manualCode.isEmpty)
                    .opacity(manualCode.isEmpty ? 0.5 : 1.0)
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(Color(red: 0.08, green: 0.13, blue: 0.30).opacity(0.95))
                )
                .padding(.horizontal, 40)
                .transition(.scale(scale: 0.95).combined(with: .opacity))
            }

            // Result toast
            if showResult {
                VStack {
                    Spacer()
                    Text(resultMessage)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(Color(red: 0.10, green: 0.15, blue: 0.35).opacity(0.95))
                        )
                        .padding(.bottom, 140)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35), value: showManualEntry)
        .animation(.easeInOut(duration: 0.3), value: showResult)
        .onAppear { requestCameraIfNeeded() }
    }

    // MARK: - Torch Button
    private var torchButton: some View {
        Button(action: { isTorchOn.toggle() }) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isTorchOn
                          ? Color(red: 0.95, green: 0.73, blue: 0.20).opacity(0.3)
                          : Color(red: 0.10, green: 0.15, blue: 0.30))
                    .frame(width: 44, height: 44)
                    .overlay(RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(Color(red: 0.30, green: 0.60, blue: 1.00).opacity(0.3), lineWidth: 1))
                Image(systemName: "bolt.fill")
                    .font(.system(size: 18))
                    .foregroundColor(isTorchOn ? Color(red: 0.95, green: 0.73, blue: 0.20) : Color(red: 0.35, green: 0.65, blue: 1.00))
            }
        }
    }

    // MARK: - Logic
    private func requestCameraIfNeeded() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraPermission = .authorized
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    cameraPermission = granted ? .authorized : .denied
                }
            }
        default:
            cameraPermission = AVCaptureDevice.authorizationStatus(for: .video)
        }
    }

    private func handleScannedCode(_ code: String) {
        guard !code.isEmpty else { return }
        // TODO: add custom QR code handlers here
        resultMessage = "❌ Invalid code"
        showResult = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            showResult = false
        }
    }
}

// MARK: - Scan Frame Overlay
struct ScanFrame: View {
    @State private var scanLineOffset: CGFloat = -120
    let cornerSize: CGFloat = 32
    let lineWidth: CGFloat = 4
    let color = Color(red: 0.30, green: 0.70, blue: 1.00)

    var body: some View {
        ZStack {
            // Corner brackets — positioned with alignment in overlay
            Color.clear
                .overlay(alignment: .topLeading)    { cornerBracket().rotationEffect(.degrees(0)) }
                .overlay(alignment: .topTrailing)   { cornerBracket().rotationEffect(.degrees(90)) }
                .overlay(alignment: .bottomLeading) { cornerBracket().rotationEffect(.degrees(270)) }
                .overlay(alignment: .bottomTrailing){ cornerBracket().rotationEffect(.degrees(180)) }

            // Animated scan line
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [color.opacity(0), color, color.opacity(0)],
                        startPoint: .leading, endPoint: .trailing
                    )
                )
                .frame(height: 2)
                .offset(y: scanLineOffset)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true)) {
                scanLineOffset = 120
            }
        }
    }

    private func cornerBracket() -> some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: cornerSize))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: cornerSize, y: 0))
        }
        .stroke(color, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        .frame(width: cornerSize, height: cornerSize)
    }
}

// MARK: - QR Camera View (UIViewRepresentable)
struct QRCameraView: UIViewRepresentable {
    let isTorchOn: Bool
    let onCodeScanned: (String) -> Void

    func makeUIView(context: Context) -> CameraPreviewUIView {
        let view = CameraPreviewUIView()
        view.backgroundColor = .black

        let session = AVCaptureSession()
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device) else { return view }

        session.addInput(input)

        let output = AVCaptureMetadataOutput()
        session.addOutput(output)
        output.setMetadataObjectsDelegate(context.coordinator, queue: .main)
        output.metadataObjectTypes = [.qr]

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        view.previewLayer = preview
        view.layer.addSublayer(preview)

        context.coordinator.session = session
        context.coordinator.preview = preview
        context.coordinator.device = device

        DispatchQueue.global(qos: .userInitiated).async { session.startRunning() }

        return view
    }

    func updateUIView(_ uiView: CameraPreviewUIView, context: Context) {
        // Frame is updated in layoutSubviews of CameraPreviewUIView
        // Torch
        guard let device = context.coordinator.device, device.hasTorch else { return }
        try? device.lockForConfiguration()
        device.torchMode = isTorchOn ? .on : .off
        device.unlockForConfiguration()
    }

    func makeCoordinator() -> Coordinator { Coordinator(onCodeScanned: onCodeScanned) }

    class Coordinator: NSObject, AVCaptureMetadataOutputObjectsDelegate {
        let onCodeScanned: (String) -> Void
        var session: AVCaptureSession?
        var preview: AVCaptureVideoPreviewLayer?
        var device: AVCaptureDevice?
        private var lastScanned = ""
        private var lastScanTime: Date = .distantPast

        init(onCodeScanned: @escaping (String) -> Void) {
            self.onCodeScanned = onCodeScanned
        }

        func metadataOutput(_ output: AVCaptureMetadataOutput,
                            didOutput metadataObjects: [AVMetadataObject],
                            from connection: AVCaptureConnection) {
            guard let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                  let str = obj.stringValue else { return }
            let now = Date()
            guard str != lastScanned || now.timeIntervalSince(lastScanTime) > 3 else { return }
            lastScanned = str
            lastScanTime = now
            onCodeScanned(str)
        }
    }
}

// UIView subclass that keeps preview layer in sync with its bounds
class CameraPreviewUIView: UIView {
    var previewLayer: AVCaptureVideoPreviewLayer?

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer?.frame = bounds
    }
}
