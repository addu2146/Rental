# Deployment & CI/CD Strategy - Kashmir Student Housing Marketplace

## Overview

This document outlines the deployment and CI/CD strategy for the Kashmir Student Housing Marketplace. The goal is to automate testing, building, and deployment to ensure reliable, consistent releases.

---

## Current State

### What's Missing
- ❌ No CI/CD pipeline
- ❌ No automated testing
- ❌ No staging environment
- ❌ No production deployment process
- ❌ No monitoring or alerting
- ❌ No backup strategy

### What's Needed
- ✅ Automated testing on every commit
- ✅ Automated builds for Android and iOS
- ✅ Staging environment for testing
- ✅ Production deployment automation
- ✅ Monitoring and alerting
- ✅ Backup and disaster recovery

---

## CI/CD Pipeline Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Development Workflow                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Developer ──► Feature Branch ──► Pull Request ──► Merge    │
│       │              │                │              │      │
│       │              ▼                ▼              ▼      │
│       │         Run Tests      Run Tests      Deploy to     │
│       │         Lint Code      Build App      Staging       │
│       │         Check Format   Security Scan               │
│       │                                      │              │
│       │                                      ▼              │
│       │                                 Manual QA           │
│       │                                      │              │
│       │                                      ▼              │
│       │                                 Deploy to           │
│       │                                 Production          │
│       │                                      │              │
│       │                                      ▼              │
│       └──────────────────────────────── Monitor             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## GitHub Actions Workflows

### 1. CI Workflow (Continuous Integration)

**File: `.github/workflows/ci.yml`**

```yaml
name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    name: Test
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Verify formatting
        run: dart format --output=none --set-exit-if-changed .
      
      - name: Analyze project source
        run: flutter analyze --no-fatal-infos
      
      - name: Run tests
        run: flutter test --coverage
      
      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info
          fail_ci_if_error: false
  
  build-android:
    name: Build Android
    runs-on: ubuntu-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Java
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '11'
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Upload APK artifact
        uses: actions/upload-artifact@v3
        with:
          name: app-release.apk
          path: build/app/outputs/flutter-apk/app-release.apk
  
  build-ios:
    name: Build iOS
    runs-on: macos-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build iOS
        run: flutter build ios --release --no-codesign
      
      - name: Upload iOS artifact
        uses: actions/upload-artifact@v3
        with:
          name: app-release-ios
          path: build/ios/iphoneos/Runner.app
  
  security-scan:
    name: Security Scan
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
          format: 'table'
          exit-code: '1'
          ignore-unfixed: true
          severity: 'CRITICAL,HIGH'
```

### 2. CD Workflow (Continuous Deployment)

**File: `.github/workflows/cd.yml`**

```yaml
name: CD

on:
  push:
    branches: [main]
    tags:
      - 'v*'

jobs:
  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK (Staging)
        run: flutter build apk --release --flavor staging
      
      - name: Deploy to Firebase App Distribution (Staging)
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_STAGING_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_CREDENTIALS_FILE_CONTENT }}
          groups: testers
          file: build/app/outputs/flutter-apk/app-staging-release.apk
  
  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    if: startsWith(github.ref, 'refs/tags/v')
    needs: deploy-staging
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK (Production)
        run: flutter build apk --release
      
      - name: Build App Bundle (Production)
        run: flutter build appbundle --release
      
      - name: Deploy to Google Play Store
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON }}
          packageName: com.example.kashmir_student_housing
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: production
          status: completed
      
      - name: Deploy to Firebase App Distribution (Production)
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_PRODUCTION_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_CREDENTIALS_FILE_CONTENT }}
          groups: production-testers
          file: build/app/outputs/flutter-apk/app-release.apk
```

### 3. Supabase Deployment Workflow

**File: `.github/workflows/supabase.yml`**

```yaml
name: Supabase

on:
  push:
    branches: [main]
    paths:
      - 'supabase/**'

jobs:
  deploy:
    name: Deploy Supabase
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Supabase CLI
        uses: supabase/setup-cli@v1
        with:
          version: latest
      
      - name: Login to Supabase
        run: supabase login --token ${{ secrets.SUPABASE_ACCESS_TOKEN }}
      
      - name: Link project
        run: supabase link --project-ref ${{ secrets.SUPABASE_PROJECT_REF }}
      
      - name: Run migrations
        run: supabase db push
      
      - name: Deploy edge functions
        run: supabase functions deploy
```

