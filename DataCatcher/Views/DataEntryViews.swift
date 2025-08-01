import SwiftUI
import CoreData

// MARK: - Data Entry Form View
struct DataEntryFormView: View {
    let template: Template
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var formData: [String: Any] = [:]
    @State private var showingSaveAlert = false
    @State private var saveError: String?
    
    var body: some View {
        Form {
            if let fields = template.fields?.allObjects as? [Field] {
                ForEach(fields.sorted { $0.order < $1.order }, id: \.id) { field in
                    Section(field.name ?? "Unnamed Field") {
                        FieldInputView(field: field, value: binding(for: field))
                    }
                }
            }
        }
        .navigationTitle(template.name ?? "Data Entry")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveEntry()
                }
                .disabled(!isFormValid)
            }
        }
        .alert("Save Error", isPresented: $showingSaveAlert) {
            Button("OK") { }
        } message: {
            Text(saveError ?? "Unknown error occurred")
        }
    }
    
    private func binding(for field: Field) -> Binding<Any> {
        Binding(
            get: {
                formData[field.name ?? ""] ?? getDefaultValue(for: field)
            },
            set: { newValue in
                formData[field.name ?? ""] = newValue
            }
        )
    }
    
    private func getDefaultValue(for field: Field) -> Any {
        switch field.fieldType {
        case "text":
            return ""
        case "number":
            return 0
        case "date":
            return Date()
        case "boolean":
            return false
        case "dropdown":
            return ""
        case "multiselect":
            return [String]()
        default:
            return ""
        }
    }
    
    private var isFormValid: Bool {
        guard let fields = template.fields?.allObjects as? [Field] else { return false }
        
        for field in fields {
            if field.isRequired {
                let value = formData[field.name ?? ""]
                if value == nil || (value is String && (value as? String ?? "").isEmpty) {
                    return false
                }
            }
        }
        return true
    }
    
    private func saveEntry() {
        let entry = DataEntry(context: viewContext)
        entry.id = UUID()
        entry.templateName = template.name
        entry.createdAt = Date()
        entry.values = formData
        entry.template = template
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            saveError = error.localizedDescription
            showingSaveAlert = true
        }
    }
}

// MARK: - Field Input View
struct FieldInputView: View {
    let field: Field
    @Binding var value: Any
    
    var body: some View {
        switch field.fieldType {
        case "text":
            TextField("Enter text", text: textBinding)
        case "number":
            HStack {
                TextField("Enter number", value: numberBinding, format: .number)
                    .keyboardType(.decimalPad)
            }
        case "date":
            DatePicker("Select date", selection: dateBinding, displayedComponents: .date)
        case "boolean":
            Toggle(field.name ?? "Toggle", isOn: booleanBinding)
        case "dropdown":
            Picker(field.name ?? "Select option", selection: textBinding) {
                Text("Select an option").tag("")
                ForEach(field.options as? [String] ?? [], id: \.self) { option in
                    Text(option).tag(option)
                }
            }
        case "multiselect":
            MultiSelectView(options: field.options as? [String] ?? [], selectedOptions: multiSelectBinding)
        default:
            TextField("Enter value", text: textBinding)
        }
    }
    
    private var textBinding: Binding<String> {
        Binding(
            get: { value as? String ?? "" },
            set: { value = $0 }
        )
    }
    
    private var numberBinding: Binding<Double> {
        Binding(
            get: { value as? Double ?? 0 },
            set: { value = $0 }
        )
    }
    
    private var dateBinding: Binding<Date> {
        Binding(
            get: { value as? Date ?? Date() },
            set: { value = $0 }
        )
    }
    
    private var booleanBinding: Binding<Bool> {
        Binding(
            get: { value as? Bool ?? false },
            set: { value = $0 }
        )
    }
    
    private var multiSelectBinding: Binding<[String]> {
        Binding(
            get: { value as? [String] ?? [] },
            set: { value = $0 }
        )
    }
}

