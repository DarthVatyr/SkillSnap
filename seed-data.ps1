# Seed more data to test caching performance with larger datasets

$apiUrl = "http://localhost:5093"

Write-Host "Logging in as admin..." -ForegroundColor Cyan
$loginBody = @{
    email = "admin@skillsnap.com"
    password = "Admin@123"
} | ConvertTo-Json

$loginResponse = Invoke-RestMethod -Uri "$apiUrl/api/auth/login" -Method POST -Headers @{"Content-Type"="application/json"} -Body $loginBody
$token = $loginResponse.token

Write-Host "Token obtained. Adding test data..." -ForegroundColor Green
Write-Host ""

# Add 50 projects
Write-Host "Adding 50 projects..." -ForegroundColor Yellow
for ($i = 1; $i -le 50; $i++) {
    $project = @{
        portfolioUserId = 1
        title = "Test Project $i"
        description = "This is a test project number $i created to demonstrate caching performance improvements"
        imageUrl = "https://via.placeholder.com/300x200?text=Project+$i"
    } | ConvertTo-Json
    
    try {
        Invoke-RestMethod -Uri "$apiUrl/api/projects" -Method POST -Headers @{"Content-Type"="application/json";"Authorization"="Bearer $token"} -Body $project | Out-Null
        Write-Host "  Created project $i" -ForegroundColor Gray
    } catch {
        Write-Host "  Failed to create project $i" -ForegroundColor Red
    }
}

Write-Host ""

# Add 30 skills
Write-Host "Adding 30 skills..." -ForegroundColor Yellow
$skillLevels = @("Beginner", "Intermediate", "Advanced", "Expert")
$skillNames = @(
    "JavaScript", "TypeScript", "Python", "Java", "C#", "Go", "Rust", "Ruby", "PHP", "Swift",
    "React", "Angular", "Vue", "Node.js", "Django", "Flask", "Spring Boot", "ASP.NET", "Express", "FastAPI",
    "PostgreSQL", "MongoDB", "Redis", "Docker", "Kubernetes", "AWS", "Azure", "Git", "CI/CD", "TDD"
)

for ($i = 0; $i -lt 30; $i++) {
    $skill = @{
        portfolioUserId = 1
        name = $skillNames[$i]
        level = $skillLevels[$i % 4]
    } | ConvertTo-Json
    
    try {
        Invoke-RestMethod -Uri "$apiUrl/api/skills" -Method POST -Headers @{"Content-Type"="application/json";"Authorization"="Bearer $token"} -Body $skill | Out-Null
        Write-Host "  Created skill: $($skillNames[$i])" -ForegroundColor Gray
    } catch {
        Write-Host "  Failed to create skill: $($skillNames[$i])" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "Data seeding complete!" -ForegroundColor Green
Write-Host "Run .\test-perf.ps1 to see the caching performance improvement" -ForegroundColor Cyan
