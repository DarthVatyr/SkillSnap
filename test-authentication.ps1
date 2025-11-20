# SkillSnap Authentication Testing Script
# This script tests the complete authentication and authorization flow

param(
    [string]$ApiUrl = "http://localhost:5093/api",
    [string]$ClientUrl = "http://localhost:5038"
)

# Color output functions
function Write-Success { Write-Host "[PASS] $args" -ForegroundColor Green }
function Write-Failure { Write-Host "[FAIL] $args" -ForegroundColor Red }
function Write-Info { Write-Host "[INFO] $args" -ForegroundColor Cyan }
function Write-Section { Write-Host "`n========== $args ==========" -ForegroundColor Yellow }

# Test counter
$script:TotalTests = 0
$script:PassedTests = 0
$script:FailedTests = 0

function Test-Condition {
    param(
        [string]$TestName,
        [bool]$Condition,
        [string]$FailureMessage = ""
    )
    $script:TotalTests++
    if ($Condition) {
        Write-Success "$TestName"
        $script:PassedTests++
        return $true
    } else {
        Write-Failure "$TestName"
        if ($FailureMessage) {
            Write-Host "   Details: $FailureMessage" -ForegroundColor Gray
        }
        $script:FailedTests++
        return $false
    }
}

# Check if API and Client are running
Write-Section "Pre-flight Checks"

try {
    $apiCheck = Invoke-WebRequest -Uri "$ApiUrl/projects" -Method GET -TimeoutSec 5 -UseBasicParsing
    Test-Condition "API is running at $ApiUrl" ($apiCheck.StatusCode -eq 200)
} catch {
    Test-Condition "API is running at $ApiUrl" $false "Cannot reach API. Make sure it's running with 'dotnet run' in SkillSnap.Api folder"
    Write-Info "Exiting - API must be running to continue"
    exit 1
}

try {
    $clientCheck = Invoke-WebRequest -Uri $ClientUrl -Method GET -TimeoutSec 5 -UseBasicParsing
    Test-Condition "Client is running at $ClientUrl" ($clientCheck.StatusCode -eq 200)
} catch {
    Test-Condition "Client is running at $ClientUrl" $false "Cannot reach client. Make sure it's running with 'dotnet run' in SkillSnap.Client folder"
}

# Test 1: Register a new user
Write-Section "Test 1: User Registration"

$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$testUser = @{
    email = "testuser$timestamp@example.com"
    password = "Test@123!"
    confirmPassword = "Test@123!"
    fullName = "Test User $timestamp"
}

try {
    $registerResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/register" -Method POST -Body ($testUser | ConvertTo-Json) -ContentType "application/json"
    
    Test-Condition "Registration endpoint returns response" ($null -ne $registerResponse)
    Test-Condition "Registration returns JWT token" ($null -ne $registerResponse.token -and $registerResponse.token.Length -gt 0)
    Test-Condition "Registration returns correct email" ($registerResponse.email -eq $testUser.email)
    Test-Condition "Registration returns full name" ($registerResponse.fullName -eq $testUser.fullName)
    Test-Condition "Registration returns expiration date" ($null -ne $registerResponse.expiration)
    
    $userToken = $registerResponse.token
    Write-Info "Registered user: $($testUser.email)"
} catch {
    Test-Condition "Registration endpoint returns response" $false $_.Exception.Message
    Write-Info "Skipping remaining tests - registration failed"
    exit 1
}

# Test 2: Login with registered user
Write-Section "Test 2: User Login"

$loginRequest = @{
    email = $testUser.email
    password = $testUser.password
}

try {
    $loginResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" -Method POST -Body ($loginRequest | ConvertTo-Json) -ContentType "application/json"
    
    Test-Condition "Login endpoint returns response" ($null -ne $loginResponse)
    Test-Condition "Login returns JWT token" ($null -ne $loginResponse.token -and $loginResponse.token.Length -gt 0)
    Test-Condition "Login token is different from registration token" ($loginResponse.token -ne $userToken)
    Test-Condition "Login returns correct email" ($loginResponse.email -eq $testUser.email)
    
    $userToken = $loginResponse.token
} catch {
    Test-Condition "Login endpoint returns response" $false $_.Exception.Message
}

# Test 3: Login with invalid credentials
Write-Section "Test 3: Invalid Login"

