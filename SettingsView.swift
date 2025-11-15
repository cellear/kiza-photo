import SwiftUI

struct SettingsView: View {
    @ObservedObject var settings: CameraSettings
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Camera Settings")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.top)
            
            // Resolution selection
            VStack(alignment: .leading, spacing: 10) {
                Text("Resolution")
                    .font(.headline)
                
                Picker("Resolution", selection: $settings.resolution) {
                    ForEach(PhotoResolution.allCases, id: \.self) { resolution in
                        Text(resolution.rawValue).tag(resolution)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            
            // Orientation selection
            VStack(alignment: .leading, spacing: 10) {
                Text("Orientation")
                    .font(.headline)
                
                Picker("Orientation", selection: $settings.orientation) {
                    ForEach(PhotoOrientation.allCases, id: \.self) { orientation in
                        Text(orientation.rawValue).tag(orientation)
                    }
                }
                .pickerStyle(.segmented)
            }
            .padding(.horizontal)
            
            // Preview size slider
            VStack(alignment: .leading, spacing: 10) {
                Text("Preview Size")
                    .font(.headline)
                
                HStack {
                    Text("Small")
                        .font(.caption)
                    Slider(value: $settings.previewSize, in: 0.3...0.9)
                    Text("Large")
                        .font(.caption)
                }
                
                Text("\(Int(settings.previewSize * 100))% of screen")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal)
            
            Spacer()
            
            Button("Done") {
                isPresented = false
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .cornerRadius(10)
            .padding(.horizontal)
            .padding(.bottom)
        }
        .background(Color(UIColor.systemBackground))
        .cornerRadius(20, corners: [.topLeft, .topRight])
        .shadow(radius: 10)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

#Preview {
    SettingsView(settings: CameraSettings(), isPresented: .constant(true))
}

