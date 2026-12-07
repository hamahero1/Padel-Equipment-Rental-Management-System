# Padel Equipment Rental & Management System

Flutter + Firebase mobile app for renting padel equipment.

## Features

### Player
- Sign up & login (birthdate picked with a calendar)
- Remember me & forgot password (reset email)
- Browse categories and equipment (rackets, balls, shoes, bags, accessories...)
- Search by **text**, **voice** and **barcode** (camera)
- Rental cart: add multiple items, edit quantity, choose hours
- Total rental cost calculated before submitting
- "My rentals" history

### Facility owner
- Add / edit / delete equipment
- Create / rename / delete categories
- Set rental price & available quantity
- Transactions report of rentals / returns on a specific date (and mark rentals as returned)

## Tech
| Part | Package |
|------|---------|
| Database | Cloud Firestore |
| Authentication | Firebase Auth (email & password) |
| State management | provider |
| Remember me | shared_preferences |
| Voice search | speech_to_text |
| Barcode search | mobile_scanner |

## Firestore structure
```
users/{uid}        name, email, phone, birthDate, role ("player" | "owner")
categories/{id}    name
equipment/{id}     name, nameLower, description, categoryId, categoryName,
                   pricePerHour, quantity, barcode, imageUrl
rentals/{id}       userId, userName, userEmail, items[], hours, total,
                   status ("rented" | "returned"), rentDate, rentDay,
                   returnDate, returnDay
```

## Project structure
```
lib/
  core/        theme, routes, validators, formatters
  models/      AppUser, Category, Equipment, CartItem, Rental
  services/    auth, catalog, rental, owner (all Firebase code)
  providers/   CartProvider
  screens/     auth/, player/, search/, cart/, owner/
  widgets/     shared widgets
```

## Run
```bash
flutter pub get
flutter run
```

## Make an owner account
1. Sign up normally in the app.
2. Firebase Console > Firestore > `users` > your user > change `role` to `owner`.
3. Log out and log in again: the owner dashboard opens.

## Team
| Member | Part |
|--------|------|
| Member 1 (leader) | Project setup, Firebase, models, navigation |
| Member 2 | Authentication |
| Member 3 | Cart & rentals |
| Member 4 | Categories & products |
| Member 5 | Search (text / voice / barcode) |
| Member 6 | Facility owner: equipment (add / edit / delete, price & quantity) |
| Member 7 | Facility owner: categories, dashboard, transactions report |
