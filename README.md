# QuizInt – AI-Powered Technical Quiz Application

QuizInt is an AI-powered technical quiz application designed to help students improve their technical knowledge through dynamically generated, topic-based assessments.

The application allows users to select computer science domains, choose difficulty levels, and attempt timed quizzes. Questions are dynamically generated using the Google Gemini API, while the backend manages quiz generation, request processing, and evaluation.

## Demo Video

[Watch QuizInt Demo](https://drive.google.com/file/d/1ARa8LL-EsjNGQFTPGgskWUReGtEQXxUl/view?usp=drive_link)

## Features

- Email and password registration and sign-in.
- Google sign-in through Firebase Authentication.
- Firebase Authentication integration.
- Personalized user dashboard.
- Multiple computer science domains:
  - Web Development
  - Android Development
  - Java
  - Python
  - Data Structures & Algorithms
  - Cyber Security
- Three difficulty levels: Easy, Medium, and Hard.
- Dynamically generated quiz questions using Google Gemini API.
- Multiple-choice question interface.
- Timed assessments with a countdown timer.
- Question navigation with Previous and Next options.
- Automatic answer evaluation and score calculation.
- Quiz result dashboard displaying:
  - Overall percentage score
  - Correct answers
  - Incorrect answers
  - Skipped questions
- Retake quiz functionality.
- User profile and sign-out options.

## Tech Stack

| Layer | Technologies |
|---|---|
| Mobile Application | Flutter, Dart |
| State Management | Flutter |
| Authentication | Firebase Authentication |
| Backend | Java, Spring Boot |
| API | Spring Web, REST APIs |
| AI Integration | Google Gemini API |
| Database | MySQL |
| Persistence | Spring Data JPA, Hibernate |
| Build Tools | Maven, Flutter CLI |

## Application Workflow

1. Users register or sign in using Firebase Authentication.
2. After successful authentication, users access the QuizInt dashboard.
3. Users select a computer science domain such as Java, Python, Web Development, or Data Structures & Algorithms.
4. Users choose their preferred difficulty level: Easy, Medium, or Hard.
5. The Flutter application sends a quiz generation request to the Spring Boot backend.
6. The backend processes the request and communicates with the Google Gemini API to generate relevant multiple-choice questions.
7. Generated questions are processed and returned to the Flutter application through REST APIs.
8. Users attempt the quiz within the allotted time.
9. The application evaluates submitted answers and calculates the final score.
10. Users can view their results, retake the quiz, or return to the home dashboard.

## Getting Started

Follow these instructions to set up and run QuizInt locally.

### Prerequisites

Install the following tools:

- Flutter SDK.
- Dart SDK compatible with the version specified in `Frontend/pubspec.yaml`.
- Java JDK compatible with the backend Maven configuration.
- Apache Maven.
- MySQL Server.
- Android Studio with an Android emulator or a physical Android device.
- Firebase project with Firebase Authentication enabled.
- Google Gemini API key.

Verify your installations:

```bash
flutter --version
dart --version
java -version
mvn -version
```

### 1. Clone the Repository

```bash
git clone https://github.com/vishnuvarma681/QuizInt.git
cd QuizInt
```

The repository contains the following structure:

```text
QuizInt/
│
├── Backend/
│   ├── src/
│   │   └── main/
│   │       ├── java/
│   │       └── resources/
│   ├── pom.xml
│   └── ...
│
├── Frontend/
│   ├── android/
│   ├── lib/
│   ├── assets/
│   ├── pubspec.yaml
│   └── ...
│
└── README.md
```

### 2. Configure MySQL

Start your MySQL server and create a database:

```sql
CREATE DATABASE quizint_db;
```

Configure your database connection in the backend configuration file.

For example, the database configuration can use:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/quizint_db
spring.datasource.username=root
spring.datasource.password=YOUR_MYSQL_PASSWORD

spring.jpa.hibernate.ddl-auto=update
spring.jpa.show-sql=false
```

Use your actual database name and credentials according to the backend configuration.

### 3. Configure the Backend

Navigate to the backend directory:

```bash
cd Backend
```

Open the backend project in IntelliJ IDEA or your preferred Java IDE.

Configure the following:

- MySQL database connection.
- Google Gemini API key.
- Firebase configuration if required by the backend authentication implementation.
- Server port and other application properties.

**Gemini API Configuration**

1. Visit Google AI Studio.
2. Generate a Gemini API key.
3. Configure the API key in the backend using an environment variable or a local configuration file.

Never commit your actual API key to GitHub.

### 4. Configure Firebase

QuizInt uses Firebase Authentication for user registration and sign-in.

**Firebase Android Configuration**

1. Open the Firebase Console.
2. Create or select your Firebase project.
3. Register your Android application using its actual application ID.
4. Download `google-services.json`.
5. Place the file inside:

```text
Frontend/android/app/google-services.json
```

6. Open Firebase Authentication.
7. Enable the following authentication providers:
   - Email/Password
   - Google Sign-In

For Google Sign-In, configure the required SHA-1 and SHA-256 fingerprints in your Firebase project settings.

Keep Firebase configuration files and credentials secure.

### 5. Run the Backend

From the repository root:

```bash
cd Backend
```

Start the Spring Boot application:

```bash
mvn clean spring-boot:run
```

The backend should start on the configured application port.

Keep the backend terminal running.

### 6. Configure and Run the Flutter Application

Open another terminal:

```bash
cd Frontend
```

Install the required dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Select an Android emulator or connect a physical Android device.

### 7. Backend Connectivity

For Android Emulator:

Use the Android Emulator host alias to access your computer's local backend:

```text
http://10.0.2.2:<BACKEND_PORT>
```

For a Physical Android Device:

1. Connect your phone and computer to the same Wi-Fi network.
2. Find your computer's local IP address.
3. Update the backend base URL in the Flutter application's API configuration.
4. Ensure that the backend port is accessible through your firewall.

For example:

```text
http://192.168.1.10:<BACKEND_PORT>
```

Make sure the Flutter application and Spring Boot backend use the same configured port.

## Configuration Checklist

Before running the application, verify the following:

- [ ] MySQL Server is running.
- [ ] The `quizint_db` database exists.
- [ ] Database credentials are configured correctly.
- [ ] Google Gemini API key is configured securely.
- [ ] Firebase project is configured.
- [ ] Email/Password authentication is enabled.
- [ ] Google Sign-In is enabled if required.
- [ ] `google-services.json` exists in the correct Android directory.
- [ ] Backend API URL is configured correctly in Flutter.
- [ ] Backend is running before starting the Flutter application.

## Troubleshooting

| Problem | What to Check |
|---|---|
| Firebase initialization fails | Verify `google-services.json` and the Android application ID. |
| Google Sign-In fails | Check Firebase authentication settings and SHA fingerprints. |
| MySQL connection fails | Verify MySQL is running and database credentials are correct. |
| Gemini API request fails | Verify the API key, model configuration, and API availability. |
| Quiz questions are not generated | Check backend logs and Gemini API responses. |
| Flutter cannot connect to backend | Verify the backend URL, port, and network configuration. |
| Quiz submission fails | Check the backend evaluation endpoint and request format. |

## Security Notes

- Never commit API keys, database passwords, or private credentials.
- Store Gemini API keys using environment variables or a secure configuration mechanism.
- Keep Firebase configuration and authentication credentials protected.
- Validate incoming API requests on the backend.
- Avoid exposing sensitive backend configuration in the Flutter application.
- Use HTTPS and appropriate security configurations for production deployment.

## Future Improvements

Potential areas for future development include:

- Quiz history and performance tracking.
- Personalized learning recommendations.
- Leaderboards and competitive quiz challenges.
- Detailed explanations for incorrect answers.
- Advanced analytics and progress visualization.
- Additional technical domains and question categories.
- Push notifications and daily quiz challenges.

---

**Developed by Vishnu Varma.**
