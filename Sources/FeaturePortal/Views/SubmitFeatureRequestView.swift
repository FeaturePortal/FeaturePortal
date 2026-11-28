import SwiftUI

struct SubmitFeatureRequestView: View {
    let model: FeaturePortalModel

    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    @State private var title = ""
    @State private var description = ""
    @State private var email = ""
    @State private var isSubmitting = false
    @State private var showError = false

    private enum Field {
        case title, description, email
    }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text("New request")
                            .font(.system(.largeTitle, design: .serif).weight(.semibold))
                            .accessibilityAddTraits(.isHeader)
                        #if os(iOS)
                        Spacer(minLength: 0)
                        Button("Cancel") { dismiss() }
                            .frame(minHeight: 44)
                            .disabled(isSubmitting)
                        #endif
                    }

                    VStack(alignment: .leading, spacing: 18) {
                        formField("Title", note: "3–120 characters", field: .title, warning: cleanTitle.utf16.count > 120) {
                            TextField("Give your idea a name", text: $title)
                                #if os(iOS)
                                .textInputAutocapitalization(.sentences)
                                #endif
                                .submitLabel(.next)
                                .onSubmit { focusedField = .description }
                        }

                        formField("Description", note: "10–5,000 characters", field: .description, warning: cleanDescription.utf16.count > 5_000) {
                            TextField("What would you like to do?", text: $description, axis: .vertical)
                                .lineLimit(4...9)
                                #if os(iOS)
                                .textInputAutocapitalization(.sentences)
                                #endif
                        }

                        formField("Email", note: "Optional", field: .email) {
                            TextField("you@example.com", text: $email)
                                #if os(iOS)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                #endif
                                .autocorrectionDisabled()
                                .textContentType(.emailAddress)
                                .submitLabel(.done)
                                .onSubmit { focusedField = nil }
                        }
                    }
                    .disabled(isSubmitting)

                    if !emailIsValid {
                        Label("Enter an email address with an @ sign.", systemImage: "info.circle")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(maxWidth: 560, alignment: .leading)
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            #endif

            Divider()
            footer
        }
        .background(Color.featurePortalBackground)
        .tint(.featurePortalPrimary)
        .interactiveDismissDisabled(isSubmitting)
        .alert("Couldn’t submit request", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your draft is here. Try submitting it again.")
        }
        #if os(macOS)
        .onAppear { focusedField = .title }
        #endif
    }

    private func formField<Content: View>(
        _ label: LocalizedStringKey,
        note: LocalizedStringKey,
        field: Field,
        warning: Bool = false,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text(label).font(.headline)
                    Spacer()
                    Text(note).font(.caption).foregroundStyle(warning ? Color.featurePortalRed : .secondary)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).font(.headline)
                    Text(note).font(.caption).foregroundStyle(warning ? Color.featurePortalRed : .secondary)
                }
            }
            .accessibilityHidden(true)

            content()
                .font(.body)
                .textFieldStyle(.plain)
                .focused($focusedField, equals: field)
                .padding(12)
                .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
                .background(Color.featurePortalCardBackground, in: .rect(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(focusedField == field ? Color.featurePortalPrimary : .featurePortalBorder,
                                      lineWidth: focusedField == field ? 1.5 : 1)
                        .allowsHitTesting(false)
                }
                .accessibilityLabel(Text(label))
                .accessibilityHint(Text(note))
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            #if os(macOS)
            Spacer()
            Button("Cancel") { dismiss() }
                .keyboardShortcut(.cancelAction)
                .disabled(isSubmitting)
            #endif

            Button(action: submitRequest) {
                HStack(spacing: 8) {
                    if isSubmitting {
                        ProgressView().controlSize(.small)
                        Text("Submitting…")
                    } else {
                        Label("Submit request", systemImage: "arrow.up.circle.fill")
                    }
                }
                .font(.headline)
                #if os(iOS)
                .frame(maxWidth: .infinity, minHeight: 32)
                #endif
            }
            .buttonStyle(.borderedProminent)
            .tint(.featurePortalActionFill)
            .buttonBorderShape(.roundedRectangle(radius: 12))
            .controlSize(.large)
            .keyboardShortcut(.return, modifiers: .command)
            .disabled(!isValid || isSubmitting)
        }
        .frame(maxWidth: 560)
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color.featurePortalCardBackground)
    }

    private var cleanTitle: String { title.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var cleanDescription: String { description.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var cleanEmail: String { email.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var emailIsValid: Bool { cleanEmail.isEmpty || cleanEmail.contains("@") }
    private var isValid: Bool {
        cleanTitle.count >= 3 && cleanTitle.utf16.count <= 120 &&
        cleanDescription.count >= 10 && cleanDescription.utf16.count <= 5_000 && emailIsValid
    }

    private func submitRequest() {
        guard isValid, !isSubmitting else { return }
        let request = FeatureWishRequest(title: cleanTitle, description: cleanDescription,
                                         authorEmail: cleanEmail.isEmpty ? nil : cleanEmail)
        isSubmitting = true
        focusedField = nil
        Task {
            defer { isSubmitting = false }
            do {
                try await model.submitFeatureRequest(request)
                dismiss()
            } catch {
                FeaturePortalLog.ui.error("Request submission failed")
                showError = true
            }
        }
    }
}

#Preview {
    SubmitFeatureRequestView(model: FeaturePortalModel(useMockData: true))
}
