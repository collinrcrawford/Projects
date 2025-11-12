# How to Open This App in Swift Playgrounds on iPad

This guide will help you get the Politician Fact Checker app running in Swift Playgrounds on your iPad.

## Prerequisites

- **iPad** with iPadOS 16.0 or later
- **Swift Playgrounds 4.0** or later (free from App Store)
- **iCloud Drive** or **Files app** access
- **API Keys** (you'll need to get these - see below)

## Step 1: Transfer the Playground to Your iPad

There are several ways to get the `.swiftpm` folder to your iPad:

### Option A: Using iCloud Drive (Recommended)

1. **On your Mac/PC:**
   - Open Finder (Mac) or File Explorer (Windows)
   - Navigate to: `/home/user/Projects/PoliticianFactCheck-Playground.swiftpm`
   - Copy the entire `PoliticianFactCheck-Playground.swiftpm` folder
   - Paste it into your **iCloud Drive** folder

2. **On your iPad:**
   - Open the **Files** app
   - Navigate to **iCloud Drive**
   - Find the `PoliticianFactCheck-Playground.swiftpm` folder
   - Tap on it to open in Swift Playgrounds

### Option B: Using AirDrop

1. **On your Mac:**
   - Right-click the `PoliticianFactCheck-Playground.swiftpm` folder
   - Select **Share → AirDrop**
   - Choose your iPad

2. **On your iPad:**
   - Accept the AirDrop
   - Choose **Save to Files**
   - Save to a location (Documents or iCloud Drive)
   - Open the **Files** app and tap the folder

### Option C: Using Email/Cloud Storage

1. **Compress the folder:**
   ```bash
   cd /home/user/Projects
   zip -r PoliticianFactCheck-Playground.zip PoliticianFactCheck-Playground.swiftpm
   ```

2. Email the zip file to yourself or upload to Dropbox/Google Drive

3. **On your iPad:**
   - Download the zip file
   - Tap to extract in Files app
   - Tap the `.swiftpm` folder to open in Swift Playgrounds

### Option D: Direct Git Clone (Advanced)

1. **On your iPad:**
   - Install **Working Copy** app (git client)
   - Clone this repository
   - Open the `PoliticianFactCheck-Playground.swiftpm` folder
   - Tap Share → Swift Playgrounds

## Step 2: Open in Swift Playgrounds

1. **Launch Swift Playgrounds** on your iPad
2. Tap **My Playgrounds**
3. You should see **PoliticianFactCheck**
4. Tap to open it

**Alternative if not showing:**
1. Open **Files** app
2. Navigate to where you saved the `.swiftpm` folder
3. Tap and hold on `PoliticianFactCheck-Playground.swiftpm`
4. Tap **Share**
5. Select **Swift Playgrounds**

## Step 3: Get Your API Keys

You'll need to get API keys from these services:

### ProPublica Congress API (Required)

1. **On your iPad Safari:**
   - Visit: https://www.propublica.org/datastore/api/propublica-congress-api
   - Fill out the form
   - Check your email for the API key
   - Copy the key

### Claude API from Anthropic (Required)

1. **On your iPad Safari:**
   - Visit: https://console.anthropic.com/
   - Create an account
   - Go to API Keys section
   - Create a new key
   - Copy the key
   - **Important:** Add credits to your account (Settings → Billing)

## Step 4: Run the App

1. **In Swift Playgrounds:**
   - Tap the **▶️ Play** button (top right)
   - The app will compile and run

2. **First Launch:**
   - You'll see the Welcome screen
   - Tap **"Configure API Keys to Get Started"**

3. **Enter Your API Keys:**
   - Paste your ProPublica API key
   - Paste your Claude API key
   - OpenSecrets is optional (using mock data)

4. **Start Using:**
   - Tap the **Search** tab
   - Browse or search for politicians
   - Analyze their honesty!

## Important Notes for iPad

### Things That Work Great:
✅ All UI and navigation
✅ API calls and networking
✅ Search and filtering
✅ AI analysis with Claude
✅ Data display and visualization
✅ Secure keychain storage

### iPad-Specific Tips:

1. **Keyboard Shortcuts:**
   - ⌘R to run the app
   - ⌘. to stop
   - ⌘K to clear console

2. **Editing Code:**
   - Tap any `.swift` file in the sidebar to edit
   - Use the on-screen keyboard or connect a Bluetooth keyboard
   - Code completion works with a connected keyboard

3. **Viewing Multiple Files:**
   - In landscape mode, you can see code and preview side-by-side
   - Tap the file navigator icon to browse files

4. **Console Output:**
   - Swipe up from bottom to see console
   - Useful for debugging API calls

## Troubleshooting

### "Cannot Open Playground"
- Make sure the folder name ends in `.swiftpm`
- Try copying it to iCloud Drive instead of local storage
- Update Swift Playgrounds to latest version

### "Build Failed"
- Check that all files were transferred
- Look for any file import errors in console
- Make sure you have internet connection

### "API Key Errors"
- Verify keys are pasted correctly (no extra spaces)
- Check your internet connection
- For Claude: Verify you have credits in your account
- For ProPublica: Verify your daily limit hasn't been exceeded

### "Keychain Access Issues"
- This should work fine on iPad
- If issues persist, try restarting Swift Playgrounds

### "App Runs But No Data"
- Check Settings tab to verify API keys are saved
- Check your internet connection
- Look at console for API error messages
- Verify ProPublica API is operational

## Performance on iPad

The app should run smoothly on iPad, but note:

- **Initial load** may take 10-20 seconds on older iPads
- **AI analysis** may take 20-30 seconds (depends on Claude API)
- **Searching** is instant
- **Large lists** (500+ items) may scroll slower on older iPads

## Editing the Code on iPad

You can modify the code directly in Swift Playgrounds:

### To Change Analysis Behavior:
1. Open `Services/ClaudeService.swift`
2. Find the prompt building functions
3. Modify the prompts to change how analysis works

### To Customize UI:
1. Open any View file in the `Views/` folder
2. Modify colors, layouts, text
3. Changes appear when you run the app

### To Add Features:
1. Create new files by tapping **+** in Swift Playgrounds
2. Add new views or models
3. Import them in existing files

## Differences from Xcode Version

The iPad version has a few minor differences:

1. **No Info.plist** - Configuration is in Package.swift
2. **Simpler structure** - All files in one bundle
3. **Limited debugging** - Console only, no breakpoints
4. **Same functionality** - All features work identically!

## Recommended iPad Models

For best experience:
- **iPad Pro** (any generation) - Excellent performance
- **iPad Air** (4th gen or later) - Great performance
- **iPad** (9th gen or later) - Good performance
- **iPad mini** (6th gen or later) - Good performance

Older iPads will work but may be slower for AI analysis.

## Getting Help

If you run into issues:

1. **Check the console** (swipe up from bottom) for error messages
2. **Restart Swift Playgrounds** - Solves most issues
3. **Re-download the playground** - Files may be corrupted
4. **Check API status** - ProPublica or Claude may be down
5. **Verify API keys** - Most common issue

## What to Try First

Once you have it running:

1. **Search** for a famous politician (e.g., "Warren", "Cruz", "Sanders")
2. **View their details** - See bills, votes, lobbying data
3. **Analyze promises:**
   - Tap "Analyze Promises"
   - Enter a sample promise like: "I will fight for healthcare reform"
   - Wait for AI analysis
4. **Check rankings** - See sample rankings of all politicians
5. **Explore different tabs** - Bills, Votes, Lobbying, Fact Checks

## Sample Promises to Try

If you want to test the analysis feature, try these with different politicians:

- "I support renewable energy and climate action"
- "I will reduce government spending and lower taxes"
- "I will fight for healthcare reform"
- "I support strong border security"
- "I will protect Social Security and Medicare"

The AI will compare these against their actual voting records and bills!

## Conclusion

You now have a full-featured iOS app running on your iPad in Swift Playgrounds! This is the exact same code that would run in Xcode on a Mac, just packaged for Swift Playgrounds.

Enjoy fact-checking politicians from your iPad! 🎉

---

**Need the files?** The playground is in: `PoliticianFactCheck-Playground.swiftpm/`

**Having issues?** Check the README.md for detailed API documentation and troubleshooting.
