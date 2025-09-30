# App Icon Implementation Instructions

## New App Icon Design
The new app icon features:
- **Background**: Teal/turquoise rounded square (#20B2AA)
- **Left side**: White person silhouette
- **Right side**: White clipboard with checkmark

## Implementation Steps

### 1. Create the Icon Image
You need to create a high-resolution (1024x1024) version of the icon with:
- Teal background (#20B2AA)
- White person silhouette on the left
- White clipboard with checkmark on the right
- Rounded corners

### 2. Generate All Required Sizes

#### Android Icons
Replace the following files in `android/app/src/main/res/`:
- `mipmap-mdpi/ic_launcher.png` (48x48)
- `mipmap-hdpi/ic_launcher.png` (72x72)
- `mipmap-xhdpi/ic_launcher.png` (96x96)
- `mipmap-xxhdpi/ic_launcher.png` (144x144)
- `mipmap-xxxhdpi/ic_launcher.png` (192x192)

#### iOS Icons
Replace the following files in `ios/Runner/Assets.xcassets/AppIcon.appiconset/`:
- `Icon-App-20x20@1x.png` (20x20)
- `Icon-App-20x20@2x.png` (40x40)
- `Icon-App-20x20@3x.png` (60x60)
- `Icon-App-29x29@1x.png` (29x29)
- `Icon-App-29x29@2x.png` (58x58)
- `Icon-App-29x29@3x.png` (87x87)
- `Icon-App-40x40@1x.png` (40x40)
- `Icon-App-40x40@2x.png` (80x80)
- `Icon-App-40x40@3x.png` (120x120)
- `Icon-App-60x60@2x.png` (120x120)
- `Icon-App-60x60@3x.png` (180x180)
- `Icon-App-76x76@1x.png` (76x76)
- `Icon-App-76x76@2x.png` (152x152)
- `Icon-App-83.5x83.5@2x.png` (167x167)
- `Icon-App-1024x1024@1x.png` (1024x1024)

#### Web Icons
Replace the following files in `web/icons/`:
- `Icon-192.png` (192x192)
- `Icon-512.png` (512x512)
- `Icon-maskable-192.png` (192x192)
- `Icon-maskable-512.png` (512x512)

### 3. Tools for Icon Generation
You can use online tools like:
- [App Icon Generator](https://appicon.co/)
- [Icon Kitchen](https://icon.kitchen/)
- [Flutter Icon Generator](https://fluttericon.com/)

Or use image editing software like:
- Adobe Photoshop
- GIMP (free)
- Canva
- Figma

### 4. Verification
After replacing all icon files:
1. Clean and rebuild the project: `flutter clean && flutter pub get`
2. Test on different platforms
3. Verify icons appear correctly in app launchers

## Design Specifications
- **Background Color**: #20B2AA (Light Sea Green)
- **Icon Color**: White (#FFFFFF)
- **Shape**: Rounded square
- **Style**: Flat, minimalist design
- **Elements**: Person silhouette + Clipboard with checkmark

The icon represents worker management and task completion, perfect for your control/management application.

