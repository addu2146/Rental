# Student Housing Marketplace - Flutter Development Skill

## When to Use This Skill

Use this skill when building a **location-based marketplace app** with Flutter, specifically for:
- Student housing platforms
- Rental marketplaces
- Property listing applications
- Location-based service apps
- Multi-role applications (students, owners, admins)

**Triggers**: "build student housing app", "create rental marketplace", "Flutter + Supabase + Maps", "property listing platform", "accommodation finder"

---

## Core Architecture

### Tech Stack (Non-Negotiable)
```yaml
Frontend: Flutter 3.10+
State Management: Riverpod 3.0
Backend: Supabase (PostgreSQL)
Auth: Phone OTP via Supabase
Maps: Google Maps Flutter + Geolocator
Payments: Razorpay (India) or Stripe (Global)
```

### Project Structure
```
lib/
├── main.dart                    # App entry + Supabase init
├── core/
│   ├── constants/               # App constants, API keys
│   ├── theme/                   # Colors, text styles
│   └── widgets/                 # Reusable components
├── models/                      # Data models (freezed)
├── providers/                   # Riverpod state
├── repositories/                # Supabase API layer
├── services/                    # External services (maps, payments)
└── features/                    # Feature-based modules
    ├── auth/
    ├── home/
    ├── property/
    └── profile/
```

---

## Implementation Patterns

### 1. Supabase Setup (CRITICAL FIRST STEP)

**Database Schema:**
```sql
-- Core tables with RLS enabled
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  phone VARCHAR(15) UNIQUE NOT NULL,
  role VARCHAR(20) CHECK (role IN ('student', 'owner', 'admin')),
  verified BOOLEAN DEFAULT false
);

CREATE TABLE properties (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_id UUID REFERENCES users(id),
  title VARCHAR(200) NOT NULL,
  price INTEGER NOT NULL,
  latitude DECIMAL(10, 8) NOT NULL,
  longitude DECIMAL(11, 8) NOT NULL,
  room_type VARCHAR(20),
  amenities TEXT[],
  approved BOOLEAN DEFAULT false
);

-- ALWAYS enable Row Level Security
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;

-- Example policy: students see only approved
CREATE POLICY "Students see approved"
ON properties FOR SELECT
USING (approved = true);
```

**RLS Rules (MANDATORY):**
- Students: Read only approved properties
- Owners: CRUD own properties only
- Admins: Full access
- Never skip RLS — it's your security layer

### 2. Riverpod State Management

**Pattern: Repository → Provider → UI**

```dart
// 1. Repository (Supabase calls)
class PropertyRepository {
  final _client = Supabase.instance.client;
  
  Future<List<Property>> getProperties({
    int? minPrice,
    int? maxPrice,
    String? roomType,
  }) async {
    var query = _client.from('properties')
        .select()
        .eq('approved', true);
    
    if (minPrice != null) query = query.gte('price', minPrice);
    if (maxPrice != null) query = query.lte('price', maxPrice);
    
    final data = await query;
    return data.map((json) => Property.fromJson(json)).toList();
  }
}

// 2. Riverpod Provider
@riverpod
class Properties extends _$Properties {
  @override
  Future<List<Property>> build() async {
    return ref.read(propertyRepositoryProvider).getProperties();
  }
  
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      return ref.read(propertyRepositoryProvider).getProperties();
    });
  }
}

// 3. UI Consumption
class HomeScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propertiesAsync = ref.watch(propertiesProvider);
    
    return propertiesAsync.when(
      data: (properties) => ListView.builder(...),
      loading: () => CircularProgressIndicator(),
      error: (error, stack) => ErrorWidget(error),
    );
  }
}
```

**Riverpod Best Practices:**
- Use `@riverpod` annotation (code generation)
- Handle loading/error states with `.when()`
- Separate read-only (`ref.watch`) from actions (`ref.read`)
- Keep business logic in providers, not widgets

### 3. Google Maps Integration

**Complete Pattern:**

