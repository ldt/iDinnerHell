# Family Meal Planner

A comprehensive iOS application that helps families decide on weekly menus based on individual preferences, dietary restrictions, and cooking skills. Built with SwiftUI and leveraging the full iOS ecosystem including CloudKit for sync and AI for intelligent meal suggestions.

## Features

### 🍽️ Smart Menu Planning
- **Weekly Menu Generation**: Automatically generates balanced weekly menus based on family preferences
- **Member Compatibility**: Shows which family members will enjoy each dish
- **Cook Assignment**: Intelligently assigns cooks based on dish difficulty and individual skill levels
- **Preference Matching**: Considers dietary restrictions, favorite foods, dislikes, and cooking times

### 👨‍👩‍👧‍👦 Family Management
- **Member Onboarding**: Comprehensive onboarding flow for each family member
- **Taste Profiles**: Track what each person likes and dislikes
- **Dietary Restrictions**: Support for vegan, vegetarian, gluten-free, and more
- **Cooking Skills**: Track cooking skill levels (Beginner to Expert)
- **Food Categories**: Favorite cuisine types (Italian, Asian, Mexican, etc.)

### 🥗 Flexible Preferences
- **Family Diet Options**: Set family-wide vegan or vegetarian preferences
- **Meat Frequency**: Control maximum meat dishes per week
- **Seasonal Vegetables**: Prefer seasonal, locally-available produce
- **Cooking Time**: Choose between quick, moderate, or relaxed meal preparation
- **Budget Levels**: Budget, Moderate, or Premium options
- **Ingredient Blacklist**: Avoid specific ingredients across all meals

### 🤖 AI-Powered Features
- **Dish Transformation**: Transform desired dishes into family-friendly recipes using GenAI
- **Smart Suggestions**: Get AI-powered recipe suggestions based on family preferences
- **Recipe Adaptation**: Automatically adapt recipes to dietary restrictions
- **Ingredient Substitution**: Intelligent ingredient replacements

### 🎤 Voice Input
- **Dictation Support**: Add dishes using voice input
- **Speech Recognition**: Powered by iOS Speech framework
- **Hands-Free Operation**: Perfect for when you're cooking

### ☁️ CloudKit Sync
- **Cross-Device Sync**: All data syncs across your Apple devices
- **Private Database**: Your family data stays private
- **Real-Time Updates**: Changes sync automatically
- **Offline Support**: Works offline, syncs when connected

### 🛒 Grocery List
- **Auto-Generated Lists**: Automatically creates grocery lists from weekly menus
- **Smart Aggregation**: Combines duplicate ingredients with quantities
- **Checkable Items**: Mark items as you shop
- **Share List**: Export and share grocery lists

## Technical Stack

- **Language**: Swift 5.0+
- **UI Framework**: SwiftUI
- **iOS Version**: iOS 17.0+
- **Cloud Sync**: CloudKit
- **AI Integration**: OpenAI API (GPT-4)
- **Speech**: iOS Speech Recognition framework
- **Architecture**: MVVM with @ObservableObject

## Project Structure

```
FamilyMealPlanner/
├── FamilyMealPlannerApp.swift          # App entry point
├── Models/
│   ├── FamilyMember.swift              # Family member data model
│   ├── Dish.swift                      # Dish/recipe data model
│   ├── FamilyPreferences.swift         # Family-wide preferences
│   └── WeeklyMenu.swift                # Weekly menu & grocery list
├── Services/
│   ├── CloudKitManager.swift           # CloudKit sync manager
│   ├── AIService.swift                 # OpenAI integration
│   └── DictationService.swift          # Speech recognition
├── ViewModels/
│   ├── FamilyManager.swift             # Family member management
│   ├── MenuManager.swift               # Menu & dish management
│   └── PreferencesManager.swift        # Preferences management
├── Views/
│   ├── ContentView.swift               # Main app view
│   ├── Onboarding/                     # Onboarding flow
│   │   ├── OnboardingView.swift
│   │   ├── AddFamilyMemberView.swift
│   │   └── PreferencesSetupView.swift
│   ├── Menu/                           # Menu views
│   │   ├── MenuView.swift
│   │   └── GroceryListView.swift
│   ├── Dishes/                         # Dish management
│   │   ├── DishesView.swift
│   │   ├── AddDishView.swift
│   │   └── DishDetailView.swift
│   ├── Family/                         # Family management
│   │   └── FamilyView.swift
│   └── Settings/                       # Settings & preferences
│       └── SettingsView.swift
├── Info.plist                          # App configuration
└── FamilyMealPlanner.entitlements      # App capabilities
```

## Setup Instructions

### Prerequisites

1. **Xcode 15.0+** installed on your Mac
2. **Apple Developer Account** (free or paid)
3. **OpenAI API Key** (for AI features)

### Installation

1. **Clone the repository**:
   ```bash
   git clone https://github.com/yourusername/iDinnerHell.git
   cd iDinnerHell
   ```

2. **Open in Xcode**:
   ```bash
   open FamilyMealPlanner.xcodeproj
   ```

3. **Configure Signing & Capabilities**:
   - Select the `FamilyMealPlanner` target
   - Go to "Signing & Capabilities"
   - Select your development team
   - Update the bundle identifier to a unique one (e.g., `com.yourname.familymealplanner`)

4. **Configure iCloud**:
   - In "Signing & Capabilities", ensure "iCloud" is enabled
   - Make sure "CloudKit" is checked
   - Update the iCloud container identifier in:
     - `FamilyMealPlanner.entitlements`
     - `Services/CloudKitManager.swift` (line 26)
     - `Info.plist`
   - Change `iCloud.com.familymealplanner.app` to your unique identifier

