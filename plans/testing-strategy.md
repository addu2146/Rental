# Testing Strategy - Kashmir Student Housing Marketplace

## Overview

This document defines the comprehensive testing strategy for the Kashmir Student Housing Marketplace application. The goal is to achieve high code quality, prevent regressions, and ensure a reliable user experience.

---

## Testing Pyramid

```
        /\
       /  \
      / E2E \        <- Few, slow, expensive
     /--------\
    / Integration\   <- Some, medium speed
   /--------------\
  /   Unit Tests   \ <- Many, fast, cheap
 /------------------\
```

### Unit Tests (70%)
- **Purpose**: Test individual functions, methods, and classes in isolation
- **Speed**: Very fast (< 1 second per test)
- **Cost**: Low
- **Coverage Target**: 80%+

### Integration Tests (20%)
- **Purpose**: Test interactions between components
- **Speed**: Medium (1-5 seconds per test)
- **Cost**: Medium
- **Coverage Target**: 60%+

### End-to-End Tests (10%)
- **Purpose**: Test complete user flows
- **Speed**: Slow (5-30 seconds per test)
- **Cost**: High
- **Coverage Target**: 40%+

---

## Test Categories

### 1. Unit Tests

#### Repository Tests
Test all repository methods with mocked dependencies.

**Files to create:**
```
test/unit/repositories/
├── auth_repository_test.dart
├── property_repository_test.dart
├── user_repository_test.dart
├── storage_repository_test.dart
└── chat_repository_test.dart
```

**Example:**
```dart
void main() {
  group('PropertyRepository', () {
    late PropertyRepository repository;
    late MockSupabaseClient mockClient;

    setUp(() {
      mockClient = MockSupabaseClient();
      repository = PropertyRepository(client: mockClient);
    });

    group('searchProperties', () {
      test('returns properties matching filter', () async {
        // Arrange
        final filter = PropertySearchFilter(minPrice: 1000, maxPrice: 5000);
        final mockResponse = [
          {'id': '1', 'title': 'Test', 'price': 3000},
        ];
        when(() => mockClient.rpc('search_properties', params: any()))
            .thenAnswer((_) async => mockResponse);

        // Act
        final result = await repository.searchProperties(filter);

        // Assert
        expect(result, isA<List<PropertyModel>>());
        expect(result.length, 1);
        expect(result.first.price, 3000);
      });

      test('throws exception on network error', () async {
        // Arrange
        when(() => mockClient.rpc('search_properties', params: any()))
            .thenThrow(Exception('Network error'));

        // Act & Assert
        expect(
          () => repository.searchProperties(PropertySearchFilter()),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
```

#### Provider Tests
Test all providers with mocked repositories.

**Files to create:**
```
test/unit/providers/
├── auth_provider_test.dart
├── property_provider_test.dart
├── user_provider_test.dart
├── filter_provider_test.dart
└── wishlist_provider_test.dart
```

**Example:**
```dart
void main() {
  group('AuthProvider', () {
    late ProviderContainer container;
    late MockAuthRepository mockRepository;

    setUp(() {
      mockRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('signInWithPhone updates state to loading', () async {
      // Arrange
      when(() => mockRepository.signInWithPhone(any()))
          .thenAnswer((_) async {});

      // Act
      await container.read(authControllerProvider.notifier).signInWithPhone('1234567890');

      // Assert
      final state = container.read(authControllerProvider);
      expect(state.isLoading, false);
      expect(state.hasError, false);
    });
  });
}
```

#### Model Tests
Test model serialization and deserialization.

**Files to create:**
```
test/unit/models/
├── property_model_test.dart
├── user_model_test.dart
├── inquiry_model_test.dart
└── review_model_test.dart
```

**Example:**
```dart
void main() {
  group('PropertyModel', () {
    test('fromJson creates valid model', () {
      final json = {
        'id': 'prop-1',
        'owner_id': 'owner-1',
        'title': 'Test Property',
        'price': 5000,
        'room_type': 'shared',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final model = PropertyModel.fromJson(json);

      expect(model.id, 'prop-1');
      expect(model.price, 5000);
      expect(model.roomType, RoomType.shared);
    });

    test('toJson serializes correctly', () {
      final model = PropertyModel(
        id: 'prop-1',
        ownerId: 'owner-1',
        title: 'Test',
        description: 'Desc',
        price: 5000,
        address: 'Address',
        district: 'Srinagar',
        lat: 34.1,
        lng: 74.8,
        roomType: RoomType.shared,
        capacity: 1,
        amenities: ['wifi'],
        available: true,
        approved: true,
        views: 0,
        imageUrls: [],
        distances: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final json = model.toJson();

      expect(json['id'], 'prop-1');
      expect(json['price'], 5000);
    });
  });
}
```