```dart
// 1. Add permissions (AndroidManifest.xml)
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>

// 2. Get API Key from Google Cloud Console
// Enable: Maps SDK for Android, Maps SDK for iOS

// 3. Add to AndroidManifest.xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"/>

// 4. Implement in Flutter
class PropertyMapWidget extends StatefulWidget {
  final double latitude;
  final double longitude;

  @override
  State<PropertyMapWidget> createState() => _PropertyMapWidgetState();
}

class _PropertyMapWidgetState extends State<PropertyMapWidget> {
  late GoogleMapController _mapController;
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: LatLng(widget.latitude, widget.longitude),
          zoom: 15,
        ),
        markers: {
          Marker(
            markerId: MarkerId('property'),
            position: LatLng(widget.latitude, widget.longitude),
          ),
        },
        onMapCreated: (controller) => _mapController = controller,
      ),
    );
  }
}

// 5. Calculate distance (for filtering)
import 'package:geolocator/geolocator.dart';

double distance = Geolocator.distanceBetween(
  propertyLat, propertyLng,
  universityLat, universityLng,
) / 1000; // Convert to km

// Filter: properties within 5km
if (distance < 5) {
  // Show property
}
```

**Critical: Location Permissions**
```dart
// Always check permissions before accessing location
Future<Position> getCurrentLocation() async {
  bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
  if (!serviceEnabled) {
    throw Exception('Location services disabled');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }
  }

  return await Geolocator.getCurrentPosition();
}
```

### 4. Image Upload (Optimized)

**NEVER upload raw images — always compress first**

```dart
import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

class ImageService {
  final _client = Supabase.instance.client;
  
  Future<List<String>> uploadImages(
    List<XFile> images, {
    required String folder,
  }) async {
    final urls = <String>[];
    
    for (var image in images) {
      // 1. Compress image
      final compressed = await FlutterImageCompress.compressAndGetFile(
        image.path,
        '${image.path}_compressed.jpg',
        quality: 85,
        minWidth: 1920,
        minHeight: 1080,
      );
      
      // 2. Upload to Supabase Storage
      final bytes = await compressed!.readAsBytes();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      
      await _client.storage
          .from(folder)
          .uploadBinary('$fileName', bytes);
      
      // 3. Get public URL
      final url = _client.storage.from(folder).getPublicUrl(fileName);
      urls.add(url);
    }
    
    return urls;
  }
}
```

**Image Best Practices:**
- Max 5 images per property
- Compress to <500KB each
- Use WebP format for best compression
- Lazy load with `CachedNetworkImage`
- Show placeholder while loading (Shimmer)

### 5. Phone Authentication (India-Specific)

**Supabase Phone Auth:**

```dart
class AuthRepository {
  final _client = Supabase.instance.client;
  
  // Send OTP
  Future<void> signInWithPhone(String phone) async {
    // Ensure +91 prefix for India
    String formattedPhone = phone.startsWith('+91') 
        ? phone 
        : '+91$phone';
    
    await _client.auth.signInWithOtp(
      phone: formattedPhone,
      shouldCreateUser: true,
    );
  }
  
  // Verify OTP
  Future<void> verifyOtp(String phone, String otp) async {
    await _client.auth.verifyOTP(
      phone: phone,
      token: otp,
      type: OtpType.sms,
    );
    
    // After verification, create user record
    final user = _client.auth.currentUser;
    if (user != null) {
      await _createUserRecord(user.id, phone);
    }
  }
  
  Future<void> _createUserRecord(String userId, String phone) async {
    final existing = await _client
        .from('users')
        .select()
        .eq('id', userId)
        .maybeSingle();
    
    if (existing == null) {
      await _client.from('users').insert({
        'id': userId,
        'phone': phone,
        'role': 'student', // Default role
      });
    }
  }
}
```

**UI Pattern:**
```dart
// Step 1: Phone Input
TextFormField(
  decoration: InputDecoration(
    labelText: 'Phone Number',
    hintText: '9876543210',
    prefixText: '+91 ',
  ),
  keyboardType: TextInputType.phone,
  validator: (value) {
    if (value == null || value.length != 10) {
      return 'Enter valid 10-digit number';
    }
    return null;
  },
)

// Step 2: OTP Input
OtpTextField(
  numberOfFields: 6,
  onSubmit: (String code) async {
    await ref.read(authProvider.notifier).verifyOtp(phone, code);
  },
)
```

### 6. Razorpay Integration (India Payments)

**Setup:**
```dart
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentService {
  late Razorpay _razorpay;
  
  void initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleWallet);
  }
  
  void openCheckout({
    required int amount, // in paise (₹499 = 49900)
    required String description,
  }) {
    var options = {
      'key': 'rzp_test_YOUR_KEY',
      'amount': amount, // ₹499 × 100 = 49900 paise
      'name': 'Kashmir Student Housing',
      'description': description,
      'prefill': {
        'contact': '9876543210',
        'email': 'user@example.com',
      },
    };
    
    _razorpay.open(options);
  }
  
  void _handleSuccess(PaymentSuccessResponse response) {
    // Update database: mark listing as featured
    print('Payment ID: ${response.paymentId}');
  }
  
  void _handleError(PaymentFailureResponse response) {
    print('Error: ${response.message}');
  }
  
  void dispose() {
    _razorpay.clear();
  }
}
```

