import Foundation

enum PhotoResolution: String, CaseIterable {
    case low = "Low (640x480)"
    case medium = "Medium (1280x960)"
    case high = "High (1920x1440)"
    case full = "Full Resolution"
    
    var maxWidth: CGFloat? {
        switch self {
        case .low: return 640
        case .medium: return 1280
        case .high: return 1920
        case .full: return nil
        }
    }
}

enum PhotoOrientation: String, CaseIterable {
    case portrait = "Portrait"
    case landscape = "Landscape"
    
    var aspectRatio: CGFloat {
        switch self {
        case .portrait: return 3.0 / 4.0  // height/width
        case .landscape: return 4.0 / 3.0  // width/height
        }
    }
}

class CameraSettings: ObservableObject {
    @Published var resolution: PhotoResolution = .medium
    @Published var orientation: PhotoOrientation = .landscape
    @Published var previewSize: CGFloat = 0.6  // Fraction of screen (0.0 to 1.0)
}

