# Travel Talk BD - JSON Requirements

This folder contains all the JSON schema requirements for the Travel Talk BD website sections. Each file represents a different section that can be managed through your Flutter app and synced with Firebase.

## Files Overview

1. **exclusive_offers.json** - Tour packages and visa offers
2. **destinations.json** - Tourist destinations with details
3. **visa_packages.json** - Visa processing packages
4. **testimonials.json** - Customer reviews and testimonials
5. **company_info.json** - Company information and contact details
6. **bookings.json** - Customer booking submissions
7. **hero_content.json** - Hero section content
8. **about_content.json** - About section content
9. **footer_content.json** - Footer information and links
10. **contact_submissions.json** - Contact form submissions
11. **newsletter_subscriptions.json** - Newsletter email subscriptions

## Firebase Database Structure

```
travel_talk_bd/
├── exclusive_offers/
├── destinations/
├── visa_packages/
├── testimonials/
├── company_info/
├── bookings/
├── hero_content/
├── about_content/
├── footer_content/
├── contact_submissions/
└── newsletter_subscriptions/
```

## Usage Notes

- All image fields should contain full URLs to Firebase Storage or CDN
- Use Firebase server timestamps for consistency
- Implement proper validation for email, phone numbers, and required fields
- Use Firebase listeners for real-time data synchronization
- Consider implementing offline caching for better user experience

## Data Types

- **string**: Text content
- **number**: Numeric values
- **boolean**: true/false values
- **timestamp**: Firebase server timestamp
- **string array**: Array of text values
- **image URL**: Full URL to image file
- **URL**: Full URL to external links