**IMPORTANT**: Razorpay amounts are in **paise** (₹1 = 100 paise)
- ₹299 listing fee → `amount: 29900`
- ₹799 featured → `amount: 79900`

### 7. Search & Filtering Pattern

**Efficient Multi-Filter Query:**

```dart
@riverpod
class FilteredProperties extends _$FilteredProperties {
  @override
  Future<List<Property>> build({
    int? minPrice,
    int? maxPrice,
    String? roomType,
    List<String>? amenities,
    double? maxDistance,
  }) async {
    final repo = ref.read(propertyRepositoryProvider);
    var properties = await repo.getProperties();
    
    // Client-side filtering for complex conditions
    if (minPrice != null) {
      properties = properties.where((p) => p.price >= minPrice).toList();
    }
    if (maxPrice != null) {
      properties = properties.where((p) => p.price <= maxPrice).toList();
    }
    if (roomType != null) {
      properties = properties.where((p) => p.roomType == roomType).toList();
    }
    if (amenities != null && amenities.isNotEmpty) {
      properties = properties.where((p) {
        return amenities.every((a) => p.amenities.contains(a));
      }).toList();
    }
    if (maxDistance != null) {
      // Assume university location is known
      properties = properties.where((p) {
        return (p.distanceToUni ?? double.infinity) <= maxDistance * 1000;
      }).toList();
    }
    
    // Sort by distance
    properties.sort((a, b) => 
      (a.distanceToUni ?? 99999).compareTo(b.distanceToUni ?? 99999)
    );
    
    return properties;
  }
}
```

**Filter UI:**
```dart
// Filter chips
Wrap(
  spacing: 8,
  children: [
    FilterChip(
      label: Text('₹2k-4k'),
      selected: selectedPriceRange == PriceRange.low,
      onSelected: (selected) {
        setState(() => selectedPriceRange = selected ? PriceRange.low : null);
      },
    ),
    FilterChip(
      label: Text('Shared'),
      selected: selectedRoomType == 'shared',
      onSelected: (selected) {
        setState(() => selectedRoomType = selected ? 'shared' : null);
      },
    ),
  ],
)
```

---

## Performance Optimization

### 1. Image Optimization
```dart
// Use CachedNetworkImage everywhere
CachedNetworkImage(
  imageUrl: property.imageUrl,
  placeholder: (context, url) => Shimmer.fromColors(
    baseColor: Colors.grey[300]!,
    highlightColor: Colors.grey[100]!,
    child: Container(color: Colors.white),
  ),
  errorWidget: (context, url, error) => Icon(Icons.error),
  fit: BoxFit.cover,
)
```

### 2. Lazy Loading
```dart
// For long lists, use ListView.builder (not ListView)
ListView.builder(
  itemCount: properties.length,
  itemBuilder: (context, index) {
    return PropertyCard(property: properties[index]);
  },
)

// For images, use RepaintBoundary
RepaintBoundary(
  child: PropertyCard(property: property),
)
```

### 3. Caching
```dart
// Riverpod auto-caches, but you can control it
@riverpod
Future<Property> propertyDetail(PropertyDetailRef ref, String id) async {
  // Cache for 5 minutes
  final link = ref.keepAlive();
  Timer(Duration(minutes: 5), link.close);
  
  return await ref.read(propertyRepositoryProvider).getProperty(id);
}
```

---

## Security Checklist

**NEVER commit these to version control:**
- [ ] API keys (.env file)
- [ ] Supabase credentials
- [ ] Razorpay keys
- [ ] Keystore files

**ALWAYS use:**
- [ ] Row Level Security (RLS) on Supabase
- [ ] Environment variables (flutter_dotenv)
- [ ] Input validation
- [ ] Rate limiting (via RLS policies)
- [ ] HTTPS only

**Example .gitignore additions:**
```
.env
*.keystore
google-services.json
GoogleService-Info.plist
```

---

## Common Pitfalls & Solutions

### Pitfall 1: Not Enabling RLS
❌ **Wrong**: Skipping RLS because "it's complex"
✅ **Right**: Always enable RLS from day 1

```sql
-- This is NON-NEGOTIABLE
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
```