$invalidLogin = @{
    email = "invalid@example.com"
    password = "WrongPassword"
}

try {
    $invalidResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" -Method POST -Body ($invalidLogin | ConvertTo-Json) -ContentType "application/json"
    Test-Condition "Invalid login is rejected" $false "Login succeeded when it should have failed"
} catch {
    Test-Condition "Invalid login returns 401 Unauthorized" ($_.Exception.Response.StatusCode.Value__ -eq 401)
}

# Test 4: Admin login
Write-Section "Test 4: Admin Login"

$adminLogin = @{
    email = "admin@skillsnap.com"
    password = "Admin@123"
}

try {
    $adminResponse = Invoke-RestMethod -Uri "$ApiUrl/auth/login" -Method POST -Body ($adminLogin | ConvertTo-Json) -ContentType "application/json"
    
    Test-Condition "Admin login succeeds" ($null -ne $adminResponse.token)
    Test-Condition "Admin returns correct email" ($adminResponse.email -eq "admin@skillsnap.com")
    
    $adminToken = $adminResponse.token
    
    # Decode JWT to check role (simple base64 decode of payload)
    $tokenParts = $adminToken.Split('.')
    if ($tokenParts.Length -eq 3) {
        $payload = $tokenParts[1]
        # Add padding if needed
        while ($payload.Length % 4 -ne 0) { $payload += "=" }
        $payloadJson = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($payload))
        $payloadObject = $payloadJson | ConvertFrom-Json
        
        $hasAdminRole = $payloadObject.'http://schemas.microsoft.com/ws/2008/06/identity/claims/role' -eq 'Admin'
        Test-Condition "Admin token contains Admin role" $hasAdminRole
    }
} catch {
    Test-Condition "Admin login succeeds" $false $_.Exception.Message
}

# Test 5: Public endpoints (unauthenticated)
Write-Section "Test 5: Public Endpoints"

try {
    $projects = Invoke-RestMethod -Uri "$ApiUrl/projects" -Method GET
    Test-Condition "GET /projects works without authentication" ($null -ne $projects)
    
    $skills = Invoke-RestMethod -Uri "$ApiUrl/skills" -Method GET
    Test-Condition "GET /skills works without authentication" ($null -ne $skills)
} catch {
    Test-Condition "Public endpoints accessible" $false $_.Exception.Message
}

# Test 6: Protected endpoints - Create Project (requires auth)
Write-Section "Test 6: Create Project (Authenticated)"

$newProject = @{
    title = "Test Project $timestamp"
    description = "Created by automated test"
    imageUrl = "https://via.placeholder.com/300x200"
    portfolioUserId = 1
}

# Try without token (should fail)
try {
    $unauthorizedCreate = Invoke-RestMethod -Uri "$ApiUrl/projects" -Method POST -Body ($newProject | ConvertTo-Json) -ContentType "application/json"
    Test-Condition "POST /projects without token is rejected" $false "Request succeeded when it should have failed"
} catch {
    Test-Condition "POST /projects without token returns 401" ($_.Exception.Response.StatusCode.Value__ -eq 401)
}

# Try with token (should succeed)
try {
    $headers = @{
        Authorization = "Bearer $userToken"
    }
    $createdProject = Invoke-RestMethod -Uri "$ApiUrl/projects" -Method POST -Body ($newProject | ConvertTo-Json) -ContentType "application/json" -Headers $headers
    
    Test-Condition "POST /projects with token succeeds" ($null -ne $createdProject.id)
    Test-Condition "Created project has correct title" ($createdProject.title -eq $newProject.title)
    
    $testProjectId = $createdProject.id
} catch {
    Test-Condition "POST /projects with token succeeds" $false $_.Exception.Message
}

# Test 7: Update Project (requires auth)
Write-Section "Test 7: Update Project (Authenticated)"

if ($testProjectId) {
    $updatedProject = @{
        id = $testProjectId
        title = "Updated Test Project $timestamp"
        description = "Updated by automated test"
        imageUrl = "https://via.placeholder.com/300x200"
        portfolioUserId = 1
    }
    
    try {
        $headers = @{
            Authorization = "Bearer $userToken"
        }
        $updateResult = Invoke-RestMethod -Uri "$ApiUrl/projects/$testProjectId" -Method PUT -Body ($updatedProject | ConvertTo-Json) -ContentType "application/json" -Headers $headers
        
        Test-Condition "PUT /projects with token succeeds" $true
        
        # Verify update
        $verifyProject = Invoke-RestMethod -Uri "$ApiUrl/projects/$testProjectId" -Method GET
        Test-Condition "Project title was updated" ($verifyProject.title -eq $updatedProject.title)
    } catch {
        Test-Condition "PUT /projects with token succeeds" $false $_.Exception.Message
    }
}

