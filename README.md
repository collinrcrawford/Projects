# Politician Fact Checker - iOS App

A comprehensive SwiftUI iOS application that fact-checks politicians and ranks them based on honesty and truthfulness. The app analyzes campaign promises vs. actual actions, tracks lobbying influences, and identifies questionable bills using multiple data sources and AI analysis.

## Features

### Core Functionality
- **Search Politicians** - Browse and search current members of Congress (Senate and House)
- **Honesty Scoring** - AI-powered honesty ratings (1-10 scale) based on multiple factors
- **Promise Tracking** - Compare campaign promises against actual voting records and bills
- **Bill Analysis** - Identify "shady" or questionable bills with AI analysis
- **Lobbying Tracking** - Monitor financial influences and special interest connections
- **Fact Checking** - Aggregate and display fact-check ratings
- **Rankings Dashboard** - Compare politicians with filterable rankings

### Data Sources
1. **ProPublica Congress API** - Bills, votes, and member information
2. **OpenSecrets** - Lobbying and campaign finance data (mock data included)
3. **PolitiFact** - Fact-checking data (mock data included)
4. **Claude AI (Anthropic)** - Advanced analysis of promises, bills, and honesty scoring

## Technical Architecture

### Project Structure
```
PoliticianFactCheck/
├── App/
│   ├── PoliticianFactCheckApp.swift    # Main app entry point
│   └── ContentView.swift                # Root view
├── Models/
│   ├── Politician.swift                 # Politician data models
│   ├── Bill.swift                       # Bill and legislation models
│   ├── Vote.swift                       # Voting record models
│   ├── Lobbying.swift                   # Lobbying and contribution models
│   ├── FactCheck.swift                  # Fact-checking models
│   └── Analysis.swift                   # AI analysis and scoring models
├── ViewModels/
│   ├── PoliticianSearchViewModel.swift  # Search functionality
│   ├── PoliticianDetailViewModel.swift  # Detail view logic
│   └── RankingsViewModel.swift          # Rankings and filtering
├── Views/
│   ├── WelcomeView.swift               # Onboarding screen
│   ├── PoliticianSearchView.swift      # Search interface
│   ├── PoliticianDetailView.swift      # Politician details
│   ├── BillsTab.swift                  # Bills display
│   ├── VotesTab.swift                  # Voting record display
│   ├── LobbyingTab.swift               # Lobbying data display
│   ├── FactChecksTab.swift             # Fact checks display
│   ├── PromiseInputView.swift          # Promise analysis input
│   ├── RankingsView.swift              # Rankings dashboard
│   └── SettingsView.swift              # API key configuration
├── Services/
│   ├── ProPublicaService.swift         # ProPublica API integration
│   ├── OpenSecretsService.swift        # OpenSecrets integration
│   ├── PolitiFactService.swift         # PolitiFact integration
│   └── ClaudeService.swift             # Claude AI integration
└── Utilities/
    ├── APIKeyManager.swift             # Secure keychain storage
    └── Extensions.swift                # Helper extensions
```

### Key Technologies
- **SwiftUI** - Modern declarative UI framework
- **Combine** - Reactive programming
- **iOS Keychain** - Secure API key storage
- **URLSession** - Networking
- **Async/Await** - Concurrent programming

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- iOS 16.0 or later
- Swift 5.9 or later

### API Keys Required

1. **ProPublica Congress API** (Required)
   - Get your key at: https://www.propublica.org/datastore/api/propublica-congress-api
   - Free tier available

2. **Claude API** (Required)
   - Get your key at: https://console.anthropic.com/
   - Credit-based pricing

3. **OpenSecrets API** (Optional)
   - Note: The OpenSecrets API has been sunset
   - Mock data is used for demonstration
   - Alternative: Use FEC API or bulk data downloads

### Installation

1. **Open in Xcode**
   ```bash
   cd PoliticianFactCheck
   open PoliticianFactCheck.xcodeproj
   ```

2. **Configure Project**
   - Set your Development Team in project settings
   - Update Bundle Identifier if needed
   - Ensure minimum deployment target is iOS 16.0

3. **Run the App**
   - Select a simulator or device
   - Build and run (⌘R)

4. **Configure API Keys**
   - On first launch, tap "Configure API Keys to Get Started"
   - Enter your ProPublica API key
   - Enter your Claude API key
   - OpenSecrets key is optional (using mock data)

## Usage Guide

### Searching for Politicians
1. Launch the app and navigate to the "Search" tab
2. Use the search bar to find politicians by name or state
3. Filter by chamber (Senate, House, or All)
4. Tap on a politician to view details

### Analyzing a Politician
1. Select a politician from search results
2. The app automatically loads their bills, votes, and lobbying data
3. Tap "Analyze Promises" to input campaign promises
4. Enter promises or statements (minimum 1)
5. Tap "Analyze Promises vs. Actions"
6. Wait for AI analysis to complete

