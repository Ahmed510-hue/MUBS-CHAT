# AI Assistant Setup Instructions

Your Flutter app now has a real AI assistant powered by Google's Gemini AI! Follow these steps to get it working:

## Step 1: Get Your Gemini API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy your API key

## Step 2: Add Your API Key

Open the file `lib/services/ai_service.dart` and replace this line:

```dart
static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

With your actual API key:

```dart
static const String _apiKey = 'AIzaSy...your-actual-key-here';
```

## Step 3: Run Your App

```bash
flutter pub get
flutter run
```

## What Your AI Can Do

Your AI assistant can now:

✅ **Answer any question** - Just like ChatGPT or DeepSeek
- Math problems and equations
- Science concepts
- History and literature
- Programming help
- Study tips and exam preparation
- Homework assistance

✅ **Analyze images** - Take a photo or upload from gallery
- Read text from images
- Solve math problems from photos
- Explain diagrams and charts
- Analyze study notes

✅ **Maintain conversation context** - The AI remembers your conversation
- Follow-up questions work naturally
- Context-aware responses
- Multi-turn conversations

## Example Questions Students Can Ask

- "Explain photosynthesis in simple terms"
- "How do I solve quadratic equations?"
- "What's the difference between mitosis and meiosis?"
- "Help me understand Shakespeare's Macbeth"
- "Explain Newton's laws of motion"
- "How do I write a good essay?"
- "What are the best study techniques for exams?"

## Image Analysis Examples

- Take a photo of homework problems
- Upload images of textbook pages
- Scan handwritten notes
- Capture whiteboard content
- Analyze diagrams and charts

## Important Notes

⚠️ **API Key Security**: Never commit your API key to version control. Consider using environment variables or secure storage for production apps.

⚠️ **Free Tier Limits**: Gemini has a free tier with rate limits. For heavy usage, you may need to upgrade.

⚠️ **Internet Required**: The AI needs an internet connection to work.

## Troubleshooting

**Error: "API key not valid"**
- Make sure you copied the entire API key
- Check that there are no extra spaces
- Verify the key is active in Google AI Studio

**Error: "Failed to generate response"**
- Check your internet connection
- Verify the API key is correct
- Check if you've exceeded rate limits

**Image analysis not working**
- Ensure camera/gallery permissions are granted
- Check that the image file size isn't too large
- Verify internet connection

## Need Help?

If you encounter any issues, check:
1. Your API key is correctly set
2. You have internet connection
3. All dependencies are installed (`flutter pub get`)
4. Permissions are granted for camera/gallery access
