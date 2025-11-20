using System.Security.Claims;

namespace SkillSnap.Client.Services;

/// <summary>
/// Service to manage user session state across the Blazor application.
/// Stores current user information to avoid repeated authentication state checks.
/// </summary>
public class UserSessionService
{
    private string? _userId;
    private string? _email;
    private string? _fullName;
    private List<string> _roles = new();
    private bool _isAuthenticated;

    public event Action? OnChange;

    public string? UserId => _userId;
    public string? Email => _email;
    public string? FullName => _fullName;
    public IReadOnlyList<string> Roles => _roles.AsReadOnly();
    public bool IsAuthenticated => _isAuthenticated;
    public bool IsAdmin => _roles.Contains("Admin");

    /// <summary>
    /// Initialize session from authentication state claims
    /// </summary>
    public void Initialize(ClaimsPrincipal user)
    {
        if (user.Identity?.IsAuthenticated == true)
        {
            _isAuthenticated = true;
            _userId = user.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            _email = user.FindFirst(ClaimTypes.Email)?.Value;
            _fullName = user.FindFirst(ClaimTypes.Name)?.Value;
            _roles = user.FindAll(ClaimTypes.Role).Select(c => c.Value).ToList();
        }
        else
        {
            Clear();
        }
        
        NotifyStateChanged();
    }

    /// <summary>
    /// Clear session state on logout
    /// </summary>
    public void Clear()
    {
        _userId = null;
        _email = null;
        _fullName = null;
        _roles.Clear();
        _isAuthenticated = false;
        
        NotifyStateChanged();
    }

    /// <summary>
    /// Update user's full name (e.g., after profile update)
    /// </summary>
    public void UpdateFullName(string fullName)
    {
        _fullName = fullName;
        NotifyStateChanged();
    }

    private void NotifyStateChanged() => OnChange?.Invoke();
}
