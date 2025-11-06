# TravelTalk - Backend Management App

A Flutter admin application with Firebase Realtime Database integration for managing website content including company information, visa processing, and travel posts.

## Features

### CRUD Operations
- **Company Information**: Manage logo, about us, privacy policy, and company address
- **Visa Processing**: Manage visa types, rules, prices, and thumbnail images
- **Travel Posts**: Manage travel blog posts with title, description, location, rating, and tags
- **Real-time Updates**: All changes sync instantly across your React website

### Additional Features
- **Admin Dashboard**: Centralized management interface
- **Company Info Management**: Single record for company details
- **Visa Processing Management**: Full CRUD for visa services
- **Travel Posts Management**: Blog post management system
- **Real-time Data Sync**: Instant updates to your React website
- **Search & Filter**: Find content quickly
- **Responsive UI**: Material Design 3 interface
- **Error Handling**: Robust error management

## Project Structure

```
lib/
├── main.dart                 # App entry point with Firebase initialization
├── models/
│   ├── travel_post.dart     # Data model for travel posts
│   ├── company_info.dart    # Data model for company information
│   └── visa_processing.dart # Data model for visa processing
├── services/
│   └── realtime_database_service.dart # Firebase Realtime Database CRUD operations
└── screens/
    ├── admin_dashboard.dart  # Main admin dashboard
    ├── company_info_screen.dart # Company information management
    ├── visa_processing_screen.dart # Visa processing management
    ├── add_edit_visa_screen.dart # Visa form
    ├── home_screen.dart      # Travel posts management
    ├── add_edit_post_screen.dart # Travel post form
    └── post_detail_screen.dart  # Travel post details
```

## Data Models

### CompanyInfo Model
- `logoUrl`: Company logo image URL
- `about`: About us content
- `privacyPolicy`: Privacy policy content
- `address`: Company address
- `createdAt` & `updatedAt`: Timestamps

### VisaProcessing Model
- `thumbnailUrl`: Visa thumbnail image URL
- `visaName`: Name of the visa
- `visaRules`: Detailed rules and requirements
- `price`: Visa processing price
- `visaType`: Type of visa (Tourist, Business, etc.)
- `createdAt` & `updatedAt`: Timestamps

### TravelPost Model
- `title`: Post title
- `description`: Detailed description
- `location`: Travel location
- `rating`: Optional rating (1-5)
- `tags`: List of tags for categorization
- `createdAt` & `updatedAt`: Timestamps

## Firebase Setup

The app is configured to use Firebase Realtime Database with the following structure:
- `company_info`: Single record for company information
- `visa_processing`: Visa processing entries as JSON tree
- `travel_posts`: Travel blog posts as JSON tree

## Getting Started

1. Make sure you have Flutter installed
2. Run `flutter pub get` to install dependencies
3. Ensure Firebase is properly configured in your project
4. Run `flutter run` to start the application

## Usage

### Admin Dashboard
1. **Company Info**: Manage your website's company information
2. **Visa Processing**: Add, edit, and manage visa services
3. **Travel Posts**: Manage blog posts and travel content
4. **Analytics**: View website statistics (coming soon)

### Company Information Management
1. **Edit Mode**: Toggle edit mode to modify company details
2. **Logo URL**: Update your company logo
3. **About Us**: Manage about us content
4. **Privacy Policy**: Update privacy policy
5. **Address**: Manage company address

### Visa Processing Management
1. **Add Visa**: Create new visa processing entries
2. **Edit Visa**: Modify existing visa information
3. **Search**: Filter visas by type
4. **Delete**: Remove visa entries
5. **Pricing**: Set visa processing prices

### Travel Posts Management
1. **Add Posts**: Create new travel blog posts
2. **Edit Posts**: Modify existing posts
3. **Search**: Filter posts by location
4. **Rating Filter**: Show posts by minimum rating
5. **Delete**: Remove posts

## Dependencies

- `firebase_core`: Firebase core functionality
- `firebase_database`: Realtime Database
- `firebase_auth`: Authentication (for future use)
- `flutter`: Flutter framework