### Pitfall 2: Large Image Uploads
❌ **Wrong**: Upload 5MB+ images directly
✅ **Right**: Compress to <500KB

```dart
// Always compress
await FlutterImageCompress.compressAndGetFile(
  path,
  output,
  quality: 85,
);
```

### Pitfall 3: Ignoring Location Permissions
❌ **Wrong**: Assume permission is granted
✅ **Right**: Check & request every time

```dart
await Geolocator.checkPermission();
await Geolocator.requestPermission();
```

### Pitfall 4: Blocking UI Thread
❌ **Wrong**: Heavy computation on main thread
✅ **Right**: Use async/await everywhere

```dart
// Wrong
final properties = getPropertiesSync(); // Blocks UI

// Right
final properties = await getProperties(); // Async
```

### Pitfall 5: Not Handling Errors
❌ **Wrong**: Assume API always succeeds
✅ **Right**: Use Riverpod's error handling

```dart
return propertiesAsync.when(
  data: (data) => ListView(...),
  loading: () => LoadingWidget(),
  error: (error, stack) => ErrorWidget(error), // ALWAYS handle
);
```

---

## Testing Strategy

### Unit Tests
```dart
test('Property price filter works', () {
  final properties = [
    Property(price: 3000),
    Property(price: 5000),
    Property(price: 7000),
  ];
  
  final filtered = properties.where((p) => 
    p.price >= 4000 && p.price <= 6000
  ).toList();
  
  expect(filtered.length, 1);
  expect(filtered.first.price, 5000);
});
```

### Widget Tests
```dart
testWidgets('PropertyCard shows price', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: PropertyCard(
        property: Property(price: 5000, title: 'Test'),
      ),
    ),
  );
  
  expect(find.text('₹5000/month'), findsOneWidget);
});
```

---

## Deployment Checklist

### Before Launch
- [ ] Remove all `print()` statements
- [ ] Replace test API keys with production keys
- [ ] Test on 5+ real devices
- [ ] Enable ProGuard (Android)
- [ ] Set `--release` flag for builds
- [ ] Test phone auth with real SMS
- [ ] Test payments in test mode
- [ ] Get 10+ beta testers
- [ ] Set up crash reporting (Firebase Crashlytics)
- [ ] Configure deep links

### Build Commands
```bash
# Android
flutter build appbundle --release

# iOS
flutter build ios --release

# Analyze code
flutter analyze

# Run tests
flutter test
```

---

## Emergency Fixes

### "Supabase RLS blocking everything!"
```sql
-- Temporarily disable for debugging (DEV ONLY!)
ALTER TABLE properties DISABLE ROW LEVEL SECURITY;

-- Re-enable after fixing
ALTER TABLE properties ENABLE ROW LEVEL SECURITY;
```

### "Images not loading!"
- Check Storage bucket is public
- Verify URLs are correct
- Check CORS settings in Supabase

### "Maps not showing!"
- Verify API key in both Android & iOS
- Enable billing in Google Cloud
- Check permissions in manifest

---

## Success Metrics

Track these from day 1:

```dart
// Firebase Analytics
FirebaseAnalytics.instance.logEvent(
  name: 'property_view',
  parameters: {
    'property_id': id,
    'price': price,
    'location': city,
  },
);
```

**Key Metrics:**
- Time to first property view: <2 seconds
- Search to result time: <1 second
- Image load time: <500ms
- Crash-free rate: >99%
- Session duration: >3 minutes

---

## Final Wisdom

1. **Start with Supabase schema** — get this right, everything else follows
2. **Use Riverpod everywhere** — consistent state management
3. **Compress all images** — performance is UX
4. **Enable RLS immediately** — security is not optional
5. **Test with real users early** — build what they need, not what you think they need
6. **Keep it simple** — MVP first, features later

**Remember**: A working simple app > a broken complex app

---

## Quick Reference

```dart
// Essential imports
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cached_network_image/cached_network_image.dart';

// Supabase client
final supabase = Supabase.instance.client;

// Auth state
final user = supabase.auth.currentUser;

// Query with filters
await supabase
    .from('properties')
    .select()
    .eq('approved', true)
    .gte('price', minPrice)
    .lte('price', maxPrice);

// Upload image
await supabase.storage
    .from('property-images')
    .upload('filename.jpg', bytes);

// Get public URL
final url = supabase.storage
    .from('property-images')
    .getPublicUrl('filename.jpg');
```

This skill encapsulates best practices from building 10+ similar apps. Follow it, and you'll avoid 90% of common mistakes. 🚀