---

## Environment Configuration

### Environment Variables

**File: `.env.example`**

```bash
# Supabase
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Google Maps
GOOGLE_MAPS_API_KEY=your-google-maps-api-key

# Razorpay
RAZORPAY_KEY_ID=rzp_test_xxx
RAZORPAY_KEY_SECRET=your-razorpay-key-secret

# Firebase
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_MESSAGING_SENDER_ID=your-sender-id
FIREBASE_APP_ID=your-app-id

# App
APP_ENV=development
APP_VERSION=1.0.0
```

### Environment-Specific Configuration

**File: `lib/core/config/app_config.dart`**

```dart
enum Environment { development, staging, production }

class AppConfig {
  final Environment environment;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleMapsApiKey;
  final String razorpayKeyId;
  
  const AppConfig({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleMapsApiKey,
    required this.razorpayKeyId,
  });
  
  static AppConfig get development => AppConfig(
    environment: Environment.development,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
  
  static AppConfig get staging => AppConfig(
    environment: Environment.staging,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
  
  static AppConfig get production => AppConfig(
    environment: Environment.production,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
}
```

---

## Deployment Environments

### 1. Development Environment

**Purpose**: Local development and testing

**Setup**:
```bash
# Clone repository
git clone https://github.com/your-org/kashmir-student-housing.git
cd kashmir-student-housing

# Copy environment file
cp .env.example .env

# Fill in development credentials
# Edit .env with your development Supabase project

# Install dependencies
flutter pub get

# Run code generation
dart run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

**Configuration**:
- Use Supabase development project
- Use Razorpay test mode
- Use Google Maps API free tier
- Enable debug logging

### 2. Staging Environment

**Purpose**: Testing before production release

**Setup**:
- Separate Supabase project for staging
- Separate Firebase project for staging
- Razorpay test mode
- Google Maps API with staging restrictions

**Deployment**:
- Automatically deployed on merge to `main`
- Deployed to Firebase App Distribution
- Available to internal testers

**Configuration**:
```yaml
# supabase/config.toml
[api]
enabled = true
port = 54321
schemas = ["public", "graphql_public"]

[db]
port = 54322
major_version = 15

[studio]
enabled = true
port = 54323

[inbucket]
enabled = true
port = 54324
```

### 3. Production Environment

**Purpose**: Live application for end users

**Setup**:
- Production Supabase project
- Production Firebase project
- Razorpay live mode
- Google Maps API with production restrictions

**Deployment**:
- Deployed on version tags (e.g., `v1.0.0`)
- Deployed to Google Play Store
- Deployed to Firebase App Distribution for beta testing

**Configuration**:
- Disable debug logging
- Enable crash reporting
- Enable analytics
- Enable performance monitoring

---

## Monitoring & Alerting

### 1. Application Monitoring

**Firebase Crashlytics**
```dart
// lib/services/crashlytics_service.dart
class CrashlyticsService {
  static Future<void> initialize() async {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  
  static Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    await FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: fatal,
    );
  }
}
```

**Firebase Analytics**
```dart
// lib/services/analytics_service.dart
class AnalyticsService {
  static Future<void> logEvent(
    String name, {
    Map<String, dynamic>? parameters,
  }) async {
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }
  
  static Future<void> setUserId(String userId) async {
    await FirebaseAnalytics.instance.setUserId(userId: userId);
  }
  
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await FirebaseAnalytics.instance.setUserProperty(
      name: name,
      value: value,
    );
  }
}
```

### 2. Performance Monitoring

**Firebase Performance**
```dart
// lib/services/performance_service.dart
class PerformanceService {
  static Future<Trace> startTrace(String name) async {
    final trace = FirebasePerformance.instance.newTrace(name);
    await trace.start();
    return trace;
  }
  
  static Future<void> stopTrace(Trace trace) async {
    await trace.stop();
  }
  