// MARK: - Multi Select View
struct MultiSelectView: View {
    let options: [String]
    @Binding var selectedOptions: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(options, id: \.self) { option in
                HStack {
                    Button(action: {
                        if selectedOptions.contains(option) {
                            selectedOptions.removeAll { $0 == option }
                        } else {
                            selectedOptions.append(option)
                        }
                    }) {
                        HStack {
                            Image(systemName: selectedOptions.contains(option) ? "checkmark.square.fill" : "square")
                                .foregroundColor(selectedOptions.contains(option) ? .blue : .gray)
                            Text(option)
                            Spacer()
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}

// MARK: - Data Entry Row View
struct DataEntryRowView: View {
    let entry: DataEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.templateName ?? "Unknown Template")
                    .font(.headline)
                
                Spacer()
                
                if let createdAt = entry.createdAt {
                    Text(createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if let values = entry.values as? [String: Any] {
                Text("\(values.count) fields")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Data Entry Detail View
struct DataEntryDetailView: View {
    let entry: DataEntry
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingDeleteAlert = false
    
    var body: some View {
        List {
            Section("Entry Information") {
                HStack {
                    Text("Template")
                    Spacer()
                    Text(entry.templateName ?? "Unknown")
                        .foregroundColor(.secondary)
                }
                
                if let createdAt = entry.createdAt {
                    HStack {
                        Text("Created")
                        Spacer()
                        Text(createdAt, style: .date)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let createdAt = entry.createdAt {
                    HStack {
                        Text("Time")
                        Spacer()
                        Text(createdAt, style: .time)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            if let values = entry.values as? [String: Any] {
                Section("Data") {
                    ForEach(Array(values.keys.sorted()), id: \.self) { key in
                        HStack {
                            Text(key)
                                .font(.headline)
                            Spacer()
                            Text(formatValue(values[key]))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Entry Details")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Delete", role: .destructive) {
                    showingDeleteAlert = true
                }
            }
        }
        .alert("Delete Entry", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteEntry()
            }
        } message: {
            Text("Are you sure you want to delete this entry? This action cannot be undone.")
        }
    }
    
    private func formatValue(_ value: Any?) -> String {
        guard let value = value else { return "N/A" }
        
        switch value {
        case let string as String:
            return string.isEmpty ? "N/A" : string
        case let number as NSNumber:
            return number.stringValue
        case let date as Date:
            return date.formatted(date: .abbreviated, time: .shortened)
        case let bool as Bool:
            return bool ? "Yes" : "No"
        case let array as [String]:
            return array.isEmpty ? "None selected" : array.joined(separator: ", ")
        default:
            return "\(value)"
        }
    }
    
    private func deleteEntry() {
        viewContext.delete(entry)
        
        do {
            try viewContext.save()
        } catch {
            print("Error deleting entry: \(error)")
        }
    }
}

// MARK: - Export Service
class ExportService {
    static func exportToCSV(entries: [DataEntry]) -> String {
        var csv = "Template,Date,Time"
        
        // Get all unique field names
        var allFields = Set<String>()
        for entry in entries {
            if let values = entry.values as? [String: Any] {
                allFields.formUnion(values.keys)
            }
        }
        
        // Add field names to header
        for field in allFields.sorted() {
            csv += ",\(field)"
        }
        csv += "\n"
        
        // Add data rows
        for entry in entries {
            csv += "\(entry.templateName ?? ""),"
            if let createdAt = entry.createdAt {
                csv += "\(createdAt.formatted(date: .abbreviated, time: .omitted)),"
                csv += "\(createdAt.formatted(date: .omitted, time: .shortened)),"
            } else {
                csv += ",,"
            }
            
            if let values = entry.values as? [String: Any] {
                for field in allFields.sorted() {
                    let value = values[field]
                    csv += "\(formatCSVValue(value)),"
                }
            }
            csv += "\n"
        }
        
        return csv
    }
    
    static func exportToJSON(entries: [DataEntry]) -> String {
        var jsonArray: [[String: Any]] = []
        
        for entry in entries {
            var entryDict: [String: Any] = [
                "template": entry.templateName ?? "",
                "createdAt": entry.createdAt?.timeIntervalSince1970 ?? 0
            ]
            
            if let values = entry.values as? [String: Any] {
                entryDict["data"] = values
            }
            
            jsonArray.append(entryDict)
        }
        
        let data = try? JSONSerialization.data(withJSONObject: jsonArray, options: .prettyPrinted)
        return String(data: data ?? Data(), encoding: .utf8) ?? "[]"
    }
    
    private static func formatCSVValue(_ value: Any?) -> String {
        guard let value = value else { return "" }
        
        let stringValue = "\(value)"
        // Escape quotes and wrap in quotes if contains comma or newline
        if stringValue.contains(",") || stringValue.contains("\n") || stringValue.contains("\"") {
            return "\"\(stringValue.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return stringValue
    }
} 