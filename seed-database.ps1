# PowerShell script to seed the SkillSnap database
# Run this script after starting the API server

Write-Host "SkillSnap Database Seeding Script" -ForegroundColor Cyan
Write-Host "=================================" -ForegroundColor Cyan
Write-Host ""

# Check if the API is running
$apiUrl = "http://localhost:5093/api/seed"

try {
    Write-Host "Attempting to seed the database..." -ForegroundColor Yellow
    $response = Invoke-RestMethod -Uri $apiUrl -Method POST -ErrorAction Stop
    
    Write-Host ""
    Write-Host "Success!" -ForegroundColor Green
    Write-Host "Message: $($response.message)" -ForegroundColor Green
    
    if ($response.userId) {
        Write-Host "User ID: $($response.userId)" -ForegroundColor Green
    }
}
catch {
    Write-Host ""
    Write-Host "Error: Could not connect to the API" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please make sure the API is running:" -ForegroundColor Yellow
    Write-Host "  1. Open a terminal" -ForegroundColor White
    Write-Host "  2. Navigate to SkillSnap.Api folder" -ForegroundColor White
    Write-Host "  3. Run: dotnet run" -ForegroundColor White
    Write-Host ""
    Write-Host "Then run this script again." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Error details: $($_.Exception.Message)" -ForegroundColor DarkGray
}

Write-Host ""
