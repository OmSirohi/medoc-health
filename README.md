# 🏥 Insurance Claim Management System

A comprehensive Flutter web application for managing hospital insurance claims with full workflow support from Draft to Settlement.

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![Riverpod](https://img.shields.io/badge/Riverpod-2.4+-00A3E0)
![Hive](https://img.shields.io/badge/Hive-2.2+-orange)

## ✨ Features

### Core Functionality
- ✅ **Create & Manage Claims** - Full CRUD operations for insurance claims
- ✅ **Bills Management** - Add, edit, delete bills with categories and amounts
- ✅ **Advances Tracking** - Record and manage advance payments
- ✅ **Settlements Processing** - Add settlements for approved claims
- ✅ **Automatic Calculations** - Real-time totals for bills, advances, settlements, and pending amounts

### Claim Workflow
```
Draft → Submitted → Approved → (Settlements)
                 → Rejected (Terminal)
Approved → PartiallySettled → Approved (when fully settled)
```

### Status-Based Permissions
| Status | Edit Info | Add Bills | Add Advances | Add Settlements |
|--------|-----------|-----------|--------------|-----------------|
| Draft | ✅ | ✅ | ✅ | ❌ |
| Submitted | ❌ | ❌ | ❌ | ❌ |
| Approved | ❌ | ❌ | ❌ | ✅ |
| Partially Settled | ❌ | ❌ | ❌ | ✅ |
| Rejected | ❌ | ❌ | ❌ | ❌ |

### Dashboard Features
- 📊 Summary cards with claim counts by status
- 🔍 Search by patient name, ID (UHID), or hospital
- 🏷️ Filter by claim status
- 📱 Responsive layout (desktop grid / mobile list)

### UI/UX
- 🎨 Modern Material 3 design
- 📱 Fully responsive (desktop + mobile)
- ✨ Smooth animations and transitions
- 🎯 Status badges with colors and icons
- 📜 Status timeline/history view
- ⚠️ Validation with clear error messages
- 💬 Confirmation dialogs for critical actions

## 🏗️ Architecture

```
lib/
├── main.dart                 # App entry point
├── app/
│   ├── router.dart          # GoRouter configuration
│   └── theme.dart           # Material 3 theme
├── features/
│   └── claims/
│       ├── data/
│       │   ├── models/      # Data models with Hive
│       │   └── repositories/ # ClaimRepository
│       └── presentation/
│           ├── controllers/  # Riverpod providers
│           ├── pages/        # Main screens
│           └── widgets/      # Reusable components
└── common/
    ├── constants/           # App constants
    ├── utils/               # Formatters, validators
    └── widgets/             # Shared widgets
```

## 📦 Tech Stack

| Category | Technology |
|----------|------------|
| Framework | Flutter 3.0+ |
| State Management | Riverpod |
| Local Storage | Hive |
| Routing | go_router |
| ID Generation | uuid |
| Formatting | intl |

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Chrome browser (for web)

### Installation

1. **Clone the repository**
```bash
git clone <repo-url>
cd medioc
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run the app**
```bash
flutter run -d chrome
```

The app includes **5 sample claims** across all statuses for testing.

## 🌐 Deployment

### Option 1: Firebase Hosting (Recommended)

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize hosting
firebase init hosting
# Select: build/web as public directory
# Configure as SPA: Yes

# Build Flutter web
flutter build web --release

# Deploy
firebase deploy --only hosting
```

### Option 2: GitHub Pages

```bash
# Build with base href for GitHub Pages
flutter build web --release --base-href /medioc/

# Deploy using gh-pages package or manually
# Push build/web contents to gh-pages branch
```

### Option 3: Vercel / Netlify

1. Connect your repository
2. Configure build settings:
   - **Build Command**: `flutter build web --release`
   - **Output Directory**: `build/web`
3. Deploy

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Manual Testing Checklist

1. **Dashboard**
   - [ ] Summary cards show correct counts
   - [ ] Search filters claims correctly
   - [ ] Status filter works
   - [ ] Responsive layout on resize

2. **Create Claim**
   - [ ] Form validation works
   - [ ] Add/edit/delete bills
   - [ ] Add/delete advances
   - [ ] Totals update automatically
   - [ ] Save draft works
   - [ ] Submit validates required fields

3. **Workflow Testing**
   - [ ] Draft → Submitted transition
   - [ ] Submitted → Approved transition
   - [ ] Submitted → Rejected (with reason)
   - [ ] Approved → Settlement → PartiallySettled
   - [ ] Complete settlement → Approved (Fully Settled)

4. **Settlement Constraints**
   - [ ] Cannot add to Draft/Submitted
   - [ ] Amount capped at pending
   - [ ] Warning if over-settled

## 📁 Data Models

### Claim
```dart
- claimId (UUID)
- patientName
- patientId (UHID)
- hospitalName
- insuranceProvider
- dateOfAdmission
- dateOfDischarge (optional)
- status (enum)
- bills: List<Bill>
- advances: List<Advance>
- settlements: List<Settlement>
- notes (optional)
- createdAt, updatedAt
- statusHistory: List<StatusHistory>
```

### Computed Properties
```dart
totalBillAmount = sum(bills.amount)
totalAdvanceAmount = sum(advances.amount)
totalSettlementAmount = sum(settlements.amount)
pendingAmount = totalBillAmount - (totalAdvanceAmount + totalSettlementAmount)
```

## 🎨 Bill Categories

- Accommodation, ICU, Surgery, Consultation
- Pharmacy, Diagnostics, Lab Tests, Radiology
- Anesthesia, Nursing, Emergency, Physiotherapy
- Ambulance, Maternity, Pediatric, Dental
- Ophthalmology, Cardiology, Orthopedic, Other

## 📝 Design Decisions

1. **"Settled" State**: When `pendingAmount == 0` after settlements, status stays as `Approved`. The UI shows "Fully Settled" badge instead of a separate status.

2. **Submitted Claims**: Once submitted, claims are read-only. This is cleaner for audit purposes.

3. **Attachments**: Placeholder in Bill model, but file upload not implemented (would require backend).

4. **Status History**: Stored as a list of status changes with timestamps and optional reasons.

## 🔗 Live Demo

🌐 **[View Live Demo](#)** *(Add your deployed URL here)*

## 📄 License

This project is for educational/demonstration purposes.

---

Built with ❤️ using Flutter
