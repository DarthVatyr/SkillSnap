using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;
using SkillSnap.Api.Data;
using SkillSnap.Api.Models;
using System.Diagnostics;

namespace SkillSnap.Api.Controllers;

/// <summary>
/// API controller for managing skills with caching support.
/// Provides CRUD operations with role-based authorization and performance optimization.
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class SkillsController : ControllerBase
{
    private readonly SkillSnapContext _context;
    private readonly IMemoryCache _cache;
    private readonly ILogger<SkillsController> _logger;
    
    /// <summary>Cache key for all skills list</summary>
    private const string SkillsCacheKey = "all_skills";
    
    /// <summary>Cache expiration time (5 minutes)</summary>
    private static readonly TimeSpan CacheExpiration = TimeSpan.FromMinutes(5);

    public SkillsController(SkillSnapContext context, IMemoryCache cache, ILogger<SkillsController> logger)
    {
        _context = context;
        _cache = cache;
        _logger = logger;
    }

    // GET: api/skills
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Skill>>> GetSkills()
    {
        var stopwatch = Stopwatch.StartNew();
        
        try
        {
            // Try to get from cache first
            if (!_cache.TryGetValue(SkillsCacheKey, out List<Skill>? skills))
            {
                _logger.LogInformation("Cache miss - fetching skills from database");
                
                // Cache miss - fetch from database
                skills = await _context.Skills
                    .AsNoTracking() // No tracking needed for read-only queries
                    .ToListAsync();
                
                // Store in cache with expiration
                var cacheOptions = new MemoryCacheEntryOptions()
                    .SetAbsoluteExpiration(CacheExpiration)
                    .SetPriority(CacheItemPriority.Normal);
                
                _cache.Set(SkillsCacheKey, skills, cacheOptions);
            }
            else
            {
                _logger.LogInformation("Cache hit - returning cached skills");
            }
            
            stopwatch.Stop();
            _logger.LogInformation($"GetSkills completed in {stopwatch.ElapsedMilliseconds}ms");
            
            return Ok(skills);
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError(ex, $"Error retrieving skills (took {stopwatch.ElapsedMilliseconds}ms)");
            return StatusCode(500, new { message = "An error occurred while retrieving skills" });
        }
    }

    // GET: api/skills/5
    [HttpGet("{id}")]
    public async Task<ActionResult<Skill>> GetSkill(int id)
    {
        var stopwatch = Stopwatch.StartNew();
        var cacheKey = $"skill_{id}";
        
        try
        {
            // Try to get from cache first
            if (!_cache.TryGetValue(cacheKey, out Skill? skill))
            {
                _logger.LogInformation($"Cache miss - fetching skill {id} from database");
                
                skill = await _context.Skills
                    .AsNoTracking()
                    .FirstOrDefaultAsync(s => s.Id == id);

                if (skill == null)
                {
                    return NotFound(new { message = $"Skill with ID {id} not found" });
                }
                
                // Cache individual skill
                var cacheOptions = new MemoryCacheEntryOptions()
                    .SetAbsoluteExpiration(CacheExpiration)
                    .SetPriority(CacheItemPriority.Normal);
                
                _cache.Set(cacheKey, skill, cacheOptions);
            }
            else
            {
                _logger.LogInformation($"Cache hit - returning cached skill {id}");
            }
            
            stopwatch.Stop();
            _logger.LogInformation($"GetSkill({id}) completed in {stopwatch.ElapsedMilliseconds}ms");

            return Ok(skill);
        }
        catch (Exception ex)
        {
            stopwatch.Stop();
            _logger.LogError(ex, $"Error retrieving skill {id} (took {stopwatch.ElapsedMilliseconds}ms)");
            return StatusCode(500, new { message = "An error occurred while retrieving the skill" });
        }
    }

    // POST: api/skills
    [HttpPost]
    [Authorize] // Requires authentication
    public async Task<ActionResult<Skill>> PostSkill(Skill skill)
    {
        try
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            _context.Skills.Add(skill);
            await _context.SaveChangesAsync();
            
            // Invalidate cache since data changed
            _cache.Remove(SkillsCacheKey);
            _logger.LogInformation("Cache invalidated after creating skill");

            return CreatedAtAction(nameof(GetSkill), new { id = skill.Id }, skill);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error creating skill");
            return StatusCode(500, new { message = "An error occurred while creating the skill" });
        }
    }

    // PUT: api/skills/5
    [HttpPut("{id}")]
    [Authorize] // Requires authentication
    public async Task<IActionResult> PutSkill(int id, Skill skill)
    {
        if (id != skill.Id)
        {
            return BadRequest(new { message = "Skill ID mismatch" });
        }

        _context.Entry(skill).State = EntityState.Modified;

        try
        {
            await _context.SaveChangesAsync();
            
            // Invalidate both individual and list cache
            _cache.Remove(SkillsCacheKey);
            _cache.Remove($"skill_{id}");
            _logger.LogInformation($"Cache invalidated after updating skill {id}");
            
            return NoContent();
        }
        catch (DbUpdateConcurrencyException)
        {
            if (!await SkillExists(id))
            {
                return NotFound(new { message = $"Skill with ID {id} not found" });
            }
            throw;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error updating skill {id}");
            return StatusCode(500, new { message = "An error occurred while updating the skill" });
        }
    }

    // DELETE: api/skills/5
    [HttpDelete("{id}")]
    [Authorize(Roles = "Admin")] // Only admins can delete
    public async Task<IActionResult> DeleteSkill(int id)
    {
        try
        {
            var skill = await _context.Skills.FindAsync(id);
            if (skill == null)
            {
                return NotFound(new { message = $"Skill with ID {id} not found" });
            }

            _context.Skills.Remove(skill);
            await _context.SaveChangesAsync();
            
            // Invalidate cache since data changed
            _cache.Remove(SkillsCacheKey);
            _cache.Remove($"skill_{id}");
            _logger.LogInformation($"Cache invalidated after deleting skill {id}");

            return NoContent();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, $"Error deleting skill {id}");
            return StatusCode(500, new { message = "An error occurred while deleting the skill" });
        }
    }

    private async Task<bool> SkillExists(int id)
    {
        return await _context.Skills.AsNoTracking().AnyAsync(e => e.Id == id);
    }
}
