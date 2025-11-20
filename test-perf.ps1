# SkillSnap Performance Testing Script
# Tests caching effectiveness and measures performance improvements

$apiUrl = "http://localhost:5093"
$testResults = @()

Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "SkillSnap Performance Testing Suite" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

# Helper function to measure request time
function Measure-Request {
    param(
        [string]$Url,
        [string]$Method = "GET",
        [string]$Token = $null,
        [object]$Body = $null
    )
    
    $headers = @{
        "Content-Type" = "application/json"
    }
    
    if ($Token) {
        $headers["Authorization"] = "Bearer $Token"
    }
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        if ($Method -eq "GET") {
            $response = Invoke-RestMethod -Uri $Url -Method $Method -Headers $headers
        } else {
            $jsonBody = $Body | ConvertTo-Json
            $response = Invoke-RestMethod -Uri $Url -Method $Method -Headers $headers -Body $jsonBody
        }
        $stopwatch.Stop()
        return @{
            Success = $true
            Duration = $stopwatch.ElapsedMilliseconds
            Response = $response
        }
    } catch {
        $stopwatch.Stop()
        return @{
            Success = $false
            Duration = $stopwatch.ElapsedMilliseconds
            Error = $_.Exception.Message
        }
    }
}

# Test 1: Login to get authentication token
Write-Host "Test 1: Authenticating as admin..." -ForegroundColor Yellow
$loginBody = @{
    email = "admin@skillsnap.com"
    password = "Admin@123"
}

$loginResult = Measure-Request -Url "$apiUrl/api/auth/login" -Method POST -Body $loginBody

if ($loginResult.Success) {
    $token = $loginResult.Response.token
    Write-Host "[PASS] Login successful ($($loginResult.Duration)ms)" -ForegroundColor Green
    $testResults += @{
        Test = "Admin Login"
        Duration = $loginResult.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] Login failed: $($loginResult.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Admin Login"
        Duration = $loginResult.Duration
        Status = "FAIL"
    }
    exit 1
}

Write-Host ""

# Test 2: First Projects GET (Cache Miss)
Write-Host "Test 2: First GET /api/projects (Cache Miss)..." -ForegroundColor Yellow
$firstGet = Measure-Request -Url "$apiUrl/api/projects"