# Test 8: Delete Project as regular user (should fail)
Write-Section "Test 8: Delete Project (Regular User - Should Fail)"

if ($testProjectId) {
    try {
        $headers = @{
            Authorization = "Bearer $userToken"
        }
        Invoke-RestMethod -Uri "$ApiUrl/projects/$testProjectId" -Method DELETE -Headers $headers
        Test-Condition "DELETE /projects as regular user is rejected" $false "Delete succeeded when it should have failed"
    } catch {
        Test-Condition "DELETE /projects as regular user returns 403" ($_.Exception.Response.StatusCode.Value__ -eq 403)
    }
}

# Test 9: Delete Project as Admin (should succeed)
Write-Section "Test 9: Delete Project (Admin - Should Succeed)"

if ($testProjectId -and $adminToken) {
    try {
        $headers = @{
            Authorization = "Bearer $adminToken"
        }
        Invoke-RestMethod -Uri "$ApiUrl/projects/$testProjectId" -Method DELETE -Headers $headers
        Test-Condition "DELETE /projects as admin succeeds" $true
        
        # Verify deletion
        try {
            Invoke-RestMethod -Uri "$ApiUrl/projects/$testProjectId" -Method GET
            Test-Condition "Project was deleted" $false "Project still exists"
        } catch {
            Test-Condition "Project was deleted" ($_.Exception.Response.StatusCode.Value__ -eq 404)
        }
    } catch {
        Test-Condition "DELETE /projects as admin succeeds" $false $_.Exception.Message
    }
}

# Test 10: Create and manage Skill
Write-Section "Test 10: Skill Management"

$newSkill = @{
    name = "Test Skill $timestamp"
    level = "Intermediate"
    portfolioUserId = 1
}

try {
    $headers = @{
        Authorization = "Bearer $userToken"
    }
    $createdSkill = Invoke-RestMethod -Uri "$ApiUrl/skills" -Method POST -Body ($newSkill | ConvertTo-Json) -ContentType "application/json" -Headers $headers
    
    Test-Condition "POST /skills with token succeeds" ($null -ne $createdSkill.id)
    Test-Condition "Created skill has correct name" ($createdSkill.name -eq $newSkill.name)
    Test-Condition "Created skill has correct level" ($createdSkill.level -eq $newSkill.level)
    
    $testSkillId = $createdSkill.id
    
    # Update skill
    $updatedSkill = @{
        id = $testSkillId
        name = "Updated Test Skill $timestamp"
        level = "Advanced"
        portfolioUserId = 1
    }
    
    Invoke-RestMethod -Uri "$ApiUrl/skills/$testSkillId" -Method PUT -Body ($updatedSkill | ConvertTo-Json) -ContentType "application/json" -Headers $headers
    Test-Condition "PUT /skills with token succeeds" $true
    
    # Delete skill as admin
    $adminHeaders = @{
        Authorization = "Bearer $adminToken"
    }
    Invoke-RestMethod -Uri "$ApiUrl/skills/$testSkillId" -Method DELETE -Headers $adminHeaders
    Test-Condition "DELETE /skills as admin succeeds" $true
    
} catch {
    Test-Condition "Skill management operations" $false $_.Exception.Message
}

# Final Summary
Write-Section "Test Summary"

Write-Host ""
Write-Host "Total Tests:  $script:TotalTests" -ForegroundColor White
Write-Host "Passed:       $script:PassedTests" -ForegroundColor Green
Write-Host "Failed:       $script:FailedTests" -ForegroundColor Red
Write-Host ""

if ($script:FailedTests -eq 0) {
    Write-Success "All tests passed! Authentication and authorization are working correctly."
    exit 0
} else {
    $passRate = [math]::Round(($script:PassedTests / $script:TotalTests) * 100, 1)
    Write-Host "Pass Rate: $passRate%" -ForegroundColor Yellow
    Write-Failure "Some tests failed. Please review the output above."
    exit 1
}
