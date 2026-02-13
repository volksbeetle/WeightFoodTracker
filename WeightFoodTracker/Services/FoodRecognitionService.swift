//
//  FoodRecognitionService.swift
//  WeightFoodTracker
//

import Foundation
import UIKit
import Vision
import CoreML

class FoodRecognitionService: ObservableObject {
    @Published var recognizedFood: String?
    @Published var confidence: Double = 0.0
    @Published var isProcessing: Bool = false
    @Published var errorMessage: String?
    @Published var estimatedCalories: Int?

    private var request: VNCoreMLRequest?
    private let openAIService = OpenAIService()

    init() {
        setupVision()
    }

    private func setupVision() {
        // Using MobileNetV2 for food classification
        // In production, use a food-specific model like Food-101
        guard let modelURL = Bundle.main.url(forResource: "MobileNetV2", withExtension: "mlmodelc") else {
            // Fall back to built-in Vision classification if model not available
            print("MobileNetV2 model not found, will use Vision framework fallback")
            return
        }

        do {
            let model = try VNCoreMLModel(for: MLModel(contentsOf: modelURL))
            request = VNCoreMLRequest(model: model) { [weak self] request, error in
                self?.processClassification(request: request, error: error)
            }
            request?.imageCropAndScaleOption = .centerCrop
        } catch {
            print("Failed to load ML model: \(error)")
        }
    }

    func classifyImage(_ image: UIImage) {
        guard let cgImage = image.cgImage else {
            errorMessage = "Invalid image"
            return
        }

        isProcessing = true
        recognizedFood = nil
        confidence = 0.0
        errorMessage = nil
        estimatedCalories = nil

        if KeychainHelper.hasApiKey {
            classifyWithOpenAI(image)
        } else {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.performClassification(on: cgImage)
            }
        }
    }

    private func classifyWithOpenAI(_ image: UIImage) {
        openAIService.analyzeFood(image: image) { [weak self] result in
            self?.isProcessing = false
            switch result {
            case .success(let foodResult):
                self?.recognizedFood = foodResult.foodName
                self?.confidence = foodResult.confidence
                self?.estimatedCalories = foodResult.estimatedCalories
            case .failure(let error):
                self?.errorMessage = error.localizedDescription
            }
        }
    }

    private func performClassification(on image: CGImage) {
        if let request = request {
            // Use Core ML model
            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([request])
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.errorMessage = "Classification failed: \(error.localizedDescription)"
                }
            }
        } else {
            // Fallback to Vision framework's built-in classifier
            let classifyRequest = VNClassifyImageRequest { [weak self] request, error in
                self?.processClassification(request: request, error: error)
            }

            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            do {
                try handler.perform([classifyRequest])
            } catch {
                DispatchQueue.main.async {
                    self.isProcessing = false
                    self.errorMessage = "Classification failed: \(error.localizedDescription)"
                }
            }
        }
    }

    private func processClassification(request: VNRequest, error: Error?) {
        DispatchQueue.main.async { [weak self] in
            self?.isProcessing = false

            if let error = error {
                self?.errorMessage = "Error: \(error.localizedDescription)"
                return
            }

            guard let results = request.results else {
                self?.errorMessage = "No results"
                return
            }

            // Handle VNClassificationObservation results
            if let classifications = results as? [VNClassificationObservation],
               let topResult = classifications.first {
                // Extract the food name from the identifier
                let identifier = topResult.identifier
                let foodName = self?.extractFoodName(from: identifier) ?? identifier
                self?.recognizedFood = foodName
                self?.confidence = Double(topResult.confidence)
            }
        }
    }

    private func extractFoodName(from identifier: String) -> String {
        // MobileNet identifiers often have format "n01234567_food_name"
        // or "food_name, description"
        let components = identifier.components(separatedBy: ",")
        var name = components.first ?? identifier

        // Remove numeric prefixes
        if let underscoreIndex = name.firstIndex(of: "_") {
            name = String(name[name.index(after: underscoreIndex)...])
        }

        // Replace underscores with spaces and capitalize
        return name
            .replacingOccurrences(of: "_", with: " ")
            .capitalized
    }
}
