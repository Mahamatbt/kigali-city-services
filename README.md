# Kigali City Services & Places Directory

A full-stack Flutter application designed to help Kigali residents and tourists discover, navigate, and manage essential public services and lifestyle locations.

## Features

- **Authentication**: Secure email and password registration with enforced email verification routing.
- **Directory**: Real-time stream of all public locations and services in the city.
- **Search & Filter**: Dynamic local search by name and horizontal category filtering (e.g., Hospital, Park, Café).
- **My Listings (CRUD)**: A private dashboard allowing authenticated users to Create, Read, Update, and Delete their own submitted listings.
- **Global Map View**: A unified Google Map displaying dynamic markers indicating the location and category of every listing in the directory.
- **Detail View & Navigation**: Detailed views of specific locations featuring an embedded mini-map and a "Get Directions" button that safely routes users to the device's native GPS navigation software.
- **Settings**: A user profile page with a customizable UI toggle for simulated location-based notification preferences.

## Firestore Database Structure

The application's backend is powered by Firebase Cloud Firestore, organized cleanly into two primary root collections to ensure efficient querying and strict access control logic:

### 1. `users` Collection
Stores metadata about authenticated users. The Document ID maps perfectly 1:1 with the Firebase Authentication UID.
- **Fields**: `uid` (String), `email` (String), `displayName` (String), `locationNotificationsEnabled` (Boolean), `createdAt` (Timestamp).

### 2. `listings` Collection
Stores the location data for the directory. Each listing is an independent document to allow for high scalability and rapid individual document fetching.
- **Fields**: `id` (String), `name` (String), `category` (String), `address` (String), `contactNumber` (String), `description` (String), `latitude` (Number), `longitude` (Number), `createdBy` (String - References the creator's UID), `createdAt` (Timestamp).

*Note: A Composite Index (`createdBy` Ascending, `createdAt` Descending) is required in the Firebase Console for the "My Listings" screen to fetch user-specific documents chronologically.*

## State Management Approach

The application utilizes **Riverpod (v2.x)** for robust, reactive state management and dependency injection based on a unidirectional data flow architecture. UI Widgets are strictly prohibited from communicating directly with Firebase.

- **Service Layer Injection**: Firebase logic is fully decoupled from the UI layer. `AuthService` and `FirestoreService` classes wrap the Firebase APIs and contain all business logic. They are exposed to the UI layer using structural `Provider`s.
- **Reactive Streams (`StreamProvider`)**: 
  - `authProvider` listens to `FirebaseAuth.instance.authStateChanges()` to instantly swap the Root widget router from Login to the Home Scaffold when a user authenticates.
  - `allListingsProvider` establishes a persistent WebSocket connection to the Firestore `listings` collection. When any user adds, edits, or deletes a listing in the cloud, the Stream automatically catches the remote change and triggers targeted UI rebuilds on the Directory and Map screens without ever requiring a manual screen refresh.
- **Loading & Error States**: Network calls during CRUD operations are wrapped in `try/catch` blocks locally, utilizing `setState` toggles to display Circular Progress Indicators, preventing double-submissions and providing immediate visual feedback to the user via Snackbars on success or failure.