  static Future<T> trace<T>(
    String name,
    Future<T> Function() operation,
  ) async {
    final trace = await startTrace(name);
    try {
      final result = await operation();
      await stopTrace(trace);
      return result;
    } catch (e) {
      await stopTrace(trace);
      rethrow;
    }
  }
}
```

### 3. Alerting

**Alert Rules**:
1. **Error Rate**: Alert if error rate > 5% in 5 minutes
2. **Crash Rate**: Alert if crash rate > 1% in 1 hour
3. **API Latency**: Alert if p95 latency > 2 seconds
4. **Database Connections**: Alert if connections > 80% of limit
5. **Storage Usage**: Alert if storage > 80% of limit

**Notification Channels**:
- Email for critical alerts
- Slack for warnings
- PagerDuty for production incidents

---

## Backup Strategy

### 1. Database Backups

**Supabase Automatic Backups**:
- Daily automated backups
- Point-in-time recovery (7 days)
- Manual backup before major deployments

**Manual Backup**:
```bash
# Create backup
supabase db dump -f backup_$(date +%Y%m%d_%H%M%S).sql

# Restore backup
supabase db restore -f backup_20260327_120000.sql
```

### 2. Storage Backups

**Supabase Storage**:
- Automatic replication across regions
- Versioning enabled for critical buckets
- Manual export before major changes

### 3. Code Backups

**GitHub**:
- All code in GitHub repository
- Branch protection rules
- Required reviews for main branch
- Automatic backups of repository

---

## Disaster Recovery

### Recovery Time Objectives (RTO)

| Component | RTO | RPO |
|-----------|-----|-----|
| Database | 1 hour | 5 minutes |
| Storage | 2 hours | 1 hour |
| Application | 30 minutes | 0 |
| Edge Functions | 1 hour | 0 |

### Recovery Procedures

#### Database Recovery
```bash
# 1. Identify issue
supabase db status

# 2. Restore from backup
supabase db restore -f backup_latest.sql

# 3. Verify data integrity
supabase db diff

# 4. Resume operations
supabase db start
```

#### Application Recovery
```bash
# 1. Rollback to previous version
git checkout v1.0.0
flutter build apk --release

# 2. Deploy to Firebase App Distribution
firebase appdistribution:distribute \
  --app $FIREBASE_APP_ID \
  --groups testers \
  --file build/app/outputs/flutter-apk/app-release.apk

# 3. Notify users
# Send push notification about update
```

---

## Security Considerations

### 1. Secrets Management

**GitHub Secrets**:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `SUPABASE_ACCESS_TOKEN`
- `SUPABASE_PROJECT_REF`
- `GOOGLE_MAPS_API_KEY`
- `RAZORPAY_KEY_ID`
- `RAZORPAY_KEY_SECRET`
- `FIREBASE_CREDENTIALS_FILE_CONTENT`
- `FIREBASE_STAGING_APP_ID`
- `FIREBASE_PRODUCTION_APP_ID`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

**Best Practices**:
- Never commit secrets to repository
- Use environment variables for all secrets
- Rotate secrets regularly
- Use least privilege principle

### 2. Code Security

**Security Scanning**:
- Trivy for vulnerability scanning
- Dependabot for dependency updates
- CodeQL for code analysis

**Security Headers**:
```yaml
# supabase/config.toml
[api]
extra_search_path = "public"
max_rows = 1000

[db]
major_version = 15

[auth]
site_url = "https://your-app.com"
additional_redirect_urls = ["https://your-app.com/**"]
jwt_expiry = 3600
enable_signup = true
```

### 3. Row Level Security

**Already Implemented**:
- All tables have RLS policies
- Users can only access their own data
- Admins have elevated access
- Public data is readable by all

---

## Performance Optimization

### 1. Build Optimization

**Flutter Build Optimization**:
```bash
# Build with optimization flags
flutter build apk --release \
  --shrink \
  --split-debug-info=build/debug-info \
  --obfuscate

# Build app bundle for Play Store
flutter build appbundle --release \
  --shrink \
  --split-debug-info=build/debug-info \
  --obfuscate
