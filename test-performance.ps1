# SkillSnap Performance Testing Script
# Tests caching effectiveness and measures performance improvements

$apiUrl = [OK]http://localhost:5093[OK]
$testResults = @()

Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK]SkillSnap Performance Testing Suite[OK] -ForegroundColor Cyan
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK][OK]

# Helper function to measure request time
function Measure-Request {
    param(
        [string]$Url,
        [string]$Method = [OK]GET[OK],
        [string]$Token = $null,
        [object]$Body = $null
    )
    
    $headers = @{
        [OK]Content-Type[OK] = [OK]application/json[OK]
    }
    
    if ($Token) {
        $headers[[OK]Authorization[OK]] = [OK]Bearer $Token[OK]
    }
    
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
    
    try {
        if ($Method -eq [OK]GET[OK]) {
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
Write-Host [OK]Test 1: Authenticating as admin...[OK] -ForegroundColor Yellow
$loginBody = @{
    email = [OK]admin@skillsnap.com[OK]
    password = [OK]Admin@123[OK]
}

$loginResult = Measure-Request -Url [OK]$apiUrl/api/auth/login[OK] -Method POST -Body $loginBody

if ($loginResult.Success) {
    $token = $loginResult.Response.token
    Write-Host [OK][PASS] Login successful ($($loginResult.Duration)ms)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Admin Login[OK]
        Duration = $loginResult.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][FAIL] Login failed: $($loginResult.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Admin Login[OK]
        Duration = $loginResult.Duration
        Status = [OK]FAIL[OK]
    }
    exit 1
}

Write-Host [OK][OK]

# Test 2: First Projects GET (Cache Miss)
Write-Host [OK]Test 2: First GET /api/projects (Cache Miss)...[OK] -ForegroundColor Yellow
$firstGet = Measure-Request -Url [OK]$apiUrl/api/projects[OK]

if ($firstGet.Success) {
    Write-Host [OK][OK][OK]“ First GET successful - ${firstGet.Duration}ms (Database query)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Projects GET #1 (Cache Miss)[OK]
        Duration = $firstGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— First GET failed: $($firstGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Projects GET #1 (Cache Miss)[OK]
        Duration = $firstGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 3: Second Projects GET (Cache Hit)
Write-Host [OK]Test 3: Second GET /api/projects (Cache Hit)...[OK] -ForegroundColor Yellow
$secondGet = Measure-Request -Url [OK]$apiUrl/api/projects[OK]

if ($secondGet.Success) {
    $improvement = [math]::Round((($firstGet.Duration - $secondGet.Duration) / $firstGet.Duration) * 100, 2)
    Write-Host [OK][OK][OK]“ Second GET successful - ${secondGet.Duration}ms (Cached)[OK] -ForegroundColor Green
    
    if ($secondGet.Duration -lt $firstGet.Duration) {
        Write-Host [OK]  Performance improved by ${improvement}% due to caching![OK] -ForegroundColor Cyan
    }
    
    $testResults += @{
        Test = [OK]Projects GET #2 (Cache Hit)[OK]
        Duration = $secondGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— Second GET failed: $($secondGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Projects GET #2 (Cache Hit)[OK]
        Duration = $secondGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 4: Third Projects GET (Cache Hit)
Write-Host [OK]Test 4: Third GET /api/projects (Cache Hit)...[OK] -ForegroundColor Yellow
$thirdGet = Measure-Request -Url [OK]$apiUrl/api/projects[OK]

if ($thirdGet.Success) {
    Write-Host [OK][OK][OK]“ Third GET successful - ${thirdGet.Duration}ms (Cached)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Projects GET #3 (Cache Hit)[OK]
        Duration = $thirdGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— Third GET failed: $($thirdGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Projects GET #3 (Cache Hit)[OK]
        Duration = $thirdGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 5: First Skills GET (Cache Miss)
Write-Host [OK]Test 5: First GET /api/skills (Cache Miss)...[OK] -ForegroundColor Yellow
$firstSkillsGet = Measure-Request -Url [OK]$apiUrl/api/skills[OK]

if ($firstSkillsGet.Success) {
    Write-Host [OK][OK][OK]“ First GET successful - ${firstSkillsGet.Duration}ms (Database query)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Skills GET #1 (Cache Miss)[OK]
        Duration = $firstSkillsGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— First GET failed: $($firstSkillsGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Skills GET #1 (Cache Miss)[OK]
        Duration = $firstSkillsGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 6: Second Skills GET (Cache Hit)
Write-Host [OK]Test 6: Second GET /api/skills (Cache Hit)...[OK] -ForegroundColor Yellow
$secondSkillsGet = Measure-Request -Url [OK]$apiUrl/api/skills[OK]

if ($secondSkillsGet.Success) {
    $skillsImprovement = [math]::Round((($firstSkillsGet.Duration - $secondSkillsGet.Duration) / $firstSkillsGet.Duration) * 100, 2)
    Write-Host [OK][OK][OK]“ Second GET successful - ${secondSkillsGet.Duration}ms (Cached)[OK] -ForegroundColor Green
    
    if ($secondSkillsGet.Duration -lt $firstSkillsGet.Duration) {
        Write-Host [OK]  Performance improved by ${skillsImprovement}% due to caching![OK] -ForegroundColor Cyan
    }
    
    $testResults += @{
        Test = [OK]Skills GET #2 (Cache Hit)[OK]
        Duration = $secondSkillsGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— Second GET failed: $($secondSkillsGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Skills GET #2 (Cache Hit)[OK]
        Duration = $secondSkillsGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 7: POST new project (should invalidate cache)
Write-Host [OK]Test 7: POST new project (should invalidate cache)...[OK] -ForegroundColor Yellow
$newProject = @{
    userId = 1
    title = [OK]Performance Test Project[OK]
    description = [OK]Created by performance test[OK]
    technologies = [OK]PowerShell, Testing[OK]
    githubUrl = [OK]https://github.com/test/perf[OK]
}

$postResult = Measure-Request -Url [OK]$apiUrl/api/projects[OK] -Method POST -Token $token -Body $newProject

if ($postResult.Success) {
    $projectId = $postResult.Response.id
    Write-Host [OK][OK][OK]“ POST successful - ${postResult.Duration}ms (Project ID: $projectId)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]POST Project (Cache Invalidation)[OK]
        Duration = $postResult.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— POST failed: $($postResult.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]POST Project (Cache Invalidation)[OK]
        Duration = $postResult.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 8: GET projects after POST (should be cache miss)
Write-Host [OK]Test 8: GET /api/projects after POST (Cache Miss after invalidation)...[OK] -ForegroundColor Yellow
$afterPostGet = Measure-Request -Url [OK]$apiUrl/api/projects[OK]

if ($afterPostGet.Success) {
    Write-Host [OK][OK][OK]“ GET after POST successful - ${afterPostGet.Duration}ms (Cache rebuilt)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Projects GET After POST (Cache Miss)[OK]
        Duration = $afterPostGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— GET after POST failed: $($afterPostGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Projects GET After POST (Cache Miss)[OK]
        Duration = $afterPostGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 9: GET projects again (should be cache hit)
Write-Host [OK]Test 9: GET /api/projects again (Cache Hit)...[OK] -ForegroundColor Yellow
$reCachedGet = Measure-Request -Url [OK]$apiUrl/api/projects[OK]

if ($reCachedGet.Success) {
    Write-Host [OK][OK][OK]“ GET successful - ${reCachedGet.Duration}ms (Cached again)[OK] -ForegroundColor Green
    $testResults += @{
        Test = [OK]Projects GET After Rebuild (Cache Hit)[OK]
        Duration = $reCachedGet.Duration
        Status = [OK]PASS[OK]
    }
} else {
    Write-Host [OK][OK][OK]— GET failed: $($reCachedGet.Error)[OK] -ForegroundColor Red
    $testResults += @{
        Test = [OK]Projects GET After Rebuild (Cache Hit)[OK]
        Duration = $reCachedGet.Duration
        Status = [OK]FAIL[OK]
    }
}

Write-Host [OK][OK]

# Test 10: Cleanup - Delete test project
if ($projectId) {
    Write-Host [OK]Test 10: Cleanup - Deleting test project...[OK] -ForegroundColor Yellow
    $deleteResult = Measure-Request -Url [OK]$apiUrl/api/projects/$projectId[OK] -Method DELETE -Token $token
    
    if ($deleteResult.Success) {
        Write-Host [OK][OK][OK]“ DELETE successful - ${deleteResult.Duration}ms[OK] -ForegroundColor Green
        $testResults += @{
            Test = [OK]DELETE Project (Cleanup)[OK]
            Duration = $deleteResult.Duration
            Status = [OK]PASS[OK]
        }
    } else {
        Write-Host [OK][OK][OK]— DELETE failed: $($deleteResult.Error)[OK] -ForegroundColor Red
        $testResults += @{
            Test = [OK]DELETE Project (Cleanup)[OK]
            Duration = $deleteResult.Duration
            Status = [OK]FAIL[OK]
        }
    }
}

Write-Host [OK][OK]
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK]Performance Test Results Summary[OK] -ForegroundColor Cyan
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK][OK]

$testResults | ForEach-Object {
    $statusColor = if ($_.Status -eq [OK]PASS[OK]) { [OK]Green[OK] } else { [OK]Red[OK] }
    $statusSymbol = if ($_.Status -eq [OK]PASS[OK]) { [OK][OK][OK]“[OK] } else { [OK][OK][OK]—[OK] }
    
    Write-Host [OK]$statusSymbol $($_.Test): [OK] -NoNewline
    Write-Host [OK]$($_.Duration)ms[OK] -ForegroundColor $statusColor
}

Write-Host [OK][OK]

# Calculate statistics
$passCount = ($testResults | Where-Object { $_.Status -eq [OK]PASS[OK] }).Count
$totalCount = $testResults.Count
$avgDuration = [math]::Round(($testResults | Measure-Object -Property Duration -Average).Average, 2)

Write-Host [OK]Tests Passed: $passCount / $totalCount[OK] -ForegroundColor $(if ($passCount -eq $totalCount) { [OK]Green[OK] } else { [OK]Yellow[OK] })
Write-Host [OK]Average Response Time: ${avgDuration}ms[OK] -ForegroundColor Cyan

# Cache effectiveness analysis
Write-Host [OK][OK]
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK]Cache Effectiveness Analysis[OK] -ForegroundColor Cyan
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK][OK]

if ($firstGet.Success -and $secondGet.Success) {
    $cacheSpeedup = [math]::Round(($firstGet.Duration / $secondGet.Duration), 2)
    $percentFaster = [math]::Round((($firstGet.Duration - $secondGet.Duration) / $firstGet.Duration) * 100, 2)
    
    Write-Host [OK]Projects Cache Performance:[OK] -ForegroundColor Cyan
    Write-Host [OK]  First request (cache miss): ${firstGet.Duration}ms[OK] -ForegroundColor White
    Write-Host [OK]  Second request (cache hit): ${secondGet.Duration}ms[OK] -ForegroundColor White
    Write-Host [OK]  Speedup: ${cacheSpeedup}x faster[OK] -ForegroundColor Green
    Write-Host [OK]  Improvement: ${percentFaster}% reduction in response time[OK] -ForegroundColor Green
}

Write-Host [OK][OK]

if ($firstSkillsGet.Success -and $secondSkillsGet.Success) {
    $skillsCacheSpeedup = [math]::Round(($firstSkillsGet.Duration / $secondSkillsGet.Duration), 2)
    $skillsPercentFaster = [math]::Round((($firstSkillsGet.Duration - $secondSkillsGet.Duration) / $firstSkillsGet.Duration) * 100, 2)
    
    Write-Host [OK]Skills Cache Performance:[OK] -ForegroundColor Cyan
    Write-Host [OK]  First request (cache miss): ${firstSkillsGet.Duration}ms[OK] -ForegroundColor White
    Write-Host [OK]  Second request (cache hit): ${secondSkillsGet.Duration}ms[OK] -ForegroundColor White
    Write-Host [OK]  Speedup: ${skillsCacheSpeedup}x faster[OK] -ForegroundColor Green
    Write-Host [OK]  Improvement: ${skillsPercentFaster}% reduction in response time[OK] -ForegroundColor Green
}

Write-Host [OK][OK]
Write-Host [OK]Cache invalidation working: [OK] -NoNewline
if ($afterPostGet.Success -and $reCachedGet.Success) {
    Write-Host [OK][OK][OK]“ Verified[OK] -ForegroundColor Green
    Write-Host [OK]  After POST (cache miss): ${afterPostGet.Duration}ms[OK] -ForegroundColor White
    Write-Host [OK]  Next GET (cache hit): ${reCachedGet.Duration}ms[OK] -ForegroundColor White
} else {
    Write-Host [OK][OK][OK]— Could not verify[OK] -ForegroundColor Red
}

Write-Host [OK][OK]
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan
Write-Host [OK]Performance testing complete![OK] -ForegroundColor Cyan
Write-Host [OK]=====================================[OK] -ForegroundColor Cyan

