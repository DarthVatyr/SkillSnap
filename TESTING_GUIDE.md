# SkillSnap Testing Guide

## Overview

This guide provides comprehensive testing procedures for the SkillSnap application. Tests are organized from basic functionality through advanced features.

## Prerequisites

Before testing, ensure:
1. API is running: `cd SkillSnap.Api ; dotnet run`
2. Database is seeded: `.\seed-database.ps1`
3. Client is running (for UI tests): `cd SkillSnap.Client ; dotnet run`

---

## 1. Basic API Testing

### API Endpoint Verification

Test that the API is responding correctly:

```powershell
# Get all projects
Invoke-RestMethod -Uri "http://localhost:5093/api/projects" -Method GET

# Get single project
Invoke-RestMethod -Uri "http://localhost:5093/api/projects/1" -Method GET

# Get all skills
Invoke-RestMethod -Uri "http://localhost:5093/api/skills" -Method GET

# Get all portfolio users
Invoke-RestMethod -Uri "http://localhost:5093/api/portfoliousers" -Method GET
```

**Expected Results:**
- ✅ JSON data returned for all endpoints
- ✅ No errors or exceptions
- ✅ Data structure matches model definitions

---

## 2. Client Integration Testing

### UI Component Verification

Navigate to http://localhost:5038/portfolio and verify:

#### Profile Card
- [ ] Loads user profile from database
- [ ] Shows profile image
- [ ] Displays bio text
- [ ] Shows "Loading profile..." while fetching
- [ ] Handles errors gracefully

#### Project List
- [ ] Displays projects from database
- [ ] Each project shows title, description, and image
- [ ] Shows "Loading projects..." while fetching
- [ ] Grid layout is responsive
- [ ] Add/Edit/Delete buttons visible when logged in

#### Skill Tags
- [ ] Displays skills from database
- [ ] Color-coded by proficiency level:
  - Purple: Expert
  - Pink: Advanced
  - Blue: Intermediate
  - Green: Beginner
- [ ] Shows "Loading skills..." while fetching
- [ ] Tags wrap properly on smaller screens
- [ ] Add/Edit/Delete buttons visible when logged in

### CORS Verification

Check browser DevTools (F12) → Network tab:
- [ ] All API calls return 200 OK
- [ ] No CORS errors in console
- [ ] Response times are reasonable (< 100ms)

---

## 3. Authentication & Authorization Testing

### Automated Test Suite

Run the comprehensive authentication test suite:

```powershell
.\test-authentication.ps1
```

**Tests covered (30 total):**
- User registration with validation
- User login flow
- Invalid credentials handling
- JWT token generation and validation
- Admin role verification
- Protected endpoint access control
- CRUD operation authorization
- Role-based restrictions (Admin-only delete)

**Expected Results:**
- ✅ 30/30 tests passing
- ✅ JWT tokens properly generated
- ✅ Admin role assigned correctly
- ✅ Authorization enforced on protected endpoints

### Manual Authentication Testing

1. **Register a new user:**
   - Navigate to http://localhost:5038/register
   - Fill in email, password, full name
   - Click Register
   - Should redirect to home page, logged in

2. **Login with existing user:**
   - Navigate to http://localhost:5038/login
   - Use: admin@skillsnap.com / Admin@123
   - Click Login
   - Should see user name in nav menu

3. **Test authorization:**
   - **Logged out**: Add/Edit/Delete buttons hidden
   - **Logged in (user)**: Can see Add/Edit buttons, no Delete
   - **Logged in (admin)**: Can see all buttons including Delete

4. **Test CRUD operations:**
   - Add a new project/skill
   - Edit an existing item
   - Delete an item (admin only)
   - Verify changes persist after refresh

---

## 4. Performance & Caching Testing

### Automated Performance Test Suite

Run the performance test suite:

```powershell
.\test-perf.ps1
```

**Tests covered (10 total):**
- Admin authentication
- Cache miss (first request to database)
- Cache hit (subsequent cached requests)
- Cache invalidation on data modification
- CRUD operation performance
- Complete request lifecycle

**Expected Results:**
- ✅ 10/10 tests passing
- ✅ Cache hit response times: 0-1ms
- ✅ Cache miss response times: 2-5ms
- ✅ 50-100% performance improvement on cached requests
- ✅ Cache properly invalidated after POST/PUT/DELETE

