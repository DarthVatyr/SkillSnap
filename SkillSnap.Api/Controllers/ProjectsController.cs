using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using SkillSnap.Api.Data;
using SkillSnap.Api.Models;
using System.Diagnostics;

namespace SkillSnap.Api.Controllers;

/// <summary>
/// API controller for managing portfolio projects with caching support.
/// Provides CRUD operations with role-based authorization and performance optimization.
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class ProjectsController : ControllerBase
{
    private readonly SkillSnapContext _context;
    private readonly IMemoryCache _cache;
    private readonly ILogger<ProjectsController> _logger;
    
    /// <summary>Cache key for all projects list</summary>
    private const string ProjectsCacheKey = "all_projects";
    
    /// <summary>Cache expiration time (5 minutes)</summary>
    private static readonly TimeSpan CacheExpiration = TimeSpan.FromMinutes(5);

    public ProjectsController(SkillSnapContext context, IMemoryCache cache, ILogger<ProjectsController> logger)
    {
        _context = context;
        _cache = cache;
        _logger = logger;
    }

    // GET: api/projects
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Project>>> GetProjects()
    {
        var stopwatch = Stopwatch.StartNew();
        
        try
        {
            // Try to get from cache first
            if (!_cache.TryGetValue(ProjectsCacheKey, out List<Project>? projects))
            {
                _logger.LogInformation("Cache miss - fetching projects from database");
                
                // Cache miss - fetch from database
                projects = await _context.Projects
                    .AsNoTracking() // No tracking needed for read-only queries
                    .ToListAsync();
                
                // Store in cache with expiration
                var cacheOptions = new MemoryCacheEntryOptions()
                    .SetAbsoluteExpiration(CacheExpiration)
                    .SetPriority(CacheItemPriority.Normal);
                
                _cache.Set(ProjectsCacheKey, projects, cacheOptions);
            }
            else
            {
                _logger.LogInformation("Cache hit - returning cached projects");
            }
            
            stopwatch.Stop();
            _logger.LogInformation($"GetProjects completed in {stopwatch.ElapsedMilliseconds}ms");
            
            return Ok(projects);
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError(ex, $"Error retrieving projects (took {stopwatch.ElapsedMilliseconds}ms)");
            return StatusCode(500, new { message = "An error occurred while retrieving projects" });
        }
    }

    // GET: api/projects/5
    [HttpGet("{id}")]
    public async Task<ActionResult<Project>> GetProject(int id)
    {
        var stopwatch = Stopwatch.StartNew();
        var cacheKey = $"project_{id}";
        
        try
        {
            // Try to get from cache first
            if (!_cache.TryGetValue(cacheKey, out Project? project))
            {
                _logger.LogInformation($"Cache miss - fetching project {id} from database");
                
                project = await _context.Projects
                    .AsNoTracking()
                    .FirstOrDefaultAsync(p => p.Id == id);

                if (project == null)
                {
                    return NotFound(new { message = $"Project with ID {id} not found" });
                }
                
                // Cache individual project
                var cacheOptions = new MemoryCacheEntryOptions()
                    .SetAbsoluteExpiration(CacheExpiration)
                    .SetPriority(CacheItemPriority.Normal);
                
                _cache.Set(cacheKey, project, cacheOptions);
            }
            else
            {
                _logger.LogInformation($"Cache hit - returning cached project {id}");
            }
            
            stopwatch.Stop();
            _logger.LogInformation($"GetProject({id}) completed in {stopwatch.ElapsedMilliseconds}ms");

            return Ok(project);
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError(ex, $"Error retrieving project {id} (took {stopwatch.ElapsedMilliseconds}ms)");
            return StatusCode(500, new { message = "An error occurred while retrieving the project" });
        }
    }

    // POST: api/projects
    [HttpPost]
    [Authorize] // Requires authentication
    public async Task<ActionResult<Project>> PostProject(Project project)
    {
        try
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            _context.Projects.Add(project);
            await _context.SaveChangesAsync();
            
            // Invalidate cache since data changed
            _cache.Remove(ProjectsCacheKey);
            _logger.LogInformation("Cache invalidated after creating project");

            return CreatedAtAction(nameof(GetProject), new { id = project.Id }, project);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating project");
            return StatusCode(500, new { message = "An error occurred while creating the project" });
        }
    }

    // PUT: api/projects/5
    [HttpPut("{id}")]
    [Authorize] // Requires authentication
    public async Task<IActionResult> PutProject(int id, Project project)
    {
        if (id != project.Id)
        {
            return BadRequest(new { message = "Project ID mismatch" });
        }

        _context.Entry(project).State = EntityState.Modified;

        try
        {
            await _context.SaveChangesAsync();
            
            // Invalidate both individual and list cache
            _cache.Remove(ProjectsCacheKey);
            _cache.Remove($"project_{id}");
            _logger.LogInformation($"Cache invalidated after updating project {id}");
            
            return NoContent();
        }
        catch (DbUpdateConcurrencyException)
        {
            if (!await ProjectExists(id))
            {
                return NotFound(new { message = $"Project with ID {id} not found" });
            }
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error updating project {id}");
            return StatusCode(500, new { message = "An error occurred while updating the project" });
        }
    }

    // DELETE: api/projects/5
    [HttpDelete("{id}")]
    [Authorize(Roles = "Admin")] // Only admins can delete
    public async Task<IActionResult> DeleteProject(int id)
    {
        try
        {
            var project = await _context.Projects.FindAsync(id);
            if (project == null)
            {
                return NotFound(new { message = $"Project with ID {id} not found" });
            }

            _context.Projects.Remove(project);
            await _context.SaveChangesAsync();
            
            // Invalidate cache since data changed
            _cache.Remove(ProjectsCacheKey);
            _cache.Remove($"project_{id}");
            _logger.LogInformation($"Cache invalidated after deleting project {id}");

            return NoContent();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error deleting project {id}");
            return StatusCode(500, new { message = "An error occurred while deleting the project" });
        }
    }

    private async Task<bool> ProjectExists(int id)
    {
        return await _context.Projects.AsNoTracking().AnyAsync(e => e.Id == id);
    }
}