```

### 2. Asset Optimization

**Image Optimization**:
- Use WebP format for images
- Compress images before upload
- Use appropriate image sizes
- Implement lazy loading

**Code Optimization**:
- Tree shaking enabled
- Code splitting
- Dead code elimination
- Minification

### 3. Network Optimization

**API Optimization**:
- Enable gzip compression
- Use CDN for static assets
- Implement caching headers
- Use HTTP/2

---

## Cost Estimation

### Monthly Costs (Estimated)

| Service | Free Tier | Paid Tier | Estimated Cost |
|---------|-----------|-----------|----------------|
| Supabase | 500MB database, 1GB storage | $25/month (Pro) | $25 |
| Firebase | 10GB storage, 10GB transfer | $25/month (Blaze) | $25 |
| Google Maps | $200 credit/month | $2-7 per 1000 requests | $50 |
| Razorpay | 2% transaction fee | 2% transaction fee | Variable |
| GitHub Actions | 2000 minutes/month | $4/user/month | $0 |
| **Total** | | | **$100 + variable** |

### Cost Optimization Tips
1. Use Supabase free tier for development
2. Optimize database queries to reduce costs
3. Use CDN for static assets
4. Implement caching to reduce API calls
5. Monitor usage and set alerts

---

## Implementation Checklist

### Phase 1: Setup (Week 1)
- [ ] Create GitHub Actions workflows
- [ ] Set up environment variables
- [ ] Configure Supabase projects (dev, staging, prod)
- [ ] Set up Firebase projects (dev, staging, prod)
- [ ] Configure Razorpay accounts (test, live)

### Phase 2: CI/CD (Week 2)
- [ ] Test CI workflow
- [ ] Test CD workflow
- [ ] Set up staging deployment
- [ ] Set up production deployment
- [ ] Test rollback procedures

### Phase 3: Monitoring (Week 3)
- [ ] Set up Firebase Crashlytics
- [ ] Set up Firebase Analytics
- [ ] Set up Firebase Performance
- [ ] Configure alerting rules
- [ ] Test monitoring and alerting

### Phase 4: Documentation (Week 4)
- [ ] Document deployment procedures
- [ ] Document disaster recovery procedures
- [ ] Document monitoring procedures
- [ ] Create runbooks for common issues
- [ ] Train team on procedures

---

## Success Metrics

### Deployment Metrics
- Deployment frequency: > 1 per week
- Deployment success rate: > 95%
- Rollback frequency: < 5%
- Time to deploy: < 30 minutes

### Reliability Metrics
- Uptime: > 99.9%
- Error rate: < 1%
- Crash rate: < 0.5%
- API latency p95: < 500ms

### Security Metrics
- Vulnerability scan pass rate: 100%
- Secrets exposure: 0
- Security incident response time: < 1 hour

---

## Conclusion

This deployment and CI/CD strategy ensures:
1. **Automation**: Automated testing, building, and deployment
2. **Reliability**: Consistent, repeatable deployments
3. **Security**: Secure secrets management and vulnerability scanning
4. **Monitoring**: Comprehensive monitoring and alerting
5. **Recovery**: Clear disaster recovery procedures

Following this strategy will enable the team to deliver high-quality releases quickly and reliably.

## Overview

This document outlines the deployment and CI/CD strategy for the Kashmir Student Housing Marketplace. The goal is to automate testing, building, and deployment to ensure reliable, consistent releases.

---

## Current State

### What's Missing
- ❌ No CI/CD pipeline
- ❌ No automated testing
- ❌ No staging environment
- ❌ No production deployment process
- ❌ No monitoring or alerting
- ❌ No backup strategy

### What's Needed
- ✅ Automated testing on every commit
- ✅ Automated builds for Android and iOS
- ✅ Staging environment for testing
- ✅ Production deployment automation
- ✅ Monitoring and alerting
- ✅ Backup and disaster recovery

---

## CI/CD Pipeline Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    Development Workflow                      │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  Developer ──► Feature Branch ──► Pull Request ──► Merge    │
│       │              │                │              │      │
│       │              ▼                ▼              ▼      │
│       │         Run Tests      Run Tests      Deploy to     │
│       │         Lint Code      Build App      Staging       │
│       │         Check Format   Security Scan               │
│       │                                      │              │
│       │                                      ▼              │
│       │                                 Manual QA           │
│       │                                      │              │
│       │                                      ▼              │
│       │                                 Deploy to           │
│       │                                 Production          │
│       │                                      │              │
│       │                                      ▼              │
│       └──────────────────────────────── Monitor             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## GitHub Actions Workflows

### 1. CI Workflow (Continuous Integration)

**File: `.github/workflows/ci.yml`**

```yaml
name: CI

