import SwiftUI
import CoreData

// MARK: - Template Row View
struct TemplateRowView: View {
    let template: Template
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(template.name ?? "Untitled Template")
                .font(.headline)
            
            HStack {
                Text("\(template.fields?.count ?? 0) fields")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                if let createdAt = template.createdAt {
                    Text(createdAt, style: .date)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Template Detail View
struct TemplateDetailView: View {
    let template: Template
    @Environment(\.managedObjectContext) private var viewContext
    @State private var showingEditTemplate = false
    
    var body: some View {
        List {
            Section("Template Information") {
                HStack {
                    Text("Name")
                    Spacer()
                    Text(template.name ?? "Untitled")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Fields")
                    Spacer()
                    Text("\(template.fields?.count ?? 0)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Entries")
                    Spacer()
                    Text("\(template.entries?.count ?? 0)")
                        .foregroundColor(.secondary)
                }
                
                if let createdAt = template.createdAt {
                    HStack {
                        Text("Created")
                        Spacer()
                        Text(createdAt, style: .date)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Section("Fields") {
                if let fields = template.fields?.allObjects as? [Field] {
                    ForEach(fields.sorted { ($0.order, $0.name ?? "") < ($1.order, $1.name ?? "") }, id: \.id) { field in
                        FieldRowView(field: field)
                    }
                } else {
                    Text("No fields defined")
                        .foregroundColor(.secondary)
                        .italic()
                }
            }
            
            Section("Recent Entries") {
                if let entries = template.entries?.allObjects as? [DataEntry] {
                    ForEach(entries.sorted { ($0.createdAt ?? Date.distantPast) > ($1.createdAt ?? Date.distantPast) }.prefix(5), id: \.id) { entry in
                        DataEntryRowView(entry: entry)
                    }
                } else {
                    Text("No entries yet")
                        .foregroundColor(.secondary)
                        .italic()
                }
            }
        }
        .navigationTitle(template.name ?? "Template")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditTemplate = true
                }
            }
        }
        .sheet(isPresented: $showingEditTemplate) {
            EditTemplateView(template: template)
        }
    }
}

// MARK: - Create Template View
struct CreateTemplateView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var templateName = ""
    @State private var fields: [FieldData] = []
    @State private var showingAddField = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template Details") {
                    TextField("Template Name", text: $templateName)
                }
                
                Section("Fields") {
                    ForEach(fields.indices, id: \.self) { index in
                        FieldDataRowView(fieldData: $fields[index])
                    }
                    .onDelete(perform: deleteFields)
                    
                    Button("Add Field") {
                        showingAddField = true
                    }
                }
            }
            .navigationTitle("Create Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTemplate()
                    }
                    .disabled(templateName.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddField) {
                AddFieldView { fieldData in
                    fields.append(fieldData)
                }
            }
        }
    }
    
    private func deleteFields(offsets: IndexSet) {
        fields.remove(atOffsets: offsets)
    }
    
    private func saveTemplate() {
        let template = Template(context: viewContext)
        template.id = UUID()
        template.name = templateName
        template.createdAt = Date()
        template.updatedAt = Date()
        
        for (index, fieldData) in fields.enumerated() {
            let field = Field(context: viewContext)
            field.id = UUID()
            field.name = fieldData.name
            field.fieldType = fieldData.type.rawValue
            field.isRequired = fieldData.isRequired
            field.order = Int16(index)
            field.options = fieldData.options
            field.validationRules = fieldData.validationRules
            field.template = template
        }
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving template: \(error)")
        }
    }
}

// MARK: - Edit Template View
struct EditTemplateView: View {
    let template: Template
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var templateName: String
    @State private var fields: [FieldData] = []
    @State private var showingAddField = false
    
