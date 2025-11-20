# SkillSnap Quick Start Guide

## 🚀 Getting Started in 3 Steps

### Step 1: Start the API Server

Open a terminal and run:

```powershell
cd SkillSnap.Api
dotnet run
```

✅ The API will start at: `http://localhost:5093`

You should see output like:
```
info: Microsoft.Hosting.Lifetime[14]
      Now listening on: http://localhost:5093
info: Microsoft.Hosting.Lifetime[0]
      Application started. Press Ctrl+C to shut down.
```

**Keep this terminal open!**

---

### Step 2: Seed the Database

Open a **NEW** terminal window and run:

```powershell
# Make sure you're in the SkillSnap root directory
.\seed-database.ps1
```

Or use this manual command:
```powershell
Invoke-RestMethod -Uri "http://localhost:5093/api/seed" -Method POST
```

✅ You should see a success message:
```
Success!
Message: Sample data seeded successfully!
User ID: 1
```

---

### Step 3: Start the Blazor Client

In another **NEW** terminal window, run:

```powershell
cd SkillSnap.Client
dotnet run
```

✅ The client will start at: `http://localhost:5038`

---

### Step 4: View Your Portfolio

Open your browser and navigate to:

📱 **http://localhost:5038/portfolio**

You should see:
- ✅ Alex Johnson's profile card
- ✅ 3 sample projects in a grid
- ✅ 9 skills displayed as color-coded tags

---

## 🎯 What You Should See

### Portfolio Page Features:

1. **Profile Card**
   - Circular profile image
   - Name: "Alex Johnson"
   - Bio describing full-stack development experience

2. **Project List**
   - E-Commerce Platform
   - Task Management App
   - Weather Dashboard
   - Each with image, title, and description

3. **Skill Tags**
   - Color-coded by proficiency:
     - 🟣 Purple = Expert (C#, ASP.NET Core)
     - 🔴 Pink = Advanced (Blazor, EF Core, SQL)
     - 🔵 Blue = Intermediate (JavaScript, React, Docker)
     - 🟢 Green = Beginner (Azure)

---

## 🛠️ Troubleshooting

### API won't start
- Make sure no other application is using port 5093
- Check that you're in the `SkillSnap.Api` directory
- Verify .NET 9.0 SDK is installed: `dotnet --version`

### Seed script fails
- Make sure the API is running first (Step 1)
- Check that the API is responding at http://localhost:5093
- Try the manual command instead of the script

### Client won't start
- Make sure no other application is using port 5038
- Check that you're in the `SkillSnap.Client` directory
- Try building first: `dotnet build`

### Components not showing
- Make sure you navigated to `/portfolio` not just the home page
- Check the browser console for errors (F12)
- Verify the navigation menu shows "Portfolio" link

---

## 📁 Project Files Overview

```
SkillSnap/
├── 📄 README.md                    ← Full documentation
├── 📄 PROJECT_SUMMARY.md           ← Detailed summary of what was built
├── 📄 QUICK_START.md               ← This file
├── 📄 seed-database.ps1            ← Database seeding script
├── 📂 SkillSnap.Api/               ← Backend API
│   ├── 📂 Controllers/
│   │   └── SeedController.cs       ← Endpoint to seed data
│   ├── 📂 Data/
│   │   └── SkillSnapContext.cs     ← EF Core DbContext
│   ├── 📂 Models/
│   │   ├── PortfolioUser.cs        ← User model
│   │   ├── Project.cs              ← Project model
│   │   └── Skill.cs                ← Skill model
│   └── 🗄️ skillsnap.db             ← SQLite database
└── 📂 SkillSnap.Client/            ← Frontend Blazor app
    ├── 📂 Components/
    │   ├── ProfileCard.razor       ← Profile display component
    │   ├── ProjectList.razor       ← Projects grid component
    │   └── SkillTags.razor         ← Skills tags component
    └── 📂 Pages/
        └── Portfolio.razor         ← Main portfolio page
```

---

## ✅ Verification Checklist

Make sure you can see all of these:

- [ ] API running on port 5093
- [ ] Database seeded with sample data
- [ ] Client running on port 5151
- [ ] Portfolio page loads at /portfolio
- [ ] Profile card shows Alex Johnson
- [ ] 3 projects displayed in grid
- [ ] 9 skills shown as colored tags
- [ ] Navigation menu has "Portfolio" link

---

## 🎓 What You've Built

**Congratulations!** You've successfully created:

✅ A full-stack ASP.NET Core + Blazor application  
✅ SQLite database with Entity Framework Core  
✅ Three related data models with proper relationships  
✅ RESTful API with full CRUD operations for all entities  
✅ CORS-enabled API for cross-origin requests  
✅ Three Blazor services for API communication  
✅ Three reusable Blazor components connected to live data  
✅ Responsive, professional UI design with loading & error states  
✅ Dependency injection throughout the application  

**You're ready for Part 3!** 🎉

---

## 📚 Additional Resources

- **README.md** - Complete documentation and features
- **PROJECT_SUMMARY.md** - Detailed breakdown of Parts 1 & 2
- **TESTING_GUIDE.md** - Comprehensive testing instructions for Part 2
- **Microsoft Learn** - [Blazor Documentation](https://learn.microsoft.com/aspnet/core/blazor)
- **Microsoft Learn** - [EF Core Documentation](https://learn.microsoft.com/ef/core)

---

**Need Help?** Check the main README.md file for more detailed information about each component.
