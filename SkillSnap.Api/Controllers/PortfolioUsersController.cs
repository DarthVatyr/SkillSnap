using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkillSnap.Api.Data;
using SkillSnap.Api.Models;

namespace SkillSnap.Api.Controllers;

[ApiController]
[Route("api/[controller]")]
public class PortfolioUsersController : ControllerBase
{
    private readonly SkillSnapContext _context;

    public PortfolioUsersController(SkillSnapContext context)
    {
        _context = context;
    }

    // GET: api/portfoliousers
    [HttpGet]
    public async Task<ActionResult<IEnumerable<PortfolioUser>>> GetPortfolioUsers()
    {
        try
        {
            var users = await _context.PortfolioUsers
                .Include(u => u.Projects)
                .Include(u => u.Skills)
                .ToListAsync();
            
            return Ok(users);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error retrieving portfolio users: {ex.Message}");
            return StatusCode(500, new { message = "An error occurred while retrieving portfolio users" });
        }
    }

    // GET: api/portfoliousers/5
    [HttpGet("{id}")]
    public async Task<ActionResult<PortfolioUser>> GetPortfolioUser(int id)
    {
        try
        {
            var user = await _context.PortfolioUsers
                .Include(u => u.Projects)
                .Include(u => u.Skills)
                .FirstOrDefaultAsync(u => u.Id == id);

            if (user == null)
            {
                return NotFound(new { message = $"User with ID {id} not found" });
            }

            return Ok(user);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error retrieving portfolio user {id}: {ex.Message}");
            return StatusCode(500, new { message = "An error occurred while retrieving the portfolio user" });
        }
    }

    // POST: api/portfoliousers
    [HttpPost]
    [Authorize] // Requires authentication to create portfolio users
    public async Task<ActionResult<PortfolioUser>> PostPortfolioUser(PortfolioUser user)
    {
        try
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(ModelState);
            }

            _context.PortfolioUsers.Add(user);
            await _context.SaveChangesAsync();

            return CreatedAtAction(nameof(GetPortfolioUser), new { id = user.Id }, user);
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error creating portfolio user: {ex.Message}");
            return StatusCode(500, new { message = "An error occurred while creating the portfolio user" });
        }
    }

    // PUT: api/portfoliousers/5
    [HttpPut("{id}")]
    [Authorize] // Requires authentication to update portfolio users
    public async Task<IActionResult> PutPortfolioUser(int id, PortfolioUser user)
    {
        if (id != user.Id)
        {
            return BadRequest(new { message = "User ID mismatch" });
        }

        _context.Entry(user).State = EntityState.Modified;

        try
        {
            await _context.SaveChangesAsync();
            return NoContent();
        }
        catch (DbUpdateConcurrencyException)
        {
            if (!await PortfolioUserExists(id))
            {
                return NotFound(new { message = $"User with ID {id} not found" });
            }
            throw;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error updating portfolio user {id}: {ex.Message}");
            return StatusCode(500, new { message = "An error occurred while updating the portfolio user" });
        }
    }

    // DELETE: api/portfoliousers/5
    [HttpDelete("{id}")]
    [Authorize(Roles = "Admin")] // Only admins can delete portfolio users
    public async Task<IActionResult> DeletePortfolioUser(int id)
    {
        try
        {
            var user = await _context.PortfolioUsers.FindAsync(id);
            if (user == null)
            {
                return NotFound(new { message = $"User with ID {id} not found" });
            }

            _context.PortfolioUsers.Remove(user);
            await _context.SaveChangesAsync();

            return NoContent();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error deleting portfolio user {id}: {ex.Message}");
            return StatusCode(500, new { message = "An error occurred while deleting the portfolio user" });
        }
    }

    private async Task<bool> PortfolioUserExists(int id)
    {
        return await _context.PortfolioUsers.AnyAsync(e => e.Id == id);
    }
}
