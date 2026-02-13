//
//  SettingsView.swift
//  WeightFoodTracker
//

import SwiftUI

struct SettingsView: View {
    @State private var apiKey: String = ""
    @State private var hasExistingKey: Bool = false
    @State private var showSaveConfirmation: Bool = false
    @State private var showDeleteConfirmation: Bool = false
    @State private var showKey: Bool = false

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("OpenAI API Key")
                        .font(.headline)
                    Text("Required for AI-powered calorie estimation. Your key is stored securely in the device Keychain.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                if hasExistingKey {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("API key configured")
                        Spacer()
                        Button("Remove") {
                            showDeleteConfirmation = true
                        }
                        .foregroundColor(.red)
                    }
                }

                HStack {
                    if showKey {
                        TextField("sk-...", text: $apiKey)
                            .textFieldStyle(.roundedBorder)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()
                    } else {
                        SecureField("sk-...", text: $apiKey)
                            .textFieldStyle(.roundedBorder)
                    }
                    Button(action: { showKey.toggle() }) {
                        Image(systemName: showKey ? "eye.slash" : "eye")
                    }
                }

                Button(action: saveApiKey) {
                    Text(hasExistingKey ? "Update Key" : "Save Key")
                }
                .disabled(apiKey.trimmingCharacters(in: .whitespaces).isEmpty)
            } header: {
                Text("AI Food Recognition")
            } footer: {
                Text("Without an API key, food recognition uses on-device ML which identifies food names only. With an API key, GPT-4o provides both food identification and calorie estimation.")
            }

            Section {
                HStack {
                    Text("Recognition Mode")
                    Spacer()
                    Text(hasExistingKey ? "GPT-4o (Cloud)" : "On-Device ML")
                        .foregroundColor(.secondary)
                }
            } header: {
                Text("Status")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            hasExistingKey = KeychainHelper.hasApiKey
        }
        .alert("Key Saved", isPresented: $showSaveConfirmation) {
            Button("OK", role: .cancel) {}
        }
        .alert("Remove API Key?", isPresented: $showDeleteConfirmation) {
            Button("Remove", role: .destructive) {
                _ = KeychainHelper.deleteApiKey()
                hasExistingKey = false
                apiKey = ""
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Food recognition will fall back to on-device ML.")
        }
    }

    private func saveApiKey() {
        let trimmed = apiKey.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        if KeychainHelper.save(apiKey: trimmed) {
            hasExistingKey = true
            apiKey = ""
            showSaveConfirmation = true
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
