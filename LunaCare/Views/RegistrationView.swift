//
//  RegistrationView.swift
//  LunaCare
//
//  Created by Mathew Boyd on 2025-10-09.
//  Updated by Fernanda
//

import SwiftUI

struct RegistrationView: View {
    @EnvironmentObject var auth: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var firstName: String
    @State private var lastName: String
    @State private var username        = ""
    @State private var password        = ""
    @State private var confirmPassword = ""
    @State private var isCaregiver     = false

    @State private var localError = ""
    @State private var isLoading  = false
    @State private var agreedToTerms = false
    @State private var shownDocument: LegalDocument?

    /// When `true` the view was pushed from Settings (inside an existing HomeView),
    /// so a successful sign-up pops back instead of relying on ContentView's root swap.
    private let isFromSettings: Bool

    init(firstName: String = "", lastName: String = "", isFromSettings: Bool = false) {
        self._firstName    = State(initialValue: firstName)
        self._lastName     = State(initialValue: lastName)
        self.isFromSettings = isFromSettings
    }

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            Text("Registration:")
                .font(.title)
                .fontWeight(.semibold)
                .foregroundColor(Color(.systemIndigo))

            VStack(spacing: 15) {
                // Guests upgrading from Settings are always mothers, so only offer the choice on a fresh sign-up.
                if !isFromSettings {
                    Picker("I am a", selection: $isCaregiver) {
                        Text("New mother").tag(false)
                        Text("Family caregiver").tag(true)
                    }
                    .pickerStyle(.segmented)

                    if isCaregiver {
                        Text("Sign up with the email address she invited and you'll be linked to her automatically.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }

                TextField("First Name", text: $firstName)
                    .textFieldStyle(.roundedBorder)
                TextField("Last Name", text: $lastName)
                    .textFieldStyle(.roundedBorder)
                TextField("User Name (email)", text: $username)
                    .textFieldStyle(.roundedBorder)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                SecureField("Password", text: $password)
                    .textFieldStyle(.roundedBorder)
                SecureField("Password Confirmation", text: $confirmPassword)
                    .textFieldStyle(.roundedBorder)
            }
            .padding(.horizontal, 40)
            .padding(.top, 40)

            termsAgreement
                .padding(.horizontal, 40)

            if !localError.isEmpty || !auth.errorMessage.isEmpty {
                Text(localError.isEmpty ? auth.errorMessage : localError)
                    .font(.footnote)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Button {
                guard !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                      !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    localError = "Please enter your first and last name."
                    return
                }
                guard !username.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, !password.isEmpty else {
                    localError = "Please fill in email and password."
                    return
                }
                guard password == confirmPassword else {
                    localError = "Passwords do not match."
                    return
                }
                isLoading  = true
                localError = ""
                auth.signUp(email: username,
                            password: password,
                            firstName: firstName,
                            lastName: lastName,
                            asCaregiver: isCaregiver && !isFromSettings) { success in
                    isLoading = false
                    if success && isFromSettings {
                        dismiss()
                    }
                }
            } label: {
                HStack {
                    if isLoading { ProgressView().tint(.white) }
                    Text(isLoading ? "Registering…" : "Register")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                }
                .padding()
                .background(Color(.systemIndigo))
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(.horizontal, 40)
            }
            .disabled(isLoading || !agreedToTerms)
            .opacity(agreedToTerms ? 1 : 0.5)

            Spacer()
        }
        .onAppear { auth.errorMessage = "" }
        .sheet(item: $shownDocument) { document in
            NavigationStack {
                LegalDocumentView(document: document)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { shownDocument = nil }
                        }
                    }
            }
        }
    }

    /// Required before an account can be created. Unticked by default.
    private var termsAgreement: some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                agreedToTerms.toggle()
            } label: {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .font(.title3)
                    .foregroundColor(Color(.systemIndigo))
            }
            .accessibilityLabel("Agree to the Terms of Use and Privacy Policy")
            .accessibilityValue(agreedToTerms ? "Checked" : "Not checked")

            VStack(alignment: .leading, spacing: 4) {
                Text("I agree to the Terms of Use and Privacy Policy. LunaCare is not a medical diagnosis.")
                    .font(.footnote)
                HStack(spacing: 16) {
                    Button(LegalDocument.terms.title) { shownDocument = .terms }
                    Button(LegalDocument.privacy.title) { shownDocument = .privacy }
                }
                .font(.footnote.weight(.semibold))
                .foregroundColor(Color(.systemIndigo))
            }
            Spacer(minLength: 0)
        }
    }
}

#Preview {
    RegistrationView().environmentObject(AuthViewModel())
}
