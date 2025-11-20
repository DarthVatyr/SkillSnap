# SkillSnap - Portfolio and Project Tracker

A full-stack portfolio and project tracking application built with ASP.NET Core Web API and Blazor WebAssembly.

## Project Structure

- **SkillSnap.Api** - ASP.NET Core Web API backend with Entity Framework Core and SQLite
- **SkillSnap.Client** - Blazor WebAssembly frontend application

## Technologies Used

- .NET 9.0
- ASP.NET Core Web API
- Blazor WebAssembly
- Entity Framework Core
- SQLite Database
- ASP.NET Core Identity
- JWT Bearer Authentication
- RESTful API with CRUD operations
- Dependency Injection
- HttpClient for API communication
- Blazored.LocalStorage for token management
- In-Memory Caching for performance optimization
- Scoped state management services

## Getting Started

### Prerequisites

- .NET 9.0 SDK or later
- A code editor (Visual Studio, VS Code, Rider, etc.)

### Running the Application

#### 1. Start the API

Open a terminal in the `SkillSnap.Api` folder and run:

```powershell
cd SkillSnap.Api
dotnet run
```

The API will start on `http://localhost:5093`

#### 2. Seed the Database

With the API running, open a new terminal window and run:

```powershell
Invoke-RestMethod -Uri "http://localhost:5093/api/seed" -Method POST
```

Or use the provided seed script:

```powershell
.\seed-database.ps1
```

This will populate the database with sample data including:
- A sample portfolio user (Alex Johnson)
- 3 sample projects
- 9 sample skills with different proficiency levels

#### 3. Start the Blazor Client

Open a terminal in the `SkillSnap.Client` folder and run:

```powershell
cd SkillSnap.Client
dotnet run
```

The client will start on `http://localhost:5038`

### Viewing the Application

Navigate to:
- **Home Page**: `http://localhost:5038`
- **Portfolio Page**: `http://localhost:5038/portfolio`
- **Login Page**: `http://localhost:5038/login`
- **Register Page**: `http://localhost:5038/register`

### Default Admin Account

The application seeds a default administrator account:
- **Email**: `admin@skillsnap.com`
- **Password**: `Admin@123`

This account has full administrative privileges including the ability to delete projects and skills.

## Database

The application uses SQLite with the following schema:

### PortfolioUser
- Id (int, primary key)
- Name (string)
- Bio (string)
- ProfileImageUrl (string)

### Project
- Id (int, primary key)
- Title (string)
- Description (string)
- ImageUrl (string)
- PortfolioUserId (int, foreign key)

### Skill
- Id (int, primary key)
- Name (string)
- Level (string)
- PortfolioUserId (int, foreign key)

## Blazor Components

The application includes three reusable Blazor components connected to the API:

1. **ProfileCard.razor** - Displays user profile with name, bio, and profile image (fetched from API)
2. **ProjectList.razor** - Shows projects in a responsive grid layout with:
   - Loading states and error handling
   - **Add Project** button (authenticated users only)
   - **Edit** buttons on each project (authenticated users only)
   - **Delete** buttons (Admin role only)
   - Modal form for creating/editing projects
3. **SkillTags.razor** - Displays skills as color-coded tags with:
   - Color-coded proficiency levels (Beginner, Intermediate, Advanced, Expert)
   - **Add Skill** button (authenticated users only)
   - **Edit** buttons on each skill (authenticated users only)
   - **Delete** buttons (Admin role only)
   - Modal form for creating/editing skills

### UI Authorization

The UI dynamically shows/hides functionality based on authentication state:
- **Logged Out**: View-only mode - can see all projects and skills
- **Logged In (Regular User)**: Can add and edit projects/skills
- **Logged In (Admin)**: Full permissions including delete operations

### Component Usage

The Portfolio page automatically loads data from the API:

```razor
@page "/portfolio"

<ProfileCard UserId="1" />
<ProjectList />
<SkillTags />
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register a new user (requires email, password, full name)
- `POST /api/auth/login` - Login with credentials (returns JWT token)

### Projects
- `GET /api/projects` - Get all projects (public)
- `GET /api/projects/{id}` - Get project by ID (public)
- `POST /api/projects` - Create new project (requires authentication)
- `PUT /api/projects/{id}` - Update project (requires authentication)
- `DELETE /api/projects/{id}` - Delete project (requires Admin role)

### Skills
- `GET /api/skills` - Get all skills (public)
- `GET /api/skills/{id}` - Get skill by ID (public)
- `POST /api/skills` - Create new skill (requires authentication)
- `PUT /api/skills/{id}` - Update skill (requires authentication)
- `DELETE /api/skills/{id}` - Delete skill (requires Admin role)

### Portfolio Users
- `GET /api/portfoliousers` - Get all users
- `GET /api/portfoliousers/{id}` - Get user by ID
- `POST /api/portfoliousers` - Create new user
- `PUT /api/portfoliousers/{id}` - Update user
- `DELETE /api/portfoliousers/{id}` - Delete user

## Services

The Blazor client uses the following services:

### Data Services
1. **PortfolioUserService** - Manages portfolio user data
2. **ProjectService** - Manages project data
3. **SkillService** - Manages skill data

### Authentication Services
4. **AuthService** - Handles user registration, login, and logout with JWT tokens
5. **CustomAuthStateProvider** - Manages authentication state and token persistence
6. **UserSessionService** - Centralized state management for user information (ID, email, name, roles)

All services include error handling and are registered via dependency injection.

## Performance Features

### API Caching (Part 4)
The API implements in-memory caching to improve performance:
- **Cache Duration**: 5 minutes for all GET requests
- **Cache Invalidation**: Automatic on POST/PUT/DELETE operations
- **Performance Logging**: Stopwatch timing and cache hit/miss tracking
- **Query Optimization**: AsNoTracking() for read-only operations

**Cache Keys:**
- `all_projects` - List of all projects
- `all_skills` - List of all skills  
- `project_{id}` - Individual projects
- `skill_{id}` - Individual skills

### Performance Testing

Run the comprehensive performance test suite:

```powershell
.\test-perf.ps1
```

This tests:
- Cache miss vs cache hit response times
- Cache invalidation on data changes
- Full CRUD cycle performance
- Average response times

Expected results: 50-100% performance improvement on cached requests.

### Client State Management
The Blazor client uses `UserSessionService` to maintain user state across components without repeated authentication checks.

## Development

### Database Migrations

To create a new migration:

```powershell
cd SkillSnap.Api
dotnet ef migrations add MigrationName
```

To update the database:

```powershell
dotnet ef database update
```

### Building for Production

```powershell
# Build the API
cd SkillSnap.Api
dotnet build -c Release

# Build the Client
cd SkillSnap.Client
dotnet build -c Release
```

## Future Enhancements (Part 5)

Parts 1-4 of the capstone project are complete. Future activities will add:

- **Part 5**: Advanced features and debugging

### Completed:
- ✅ **Part 1**: Application framework with data models and static components
- ✅ **Part 2**: API integration with CRUD operations and data binding
- ✅ **Part 3**: Authentication and authorization with JWT and ASP.NET Identity
- ✅ **Part 4**: Performance optimization with caching and state management

## License

This is a learning project created as part of a capstone activity.