    init(template: Template) {
        self.template = template
        self._templateName = State(initialValue: template.name ?? "")
        
        // Convert existing fields to FieldData
        let existingFields = (template.fields?.allObjects as? [Field]) ?? []
        let fieldDataArray = existingFields.sorted { $0.order < $1.order }.map { field in
            FieldData(
                name: field.name ?? "",
                type: FieldType(rawValue: field.fieldType ?? "text") ?? .text,
                isRequired: field.isRequired,
                options: field.options as? [String] ?? [],
                validationRules: field.validationRules as? [String: Any] ?? [:]
            )
        }
        self._fields = State(initialValue: fieldDataArray)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("Template Details") {
                    TextField("Template Name", text: $templateName)
                }
                
                Section("Fields") {
                    ForEach(fields.indices, id: \.self) { index in
                        FieldDataRowView(fieldData: $fields[index])
                    }
                    .onDelete(perform: deleteFields)
                    .onMove(perform: moveFields)
                    
                    Button("Add Field") {
                        showingAddField = true
                    }
                }
            }
            .navigationTitle("Edit Template")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveTemplate()
                    }
                    .disabled(templateName.isEmpty)
                }
            }
            .sheet(isPresented: $showingAddField) {
                AddFieldView { fieldData in
                    fields.append(fieldData)
                }
            }
        }
    }
    
    private func deleteFields(offsets: IndexSet) {
        fields.remove(atOffsets: offsets)
    }
    
    private func moveFields(from source: IndexSet, to destination: Int) {
        fields.move(fromOffsets: source, toOffset: destination)
    }
    
    private func saveTemplate() {
        template.name = templateName
        template.updatedAt = Date()
        
        // Remove existing fields
        if let existingFields = template.fields?.allObjects as? [Field] {
            for field in existingFields {
                viewContext.delete(field)
            }
        }
        
        // Add new fields
        for (index, fieldData) in fields.enumerated() {
            let field = Field(context: viewContext)
            field.id = UUID()
            field.name = fieldData.name
            field.fieldType = fieldData.type.rawValue
            field.isRequired = fieldData.isRequired
            field.order = Int16(index)
            field.options = fieldData.options
            field.validationRules = fieldData.validationRules
            field.template = template
        }
        
        do {
            try viewContext.save()
            dismiss()
        } catch {
            print("Error saving template: \(error)")
        }
    }
}

// MARK: - Field Row View
struct FieldRowView: View {
    let field: Field
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(field.name ?? "Unnamed Field")
                    .font(.headline)
                
                Spacer()
                
                if field.isRequired {
                    Text("Required")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.2))
                        .foregroundColor(.red)
                        .cornerRadius(4)
                }
            }
            
            Text(field.fieldType ?? "text")
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Supporting Types
struct FieldData {
    var name: String
    var type: FieldType
    var isRequired: Bool
    var options: [String]
    var validationRules: [String: Any]
}

enum FieldType: String, CaseIterable {
    case text = "text"
    case number = "number"
    case date = "date"
    case boolean = "boolean"
    case dropdown = "dropdown"
    case multiselect = "multiselect"
    
    var displayName: String {
        switch self {
        case .text: return "Text"
        case .number: return "Number"
        case .date: return "Date"
        case .boolean: return "Boolean"
        case .dropdown: return "Dropdown"
        case .multiselect: return "Multi-select"
        }
    }
}

// MARK: - Field Data Row View
struct FieldDataRowView: View {
    @Binding var fieldData: FieldData
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(fieldData.name.isEmpty ? "Unnamed Field" : fieldData.name)
                    .font(.headline)
                
                Spacer()
                
                if fieldData.isRequired {
                    Text("Required")
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red.opacity(0.2))
                        .foregroundColor(.red)
                        .cornerRadius(4)
                }
            }
            
            Text(fieldData.type.displayName)
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Add Field View
struct AddFieldView: View {
    @Environment(\.dismiss) private var dismiss
    let onAdd: (FieldData) -> Void
    
    @State private var fieldName = ""
    @State private var fieldType: FieldType = .text
    @State private var isRequired = false
    @State private var options: [String] = []
    @State private var newOption = ""
    
    var body: some View {
        NavigationView {
            Form {
                Section("Field Details") {
                    TextField("Field Name", text: $fieldName)
                    
                    Picker("Field Type", selection: $fieldType) {
                        ForEach(FieldType.allCases, id: \.self) { type in
                            Text(type.displayName).tag(type)
                        }
                    }
                    
                    Toggle("Required", isOn: $isRequired)
                }
                
                if fieldType == .dropdown || fieldType == .multiselect {
                    Section("Options") {
                        ForEach(options, id: \.self) { option in
                            Text(option)
                        }
                        .onDelete(perform: deleteOptions)
                        
                        HStack {
                            TextField("New Option", text: $newOption)
                            Button("Add") {
                                if !newOption.isEmpty {
                                    options.append(newOption)
                                    newOption = ""
                                }
                            }
                            .disabled(newOption.isEmpty)
                        }
                    }
                }
            }
            .navigationTitle("Add Field")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        let fieldData = FieldData(
                            name: fieldName,
                            type: fieldType,
                            isRequired: isRequired,
                            options: options,
                            validationRules: [:]
                        )
                        onAdd(fieldData)
                        dismiss()
                    }
                    .disabled(fieldName.isEmpty)
                }
            }
        }
    }
    
    private func deleteOptions(offsets: IndexSet) {
        options.remove(atOffsets: offsets)
    }
} 