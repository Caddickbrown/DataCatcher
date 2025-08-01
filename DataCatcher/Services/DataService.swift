import Foundation
import CoreData
import SwiftUI

// MARK: - Data Service
class DataService: ObservableObject {
    static let shared = DataService()
    
    private init() {}
    
    // MARK: - Import Functions
    func importFromCSV(_ csvString: String, context: NSManagedObjectContext) throws {
        let lines = csvString.components(separatedBy: .newlines)
        guard lines.count > 1 else { throw DataServiceError.invalidFormat }
        
        let headers = lines[0].components(separatedBy: ",")
        let dataLines = Array(lines.dropFirst())
        
        for line in dataLines where !line.isEmpty {
            let values = parseCSVLine(line)
            guard values.count >= 3 else { continue }
            
            let templateName = values[0]
            let dateString = values[1]
            let timeString = values[2]
            
            // Find or create template
            let template = findOrCreateTemplate(name: templateName, context: context)
            
            // Create data entry
            let entry = DataEntry(context: context)
            entry.id = UUID()
            entry.templateName = templateName
            entry.template = template
            
            // Parse date and time
            if let date = parseDate(dateString: dateString, timeString: timeString) {
                entry.createdAt = date
            } else {
                entry.createdAt = Date()
            }
            
            // Parse field values
            var fieldValues: [String: Any] = [:]
            for (index, header) in headers.enumerated().dropFirst(3) {
                if index < values.count {
                    fieldValues[header] = parseFieldValue(values[index])
                }
            }
            entry.values = fieldValues
        }
        
        try context.save()
    }
    
    func importFromJSON(_ jsonString: String, context: NSManagedObjectContext) throws {
        guard let data = jsonString.data(using: .utf8) else {
            throw DataServiceError.invalidFormat
        }
        
        let jsonArray = try JSONSerialization.jsonObject(with: data) as? [[String: Any]] ?? []
        
        for entryDict in jsonArray {
            guard let templateName = entryDict["template"] as? String else { continue }
            
            // Find or create template
            let template = findOrCreateTemplate(name: templateName, context: context)
            
            // Create data entry
            let entry = DataEntry(context: context)
            entry.id = UUID()
            entry.templateName = templateName
            entry.template = template
            
            // Parse date
            if let timestamp = entryDict["createdAt"] as? TimeInterval {
                entry.createdAt = Date(timeIntervalSince1970: timestamp)
            } else {
                entry.createdAt = Date()
            }
            
            // Parse data
            if let data = entryDict["data"] as? [String: Any] {
                entry.values = data
            }
        }
        
        try context.save()
    }
    
    // MARK: - Export Functions
    func exportToCSV(entries: [DataEntry]) -> String {
        return ExportService.exportToCSV(entries: entries)
    }
    
    func exportToJSON(entries: [DataEntry]) -> String {
        return ExportService.exportToJSON(entries: entries)
    }
    
    // MARK: - Validation Functions
    func validateTemplate(_ template: Template) -> [String] {
        var errors: [String] = []
        
        if template.name?.isEmpty ?? true {
            errors.append("Template name is required")
        }
        
        if let fields = template.fields?.allObjects as? [Field] {
            for field in fields {
                if field.name?.isEmpty ?? true {
                    errors.append("Field name is required")
                }
                
                if field.fieldType?.isEmpty ?? true {
                    errors.append("Field type is required")
                }
                
                if (field.fieldType == "dropdown" || field.fieldType == "multiselect") {
                    let options = field.options as? [String] ?? []
                    if options.isEmpty {
                        errors.append("Dropdown/multiselect fields must have options")
                    }
                }
            }
        } else {
            errors.append("Template must have at least one field")
        }
        
        return errors
    }
    