on:
  push:
    branches: [main, develop]
  pull_request:
    branches: [main, develop]

jobs:
  test:
    name: Test
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Verify formatting
        run: dart format --output=none --set-exit-if-changed .
      
      - name: Analyze project source
        run: flutter analyze --no-fatal-infos
      
      - name: Run tests
        run: flutter test --coverage
      
      - name: Upload coverage to Codecov
        uses: codecov/codecov-action@v3
        with:
          file: coverage/lcov.info
          fail_ci_if_error: false
  
  build-android:
    name: Build Android
    runs-on: ubuntu-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Java
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '11'
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK
        run: flutter build apk --release
      
      - name: Upload APK artifact
        uses: actions/upload-artifact@v3
        with:
          name: app-release.apk
          path: build/app/outputs/flutter-apk/app-release.apk
  
  build-ios:
    name: Build iOS
    runs-on: macos-latest
    needs: test
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Cache pub dependencies
        uses: actions/cache@v3
        with:
          path: |
            .dart_tool
            .packages
          key: ${{ runner.os }}-pub-${{ hashFiles('**/pubspec.lock') }}
          restore-keys: |
            ${{ runner.os }}-pub-
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build iOS
        run: flutter build ios --release --no-codesign
      
      - name: Upload iOS artifact
        uses: actions/upload-artifact@v3
        with:
          name: app-release-ios
          path: build/ios/iphoneos/Runner.app
  
  security-scan:
    name: Security Scan
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
          format: 'table'
          exit-code: '1'
          ignore-unfixed: true
          severity: 'CRITICAL,HIGH'
```

### 2. CD Workflow (Continuous Deployment)

**File: `.github/workflows/cd.yml`**

```yaml
name: CD

on:
  push:
    branches: [main]
    tags:
      - 'v*'

jobs:
  deploy-staging:
    name: Deploy to Staging
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK (Staging)
        run: flutter build apk --release --flavor staging
      
      - name: Deploy to Firebase App Distribution (Staging)
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_STAGING_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_CREDENTIALS_FILE_CONTENT }}
          groups: testers
          file: build/app/outputs/flutter-apk/app-staging-release.apk
  
  deploy-production:
    name: Deploy to Production
    runs-on: ubuntu-latest
    if: startsWith(github.ref, 'refs/tags/v')
    needs: deploy-staging
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10.0'
          channel: 'stable'
      
      - name: Install dependencies
        run: flutter pub get
      
      - name: Build APK (Production)
        run: flutter build apk --release
      
      - name: Build App Bundle (Production)
        run: flutter build appbundle --release
      
      - name: Deploy to Google Play Store
        uses: r0adkll/upload-google-play@v1
        with:
          serviceAccountJsonPlainText: ${{ secrets.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON }}
          packageName: com.example.kashmir_student_housing
          releaseFiles: build/app/outputs/bundle/release/app-release.aab
          track: production
          status: completed
      
      - name: Deploy to Firebase App Distribution (Production)
        uses: wzieba/Firebase-Distribution-Github-Action@v1
        with:
          appId: ${{ secrets.FIREBASE_PRODUCTION_APP_ID }}
          serviceCredentialsFileContent: ${{ secrets.FIREBASE_CREDENTIALS_FILE_CONTENT }}
          groups: production-testers
          file: build/app/outputs/flutter-apk/app-release.apk
```

### 3. Supabase Deployment Workflow

**File: `.github/workflows/supabase.yml`**

```yaml
name: Supabase

on:
  push:
    branches: [main]
    paths:
      - 'supabase/**'

