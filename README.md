# CityConnect 🏙️

CityConnect is a civic engagement platform built with Flutter that empowers citizens to report local issues and enables city departments to track and resolve them efficiently.

## 🌟 Features

### For Citizens 🙋‍♂️
-   **Report Issues**: Easily report problems like potholes, garbage, or water issues with photos and location.
-   **Anonymous Reporting**: Option to report issues without revealing identity.
-   **Feed & Explore**: Browse reported issues, filter by category (Roads, Waste, etc.), and see what's trending.
-   **Track Progress**: Monitor the status of reported issues (Pending, In Progress, Resolved).
-   **Navigation**: Get directions to issue locations using Google Maps integration.
-   **Gamification**: Earn points for reporting issues and climb the leaderboard.
-   **Profiles**: Manage your profile, view your badge collection, and reporting history.

### For Departments 🏢
-   **Dashboard**: Dedicated dashboard to view and manage issues assigned to your department.
-   **Status Management**: Update issue status (In Progress, Resolved, Rejected) with official remarks.
-   **Proof of Resolution**: Upload "After" photos when resolving issues to provide transparency.
-   **Department Profile**: Official profile page with helpline statistics, and a gallery of resolved work.

## 📱 Tech Stack

-   **Framework**: Flutter (Dart)
-   **State Management**: Riverpod
-   **Backend**: Firebase (Auth, Firestore)
-   **Maps**: `flutter_map`, `latlong2` (OpenStreetMap)
-   **Image Storage**: Cloudinary
-   **Other Key Packages**:
    -   `flutter_dotenv` (Environment Variables)
    -   `cached_network_image` (Image Display)
    -   `lucide_icons` (Iconography)
    -   `google_fonts` (Typography)

## 🚀 Getting Started

### Prerequisites
-   Flutter SDK installed
-   Firebase project setup
-   Cloudinary account

### Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/AjinkyaK03/CityConnect.git
    cd CityConnect
    ```

2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```

3.  **Environment Setup**:
    -   Create a `.env` file in the root directory.
    -   Copy the contents from `.env.example`:
        ```txt
        CLOUDINARY_CLOUD_NAME=your_cloud_name
        CLOUDINARY_UPLOAD_PRESET=your_upload_preset
        ```
    -   Replace the values with your actual Cloudinary credentials.

4.  **Firebase Setup**:
    -   Ensure `firebase_options.dart` is correctly configured for your Firebase project (using `flutterfire configure`).

5.  **Run the app**:
    ```bash
    flutter run
    ```

## 📸 Screenshots

*(Add screenshots of your app here)*

## 🤝 Contribution

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

This project is licensed under the MIT License.
