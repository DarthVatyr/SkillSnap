using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkillSnap.Api.Data;
using SkillSnap.Api.Models;

namespace SkillSnap.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class SeedController : ControllerBase
{
    private readonly SkillSnapContext _context;

    public SeedController(SkillSnapContext context)
    {
        _context = context;
    }

    [HttpPost]
    public async Task<IActionResult> SeedData()
    {
        // Check if data already exists
        if (await _context.PortfolioUsers.AnyAsync())
        {
            return Ok(new { message = "Database already contains data." });
        }

        // Create a sample user
        var user = new PortfolioUser
        {
            Name = "Alex Johnson",
            Bio = "Full-stack developer passionate about building modern web applications with .NET and Blazor.",
            ProfileImageUrl = "https://ui-avatars.com/api/?name=Alex+Johnson&size=200&background=0D8ABC&color=fff"
        };

        _context.PortfolioUsers.Add(user);
        await _context.SaveChangesAsync();

        // Create sample projects
        var projects = new List<Project>
        {
            new Project
            {
                Title = "E-Commerce Platform",
                Description = "A full-featured online shopping platform built with ASP.NET Core and React. Features include product catalog, shopping cart, and payment integration.",
                ImageUrl = "https://images.unsplash.com/photo-1557821552-17105176677c?w=400&h=300&fit=crop",
                PortfolioUserId = user.Id
            },
            new Project
            {
                Title = "Task Management App",
                Description = "A collaborative task management application using Blazor WebAssembly and SignalR for real-time updates.",
                ImageUrl = "https://images.unsplash.com/photo-1454165804606-c3d57bc86b40?w=400&h=300&fit=crop",
                PortfolioUserId = user.Id
            },
            new Project
            {
                Title = "Weather Dashboard",
                Description = "Real-time weather tracking dashboard with interactive maps and forecasts using OpenWeather API.",
                ImageUrl = "https://images.unsplash.com/photo-1592210454359-9043f067919b?w=400&h=300&fit=crop",
                PortfolioUserId = user.Id
            }
        };

        _context.Projects.AddRange(projects);

        // Create sample skills
        var skills = new List<Skill>
        {
            new Skill { Name = "C#", Level = "Expert", PortfolioUserId = user.Id },
            new Skill { Name = "ASP.NET Core", Level = "Expert", PortfolioUserId = user.Id },
            new Skill { Name = "Blazor", Level = "Advanced", PortfolioUserId = user.Id },
            new Skill { Name = "Entity Framework Core", Level = "Advanced", PortfolioUserId = user.Id },
            new Skill { Name = "SQL", Level = "Advanced", PortfolioUserId = user.Id },
            new Skill { Name = "JavaScript", Level = "Intermediate", PortfolioUserId = user.Id },
            new Skill { Name = "React", Level = "Intermediate", PortfolioUserId = user.Id },
            new Skill { Name = "Docker", Level = "Intermediate", PortfolioUserId = user.Id },
            new Skill { Name = "Azure", Level = "Beginner", PortfolioUserId = user.Id }
        };

        _context.Skills.AddRange(skills);
        await _context.SaveChangesAsync();

        return Ok(new { message = "Sample data seeded successfully!", userId = user.Id });
    }
}