#### Service Tests
Test all services with mocked dependencies.

**Files to create:**
```
test/unit/services/
├── image_service_test.dart
├── location_service_test.dart
├── payment_service_test.dart
├── notification_service_test.dart
└── logging_service_test.dart
```

#### Utility Tests
Test all utility functions.

**Files to create:**
```
test/unit/utils/
├── validators_test.dart
├── formatters_test.dart
└── extensions_test.dart
```

---

### 2. Widget Tests

Test all screens and widgets.

**Files to create:**
```
test/widget/
├── screens/
│   ├── login_screen_test.dart
│   ├── home_screen_test.dart
│   ├── property_detail_screen_test.dart
│   ├── add_property_screen_test.dart
│   ├── profile_screen_test.dart
│   └── admin_dashboard_screen_test.dart
├── widgets/
│   ├── property_card_test.dart
│   ├── search_bar_widget_test.dart
│   ├── filter_chip_group_test.dart
│   ├── image_carousel_test.dart
│   └── amenities_grid_test.dart
```

**Example:**
```dart
void main() {
  group('LoginScreen', () {
    testWidgets('displays phone input field', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
    });

    testWidgets('validates phone number', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), '123');
      await tester.tap(find.text('Send OTP'));
      await tester.pump();

      expect(find.text('Invalid phone number'), findsOneWidget);
    });

    testWidgets('submits valid phone number', (tester) async {
      final mockRepository = MockAuthRepository();
      when(() => mockRepository.signInWithPhone(any()))
          .thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepository),
          ],
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), '1234567890');
      await tester.tap(find.text('Send OTP'));
      await tester.pump();

      verify(() => mockRepository.signInWithPhone('1234567890')).called(1);
    });
  });
}
```

---

### 3. Integration Tests

Test complete user flows.

**Files to create:**
```
test/integration/
├── auth_flow_test.dart
├── property_creation_flow_test.dart
├── inquiry_flow_test.dart
├── payment_flow_test.dart
└── search_flow_test.dart
```

**Example:**
```dart
void main() {
  group('Authentication Flow', () {
    testWidgets('complete login flow', (tester) async {
      await tester.pumpWidget(HousingApp());

      // Navigate to login
      expect(find.text('Login'), findsOneWidget);

      // Enter phone number
      await tester.enterText(find.byType(TextField), '1234567890');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Verify OTP screen
      expect(find.text('Enter OTP'), findsOneWidget);

      // Enter OTP
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();

      // Verify home screen
      expect(find.text('Find Housing'), findsOneWidget);
    });
  });

  group('Property Creation Flow', () {
    testWidgets('owner can create property', (tester) async {
      // Login as owner
      await tester.pumpWidget(HousingApp());
      // ... login steps

      // Navigate to add property
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Fill property form
      await tester.enterText(find.byKey(Key('title')), 'Test Property');
      await tester.enterText(find.byKey(Key('description')), 'Test Description');
      await tester.enterText(find.byKey(Key('price')), '5000');
      // ... more fields

      // Submit
      await tester.tap(find.text('Submit for Approval'));
      await tester.pumpAndSettle();

      // Verify success
      expect(find.text('Property submitted for admin approval'), findsOneWidget);
    });
  });
}
```

---

## Test Coverage

### Coverage Targets

| Component | Target | Current |
|-----------|--------|---------|
| Repositories | 80% | 0% |
| Providers | 80% | 0% |
| Models | 90% | 10% |
| Services | 70% | 0% |
| Widgets | 60% | 5% |
| Overall | 70% | 3% |

### Coverage Reporting

**Setup:**
```yaml
# pubspec.yaml
dev_dependencies:
  coverage: ^1.0.0
```

**Generate coverage:**
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

**CI integration:**
```yaml
# .github/workflows/test.yml
- name: Run tests with coverage
  run: flutter test --coverage

- name: Upload coverage to Codecov
  uses: codecov/codecov-action@v3
  with:
    file: coverage/lcov.info
```

---

## Test Data Management

### Test Fixtures

Create reusable test data.