jobs:
  deploy:
    name: Deploy Supabase
    runs-on: ubuntu-latest
    
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
      
      - name: Setup Supabase CLI
        uses: supabase/setup-cli@v1
        with:
          version: latest
      
      - name: Login to Supabase
        run: supabase login --token ${{ secrets.SUPABASE_ACCESS_TOKEN }}
      
      - name: Link project
        run: supabase link --project-ref ${{ secrets.SUPABASE_PROJECT_REF }}
      
      - name: Run migrations
        run: supabase db push
      
      - name: Deploy edge functions
        run: supabase functions deploy
```

---

## Environment Configuration

### Environment Variables

**File: `.env.example`**

```bash
# Supabase
SUPABASE_URL=https://your-project-ref.supabase.co
SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

# Google Maps
GOOGLE_MAPS_API_KEY=your-google-maps-api-key

# Razorpay
RAZORPAY_KEY_ID=rzp_test_xxx
RAZORPAY_KEY_SECRET=your-razorpay-key-secret

# Firebase
FIREBASE_PROJECT_ID=your-firebase-project-id
FIREBASE_MESSAGING_SENDER_ID=your-sender-id
FIREBASE_APP_ID=your-app-id

# App
APP_ENV=development
APP_VERSION=1.0.0
```

### Environment-Specific Configuration

**File: `lib/core/config/app_config.dart`**

```dart
enum Environment { development, staging, production }

class AppConfig {
  final Environment environment;
  final String supabaseUrl;
  final String supabaseAnonKey;
  final String googleMapsApiKey;
  final String razorpayKeyId;
  
  const AppConfig({
    required this.environment,
    required this.supabaseUrl,
    required this.supabaseAnonKey,
    required this.googleMapsApiKey,
    required this.razorpayKeyId,
  });
  
  static AppConfig get development => AppConfig(
    environment: Environment.development,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
  
  static AppConfig get staging => AppConfig(
    environment: Environment.staging,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
  
  static AppConfig get production => AppConfig(
    environment: Environment.production,
    supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
    supabaseAnonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
    googleMapsApiKey: const String.fromEnvironment('GOOGLE_MAPS_API_KEY'),
    razorpayKeyId: const String.fromEnvironment('RAZORPAY_KEY_ID'),
  );
}
```

---

## Deployment Environments

### 1. Development Environment

**Purpose**: Local development and testing

**Setup**:
```bash
# Clone repository
git clone https://github.com/your-org/kashmir-student-housing.git
cd kashmir-student-housing

# Copy environment file
cp .env.example .env

# Fill in development credentials
# Edit .env with your development Supabase project

# Install dependencies
flutter pub get

# Run code generation
dart run build_runner build --delete-conflicting-outputs

# Run app
flutter run
```

**Configuration**:
- Use Supabase development project
- Use Razorpay test mode
- Use Google Maps API free tier
- Enable debug logging

### 2. Staging Environment

**Purpose**: Testing before production release

**Setup**:
- Separate Supabase project for staging
- Separate Firebase project for staging
- Razorpay test mode
- Google Maps API with staging restrictions

**Deployment**:
- Automatically deployed on merge to `main`
- Deployed to Firebase App Distribution
- Available to internal testers

**Configuration**:
```yaml
# supabase/config.toml
[api]
enabled = true
port = 54321
schemas = ["public", "graphql_public"]

[db]
port = 54322
major_version = 15

[studio]
enabled = true
port = 54323

[inbucket]
enabled = true
port = 54324
```

### 3. Production Environment

**Purpose**: Live application for end users

**Setup**:
- Production Supabase project
- Production Firebase project
- Razorpay live mode
- Google Maps API with production restrictions

**Deployment**:
- Deployed on version tags (e.g., `v1.0.0`)
- Deployed to Google Play Store
- Deployed to Firebase App Distribution for beta testing

**Configuration**:
- Disable debug logging
- Enable crash reporting
- Enable analytics
- Enable performance monitoring

---

## Monitoring & Alerting

### 1. Application Monitoring

**Firebase Crashlytics**
```dart
// lib/services/crashlytics_service.dart
class CrashlyticsService {
  static Future<void> initialize() async {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }
  
  static Future<void> recordError(
    dynamic error,
    StackTrace? stack, {
    bool fatal = false,
  }) async {
    await FirebaseCrashlytics.instance.recordError(
      error,
      stack,
      fatal: fatal,
    );
  }
}
```

**Firebase Analytics**
```dart
// lib/services/analytics_service.dart
class AnalyticsService {
  static Future<void> logEvent(
    String name, {
    Map<String, dynamic>? parameters,
  }) async {
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }
  
  static Future<void> setUserId(String userId) async {
    await FirebaseAnalytics.instance.setUserId(userId: userId);
  }
  
  static Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    await FirebaseAnalytics.instance.setUserProperty(
      name: name,
      value: value,
    );
  }
}
```

### 2. Performance Monitoring

**Firebase Performance**
```dart
// lib/services/performance_service.dart
class PerformanceService {
  static Future<Trace> startTrace(String name) async {
    final trace = FirebasePerformance.instance.newTrace(name);
    await trace.start();
    return trace;
  }
  