### Manual Performance Testing

1. **Seed additional test data** (for better visibility):
   ```powershell
   .\seed-data.ps1
   ```

2. **Monitor API logs:**
   - Watch API terminal for cache hit/miss messages
   - First GET request: "Cache miss - fetching from database"
   - Second GET request: "Cache hit - returning cached data"

3. **Test cache invalidation:**
   - GET /api/projects → Cache miss
   - GET /api/projects → Cache hit
   - POST new project → Cache invalidated
   - GET /api/projects → Cache miss (rebuilt)
   - GET /api/projects → Cache hit

### Performance Benchmarks

With caching enabled:
- **First request (cache miss)**: 2-5ms
- **Cached requests (cache hit)**: 0-1ms (instant)
- **After write operation**: 1-3ms (cache rebuild)
- **Overall improvement**: 50-100% faster on cached data

---

## Common Issues & Troubleshooting

### "Loading..." never disappears

**Causes:**
- API not running
- CORS blocking requests
- Database not seeded

**Debug:**
```powershell
# Test API directly
Invoke-RestMethod -Uri "http://localhost:5093/api/projects"

# Re-seed database
.\seed-database.ps1
```

### CORS Errors in Browser

**Error:**
```
Access to fetch from origin 'http://localhost:5038' has been blocked by CORS policy
```

**Solution:**
- Verify `AllowBlazorClient` policy in API Program.cs
- Check port 5038 is in allowed origins
- Ensure `app.UseCors()` called before `app.UseHttpsRedirection()`
- Restart API server

### Authentication Issues

**Token not persisting:**
- Check browser LocalStorage (F12 → Application → Local Storage)
- Verify Blazored.LocalStorage package installed
- Clear browser cache and retry

**Unauthorized errors:**
- Check token in request headers (F12 → Network → Headers)
- Verify token hasn't expired (1-hour limit)
- Re-login to get fresh token

### Build Errors

```powershell
# Clean and rebuild
cd SkillSnap.Api
dotnet clean
dotnet build

cd ../SkillSnap.Client  
dotnet clean
dotnet build
```

---

## Test Data Management

### Seed Basic Data
```powershell
.\seed-database.ps1
```
Creates:
- 1 sample user (Alex Johnson)
- 3 sample projects
- 9 sample skills

### Seed Performance Test Data
```powershell
.\seed-data.ps1
```
Adds:
- 50 additional projects
- 30 additional skills

### Reset Database
```powershell
cd SkillSnap.Api
Remove-Item skillsnap.db
dotnet ef database update
.\seed-database.ps1
```

---

## Success Criteria

Your SkillSnap application is fully functional when:

### Basic Functionality
- [x] All API endpoints respond correctly
- [x] CORS properly configured (no console errors)
- [x] Portfolio page loads data from database
- [x] All components display real data
- [x] Loading states work properly

### Authentication & Authorization
- [x] Users can register and login
- [x] JWT tokens generated and validated
- [x] Protected endpoints enforce authentication
- [x] Role-based authorization works (Admin vs User)
- [x] UI buttons shown/hidden based on auth state
- [x] CRUD operations require appropriate permissions

### Performance
- [x] Caching reduces response times significantly
- [x] Cache invalidation works on data changes
- [x] Performance tests pass (10/10)
- [x] Sub-millisecond response times on cached data

### Testing
- [x] Authentication test suite passes (30/30)
- [x] Performance test suite passes (10/10)
- [x] No errors in browser console
- [x] No errors in API logs

---

## Quick Test Checklist

Before considering the project complete, verify:

```powershell
# 1. Run authentication tests
.\test-authentication.ps1
# Expected: 30/30 passing

# 2. Run performance tests  
.\test-perf.ps1
# Expected: 10/10 passing

# 3. Manual UI test
# - Login as admin@skillsnap.com
# - Add a project
# - Edit a skill
# - Delete an item (admin only)
# - Logout and verify buttons hidden

# 4. Check browser console (F12)
# - No errors
# - All API calls successful
# - Cache headers present
```

---

**Testing Complete!** 🎉

If all tests pass, your SkillSnap application is production-ready with:
- ✅ Full-stack architecture
- ✅ RESTful API with CRUD operations
- ✅ JWT authentication & role-based authorization
- ✅ Performance optimization with caching
- ✅ Comprehensive test coverage

