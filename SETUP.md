# Quick Setup Guide

## Creating the Xcode Project

Since this is SwiftUI code, you'll need to create an Xcode project. Follow these steps:

### Option 1: Create New Xcode Project (Recommended)

1. **Open Xcode**
   - Launch Xcode (15.0 or later)

2. **Create New Project**
   - File → New → Project
   - Select "iOS" → "App"
   - Click "Next"

3. **Configure Project**
   - **Product Name**: PoliticianFactCheck
   - **Team**: Select your team
   - **Organization Identifier**: com.yourcompany
   - **Bundle Identifier**: com.yourcompany.PoliticianFactCheck
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Storage**: None (we're not using Core Data in this version)
   - Click "Next"

4. **Choose Location**
   - Navigate to this directory: `/home/user/Projects/`
   - **IMPORTANT**: Uncheck "Create Git repository" (we already have one)
   - Click "Create"

5. **Replace Generated Files**
   - Delete the default ContentView.swift and {ProjectName}App.swift
   - **IMPORTANT**: In Xcode's Project Navigator, right-click on "PoliticianFactCheck" folder
   - Select "Add Files to PoliticianFactCheck..."
   - Navigate to the `PoliticianFactCheck` folder in this repo
   - Select ALL folders: App, Models, ViewModels, Views, Services, Utilities
   - Check "Copy items if needed"
   - Check "Create groups"
   - Click "Add"

6. **Replace Info.plist**
   - Use the Info.plist from this repository
   - Copy it to replace the default one

7. **Configure Build Settings**
   - Select the project in Project Navigator
   - Under "Signing & Capabilities", select your development team
   - Under "Deployment Info", set minimum iOS version to 16.0

8. **Build and Run**
   - Select a simulator (iPhone 14 Pro or later recommended)
   - Press ⌘R to build and run

### Option 2: Import Files into Existing Project

If you already have an Xcode project:

1. Open your existing project
2. Right-click on your project folder in Project Navigator
3. Select "Add Files to [ProjectName]..."
4. Navigate to `PoliticianFactCheck/PoliticianFactCheck/`
5. Select all folders and click "Add"
6. Update your Info.plist with the settings from this project's Info.plist

## File Structure in Xcode

After adding files, your Xcode project should show:

```
PoliticianFactCheck/
├── App/
│   ├── PoliticianFactCheckApp.swift
│   └── ContentView.swift
├── Models/
│   ├── Politician.swift
│   ├── Bill.swift
│   ├── Vote.swift
│   ├── Lobbying.swift
│   ├── FactCheck.swift
│   └── Analysis.swift
├── ViewModels/
│   ├── PoliticianSearchViewModel.swift
│   ├── PoliticianDetailViewModel.swift
│   └── RankingsViewModel.swift
├── Views/
│   ├── WelcomeView.swift
│   ├── PoliticianSearchView.swift
│   ├── PoliticianDetailView.swift
│   ├── BillsTab.swift
│   ├── VotesTab.swift
│   ├── LobbyingTab.swift
│   ├── FactChecksTab.swift
│   ├── PromiseInputView.swift
│   ├── RankingsView.swift
│   └── SettingsView.swift
├── Services/
│   ├── ProPublicaService.swift
│   ├── OpenSecretsService.swift
│   ├── PolitiFactService.swift
│   └── ClaudeService.swift
├── Utilities/
│   ├── APIKeyManager.swift
│   └── Extensions.swift
├── Info.plist
└── Assets.xcassets/
```

## Getting API Keys

### 1. ProPublica Congress API (Required)
- Visit: https://www.propublica.org/datastore/api/propublica-congress-api
- Fill out the form with your details
- You'll receive an API key via email
- **Free tier**: 5,000 requests per day

### 2. Claude API from Anthropic (Required)
- Visit: https://console.anthropic.com/
- Sign up for an account
- Navigate to API Keys section
- Create a new API key
- **Pricing**: Credit-based, see https://www.anthropic.com/pricing
- **Note**: You'll need to add credits to your account

### 3. OpenSecrets (Optional - Currently Using Mock Data)
- The OpenSecrets API has been discontinued
- This app uses mock data for demonstration
- For production, consider:
  - FEC API: https://api.open.fec.gov/developers/
  - OpenSecrets bulk data: https://www.opensecrets.org/open-data/bulk-data

## First Run Configuration

1. **Build the app** in Xcode (⌘B)
2. **Run the app** (⌘R)
3. You'll see the Welcome screen
4. Tap **"Configure API Keys to Get Started"**
5. Enter your **ProPublica API Key**
6. Enter your **Claude API Key**
7. Tap the **Search tab** to start exploring

## Testing the App

### Test Search Functionality
1. Go to Search tab
2. The app will automatically load current members of Congress
3. Try searching for "Warren" or "Cruz"
4. Filter by Senate or House

### Test Politician Analysis
1. Select any politician from search
2. Wait for data to load (bills, votes, lobbying info)
3. Tap "Analyze Promises"
4. Enter sample promises like:
   - "I will fight for healthcare reform"
   - "I support renewable energy"
   - "I will reduce government spending"
5. Tap "Analyze Promises vs. Actions"
6. Wait for AI analysis (may take 10-30 seconds)

### Test Rankings
1. Go to Rankings tab
2. Tap "Load Sample Rankings" to see demo data
3. Try filtering by party or chamber
4. Sort by different criteria

## Troubleshooting

### Build Errors

**"No such module 'SwiftUI'"**
- Ensure deployment target is iOS 16.0 or later
- Clean build folder (⌘⇧K) and rebuild

**Missing files**
- Verify all files were added to the project
- Check "Target Membership" in File Inspector
- All files should be checked for PoliticianFactCheck target

**Signing errors**
- Select your development team in project settings
- Update bundle identifier if needed

### Runtime Issues

**App crashes on launch**
- Check Console for error messages
- Verify Info.plist is properly configured
- Ensure all View files are included

**Data not loading**
- Check Settings tab to verify API keys are entered
- Check internet connection
- Review ProPublica API status

**Analysis fails**
- Verify Claude API key is correct
- Check Claude API credits
- Ensure promises are not empty
- Check Console for detailed errors

## Performance Tips

1. **API Caching**: The app currently makes fresh API calls. For production:
   - Implement URLCache or custom caching
   - Store frequently accessed data locally
   - Add cache expiration logic

2. **Image Loading**: Politician images load asynchronously
   - Consider adding image caching
   - Use placeholder images

3. **Large Lists**: For large datasets:
   - Implement pagination
   - Add pull-to-refresh
   - Consider lazy loading

## Development Tips

### Debugging API Calls
Add breakpoints or print statements in:
- `ProPublicaService.swift` - performRequest method
- `ClaudeService.swift` - sendMessage method

### Testing Without APIs
To test UI without real API calls:
- Use mock data in ViewModels
- Comment out API service initialization
- Use preview data in SwiftUI Previews

### Customizing Analysis
Modify prompts in `ClaudeService.swift`:
- `buildPromiseAnalysisPrompt` - Promise keeping logic
- `buildBillAnalysisPrompt` - Bill shadiness detection
- `buildHonestyScorePrompt` - Overall scoring algorithm

## Next Steps

After successful setup:
1. ✅ Configure API keys
2. ✅ Test politician search
3. ✅ Try promise analysis
4. ✅ View rankings
5. 📖 Read the full README.md for detailed features
6. 🚀 Customize for your needs

## Support Resources

- **ProPublica API Docs**: https://projects.propublica.org/api-docs/congress-api/
- **Claude API Docs**: https://docs.anthropic.com/
- **SwiftUI Tutorials**: https://developer.apple.com/tutorials/swiftui
- **Xcode Help**: https://developer.apple.com/documentation/xcode

---

**Ready to start?** Open Xcode and follow Option 1 above!
