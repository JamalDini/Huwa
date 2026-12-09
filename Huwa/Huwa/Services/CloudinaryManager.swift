//
//  CloudinaryManager.swift
//  Huwa
//
//  Uploads images to Cloudinary (same as the Class 2 lab).
//  Settings > Upload > Add upload preset: name huwa_preset, Signing mode Unsigned.
//

import UIKit

enum CloudinaryError: Error {
    case invalidImage
    case uploadFailed
}

class CloudinaryManager {
    static let shared = CloudinaryManager()   // Singleton

    // Replace with your Cloudinary credentials
    let cloudName = "YOUR_CLOUD_NAME"
    let uploadPreset = "huwa_preset"

    private init() {}

    func uploadImage(_ image: UIImage) async throws -> String {
        guard let imageData = image.jpegData(compressionQuality: 0.8) else {
            throw CloudinaryError.invalidImage
        }

        let url = URL(string: "https://api.cloudinary.com/v1_1/\(cloudName)/image/upload")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"upload_preset\"\r\n\r\n".utf8))
        body.append(Data("\(uploadPreset)\r\n".utf8))
        body.append(Data("--\(boundary)\r\n".utf8))
        body.append(Data("Content-Disposition: form-data; name=\"file\"; filename=\"photo.jpg\"\r\n".utf8))
        body.append(Data("Content-Type: image/jpeg\r\n\r\n".utf8))
        body.append(imageData)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))

        let (data, response) = try await URLSession.shared.upload(for: request, from: body)


        guard let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode),
              let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let secureURL = json["secure_url"] as? String else {
            throw CloudinaryError.uploadFailed
        }
        return secureURL
    }
}