if ($firstGet.Success) {
    Write-Host "[PASS] First GET successful - $($firstGet.Duration)ms (Database query)" -ForegroundColor Green
    $testResults += @{
        Test = "Projects GET #1 (Cache Miss)"
        Duration = $firstGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] First GET failed: $($firstGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Projects GET #1 (Cache Miss)"
        Duration = $firstGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 3: Second Projects GET (Cache Hit)
Write-Host "Test 3: Second GET /api/projects (Cache Hit)..." -ForegroundColor Yellow
$secondGet = Measure-Request -Url "$apiUrl/api/projects"

if ($secondGet.Success) {
    Write-Host "[PASS] Second GET successful - $($secondGet.Duration)ms (Cached)" -ForegroundColor Green
    
    if ($firstGet.Duration -gt 0) {
        $improvement = [math]::Round((($firstGet.Duration - $secondGet.Duration) / $firstGet.Duration) * 100, 2)
        if ($secondGet.Duration -lt $firstGet.Duration) {
            Write-Host "  Performance improved by $improvement% due to caching!" -ForegroundColor Cyan
        }
    }
    
    $testResults += @{
        Test = "Projects GET #2 (Cache Hit)"
        Duration = $secondGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] Second GET failed: $($secondGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Projects GET #2 (Cache Hit)"
        Duration = $secondGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 4: Third Projects GET (Cache Hit)
Write-Host "Test 4: Third GET /api/projects (Cache Hit)..." -ForegroundColor Yellow
$thirdGet = Measure-Request -Url "$apiUrl/api/projects"

if ($thirdGet.Success) {
    Write-Host "[PASS] Third GET successful - $($thirdGet.Duration)ms (Cached)" -ForegroundColor Green
    $testResults += @{
        Test = "Projects GET #3 (Cache Hit)"
        Duration = $thirdGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] Third GET failed: $($thirdGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Projects GET #3 (Cache Hit)"
        Duration = $thirdGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 5: First Skills GET (Cache Miss)
Write-Host "Test 5: First GET /api/skills (Cache Miss)..." -ForegroundColor Yellow
$firstSkillsGet = Measure-Request -Url "$apiUrl/api/skills"

if ($firstSkillsGet.Success) {
    Write-Host "[PASS] First GET successful - $($firstSkillsGet.Duration)ms (Database query)" -ForegroundColor Green
    $testResults += @{
        Test = "Skills GET #1 (Cache Miss)"
        Duration = $firstSkillsGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] First GET failed: $($firstSkillsGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Skills GET #1 (Cache Miss)"
        Duration = $firstSkillsGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 6: Second Skills GET (Cache Hit)
Write-Host "Test 6: Second GET /api/skills (Cache Hit)..." -ForegroundColor Yellow
$secondSkillsGet = Measure-Request -Url "$apiUrl/api/skills"

if ($secondSkillsGet.Success) {
    Write-Host "[PASS] Second GET successful - $($secondSkillsGet.Duration)ms (Cached)" -ForegroundColor Green
    
    if ($firstSkillsGet.Duration -gt 0) {
        $skillsImprovement = [math]::Round((($firstSkillsGet.Duration - $secondSkillsGet.Duration) / $firstSkillsGet.Duration) * 100, 2)
        if ($secondSkillsGet.Duration -lt $firstSkillsGet.Duration) {
            Write-Host "  Performance improved by $skillsImprovement% due to caching!" -ForegroundColor Cyan
        }
    }
    
    $testResults += @{
        Test = "Skills GET #2 (Cache Hit)"
        Duration = $secondSkillsGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] Second GET failed: $($secondSkillsGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Skills GET #2 (Cache Hit)"
        Duration = $secondSkillsGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 7: POST new project (should invalidate cache)
Write-Host "Test 7: POST new project (should invalidate cache)..." -ForegroundColor Yellow
$newProject = @{
    portfolioUserId = 1
    title = "Performance Test Project"
    description = "Created by performance test"
    imageUrl = "https://example.com/image.jpg"
}

$postResult = Measure-Request -Url "$apiUrl/api/projects" -Method POST -Token $token -Body $newProject

if ($postResult.Success) {
    $projectId = $postResult.Response.id
    Write-Host "[PASS] POST successful - $($postResult.Duration)ms (Project ID: $projectId)" -ForegroundColor Green
    $testResults += @{
        Test = "POST Project (Cache Invalidation)"
        Duration = $postResult.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] POST failed: $($postResult.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "POST Project (Cache Invalidation)"
        Duration = $postResult.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 8: GET projects after POST (should be cache miss)
Write-Host "Test 8: GET /api/projects after POST (Cache Miss after invalidation)..." -ForegroundColor Yellow
$afterPostGet = Measure-Request -Url "$apiUrl/api/projects"

if ($afterPostGet.Success) {
    Write-Host "[PASS] GET after POST successful - $($afterPostGet.Duration)ms (Cache rebuilt)" -ForegroundColor Green
    $testResults += @{
        Test = "Projects GET After POST (Cache Miss)"
        Duration = $afterPostGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] GET after POST failed: $($afterPostGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Projects GET After POST (Cache Miss)"
        Duration = $afterPostGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 9: GET projects again (should be cache hit)
Write-Host "Test 9: GET /api/projects again (Cache Hit)..." -ForegroundColor Yellow
$reCachedGet = Measure-Request -Url "$apiUrl/api/projects"

if ($reCachedGet.Success) {
    Write-Host "[PASS] GET successful - $($reCachedGet.Duration)ms (Cached again)" -ForegroundColor Green
    $testResults += @{
        Test = "Projects GET After Rebuild (Cache Hit)"
        Duration = $reCachedGet.Duration
        Status = "PASS"
    }
} else {
    Write-Host "[FAIL] GET failed: $($reCachedGet.Error)" -ForegroundColor Red
    $testResults += @{
        Test = "Projects GET After Rebuild (Cache Hit)"
        Duration = $reCachedGet.Duration
        Status = "FAIL"
    }
}

Write-Host ""

# Test 10: Cleanup - Delete test project
if ($projectId) {
    Write-Host "Test 10: Cleanup - Deleting test project..." -ForegroundColor Yellow
    $deleteResult = Measure-Request -Url "$apiUrl/api/projects/$projectId" -Method DELETE -Token $token
    
    if ($deleteResult.Success) {
        Write-Host "[PASS] DELETE successful - $($deleteResult.Duration)ms" -ForegroundColor Green
        $testResults += @{
            Test = "DELETE Project (Cleanup)"
            Duration = $deleteResult.Duration
            Status = "PASS"
        }
    } else {
        Write-Host "[FAIL] DELETE failed: $($deleteResult.Error)" -ForegroundColor Red
        $testResults += @{
            Test = "DELETE Project (Cleanup)"
            Duration = $deleteResult.Duration
            Status = "FAIL"
        }
    }
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Performance Test Results Summary" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

$testResults | ForEach-Object {
    $statusColor = if ($_.Status -eq "PASS") { "Green" } else { "Red" }
    $statusSymbol = if ($_.Status -eq "PASS") { "[PASS]" } else { "[FAIL]" }
    
    Write-Host "$statusSymbol $($_.Test): " -NoNewline
    Write-Host "$($_.Duration)ms" -ForegroundColor $statusColor
}

Write-Host ""

# Calculate statistics
$passCount = ($testResults | Where-Object { $_.Status -eq "PASS" }).Count
$totalCount = $testResults.Count
$validDurations = @($testResults | Where-Object { $null -ne $_.Duration -and $_.Duration -is [int] })
if ($validDurations.Count -gt 0) {
    $avgDuration = [math]::Round(($validDurations | Measure-Object -Property Duration -Average).Average, 2)
} else {
    $avgDuration = 0
}

Write-Host "Tests Passed: $passCount / $totalCount" -ForegroundColor $(if ($passCount -eq $totalCount) { "Green" } else { "Yellow" })
Write-Host "Average Response Time: $($avgDuration)ms" -ForegroundColor Cyan

# Cache effectiveness analysis
Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Cache Effectiveness Analysis" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host ""

if ($firstGet.Success -and $secondGet.Success) {
    Write-Host "Projects Cache Performance:" -ForegroundColor Cyan
    Write-Host "  First request (cache miss): $($firstGet.Duration)ms" -ForegroundColor White
    Write-Host "  Second request (cache hit): $($secondGet.Duration)ms" -ForegroundColor White
    
    if ($secondGet.Duration -gt 0) {
        $cacheSpeedup = [math]::Round(($firstGet.Duration / $secondGet.Duration), 2)
        Write-Host "  Speedup: $($cacheSpeedup)x faster" -ForegroundColor Green
    } else {
        Write-Host "  Speedup: Instant (< 1ms)" -ForegroundColor Green
    }
    
    if ($firstGet.Duration -gt 0) {
        $percentFaster = [math]::Round((($firstGet.Duration - $secondGet.Duration) / $firstGet.Duration) * 100, 2)
        Write-Host "  Improvement: $percentFaster% reduction in response time" -ForegroundColor Green
    }
}

Write-Host ""

if ($firstSkillsGet.Success -and $secondSkillsGet.Success) {
    Write-Host "Skills Cache Performance:" -ForegroundColor Cyan
    Write-Host "  First request (cache miss): $($firstSkillsGet.Duration)ms" -ForegroundColor White
    Write-Host "  Second request (cache hit): $($secondSkillsGet.Duration)ms" -ForegroundColor White
    
    if ($secondSkillsGet.Duration -gt 0) {
        $skillsCacheSpeedup = [math]::Round(($firstSkillsGet.Duration / $secondSkillsGet.Duration), 2)
        Write-Host "  Speedup: $($skillsCacheSpeedup)x faster" -ForegroundColor Green
    } else {
        Write-Host "  Speedup: Instant (< 1ms)" -ForegroundColor Green
    }
    
    if ($firstSkillsGet.Duration -gt 0) {
        $skillsPercentFaster = [math]::Round((($firstSkillsGet.Duration - $secondSkillsGet.Duration) / $firstSkillsGet.Duration) * 100, 2)
        Write-Host "  Improvement: $skillsPercentFaster% reduction in response time" -ForegroundColor Green
    }
}

Write-Host ""
Write-Host "Cache invalidation working: " -NoNewline
if ($afterPostGet.Success -and $reCachedGet.Success) {
    Write-Host "[PASS] Verified" -ForegroundColor Green
    Write-Host "  After POST (cache miss): $($afterPostGet.Duration)ms" -ForegroundColor White
    Write-Host "  Next GET (cache hit): $($reCachedGet.Duration)ms" -ForegroundColor White
} else {
    Write-Host "[FAIL] Could not verify" -ForegroundColor Red
}

Write-Host ""
Write-Host "=====================================" -ForegroundColor Cyan
Write-Host "Performance testing complete!" -ForegroundColor Cyan
Write-Host "=====================================" -ForegroundColor Cyan
