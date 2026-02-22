//
//  PDFPreviewView.swift
//  sistema_uchta
//

import PDFKit
import SwiftUI

struct PDFPreviewView: View {
    let data: Data
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Button(NSLocalizedString("sale.save_pdf", comment: "")) {
                    let panel = NSSavePanel()
                    panel.allowedContentTypes = [.pdf]
                    panel.nameFieldStringValue = "receipt_\(Date().timeIntervalSince1970).pdf"
                    panel.begin { response in
                        if response == .OK, let url = panel.url {
                            try? data.write(to: url)
                        }
                    }
                }
                Button(NSLocalizedString("common.cancel", comment: "")) { onClose() }
                Spacer()
            }
            .padding()
            if let doc = PDFDocument(data: data) {
                PDFKitView(document: doc)
                    .frame(minWidth: 400, minHeight: 500)
            }
        }
        .frame(minWidth: 420, minHeight: 560)
    }
}

struct PDFKitView: NSViewRepresentable {
    let document: PDFDocument

    func makeNSView(context: Context) -> PDFView {
        let v = PDFView()
        v.document = document
        v.autoScales = true
        return v
    }

    func updateNSView(_ nsView: PDFView, context: Context) {
        nsView.document = document
    }
}
