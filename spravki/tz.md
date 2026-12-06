GLOBAL DESIGN SYSTEM (UI KIT)

    Primary Color (Pink): #FF3B64 (Use for main buttons, active tabs, headers, and card backgrounds).

    Background Color: #FFFFFF (White).

    Text Colors: #000000 (Primary Black), #A0A0A0 (Secondary Grey), #FFFFFF (White text on pink).

    Typography (Sans-Serif like Poppins/Montserrat):

        Title 1: 32px, Bold, Black/Pink.

        Title 2: 24px, Bold, Black/Pink.

        Title 3: 20px, SemiBold, Black/Pink.

        Subtitle/Text: 14px, Regular, Grey/Black.

        Caption: 12px, Regular/SemiBold, Grey.

    Buttons: Pill-shaped (border-radius: 50px), Primary Pink background, White text (14px, Bold).

    Inputs: No background, only border-bottom: 1px solid #FF3B64. Text 14px. Placeholder in grey.

    Cards: Rounded corners (border-radius: 16px), soft drop shadow.

2. SCREEN DESCRIPTIONS (Screen by Screen)
Screen 1: Splash Screen

    Layout: Full screen, background-color: #FF3B64.

    Center: White Logo (Chat bubble with "VS" inside) + Text "GAAMETIME" (32px, White, Bold) + Subtext "CONNECT WITH YOUR REALITY" (10px, White).

    Bottom: Abstract white vector lines/shapes decoration.

Screens 2, 3, 4: Onboarding (1, 2, 3)

    Layout: White background, vertical Flexbox.

    Top (50%): Large flat illustration (people playing games).

    Middle: Title 2 (Pink, centered), followed by Text (Grey, centered, max-width 80%).

    Bottom: Text "Skip" (Pink, 14px) and Pagination dots (active dot = Pink, inactive = Light Pink). Screen 3 has a large Pink button "Let's Combat!" instead of "Skip".

Screen 5: Create Account & Login

    Top: Illustration.

    Header: "Create Account" or "Welcome Back!" (Title 2, Pink).

    Form (Vertical Stack, gap 20px): Full Name, User Name, +234 Phone, Email, Password (with eye icon), Confirm Password. Inputs have only a bottom pink border.

    Login Screen Specifics: "Forgot Password?" (Pink link, right-aligned under password).

    Primary Button: "Create Account" / "Let's Combat!" (Full width, Pink, Pill).

    Social Auth: Text "Connect With:" + Row with two circular icons (Google, Facebook).

    Footer: "Already have an account? Login" (Link in Pink).

Screen 6: Landing Screen (Dashboard)

    Header: Hamburger menu icon (left), Circular Avatar (right).

    Main (ScrollView): 4 large Pink Cards (background: #FF3B64, border-radius: 20px).

        Card 1: "Schedule" + Illustration + Arrow right.

        Card 2: "Statistics" + Illustration + Arrow right.

        Card 3: "Discover Combats" + Illustration + Arrow right.

        Card 4: "Message Players" + Illustration + Arrow right.

        (Text inside cards is White).

    Bottom Tab Bar (Fixed): Pink background. 5 icons: Statistics, Discover, Center Floating Action Button (Large white circle with pink icon, overlapping the tab bar), Chat, Profile.

Screen 7: Side Menu (Drawer)

    Header: Avatar (chess pattern), Name (Title 3), Badge "Gold Player" (yellow crown).

    Menu List: Vertical list with icons and text: My Profile, Schedule, Statistics, Discover Combat, Chat, Change Language, Change App Skin.

    Bottom: Logout button (icon + text).

Screen 8: Schedule Game

    Header: Back arrow, Title "Schedule Game" (Pink).

    Form: Game Name (Input), Category (Dropdown with bottom border), Winning Price (Input).

    Date/Time Block: Two rows (From / To). Each has a date (e.g., MON, NOV 4, 2019) and time (12:30 AM).

    Description: Multiline Input.

    Checkbox: REMINDERS -> Notification.

    Button: "Publish" (Full width, Pink, Pill).

Screen 9: Success Screen (Shared Component)

    Background: background-color: #FF3B64 with a heavy blur effect (backdrop-filter: blur).

    Center: Large white circle with a Pink checkmark inside. Text "Published Successful" / "Successfully Join Combat" / "You Winner" (Title 2, White, Bold). Subtext below.

    Button: "Statistics" / "Discover combats" (Pink background, slightly darker/lighter, White text).

    Top Right: Close 'X' icon.

Screen 10: Discover Combats

    Header: Pink background. Title "Discover Combats" (White, Bold), Filter text (White). Search Bar (White pill, grey placeholder).

    Main: Sections ("Trending this week", "Most Popular Players", "Latest Combats").

    List Cards: White background, Pink border. Row: Avatar 1 (Chess pattern) + "VS" + Avatar 2. Right side: Game stats text (Game Name, Status, Winning Price).

    Bottom: Main Bottom Tab Bar.

Screen 11: Combat Information

    Header: Back arrow, "Combat Information" (Pink).

    Main: Card with Game Name + $4000. Row: 4 Avatars (Chess pattern) with "VS" and "+" signs. Description text.

    Pricing: Row of 3 white cards with pink borders (1st position $2000, etc.).

    Time Interval: Pink card with "FROM" and "TO" dates.

    Bottom: Checkbox (Notification) and large "Join Combat!" button.

Screen 12: Player Information

    Header: Back arrow, "Player Information" (Pink).

    Profile Card: White card, pink border. Large Avatar (Chess pattern with green online dot). Name "Scott Brown", Stats (Earned $5000, Stoked $2000). "Gold Player" text with crown icon.

    Tabs: "Image" / "Clips".

    List: "Player Combats" - List of matches (same card style as Discover Screen).

Screen 13: Statistics

    Header: Back arrow, "Statistics" (Pink).

    Card 1 (Pink): "THIS WEEK EARNINGS" + "$240.00" + small white line chart.

    Chart 2: Donut Chart (Grey background, Pink/Blue segments). Center text "82.3%". Title above: "Played Games".

    Chart 3: Bar Chart (7 vertical bars for Mon-Sun, Pink and Light Grey bars). Title: "Scheduled Games".

Screen 14: Game Image (Puzzle)

    Header: "Game Image" (Pink).

    Timer: Pink Card with "00:00".

    Sub-Header: Pink bar with "Hint | Puzzle | Next".

    Center: Large framed image of a puzzle (Dragon).

    Bottom: "Surrender" button (Pink, Pill).

Screen 15: Game Circle (Start & During)

    NOTE FOR AI: Logic is already implemented. ONLY style the UI container. Do not generate circle logic.

    Header: "Game Circle" (Pink), Pink Timer Card ("00:00").

    Game Area (Flex 1, White bg):

        Start State: A single visual group of concentric pink circles (Target pattern) centered in the middle.

        During State: A visual representation of scattered, empty circles with thick pink borders (border: 4px solid #FF3B64, border-radius: 50%) of varying sizes floating on the screen.

    Bottom: "Surrender" button (Pink, Pill).

Screen 16: Game End (Winner)

    Layout: Same blurred pink background as the Success Screen.

    Center: White circle with Pink checkmark. Text "You Winner" (White, Bold). Button "Discover combats" (Pink). Close 'X' top right.

Important Note for AI: Use standard FontAwesome or Feather icons for UI elements (menu, back, eye, arrows). For the "Chess pattern" avatars, generate a CSS background using repeating-linear-gradient to simulate the black and white checkerboard. Vector illustrations can be placed as placeholders (<Image source={require('./placeholder.png')} />) until real assets are provided.