**File: `test/helpers/test_data.dart`**
```dart
class TestData {
  static Map<String, dynamic> propertyJson({
    String id = 'prop-1',
    String ownerId = 'owner-1',
    String title = 'Test Property',
    int price = 5000,
  }) {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': 'Test description',
      'price': price,
      'address': 'Test Address',
      'district': 'Srinagar',
      'lat': 34.1,
      'lng': 74.8,
      'room_type': 'shared',
      'capacity': 1,
      'amenities': ['wifi'],
      'available': true,
      'approved': true,
      'views': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'property_images': [],
      'property_university_distances': [],
    };
  }

  static Map<String, dynamic> userJson({
    String id = 'user-1',
    String phone = '1234567890',
    String role = 'student',
  }) {
    return {
      'id': id,
      'phone': phone,
      'name': 'Test User',
      'email': 'test@example.com',
      'role': role,
      'verified': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
```

### Mock Generation

Use `mocktail` for mocking.

**File: `test/helpers/mock_supabase.dart`**
```dart
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder extends Mock implements PostgrestFilterBuilder<dynamic> {}
```

---

## Test Execution

### Local Development

**Run all tests:**
```bash
flutter test
```

**Run specific test file:**
```bash
flutter test test/unit/repositories/property_repository_test.dart
```

**Run tests with coverage:**
```bash
flutter test --coverage
```

**Run tests in watch mode:**
```bash
flutter test --watch
```

### CI/CD Pipeline

**GitHub Actions workflow:**
```yaml
name: Tests
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
      - run: flutter pub get
      - run: flutter test --coverage
      - uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info
```

---

## Test Naming Conventions

### File Names
- Unit tests: `*_test.dart`
- Widget tests: `*_test.dart`
- Integration tests: `*_test.dart`

### Test Group Names
- Use `group()` to organize related tests
- Name groups after the component being tested
- Example: `group('PropertyRepository', () { ... })`

### Test Names
- Use descriptive names that explain what is being tested
- Follow pattern: `test('should [expected behavior] when [condition]', () { ... })`
- Example: `test('should return properties when filter matches', () { ... })`

---

## Test Maintenance

### Regular Tasks
1. **Weekly**: Review test coverage reports
2. **Bi-weekly**: Update test data fixtures
3. **Monthly**: Refactor slow tests
4. **Quarterly**: Review and update test strategy

### Test Debt
Track and address test debt:
- Missing tests for new features
- Flaky tests
- Slow tests
- Outdated tests

---

## Tools & Libraries

### Required Dependencies
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.0
  coverage: ^1.0.0
  integration_test:
    sdk: flutter
```

### Optional Tools
- `flutter_launcher_icons`: For app icon testing
- `flutter_native_splash`: For splash screen testing
- `golden_toolkit`: For golden file testing

---

## Best Practices

### DO
- ✅ Write tests before or alongside code (TDD)
- ✅ Keep tests simple and focused
- ✅ Use descriptive test names
- ✅ Mock external dependencies
- ✅ Test edge cases and error conditions
- ✅ Keep tests independent
- ✅ Use test fixtures for reusable data

### DON'T
- ❌ Test implementation details
- ❌ Write brittle tests
- ❌ Skip tests for "simple" code
- ❌ Ignore flaky tests
- ❌ Test third-party libraries
- ❌ Duplicate test logic

---

## Success Metrics

### Code Quality
- Test coverage > 70%
- All critical paths tested
- No untested public APIs

### Reliability
- Test pass rate > 99%
- Flaky test rate < 1%
- Test execution time < 5 minutes

### Maintainability
- Test code quality matches production code
- Tests are easy to understand and modify
- Test data is well-managed

---

## Conclusion

This testing strategy ensures:
1. **High Code Quality**: Comprehensive unit and widget tests
2. **Reliability**: Integration tests for critical flows
3. **Maintainability**: Clear conventions and best practices
4. **Confidence**: High coverage and regular execution

Following this strategy will prevent regressions, improve code quality, and enable confident refactoring and feature development.

## Overview

This document defines the comprehensive testing strategy for the Kashmir Student Housing Marketplace application. The goal is to achieve high code quality, prevent regressions, and ensure a reliable user experience.

---

## Testing Pyramid

```
        /\
       /  \
      / E2E \        <- Few, slow, expensive
     /--------\
    / Integration\   <- Some, medium speed
   /--------------\
  /   Unit Tests   \ <- Many, fast, cheap
 /------------------\