    func validateDataEntry(_ entry: DataEntry, template: Template) -> [String] {
        var errors: [String] = []
        
        guard let values = entry.values as? [String: Any] else {
            errors.append("Invalid data format")
            return errors
        }
        
        if let fields = template.fields?.allObjects as? [Field] {
            for field in fields {
                let fieldName = field.name ?? ""
                let value = values[fieldName]
                
                if field.isRequired {
                    if value == nil {
                        errors.append("\(fieldName) is required")
                    } else if let stringValue = value as? String, stringValue.isEmpty {
                        errors.append("\(fieldName) is required")
                    }
                }
                
                // Type validation
                if let value = value {
                    switch field.fieldType {
                    case "number":
                        if !(value is NSNumber) {
                            errors.append("\(fieldName) must be a number")
                        }
                    case "date":
                        if !(value is Date) {
                            errors.append("\(fieldName) must be a date")
                        }
                    case "boolean":
                        if !(value is Bool) {
                            errors.append("\(fieldName) must be true or false")
                        }
                    case "dropdown":
                        if let stringValue = value as? String {
                            let options = field.options as? [String] ?? []
                            if !options.contains(stringValue) {
                                errors.append("\(fieldName) must be one of the available options")
                            }
                        }
                    case "multiselect":
                        if let arrayValue = value as? [String] {
                            let options = field.options as? [String] ?? []
                            for selectedOption in arrayValue {
                                if !options.contains(selectedOption) {
                                    errors.append("\(fieldName) contains invalid option: \(selectedOption)")
                                }
                            }
                        }
                    default:
                        break
                    }
                }
            }
        }
        
        return errors
    }
    
    // MARK: - Helper Functions
    private func findOrCreateTemplate(name: String, context: NSManagedObjectContext) -> Template {
        let fetchRequest: NSFetchRequest<Template> = Template.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "name == %@", name)
        
        if let existingTemplate = try? context.fetch(fetchRequest).first {
            return existingTemplate
        } else {
            let template = Template(context: context)
            template.id = UUID()
            template.name = name
            template.createdAt = Date()
            template.updatedAt = Date()
            return template
        }
    }
    
    private func parseCSVLine(_ line: String) -> [String] {
        var result: [String] = []
        var current = ""
        var inQuotes = false
        
        for char in line {
            switch char {
            case "\"":
                inQuotes.toggle()
            case ",":
                if !inQuotes {
                    result.append(current.trimmingCharacters(in: .whitespaces))
                    current = ""
                } else {
                    current.append(char)
                }
            default:
                current.append(char)
            }
        }
        
        result.append(current.trimmingCharacters(in: .whitespaces))
        return result
    }
    
    private func parseDate(dateString: String, timeString: String) -> Date? {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy"
        
        if let date = formatter.date(from: dateString) {
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "h:mm a"
            
            if let time = timeFormatter.date(from: timeString) {
                let calendar = Calendar.current
                let timeComponents = calendar.dateComponents([.hour, .minute], from: time)
                return calendar.date(bySettingHour: timeComponents.hour ?? 0, minute: timeComponents.minute ?? 0, second: 0, of: date)
            }
        }
        
        return nil
    }
    
    private func parseFieldValue(_ value: String) -> Any {
        // Try to parse as number
        if let number = Double(value) {
            return number
        }
        
        // Try to parse as boolean
        let lowercased = value.lowercased()
        if lowercased == "true" || lowercased == "yes" {
            return true
        } else if lowercased == "false" || lowercased == "no" {
            return false
        }
        
        // Try to parse as date
        let dateFormatters = [
            "yyyy-MM-dd",
            "MM/dd/yyyy",
            "dd/MM/yyyy"
        ]
        
        for format in dateFormatters {
            let formatter = DateFormatter()
            formatter.dateFormat = format
            if let date = formatter.date(from: value) {
                return date
            }
        }
        
        // Return as string
        return value
    }
}

// MARK: - Data Service Error
enum DataServiceError: Error, LocalizedError {
    case invalidFormat
    case importFailed
    case exportFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidFormat:
            return "The file format is invalid"
        case .importFailed:
            return "Failed to import data"
        case .exportFailed:
            return "Failed to export data"
        }
    }
} 