### Understanding Honesty Scores
- **8-10**: Highly honest, consistent voting with promises
- **6-8**: Generally honest with some inconsistencies
- **4-6**: Mixed record with notable concerns
- **1-4**: Significant honesty issues

### Viewing Rankings
1. Navigate to the "Rankings" tab
2. Filter by party, chamber, or sort criteria
3. Tap on any politician to view full details
4. Rankings update as you analyze more politicians

## AI Analysis Features

### Promise vs. Action Analysis
The Claude AI analyzes:
- Campaign promise statements
- Voting record alignment
- Sponsored/co-sponsored bills
- Consistency rating (Consistent, Mostly Consistent, Inconsistent, Directly Contradicts)

### Bill Shadiness Detection
AI identifies concerning bills based on:
- Conflicts of interest
- Lobbying connections
- Misleading titles
- Special interest benefits
- Harm to constituents

### Honesty Scoring Algorithm
Calculated from:
- Fact-check ratings (PolitiFact)
- Promise keeping rate
- Bill shadiness percentage
- Lobbying influence metrics
- Vote consistency

## Security & Privacy

### API Key Security
- All API keys stored in iOS Keychain
- Keys never transmitted except to official APIs
- Secure HTTPS connections only
- Keys can be cleared at any time

### Data Privacy
- No user data collected
- No analytics or tracking
- All data fetched from public APIs
- No data stored on external servers

## Limitations & Notes

### Mock Data
Due to API availability, the following use mock/sample data:
- **OpenSecrets**: API has been sunset, using generated sample data
- **PolitiFact**: No public API, using sample fact-check data

### Real Implementation Notes
For production use, you would need to:
1. Implement web scraping for PolitiFact (with proper rate limiting)
2. Use FEC API or OpenSecrets bulk data for lobbying information
3. Add caching layer for API responses
4. Implement data persistence (Core Data or SQLite)
5. Add error handling and retry logic
6. Implement pagination for large datasets

### API Rate Limits
- **ProPublica**: 5,000 requests per day
- **Claude**: Based on your API tier
- Implement caching to reduce API calls

## Future Enhancements

### Planned Features
- [ ] Offline mode with cached data
- [ ] Push notifications for politician updates
- [ ] Share rankings and analyses
- [ ] Export reports to PDF
- [ ] Custom promise collections
- [ ] Historical trend analysis
- [ ] Comparative analysis tools
- [ ] Widget support
- [ ] iPad optimization
- [ ] Dark mode refinements

### Data Improvements
- [ ] Real PolitiFact integration (web scraping)
- [ ] FEC API integration for campaign finance
- [ ] Vote explanation context
- [ ] Bill text analysis
- [ ] Social media statement tracking
- [ ] News article correlation

## API Documentation

### ProPublica Congress API
- Documentation: https://projects.propublica.org/api-docs/congress-api/
- Endpoints used:
  - `/congress/v1/{congress}/{chamber}/members.json`
  - `/congress/v1/members/{member-id}/bills/{type}.json`
  - `/congress/v1/members/{member-id}/votes.json`

### Claude API (Anthropic)
- Documentation: https://docs.anthropic.com/
- Model: claude-3-5-sonnet-20241022
- Features used:
  - Text analysis
  - JSON structured output
  - Multi-turn reasoning

## Troubleshooting

### API Key Issues
- Verify keys are entered correctly (no spaces)
- Check API quota hasn't been exceeded
- Ensure internet connection is active

### Data Not Loading
- Check API key configuration in Settings
- Verify internet connectivity
- Try refreshing the data
- Check ProPublica API status

### Analysis Errors
- Ensure Claude API key is valid
- Check Claude API credits/quota
- Verify promises are entered (not empty)
- Try with fewer promises initially

## Contributing

This is a demonstration project. For production use, consider:
- Adding comprehensive error handling
- Implementing unit tests
- Adding UI tests
- Improving accessibility
- Localizing for multiple languages
- Adding code documentation

## License

This project is provided as-is for educational and demonstration purposes.

## Disclaimer

This app aggregates publicly available information and provides AI-generated analysis. All analysis should be verified with primary sources. The honesty scores and analyses are algorithmic interpretations and may not reflect complete accuracy.

## Credits

- **Data Sources**: ProPublica, OpenSecrets (historical), PolitiFact (concept)
- **AI Analysis**: Anthropic Claude
- **Platform**: Apple SwiftUI
- **Icons**: SF Symbols

## Support

For issues or questions:
1. Check the troubleshooting section
2. Verify API key configuration
3. Review API documentation links
4. Check internet connectivity

---

**Version**: 1.0.0
**Minimum iOS**: 16.0
**Last Updated**: 2025
