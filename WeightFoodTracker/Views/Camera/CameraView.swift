//
//  CameraView.swift
//  WeightFoodTracker
//

import SwiftUI

struct CameraView: View {
    @EnvironmentObject var foodViewModel: FoodViewModel
    @StateObject private var cameraViewModel = CameraViewModel()
    @StateObject private var recognitionService = FoodRecognitionService()

    @State private var showRecognitionResult = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                if let image = cameraViewModel.capturedImage {
                    // Show captured image
                    capturedImageView(image)
                } else {
                    // Show capture options
                    captureOptionsView
                }
            }
            .padding()
            .navigationTitle("Scan Food")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $cameraViewModel.showImagePicker) {
                ImagePicker(
                    image: $cameraViewModel.capturedImage,
                    sourceType: cameraViewModel.sourceType
                )
            }
            .sheet(isPresented: $showRecognitionResult) {
                FoodRecognitionView(
                    image: cameraViewModel.capturedImage,
                    recognizedFood: recognitionService.recognizedFood,
                    confidence: recognitionService.confidence,
                    estimatedCalories: recognitionService.estimatedCalories,
                    onSave: { name, calories, mealType in
                        foodViewModel.addFoodEntry(
                            name: name,
                            calories: calories,
                            mealType: mealType,
                            photo: cameraViewModel.capturedImage
                        )
                        cameraViewModel.clearImage()
                        showRecognitionResult = false
                    },
                    onCancel: {
                        showRecognitionResult = false
                    }
                )
            }
            .onChange(of: cameraViewModel.capturedImage) { newImage in
                if let image = newImage {
                    recognitionService.classifyImage(image)
                }
            }
            .onChange(of: recognitionService.recognizedFood) { food in
                if food != nil && !recognitionService.isProcessing {
                    showRecognitionResult = true
                }
            }
        }
    }

    // MARK: - Capture Options View

    private var captureOptionsView: some View {
        VStack(spacing: 30) {
            Spacer()

            // Camera Icon
            Image(systemName: "camera.viewfinder")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Scan Your Food")
                .font(.title2.bold())

            Text("Take a photo of your meal and our AI will identify it and estimate the calories")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Spacer()

            // Capture Buttons
            VStack(spacing: 16) {
                Button(action: cameraViewModel.openCamera) {
                    Label("Take Photo", systemImage: "camera.fill")
                        .primaryButtonStyle()
                }
                .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                Button(action: cameraViewModel.openPhotoLibrary) {
                    Label("Choose from Library", systemImage: "photo.fill")
                        .secondaryButtonStyle()
                }
            }
            .padding(.horizontal)

            Spacer()
        }
    }

    // MARK: - Captured Image View

    private func capturedImageView(_ image: UIImage) -> some View {
        VStack(spacing: 20) {
            Image(uiImage: image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxHeight: 350)
                .cornerRadius(16)
                .shadow(radius: 5)

            if recognitionService.isProcessing {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Analyzing food...")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .padding()
            } else if let error = recognitionService.errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    Button("Try Again") {
                        recognitionService.classifyImage(image)
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
            }

            Spacer()

            HStack(spacing: 16) {
                Button(action: {
                    cameraViewModel.clearImage()
                }) {
                    Label("Retake", systemImage: "arrow.counterclockwise")
                        .secondaryButtonStyle()
                }

                if recognitionService.recognizedFood != nil {
                    Button(action: {
                        showRecognitionResult = true
                    }) {
                        Label("View Result", systemImage: "checkmark")
                            .primaryButtonStyle()
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

#Preview {
    CameraView()
        .environmentObject(FoodViewModel(context: PersistenceController.preview.container.viewContext))
}
