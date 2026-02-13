//
//  OpenAIService.swift
//  WeightFoodTracker
//

import Foundation
import UIKit

struct OpenAIFoodResult {
    let foodName: String
    let estimatedCalories: Int
    let confidence: Double
}

enum OpenAIServiceError: LocalizedError {
    case noApiKey
    case imageEncodingFailed
    case networkError(Error)
    case invalidResponse
    case apiError(String)
    case decodingError

    var errorDescription: String? {
        switch self {
        case .noApiKey: return "No API key configured. Go to Settings to add your OpenAI key."
        case .imageEncodingFailed: return "Failed to process the image."
        case .networkError(let error): return "Network error: \(error.localizedDescription)"
        case .invalidResponse: return "Invalid response from server."
        case .apiError(let message): return "API error: \(message)"
        case .decodingError: return "Could not understand the API response."
        }
    }
}

class OpenAIService {

    private let endpoint = "https://api.openai.com/v1/chat/completions"
    private let model = "gpt-4o"

    func analyzeFood(
        image: UIImage,
        completion: @escaping (Result<OpenAIFoodResult, OpenAIServiceError>) -> Void
    ) {
        guard let apiKey = KeychainHelper.getApiKey() else {
            DispatchQueue.main.async { completion(.failure(.noApiKey)) }
            return
        }

        guard let resizedImage = image.resizedForAPI(maxDimension: 512),
              let imageData = resizedImage.jpegData(compressionQuality: 0.8) else {
            DispatchQueue.main.async { completion(.failure(.imageEncodingFailed)) }
            return
        }
        let base64String = imageData.base64EncodedString()

        let requestBody: [String: Any] = [
            "model": model,
            "messages": [
                [
                    "role": "system",
                    "content": "You are a nutrition analysis assistant. Analyze food photos and respond ONLY with valid JSON."
                ],
                [
                    "role": "user",
                    "content": [
                        [
                            "type": "text",
                            "text": """
                            Look at this food photo. Identify the food and estimate the total calories \
                            for the visible portion. Respond with ONLY this JSON format, no other text:
                            {"food_name": "Name of the food", "estimated_calories": 350, "confidence": 0.85}
                            The confidence should be between 0.0 and 1.0 representing how certain you are \
                            about the identification. If you cannot identify food in the image, use \
                            {"food_name": "Unknown", "estimated_calories": 0, "confidence": 0.0}
                            """
                        ],
                        [
                            "type": "image_url",
                            "image_url": [
                                "url": "data:image/jpeg;base64,\(base64String)",
                                "detail": "low"
                            ]
                        ]
                    ]
                ]
            ],
            "max_tokens": 150,
            "temperature": 0.1
        ]

        guard let url = URL(string: endpoint) else {
            DispatchQueue.main.async { completion(.failure(.invalidResponse)) }
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30

        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            DispatchQueue.main.async { completion(.failure(.networkError(error))) }
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(.networkError(error))) }
                return
            }

            guard let data = data,
                  let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async { completion(.failure(.invalidResponse)) }
                return
            }

            guard (200...299).contains(httpResponse.statusCode) else {
                let message = self.extractErrorMessage(from: data) ?? "HTTP \(httpResponse.statusCode)"
                DispatchQueue.main.async { completion(.failure(.apiError(message))) }
                return
            }

            guard let result = self.parseResponse(data) else {
                DispatchQueue.main.async { completion(.failure(.decodingError)) }
                return
            }

            DispatchQueue.main.async { completion(.success(result)) }
        }.resume()
    }

    private func extractErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let error = json["error"] as? [String: Any],
              let message = error["message"] as? String else { return nil }
        return message
    }

    private func parseResponse(_ data: Data) -> OpenAIFoodResult? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            return nil
        }

        let cleaned = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let contentData = cleaned.data(using: .utf8),
              let foodJson = try? JSONSerialization.jsonObject(with: contentData) as? [String: Any],
              let foodName = foodJson["food_name"] as? String else {
            return nil
        }

        let calories: Int
        if let cal = foodJson["estimated_calories"] as? Int {
            calories = cal
        } else if let cal = foodJson["estimated_calories"] as? Double {
            calories = Int(cal)
        } else {
            return nil
        }

        let confidence = foodJson["confidence"] as? Double ?? 0.7

        return OpenAIFoodResult(
            foodName: foodName,
            estimatedCalories: calories,
            confidence: min(max(confidence, 0.0), 1.0)
        )
    }
}
