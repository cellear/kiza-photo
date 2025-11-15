import SwiftUI

struct CameraCaptureView: View {
    @StateObject private var settings = CameraSettings()
    @State private var capturedImage: UIImage?
    @State private var showCamera = true
    @State private var showSettings = false
    @State private var cameraCoordinator = CameraCoordinator()
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                if showCamera {
                    let previewSize = geometry.size.width * settings.previewSize
                    let previewHeight = previewSize * (settings.orientation == .landscape ? (3.0/4.0) : (4.0/3.0))
                    let previewFrame = CGRect(
                        x: (geometry.size.width - previewSize) / 2,
                        y: (geometry.size.height - previewHeight) / 2,
                        width: previewSize,
                        height: previewHeight
                    )
                    
                    CameraView(
                        capturedImage: $capturedImage,
                        isPresented: $showCamera,
                        coordinator: cameraCoordinator,
                        settings: settings,
                        previewFrame: previewFrame
                    )
                    .ignoresSafeArea()
                    
                    // Settings button
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: {
                                showSettings.toggle()
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.black.opacity(0.5))
                                    .clipShape(Circle())
                            }
                            .padding()
                        }
                        Spacer()
                    }
                    
                    // Capture button
                    VStack {
                        Spacer()
                        HStack {
                            Spacer()
                            Button(action: {
                                cameraCoordinator.capturePhoto()
                            }) {
                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 70, height: 70)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.black, lineWidth: 3)
                                            .frame(width: 60, height: 60)
                                    )
                            }
                            .padding(.bottom, 40)
                            Spacer()
                        }
                    }
                    
                    // Settings sheet
                    if showSettings {
                        SettingsView(settings: settings, isPresented: $showSettings)
                            .transition(.move(edge: .bottom))
                    }
                } else if let image = capturedImage {
                    // Preview captured image
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .overlay(
                            VStack {
                                HStack {
                                    Button("Retake") {
                                        capturedImage = nil
                                        showCamera = true
                                    }
                                    .padding()
                                    Spacer()
                                    Button("Save") {
                                        savePhoto(image)
                                    }
                                    .padding()
                                }
                                Spacer()
                            }
                        )
                }
            }
            .onChange(of: capturedImage) { newValue in
                if newValue != nil {
                    showCamera = false
                }
            }
        }
    }
    
    private func savePhoto(_ image: UIImage) {
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        // Reset to camera
        capturedImage = nil
        showCamera = true
    }
}

#Preview {
    CameraCaptureView()
}

