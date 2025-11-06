# Dynamic Form System

This Flutter app now includes a powerful dynamic form system that automatically generates UI components based on JSON schema files in the `lib/requirements/` folder.

## How It Works

### 1. JSON Schema Files
The system reads JSON files from `lib/requirements/` that define the structure of your data. Each file contains field definitions with type information.

**Example: `about_content.json`**
```json
{
  "about_content": {
    "title": "string",
    "subtitle": "string", 
    "description": "string (multiline text)",
    "companyLogo": "string (image URL)",
    "isActive": "boolean",
    "updatedAt": "timestamp"
  }
}
```

### 2. Automatic Field Type Detection
The system automatically detects field types based on the JSON schema:

- `"string"` → Text field
- `"string (multiline text)"` → Multi-line text area
- `"string (image URL)"` → Image picker + URL field
- `"string (video URL)"` → Video URL field
- `"string (URL)"` → URL field
- `"number"` → Number input field
- `"boolean"` → Checkbox
- `"timestamp"` → Date/time picker
- `"string array"` → Dynamic list of strings
- `"number array"` → Dynamic list of numbers

### 3. Generated UI Components

Based on the field types, the system automatically generates:

- **Text Fields**: Single-line and multi-line text inputs
- **Number Fields**: Numeric inputs with validation
- **Image Fields**: Image picker with preview + URL input
- **Checkboxes**: Boolean toggles
- **Date/Time Pickers**: Calendar and time selection
- **Dynamic Arrays**: Add/remove items from lists
- **Form Validation**: Required field validation

## Usage

### From Admin Dashboard

1. **Dynamic Forms**: Access all available schemas
2. **Content Manager**: Quick access to common content types

### Available Content Types

- **About Content**: Company information and descriptions
- **Hero Content**: Homepage banner content
- **Destinations**: Travel destination information
- **Testimonials**: Customer reviews and feedback
- **Visa Packages**: Visa processing information
- **Exclusive Offers**: Special deals and promotions
- **Footer Content**: Website footer information
- **Company Info**: Business details and contact info

## Features

### ✅ Implemented
- Automatic form generation from JSON schemas
- Image picker with preview
- Form validation
- Dynamic array management
- Date/time selection
- Multi-line text support
- URL and email validation
- Save and submit functionality

### 🔄 Future Enhancements
- Complex nested object support
- File upload integration
- Rich text editor for descriptions
- Form templates and presets
- Bulk data import/export
- Advanced validation rules

## File Structure

```
lib/
├── models/
│   └── form_field_model.dart          # Field type definitions
├── services/
│   └── json_schema_parser.dart        # Schema parsing logic
├── widgets/
│   └── dynamic_form_widget.dart       # Dynamic form generator
├── screens/
│   ├── dynamic_form_screen.dart       # Form display screen
│   └── admin_dashboard.dart           # Updated dashboard
└── requirements/
    ├── about_content.json
    ├── company_info.json
    ├── hero_content.json
    └── ... (other schema files)
```

## Adding New Content Types

1. Create a new JSON file in `lib/requirements/`
2. Define your schema with field types
3. The system will automatically detect and create forms for it
4. Access it through the "Dynamic Forms" section

## Example Schema

```json
{
  "my_content": {
    "title": "string",
    "description": "string (multiline text)",
    "image": "string (image URL)",
    "price": "number",
    "isActive": "boolean",
    "tags": ["string array"],
    "createdAt": "timestamp"
  }
}
```

This will generate a form with:
- Title text field
- Description multi-line text area
- Image picker with URL field
- Price number input
- Active status checkbox
- Dynamic tags list
- Created date picker

The system is fully extensible and will automatically adapt to new schema files you add!
