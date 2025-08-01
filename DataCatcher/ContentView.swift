import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            TemplatesView()
                .tabItem {
                    Image(systemName: "doc.text")
                    Text("Templates")
                }
                .tag(0)
            
            DataEntryView()
                .tabItem {
                    Image(systemName: "plus.circle")
                    Text("Data Entry")
                }
                .tag(1)
            
            DataListView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text("Data")
                }
                .tag(2)
            
            AnalysisView()
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Analysis")
                }
                .tag(3)
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
                .tag(4)
        }
        .accentColor(.blue)
    }
}

// MARK: - Templates View
struct TemplatesView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Template.name, ascending: true)],
        animation: .default)
    private var templates: FetchedResults<Template>
    
    @State private var showingCreateTemplate = false
    
    var body: some View {
        NavigationView {
            List {
                ForEach(templates) { template in
                    NavigationLink(destination: TemplateDetailView(template: template)) {
                        TemplateRowView(template: template)
                    }
                }
                .onDelete(perform: deleteTemplates)
            }
            .navigationTitle("Templates")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateTemplate = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingCreateTemplate) {
                CreateTemplateView()
            }
        }
    }
    
    private func deleteTemplates(offsets: IndexSet) {
        withAnimation {
            offsets.map { templates[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting template: \(error)")
            }
        }
    }
}

// MARK: - Data Entry View
struct DataEntryView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Template.name, ascending: true)],
        animation: .default)
    private var templates: FetchedResults<Template>
    
    var body: some View {
        NavigationView {
            List {
                ForEach(templates) { template in
                    NavigationLink(destination: DataEntryFormView(template: template)) {
                        VStack(alignment: .leading) {
                            Text(template.name ?? "Untitled Template")
                                .font(.headline)
                            Text("\(template.fields?.count ?? 0) fields")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Data Entry")
        }
    }
}

// MARK: - Data List View
struct DataListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \DataEntry.createdAt, ascending: false)],
        animation: .default)
    private var dataEntries: FetchedResults<DataEntry>
    
    var body: some View {
        NavigationView {
            List {
                ForEach(dataEntries) { entry in
                    NavigationLink(destination: DataEntryDetailView(entry: entry)) {
                        DataEntryRowView(entry: entry)
                    }
                }
                .onDelete(perform: deleteEntries)
            }
            .navigationTitle("Data")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button("Export CSV") {
                            exportToCSV()
                        }
                        Button("Export JSON") {
                            exportToJSON()
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
        }
    }
    
    private func deleteEntries(offsets: IndexSet) {
        withAnimation {
            offsets.map { dataEntries[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting entry: \(error)")
            }
        }
    }
    
    private func exportToCSV() {
        // TODO: Implement CSV export
    }
    
    private func exportToJSON() {
        // TODO: Implement JSON export
    }
}

// MARK: - Analysis View
struct AnalysisView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("Data Analysis")
                    .font(.largeTitle)
                    .padding()
                
                Text("Charts and analytics coming soon...")
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("Analysis")
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    @AppStorage("appTheme") private var appTheme = "system"
    @AppStorage("enableNotifications") private var enableNotifications = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appTheme) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                }
                
                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $enableNotifications)
                }
                
                Section("Data") {
                    Button("Export All Data") {
                        // TODO: Implement export all
                    }
                    
                    Button("Import Data") {
                        // TODO: Implement import
                    }
                    
                    Button("Clear All Data", role: .destructive) {
                        // TODO: Implement clear all
                    }
                }
                
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                    
                    Link("Privacy Policy", destination: URL(string: "https://yourwebsite.com/privacy")!)
                    Link("Terms of Service", destination: URL(string: "https://yourwebsite.com/terms")!)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

// MARK: - Preview
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}

// MARK: - Preview Persistence Controller
extension PersistenceController {
    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext
        
        // Create sample data for preview
        let template = Template(context: viewContext)
        template.id = UUID()
        template.name = "Sample Template"
        template.createdAt = Date()
        
        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()
} 