import SwiftUI
import AVFoundation

struct CameraView: UIViewControllerRepresentable {
    @Binding var capturedImage: UIImage?
    @Binding var isPresented: Bool
    var coordinator: CameraCoordinator?
    var settings: CameraSettings
    var previewFrame: CGRect
    
    func makeUIViewController(context: Context) -> CameraViewController {
        let controller = CameraViewController()
        let coord = coordinator ?? CameraCoordinator()
        coord.controller = controller
        coord.settings = settings
        controller.delegate = coord
        controller.settings = settings
        controller.previewFrame = previewFrame
        coord.onImageCaptured = { image in
            DispatchQueue.main.async {
                capturedImage = image
            }
        }
        return controller
    }
    
    func updateUIViewController(_ uiViewController: CameraViewController, context: Context) {
        uiViewController.settings = settings
        uiViewController.previewFrame = previewFrame
        uiViewController.updatePreviewFrame()
    }
    
    func makeCoordinator() -> CameraCoordinator {
        coordinator ?? CameraCoordinator()
    }
}

protocol CameraViewControllerDelegate: AnyObject {
    func didCaptureImage(_ image: UIImage)
}

class CameraCoordinator: NSObject, CameraViewControllerDelegate {
    var controller: CameraViewController?
    var settings: CameraSettings?
    var onImageCaptured: ((UIImage) -> Void)?
    
    func didCaptureImage(_ image: UIImage) {
        guard let settings = settings else {
            onImageCaptured?(image)
            return
        }
        
        // Process image based on settings
        var processedImage = image
        
        // Apply orientation cropping (landscape from vertical phone)
        if settings.orientation == .landscape {
            processedImage = cropToLandscape(processedImage)
        }
        
        // Apply resolution reduction
        if let maxWidth = settings.resolution.maxWidth {
            processedImage = resizeImage(processedImage, maxWidth: maxWidth)
        }
        
        onImageCaptured?(processedImage)
    }
    
    func capturePhoto() {
        controller?.capturePhoto()
    }
    
    private func cropToLandscape(_ image: UIImage) -> UIImage {
        let size = image.size
        let width = size.width
        let height = size.height
        
        // If already landscape, return as is
        if width > height {
            return image
        }
        
        // Crop to landscape from center (4:3 aspect ratio)
        // For portrait image, crop a horizontal strip from center
        let cropHeight = width * (3.0 / 4.0)  // height = width * 3/4 for 4:3 landscape
        let cropY = (height - cropHeight) / 2.0
        
        let cropRect = CGRect(x: 0, y: cropY, width: width, height: cropHeight)
        
        guard let cgImage = image.cgImage?.cropping(to: cropRect) else {
            return image
        }
        
        // Create new image with correct orientation
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: .right)
    }
    
    private func resizeImage(_ image: UIImage, maxWidth: CGFloat) -> UIImage {
        let size = image.size
        let aspectRatio = size.height / size.width
        let newWidth = min(maxWidth, size.width)
        let newHeight = newWidth * aspectRatio
        
        let newSize = CGSize(width: newWidth, height: newHeight)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 1.0)
        image.draw(in: CGRect(origin: .zero, size: newSize))
        let resizedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return resizedImage ?? image
    }
}

class CameraViewController: UIViewController {
    weak var delegate: CameraViewControllerDelegate?
    var settings: CameraSettings?
    var previewFrame: CGRect = .zero
    
    private var captureSession: AVCaptureSession?
    private var photoOutput: AVCapturePhotoOutput?
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var maskLayer: CALayer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        setupCamera()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updatePreviewFrame()
    }
    
    func updatePreviewFrame() {
        let frame = previewFrame.isEmpty ? view.bounds : previewFrame
        previewLayer?.frame = frame
        
        // Create dark mask around preview
        if maskLayer == nil {
            maskLayer = CALayer()
            view.layer.addSublayer(maskLayer!)
        }
        
        maskLayer?.frame = view.bounds
        maskLayer?.backgroundColor = UIColor.black.cgColor
        
        // Create hole for preview
        let maskPath = UIBezierPath(rect: view.bounds)
        let previewPath = UIBezierPath(rect: frame)
        maskPath.append(UIBezierPath(rect: frame).reversing())
        
        let mask = CAShapeLayer()
        mask.path = maskPath.cgPath
        mask.fillRule = .evenOdd
        maskLayer?.mask = mask
    }
    
    private func setupCamera() {
        let session = AVCaptureSession()
        
        guard let videoCaptureDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            return
        }
        
        do {
            let videoInput = try AVCaptureDeviceInput(device: videoCaptureDevice)
            if session.canAddInput(videoInput) {
                session.addInput(videoInput)
            }
            
            photoOutput = AVCapturePhotoOutput()
            if session.canAddOutput(photoOutput!) {
                session.addOutput(photoOutput!)
            }
            
            previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer?.videoGravity = .resizeAspectFill
            
            if let previewLayer = previewLayer {
                view.layer.addSublayer(previewLayer)
            }
            
            // Set initial preview frame
            DispatchQueue.main.async {
                self.updatePreviewFrame()
            }
            
            captureSession = session
            DispatchQueue.global(qos: .userInitiated).async {
                session.startRunning()
            }
        } catch {
            print("Camera setup error: \(error)")
        }
    }
    
    func capturePhoto() {
        guard let photoOutput = photoOutput else { return }
        
        let settings = AVCapturePhotoSettings()
        if photoOutput.availablePhotoCodecTypes.contains(.hevc) {
            settings.format = [AVVideoCodecKey: AVVideoCodecType.hevc]
        }
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        captureSession?.stopRunning()
    }
}

extension CameraViewController: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            return
        }
        
        delegate?.didCaptureImage(image)
    }
}