  static Future<void> stopTrace(Trace trace) async {
    await trace.stop();
  }
  
  static Future<T> trace<T>(
    String name,
    Future<T> Function() operation,
  ) async {
    final trace = await startTrace(name);
    try {
      final result = await operation();
      await stopTrace(trace);
      return result;
    } catch (e) {
      await stopTrace(trace);
      rethrow;
    }
  }
}
```

### 3. Alerting

**Alert Rules**:
1. **Error Rate**: Alert if error rate > 5% in 5 minutes
2. **Crash Rate**: Alert if crash rate > 1% in 1 hour
3. **API Latency**: Alert if p95 latency > 2 seconds
4. **Database Connections**: Alert if connections > 80% of limit
5. **Storage Usage**: Alert if storage > 80% of limit

**Notification Channels**:
- Email for critical alerts
- Slack for warnings
- PagerDuty for production incidents

---

## Backup Strategy

### 1. Database Backups

**Supabase Automatic Backups**:
- Daily automated backups
- Point-in-time recovery (7 days)
- Manual backup before major deployments

**Manual Backup**:
```bash
# Create backup
supabase db dump -f backup_$(date +%Y%m%d_%H%M%S).sql

# Restore backup
supabase db restore -f backup_20260327_120000.sql
```

### 2. Storage Backups

**Supabase Storage**:
- Automatic replication across regions
- Versioning enabled for critical buckets
- Manual export before major changes

### 3. Code Backups

**GitHub**:
- All code in GitHub repository
- Branch protection rules
- Required reviews for main branch
- Automatic backups of repository

---

## Disaster Recovery

### Recovery Time Objectives (RTO)

| Component | RTO | RPO |
|-----------|-----|-----|
| Database | 1 hour | 5 minutes |
| Storage | 2 hours | 1 hour |
| Application | 30 minutes | 0 |
| Edge Functions | 1 hour | 0 |

### Recovery Procedures

#### Database Recovery
```bash
# 1. Identify issue
supabase db status

# 2. Restore from backup
supabase db restore -f backup_latest.sql

# 3. Verify data integrity
supabase db diff

# 4. Resume operations
supabase db start
```

#### Application Recovery
```bash
# 1. Rollback to previous version
git checkout v1.0.0
flutter build apk --release

# 2. Deploy to Firebase App Distribution
firebase appdistribution:distribute \
  --app $FIREBASE_APP_ID \
  --groups testers \
  --file build/app/outputs/flutter-apk/app-release.apk

# 3. Notify users
# Send push notification about update
```

---

## Security Considerations

### 1. Secrets Management

**GitHub Secrets**:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`
- `SUPABASE_SERVICE_ROLE_KEY`
- `SUPABASE_ACCESS_TOKEN`
- `SUPABASE_PROJECT_REF`
- `GOOGLE_MAPS_API_KEY`
- `RAZORPAY_KEY_ID`
- `RAZORPAY_KEY_SECRET`
- `FIREBASE_CREDENTIALS_FILE_CONTENT`
- `FIREBASE_STAGING_APP_ID`
- `FIREBASE_PRODUCTION_APP_ID`
- `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`

**Best Practices**:
- Never commit secrets to repository
- Use environment variables for all secrets
- Rotate secrets regularly
- Use least privilege principle

### 2. Code Security

**Security Scanning**:
- Trivy for vulnerability scanning
- Dependabot for dependency updates
- CodeQL for code analysis

**Security Headers**:
```yaml
# supabase/config.toml
[api]
extra_search_path = "public"
max_rows = 1000

[db]
major_version = 15

[auth]
site_url = "https://your-app.com"
additional_redirect_urls = ["https://your-app.com/**"]
jwt_expiry = 3600
enable_signup = true
```

### 3. Row Level Security

**Already Implemented**:
- All tables have RLS policies
- Users can only access their own data
- Admins have elevated access
- Public data is readable by all

---

## Performance Optimization

### 1. Build Optimization

**Flutter Build Optimization**:
```bash
# Build with optimization flags
flutter build apk --release \
  --shrink \
  --split-debug-info=build/debug-info \
  --obfuscate

# Build app bundle for Play Store
flutter build appbundle --release \
  --shrink \
  --split-debug-info=build/debug-info \
  --obfuscate
```

### 2. Asset Optimization

**Image Optimization**:
- Use WebP format for images
- Compress images before upload
- Use appropriate image sizes
- Implement lazy loading

**Code Optimization**:
- Tree shaking enabled
- Code splitting
- Dead code elimination
- Minification

### 3. Network Optimization

**API Optimization**:
- Enable gzip compression
- Use CDN for static assets
- Implement caching headers
- Use HTTP/2

---

## Cost Estimation

### Monthly Costs (Estimated)

| Service | Free Tier | Paid Tier | Estimated Cost |
|---------|-----------|-----------|----------------|
| Supabase | 500MB database, 1GB storage | $25/month (Pro) | $25 |
| Firebase | 10GB storage, 10GB transfer | $25/month (Blaze) | $25 |
| Google Maps | $200 credit/month | $2-7 per 1000 requests | $50 |
| Razorpay | 2% transaction fee | 2% transaction fee | Variable |
| GitHub Actions | 2000 minutes/month | $4/user/month | $0 |
| **Total** | | | **$100 + variable** |

### Cost Optimization Tips
1. Use Supabase free tier for development
2. Optimize database queries to reduce costs
3. Use CDN for static assets
4. Implement caching to reduce API calls
5. Monitor usage and set alerts

---

## Implementation Checklist

### Phase 1: Setup (Week 1)
- [ ] Create GitHub Actions workflows
- [ ] Set up environment variables
- [ ] Configure Supabase projects (dev, staging, prod)
- [ ] Set up Firebase projects (dev, staging, prod)
- [ ] Configure Razorpay accounts (test, live)

### Phase 2: CI/CD (Week 2)
- [ ] Test CI workflow
- [ ] Test CD workflow
- [ ] Set up staging deployment
- [ ] Set up production deployment
- [ ] Test rollback procedures

### Phase 3: Monitoring (Week 3)
- [ ] Set up Firebase Crashlytics
- [ ] Set up Firebase Analytics
- [ ] Set up Firebase Performance
- [ ] Configure alerting rules
- [ ] Test monitoring and alerting

### Phase 4: Documentation (Week 4)
- [ ] Document deployment procedures
- [ ] Document disaster recovery procedures
- [ ] Document monitoring procedures
- [ ] Create runbooks for common issues
- [ ] Train team on procedures

---

## Success Metrics

### Deployment Metrics
- Deployment frequency: > 1 per week
- Deployment success rate: > 95%
- Rollback frequency: < 5%
- Time to deploy: < 30 minutes

### Reliability Metrics
- Uptime: > 99.9%
- Error rate: < 1%
- Crash rate: < 0.5%
- API latency p95: < 500ms

### Security Metrics
- Vulnerability scan pass rate: 100%
- Secrets exposure: 0
- Security incident response time: < 1 hour

---

## Conclusion

This deployment and CI/CD strategy ensures:
1. **Automation**: Automated testing, building, and deployment
2. **Reliability**: Consistent, repeatable deployments
3. **Security**: Secure secrets management and vulnerability scanning
4. **Monitoring**: Comprehensive monitoring and alerting
5. **Recovery**: Clear disaster recovery procedures

Following this strategy will enable the team to deliver high-quality releases quickly and reliably.