5. **Set up CloudKit Schema**:
   - Go to [CloudKit Dashboard](https://icloud.developer.apple.com/dashboard)
   - Select your container
   - Create the following record types:
     - `FamilyMember` (fields: id, name, tastes, dislikes, cookingSkills, dietaryRestrictions, favoriteCategories, avatarEmoji, createdAt)
     - `Dish` (fields: id, name, description, category, ingredients, hasMeat, isVegan, isVegetarian, isSeasonal, season, difficultyLevel, preparationTime, servings, instructions, tags, createdAt, createdBy)
     - `FamilyPreferences` (fields: id, isVeganFamily, isVegetarianFamily, maxMeatDishesPerWeek, preferSeasonalVegetables, budgetLevel, preferredMealTypes, avoidIngredients, cookingTimePreference)

6. **Build and Run**:
   - Select your target device or simulator
   - Press `Cmd + R` to build and run

### Configuring AI Features

1. **Get an OpenAI API Key**:
   - Visit [OpenAI API](https://platform.openai.com/)
   - Create an account and generate an API key

2. **Add API Key to the App**:
   - Run the app
   - Go to Settings tab
   - Tap "Configure OpenAI API Key"
   - Enter your API key
   - Tap "Save"

### Permissions

The app requires the following permissions:

- **Speech Recognition**: For dictating dishes and ingredients
- **Microphone**: For speech input
- **iCloud**: For syncing data across devices

These permissions will be requested automatically when needed.

## Usage

### First-Time Setup

1. **Welcome Screen**: Launch the app and tap "Get Started"
2. **Add Family Members**:
   - Add each family member
   - Set their avatar, cooking skills, and dietary restrictions
   - Add their favorite foods and dislikes
3. **Set Preferences**:
   - Configure family-wide diet (vegan, vegetarian, or neither)
   - Set maximum meat dishes per week
   - Choose cooking time preferences
   - Set budget level
   - Add ingredients to avoid

### Adding Dishes

1. **Navigate to Dishes Tab**
2. **Tap the + button**
3. **Choose one of two methods**:
   - **AI Transform**: Describe a dish in plain language or use dictation, then tap "Transform with AI"
   - **Manual Entry**: Fill in all fields manually

### Generating Weekly Menus

1. **Go to Menu Tab**
2. **Tap "Generate Menu"**
3. **Review the generated menu**:
   - See which family member will cook each day
   - Check compatibility scores for each member
   - View warnings for members who might not like certain dishes

### Creating Grocery Lists

1. **Generate a weekly menu first**
2. **Tap "Grocery List" button**
3. **Review and check off items as you shop**
4. **Share the list** using the share button

## Data Models

### FamilyMember
- Personal info (name, avatar)
- Cooking skill level
- Dietary restrictions
- Favorite food categories
- Likes and dislikes

### Dish
- Basic info (name, description, category)
- Ingredients list
- Dietary flags (vegan, vegetarian, meat)
- Seasonal information
- Difficulty level and prep time
- Step-by-step instructions

### FamilyPreferences
- Family-wide dietary choices
- Meat frequency limits
- Seasonal preference
- Budget level
- Cooking time preference
- Ingredient blacklist

### WeeklyMenu
- Week start date
- Daily meals (7 days)
- Assigned cooks
- Member compatibility scores
- Auto-generated grocery list

## Menu Generation Algorithm

The app uses a sophisticated algorithm to generate menus:

1. **Filter dishes** by family dietary restrictions (vegan, vegetarian)
2. **Respect meat limits** (max dishes with meat per week)
3. **Prefer seasonal vegetables** if enabled
4. **Match cooking time** preferences
5. **Calculate compatibility** for each family member:
   - Check dietary restrictions
   - Verify against dislikes
   - Bonus points for favorite categories
   - Bonus points for liked ingredients
6. **Assign cooks** based on dish difficulty and skill level

## CloudKit Schema

### FamilyMember Record
```
id: String
name: String
tastes: [String]
dislikes: [String]
cookingSkills: String
dietaryRestrictions: [String]
favoriteCategories: [String]
avatarEmoji: String
createdAt: Date
```

### Dish Record
```
id: String
name: String
description: String
category: String
ingredients: [String]
hasMeat: Int (0 or 1)
isVegan: Int (0 or 1)
isVegetarian: Int (0 or 1)
isSeasonal: Int (0 or 1)
season: String
difficultyLevel: String
preparationTime: Int
servings: Int
instructions: String
tags: [String]
createdAt: Date
createdBy: String
```

### FamilyPreferences Record
```
id: String
isVeganFamily: Int (0 or 1)
isVegetarianFamily: Int (0 or 1)
maxMeatDishesPerWeek: Int
preferSeasonalVegetables: Int (0 or 1)
budgetLevel: String
preferredMealTypes: [String]
avoidIngredients: [String]
cookingTimePreference: String
```

## Future Enhancements

- [ ] Recipe photos and videos
- [ ] Nutritional information tracking
- [ ] Meal planning history
- [ ] Shopping list integration with grocery delivery services
- [ ] Recipe sharing between families
- [ ] Meal prep scheduling
- [ ] Leftover tracking
- [ ] Cost estimation
- [ ] Widget support for weekly menu
- [ ] Apple Watch companion app
- [ ] Siri shortcuts for common tasks

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Built with ❤️ using SwiftUI
- Powered by OpenAI's GPT-4 for intelligent recipe generation
- Uses Apple's CloudKit for seamless sync
- Inspired by the daily challenge of "What's for dinner?"

## Support

For issues, questions, or suggestions:
- Open an issue on GitHub
- Contact: support@familymealplanner.com

---

**Happy Cooking! 🍳**
