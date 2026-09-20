# 🎓 UniConnect

<p align="center">
  <img src="assets/images/image describe.png" alt="UniConnect App Showcase" width="100%">
</p>

<h2 align="center">
  Connect • Share • Grow
</h2>

<p align="center">
  <strong>Your University Community in One Place.</strong>
</p>

<p align="center">
  A modern university community mobile application built with Flutter and Firebase,
  designed to connect students, encourage campus interaction, and support personal
  and professional growth.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" alt="Firebase">
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
  <img src="https://img.shields.io/badge/iOS-000000?style=for-the-badge&logo=apple&logoColor=white" alt="iOS">
</p>

---

## 🌱 About The Project

**UniConnect** is a university-focused social and community mobile application created to bring students together in one digital environment.

The application focuses on building a connected university community where students can:

- 🤝 Meet new people
- 👥 Connect with friends and classmates
- 📸 Share campus experiences
- 🔎 Discover university communities
- 💡 Share ideas and knowledge
- 🚀 Showcase skills and experiences
- 💼 Build a professional profile
- 🎓 Take part in campus life

The main idea behind UniConnect is simple:

> **Connect with your community. Share your experiences. Grow together.**

---

# ✨ Core Concept

<table>
<tr>
<td align="center" width="33%">

## 🤝 Connect

Find friends, classmates and new people from your university.

</td>

<td align="center" width="33%">

## 📸 Share

Share thoughts, photos, videos and experiences from university life.

</td>

<td align="center" width="33%">

## 🚀 Grow

Showcase your skills, experiences and build your professional profile.

</td>
</tr>
</table>

---

<p align="center">
  <strong>Welcome</strong>
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <strong>Meet & Connect</strong>
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <strong>Share & Discover</strong>
  &nbsp;&nbsp;&nbsp;&nbsp;&nbsp;
  <strong>Grow Your Future</strong>
</p>

---

# 🎨 UI & Design

UniConnect follows a modern, clean and friendly visual style designed specifically for university students.

### Design Highlights

- 🌿 Green-focused visual identity
- 🎓 University-inspired branding
- ☁️ Bright and welcoming campus imagery
- 📱 Mobile-first interface
- ✨ Modern onboarding experience
- 🔘 Rounded buttons and components
- 🎨 Clean white and green color palette
- 🧭 Simple and intuitive navigation
- 👥 Community-focused user experience

---

# 🧩 Planned Features

UniConnect is designed to grow into a complete university community platform.

### 👤 User & Profile

- User registration and login
- Student profile
- Profile picture
- Bio and personal information
- Skills and interests
- Academic information
- Professional profile

### 👥 Social & Community

- Create posts
- Share photos
- Share videos
- Like posts
- Comment on posts
- User interactions
- Follow/connect with students
- Discover students

### 🎓 University Community

- University communities
- Faculty communities
- Batch groups
- Club communities
- Event sharing
- Campus announcements
- Community discussions

### 💼 Professional Growth

- Skills showcase
- Experience section
- Portfolio
- Professional profile
- Career-related opportunities
- Student networking

### 🔔 Notifications

- New connections
- Likes
- Comments
- Messages
- Community updates
- Event notifications

---

# 🛠️ Technology Stack

## Frontend

<p>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white">
</p>

**Flutter** is used to build the cross-platform mobile application.

**Dart** is used as the main programming language.

---

## Backend

<p>
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=black">
</p>

Firebase is planned to provide backend services such as:

- Firebase Authentication
- Cloud Firestore
- Firebase Storage
- Firebase Cloud Messaging
- Firebase Analytics

---

# 🏗️ Project Architecture

The project follows a structured Flutter architecture to keep the application scalable and maintainable.

```text
lib/
│
├── models/
│   ├── user_model.dart
│   ├── post_model.dart
│   └── community_model.dart
│
├── utils/
│   └── app_colors.dart
│
├── controllers/
│   ├── auth_controller.dart
│   ├── home_controller.dart
│   └── profile_controller.dart
│
├── views/
│   ├── onboarding/
│   ├── auth/
│   ├── main_screen/
│   ├── home/
│   ├── discover/
│   ├── community/
│   ├── profile/
│   └── settings/
│
├── widgets/
│   ├── custom_button.dart
│   ├── custom_textfield.dart
│   ├── post_card.dart
│   └── user_card.dart
│
└── main.dart
