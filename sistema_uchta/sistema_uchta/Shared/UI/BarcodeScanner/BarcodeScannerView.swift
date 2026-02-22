//
//  BarcodeScannerView.swift
//  sistema_uchta
//
//  Сканирование штрих- и QR-кодов через камеру (AVFoundation + Vision).
//

import AVFoundation
import SwiftUI
import Vision

struct BarcodeScannerView: NSViewRepresentable {

    var onScan: (String) -> Void
    var onCancel: () -> Void

    func makeNSView(context: Context) -> BarcodeScannerNSView {
        let v = BarcodeScannerNSView()
        v.onScan = onScan
        v.onCancel = onCancel
        return v
    }

    func updateNSView(_ nsView: BarcodeScannerNSView, context: Context) {
        nsView.onScan = onScan
        nsView.onCancel = onCancel
    }
}

final class BarcodeScannerNSView: NSView {

    var onScan: (String) -> Void = { _ in }
    var onCancel: () -> Void = { }

    private var captureSession: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var lastScanned: String?
    private var lastScanTime: Date = .distantPast
    private let scanCooldown: TimeInterval = 2.0

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil {
            setupCamera()
        } else {
            stopSession()
        }
    }

    override func layout() {
        super.layout()
        previewLayer?.frame = bounds
    }

    private func setupCamera() {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                DispatchQueue.main.async {
                    if granted { self?.startSession() }
                    else { self?.onCancel() }
                }
            }
            return
        }
        startSession()
    }

    private func startSession() {
        let session = AVCaptureSession()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(for: .video) else {
            onCancel()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if session.canAddInput(input) { session.addInput(input) }
        } catch {
            onCancel()
            return
        }

        let output = AVCaptureVideoDataOutput()
        output.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "barcode.scan.queue"))
        if session.canAddOutput(output) { session.addOutput(output) }

        let layer = AVCaptureVideoPreviewLayer(session: session)
        layer.videoGravity = .resizeAspectFill
        layer.frame = bounds
        self.layer?.addSublayer(layer)

        captureSession = session
        previewLayer = layer
        session.startRunning()
    }

    private func stopSession() {
        captureSession?.stopRunning()
        previewLayer?.removeFromSuperlayer()
        captureSession = nil
        previewLayer = nil
    }

    private func handleDetectedCode(_ string: String) {
        let now = Date()
        guard now.timeIntervalSince(lastScanTime) >= scanCooldown || lastScanned != string else { return }
        lastScanned = string
        lastScanTime = now
        DispatchQueue.main.async { [weak self] in
            self?.onScan(string)
        }
    }
}

extension BarcodeScannerNSView: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let request = VNDetectBarcodesRequest { [weak self] request, error in
            guard error == nil,
                  let results = request.results as? [VNBarcodeObservation],
                  let first = results.first,
                  let payload = first.payloadStringValue else { return }
            self?.handleDetectedCode(payload)
        }
        request.symbologies = [.qr, .ean8, .ean13, .code128, .code39, .code39FullASCII, .codabar, .upce, .pdf417, .aztec]
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        try? handler.perform([request])
    }
}
