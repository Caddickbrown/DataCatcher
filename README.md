# DataCatcher

DataCatcher is an iOS and macOS Swift App that can be used to input and store data from a user. It is designed to be used by a user to input data into a template and then store the data in a database. The templates can be created by the user and then data can be input into forms. The data can be exported to CSV or JSON files. The data can be imported from CSV or JSON files. The data can be analyzed and visualized.

**Everything is Private and Local.** Your data never leaves your device.

## Features

### Core Functionality
- **Template Creation**: Create custom data entry templates with various field types
- **Data Storage**: Secure local database storage using Core Data
- **Data Entry**: Intuitive forms for data input based on your templates
- **Data Analysis**: Built-in analytics and reporting tools
- **Data Visualization**: Charts and graphs for data insights
- **Data Export**: Export to CSV or JSON formats
- **Data Import**: Import from CSV or JSON files
- **Privacy**: All data stays on your device - no cloud dependencies

### Advanced Features
- **Field Types**: Text, Number, Date, Boolean, Dropdown, Multi-select
- **Validation**: Custom validation rules for data integrity
- **Search & Filter**: Powerful search and filtering capabilities
- **Backup & Restore**: Local backup and restore functionality
- **Dark Mode**: Full dark mode support
- **iCloud Sync**: Optional iCloud synchronization (iOS/macOS)

## Installation

### Requirements
- iOS 15.0+ / macOS 12.0+
- Xcode 14.0+
- Swift 5.7+

### Building from Source
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/DataCatcher.git
   cd DataCatcher
   ```

2. Open the project in Xcode:
   ```bash
   open DataCatcher.xcodeproj
   ```

3. Select your target device/simulator and build:
   - Press `Cmd + R` to build and run
   - Or use `Product > Build` from the menu

### App Store
*Coming soon - DataCatcher will be available on the App Store for iOS and Mac App Store for macOS.*

## Usage

### Creating Templates
1. Open DataCatcher
2. Tap "Templates" in the main menu
3. Tap the "+" button to create a new template
4. Add fields by tapping "Add Field"
5. Configure field properties (name, type, validation)
6. Save your template

### Entering Data
1. Select a template from the main screen
2. Fill out the form with your data
3. Tap "Save" to store the entry
4. View all entries in the data list

### Exporting Data
1. Go to "Data" section
2. Select the data you want to export
3. Tap "Export" and choose format (CSV/JSON)
4. Share or save the exported file

### Importing Data
1. Go to "Import" section
2. Select your CSV or JSON file
3. Map fields to your template
4. Review and confirm import

## Architecture

### Project Structure
```
DataCatcher/
├── DataCatcher/
│   ├── App/
│   │   ├── DataCatcherApp.swift
│   │   └── AppDelegate.swift
│   ├── Models/
│   │   ├── Template.swift
│   │   ├── Field.swift
│   │   ├── DataEntry.swift
│   │   └── CoreData/
│   ├── Views/
│   │   ├── Templates/
│   │   ├── DataEntry/
│   │   ├── Analysis/
│   │   └── Settings/
│   ├── ViewModels/
│   ├── Services/
│   │   ├── DataService.swift
│   │   ├── ExportService.swift
│   │   └── ImportService.swift
│   └── Utilities/
├── DataCatcherTests/
└── DataCatcherUITests/
```

### Technology Stack
- **UI Framework**: SwiftUI
- **Data Persistence**: Core Data
- **Charts**: Swift Charts
- **File Handling**: Foundation framework
- **Validation**: Custom validation engine

## Development

### Getting Started
1. Ensure you have Xcode 14.0+ installed
2. Clone the repository
3. Open `DataCatcher.xcodeproj`
4. Build and run on your target device

### Code Style
- Follow Swift API Design Guidelines
- Use SwiftUI for all new UI components
- Implement MVVM architecture pattern
- Write unit tests for business logic
- Use SwiftLint for code formatting

### Testing
```bash
# Run unit tests
xcodebuild test -scheme DataCatcher -destination 'platform=iOS Simulator,name=iPhone 14'

# Run UI tests
xcodebuild test -scheme DataCatcher -destination 'platform=iOS Simulator,name=iPhone 14' -only-testing:DataCatcherUITests
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines
- Write clear, descriptive commit messages
- Include tests for new features
- Update documentation as needed
- Follow the existing code style

## Privacy & Security

- **Local Storage**: All data is stored locally on your device
- **No Cloud Dependencies**: No external services required
- **Encryption**: Data is encrypted at rest
- **No Analytics**: No tracking or analytics collection
- **Open Source**: Transparent code for security review

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

- **Documentation**: [Wiki](https://github.com/yourusername/DataCatcher/wiki)
- **Issues**: [GitHub Issues](https://github.com/yourusername/DataCatcher/issues)
- **Discussions**: [GitHub Discussions](https://github.com/yourusername/DataCatcher/discussions)

## Roadmap

### Version 1.0 (Current)
- [x] Basic template creation
- [x] Data entry forms
- [x] Local storage
- [x] CSV/JSON export
- [x] CSV/JSON import

### Version 1.1 (Planned)
- [ ] Advanced field types
- [ ] Custom validation rules
- [ ] Data visualization charts
- [ ] Search and filtering
- [ ] Dark mode support

### Version 1.2 (Future)
- [ ] iCloud synchronization
- [ ] Advanced analytics
- [ ] Template sharing
- [ ] API integrations
- [ ] Multi-language support

## Changelog

### Version 1.0.0
- Initial release
- Basic template creation and data entry
- Local storage with Core Data
- CSV and JSON import/export
- Basic data analysis features