```

### Unit Tests (70%)
- **Purpose**: Test individual functions, methods, and classes in isolation
- **Speed**: Very fast (< 1 second per test)
- **Cost**: Low
- **Coverage Target**: 80%+

### Integration Tests (20%)
- **Purpose**: Test interactions between components
- **Speed**: Medium (1-5 seconds per test)
- **Cost**: Medium
- **Coverage Target**: 60%+

### End-to-End Tests (10%)
- **Purpose**: Test complete user flows
- **Speed**: Slow (5-30 seconds per test)
- **Cost**: High
- **Coverage Target**: 40%+

---

## Test Categories

### 1. Unit Tests

#### Repository Tests
Test all repository methods with mocked dependencies.

**Files to create:**
```
test/unit/repositories/
├── auth_repository_test.dart
├── property_repository_test.dart
├── user_repository_test.dart
├── storage_repository_test.dart
└── chat_repository_test.dart
```

**Example:**
```dart
void main() {
  group('PropertyRepository', () {
    late PropertyRepository repository;
    late MockSupabaseClient mockClient;

    setUp(() {
      mockClient = MockSupabaseClient();
      repository = PropertyRepository(client: mockClient);
    });

    group('searchProperties', () {
      test('returns properties matching filter', () async {
        // Arrange
        final filter = PropertySearchFilter(minPrice: 1000, maxPrice: 5000);
        final mockResponse = [
          {'id': '1', 'title': 'Test', 'price': 3000},
        ];
        when(() => mockClient.rpc('search_properties', params: any()))
            .thenAnswer((_) async => mockResponse);

        // Act
        final result = await repository.searchProperties(filter);

        // Assert
        expect(result, isA<List<PropertyModel>>());
        expect(result.length, 1);
        expect(result.first.price, 3000);
      });

      test('throws exception on network error', () async {
        // Arrange
        when(() => mockClient.rpc('search_properties', params: any()))
            .thenThrow(Exception('Network error'));

        // Act & Assert
        expect(
          () => repository.searchProperties(PropertySearchFilter()),
          throwsA(isA<Exception>()),
        );
      });
    });
  });
}
```

#### Provider Tests
Test all providers with mocked repositories.

**Files to create:**
```
test/unit/providers/
├── auth_provider_test.dart
├── property_provider_test.dart
├── user_provider_test.dart
├── filter_provider_test.dart
└── wishlist_provider_test.dart
```

**Example:**
```dart
void main() {
  group('AuthProvider', () {
    late ProviderContainer container;
    late MockAuthRepository mockRepository;

    setUp(() {
      mockRepository = MockAuthRepository();
      container = ProviderContainer(
        overrides: [
          authRepositoryProvider.overrideWithValue(mockRepository),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('signInWithPhone updates state to loading', () async {
      // Arrange
      when(() => mockRepository.signInWithPhone(any()))
          .thenAnswer((_) async {});

      // Act
      await container.read(authControllerProvider.notifier).signInWithPhone('1234567890');

      // Assert
      final state = container.read(authControllerProvider);
      expect(state.isLoading, false);
      expect(state.hasError, false);
    });
  });
}
```

#### Model Tests
Test model serialization and deserialization.

**Files to create:**
```
test/unit/models/
├── property_model_test.dart
├── user_model_test.dart
├── inquiry_model_test.dart
└── review_model_test.dart
```

**Example:**
```dart
void main() {
  group('PropertyModel', () {
    test('fromJson creates valid model', () {
      final json = {
        'id': 'prop-1',
        'owner_id': 'owner-1',
        'title': 'Test Property',
        'price': 5000,
        'room_type': 'shared',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final model = PropertyModel.fromJson(json);

      expect(model.id, 'prop-1');
      expect(model.price, 5000);
      expect(model.roomType, RoomType.shared);
    });

    test('toJson serializes correctly', () {
      final model = PropertyModel(
        id: 'prop-1',
        ownerId: 'owner-1',
        title: 'Test',
        description: 'Desc',
        price: 5000,
        address: 'Address',
        district: 'Srinagar',
        lat: 34.1,
        lng: 74.8,
        roomType: RoomType.shared,
        capacity: 1,
        amenities: ['wifi'],
        available: true,
        approved: true,
        views: 0,
        imageUrls: [],
        distances: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final json = model.toJson();

      expect(json['id'], 'prop-1');
      expect(json['price'], 5000);
    });
  });
}
```

#### Service Tests
Test all services with mocked dependencies.

**Files to create:**
```
test/unit/services/
├── image_service_test.dart
├── location_service_test.dart
├── payment_service_test.dart
├── notification_service_test.dart
└── logging_service_test.dart
```

#### Utility Tests
Test all utility functions.

**Files to create:**
```
test/unit/utils/
├── validators_test.dart
├── formatters_test.dart
└── extensions_test.dart
```

---

### 2. Widget Tests

Test all screens and widgets.

**Files to create:**
```
test/widget/
├── screens/
│   ├── login_screen_test.dart
│   ├── home_screen_test.dart
│   ├── property_detail_screen_test.dart
│   ├── add_property_screen_test.dart
│   ├── profile_screen_test.dart
│   └── admin_dashboard_screen_test.dart
├── widgets/
│   ├── property_card_test.dart
│   ├── search_bar_widget_test.dart
│   ├── filter_chip_group_test.dart
│   ├── image_carousel_test.dart
│   └── amenities_grid_test.dart
```

**Example:**
```dart
void main() {
  group('LoginScreen', () {
    testWidgets('displays phone input field', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
    });

    testWidgets('validates phone number', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), '123');
      await tester.tap(find.text('Send OTP'));
      await tester.pump();

      expect(find.text('Invalid phone number'), findsOneWidget);
    });

    testWidgets('submits valid phone number', (tester) async {
      final mockRepository = MockAuthRepository();
      when(() => mockRepository.signInWithPhone(any()))
          .thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authRepositoryProvider.overrideWithValue(mockRepository),
          ],
          child: MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.enterText(find.byType(TextField), '1234567890');
      await tester.tap(find.text('Send OTP'));
      await tester.pump();

      verify(() => mockRepository.signInWithPhone('1234567890')).called(1);
    });
  });
}
```

---

### 3. Integration Tests

Test complete user flows.

**Files to create:**
```
test/integration/
├── auth_flow_test.dart
├── property_creation_flow_test.dart
├── inquiry_flow_test.dart
├── payment_flow_test.dart
└── search_flow_test.dart
```

**Example:**
```dart
void main() {
  group('Authentication Flow', () {
    testWidgets('complete login flow', (tester) async {
      await tester.pumpWidget(HousingApp());

      // Navigate to login
      expect(find.text('Login'), findsOneWidget);

      // Enter phone number
      await tester.enterText(find.byType(TextField), '1234567890');
      await tester.tap(find.text('Send OTP'));
      await tester.pumpAndSettle();

      // Verify OTP screen
      expect(find.text('Enter OTP'), findsOneWidget);

      // Enter OTP
      await tester.enterText(find.byType(TextField), '123456');
      await tester.tap(find.text('Verify'));
      await tester.pumpAndSettle();

      // Verify home screen
      expect(find.text('Find Housing'), findsOneWidget);
    });
  });

  group('Property Creation Flow', () {
    testWidgets('owner can create property', (tester) async {
      // Login as owner
      await tester.pumpWidget(HousingApp());
      // ... login steps

      // Navigate to add property
      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();

      // Fill property form
      await tester.enterText(find.byKey(Key('title')), 'Test Property');
      await tester.enterText(find.byKey(Key('description')), 'Test Description');
      await tester.enterText(find.byKey(Key('price')), '5000');
      // ... more fields

      // Submit
      await tester.tap(find.text('Submit for Approval'));
      await tester.pumpAndSettle();

      // Verify success
      expect(find.text('Property submitted for admin approval'), findsOneWidget);
    });
  });
}
```

---

## Test Coverage

### Coverage Targets

| Component | Target | Current |
|-----------|--------|---------|
| Repositories | 80% | 0% |
| Providers | 80% | 0% |
| Models | 90% | 10% |
| Services | 70% | 0% |
| Widgets | 60% | 5% |
| Overall | 70% | 3% |

### Coverage Reporting

**Setup:**
```yaml
# pubspec.yaml
dev_dependencies:
  coverage: ^1.0.0
```

**Generate coverage:**
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

**CI integration:**
```yaml
# .github/workflows/test.yml
- name: Run tests with coverage
  run: flutter test --coverage

- name: Upload coverage to Codecov
  uses: codecov/codecov-action@v3
  with:
    file: coverage/lcov.info
```

---

## Test Data Management

### Test Fixtures

Create reusable test data.

**File: `test/helpers/test_data.dart`**
```dart
class TestData {
  static Map<String, dynamic> propertyJson({
    String id = 'prop-1',
    String ownerId = 'owner-1',
    String title = 'Test Property',
    int price = 5000,
  }) {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'description': 'Test description',
      'price': price,
      'address': 'Test Address',
      'district': 'Srinagar',
      'lat': 34.1,
      'lng': 74.8,
      'room_type': 'shared',
      'capacity': 1,
      'amenities': ['wifi'],
      'available': true,
      'approved': true,
      'views': 0,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'property_images': [],
      'property_university_distances': [],
    };
  }

  static Map<String, dynamic> userJson({
    String id = 'user-1',
    String phone = '1234567890',
    String role = 'student',
  }) {
    return {
      'id': id,
      'phone': phone,
      'name': 'Test User',
      'email': 'test@example.com',
      'role': role,
      'verified': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
```

### Mock Generation

Use `mocktail` for mocking.

**File: `test/helpers/mock_supabase.dart`**
```dart
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockSupabaseClient extends Mock implements SupabaseClient {}

class MockGoTrueClient extends Mock implements GoTrueClient {}

class MockSupabaseQueryBuilder extends Mock implements SupabaseQueryBuilder {}

class MockPostgrestFilterBuilder extends Mock implements PostgrestFilterBuilder<dynamic> {}
```

---

## Test Execution

### Local Development

**Run all tests:**
```bash
flutter test
```

**Run specific test file:**
```bash
flutter test test/unit/repositories/property_repository_test.dart
```

**Run tests with coverage:**
```bash
flutter test --coverage
```

**Run tests in watch mode:**
```bash
flutter test --watch
```

### CI/CD Pipeline

**GitHub Actions workflow:**
```yaml
name: Tests
on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
      - run: flutter pub get
      - run: flutter test --coverage
      - uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info
```

---

## Test Naming Conventions

### File Names
- Unit tests: `*_test.dart`
- Widget tests: `*_test.dart`
- Integration tests: `*_test.dart`

### Test Group Names
- Use `group()` to organize related tests
- Name groups after the component being tested
- Example: `group('PropertyRepository', () { ... })`

### Test Names
- Use descriptive names that explain what is being tested
- Follow pattern: `test('should [expected behavior] when [condition]', () { ... })`
- Example: `test('should return properties when filter matches', () { ... })`

---

## Test Maintenance

### Regular Tasks
1. **Weekly**: Review test coverage reports
2. **Bi-weekly**: Update test data fixtures
3. **Monthly**: Refactor slow tests
4. **Quarterly**: Review and update test strategy

### Test Debt
Track and address test debt:
- Missing tests for new features
- Flaky tests
- Slow tests
- Outdated tests

---

## Tools & Libraries

### Required Dependencies
```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  mocktail: ^1.0.0
  coverage: ^1.0.0
  integration_test:
    sdk: flutter
```

### Optional Tools
- `flutter_launcher_icons`: For app icon testing
- `flutter_native_splash`: For splash screen testing
- `golden_toolkit`: For golden file testing

---

## Best Practices

### DO
- ✅ Write tests before or alongside code (TDD)
- ✅ Keep tests simple and focused
- ✅ Use descriptive test names
- ✅ Mock external dependencies
- ✅ Test edge cases and error conditions
- ✅ Keep tests independent
- ✅ Use test fixtures for reusable data

### DON'T
- ❌ Test implementation details
- ❌ Write brittle tests
- ❌ Skip tests for "simple" code
- ❌ Ignore flaky tests
- ❌ Test third-party libraries
- ❌ Duplicate test logic

---

## Success Metrics

### Code Quality
- Test coverage > 70%
- All critical paths tested
- No untested public APIs

### Reliability
- Test pass rate > 99%
- Flaky test rate < 1%
- Test execution time < 5 minutes

### Maintainability
- Test code quality matches production code
- Tests are easy to understand and modify
- Test data is well-managed

---

## Conclusion

This testing strategy ensures:
1. **High Code Quality**: Comprehensive unit and widget tests
2. **Reliability**: Integration tests for critical flows
3. **Maintainability**: Clear conventions and best practices
4. **Confidence**: High coverage and regular execution

Following this strategy will prevent regressions, improve code quality, and enable confident refactoring and feature development.

