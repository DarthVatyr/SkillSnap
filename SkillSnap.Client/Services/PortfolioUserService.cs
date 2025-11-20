using System.Net.Http.Json;
using SkillSnap.Client.Models;

namespace SkillSnap.Client.Services;

public class PortfolioUserService
{
    private readonly HttpClient _httpClient;
    private const string ApiBaseUrl = "http://localhost:5093/api";

    public PortfolioUserService(HttpClient httpClient)
    {
        _httpClient = httpClient;
    }

    public async Task<List<PortfolioUser>> GetPortfolioUsersAsync()
    {
        try
        {
            var users = await _httpClient.GetFromJsonAsync<List<PortfolioUser>>($"{ApiBaseUrl}/portfoliousers");
            return users ?? new List<PortfolioUser>();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error fetching portfolio users: {ex.Message}");
            return new List<PortfolioUser>();
        }
    }

    public async Task<PortfolioUser?> GetPortfolioUserAsync(int id)
    {
        try
        {
            return await _httpClient.GetFromJsonAsync<PortfolioUser>($"{ApiBaseUrl}/portfoliousers/{id}");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error fetching portfolio user: {ex.Message}");
            return null;
        }
    }

    public async Task<PortfolioUser?> AddPortfolioUserAsync(PortfolioUser user)
    {
        try
        {
            var response = await _httpClient.PostAsJsonAsync($"{ApiBaseUrl}/portfoliousers", user);
            response.EnsureSuccessStatusCode();
            return await response.Content.ReadFromJsonAsync<PortfolioUser>();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error adding portfolio user: {ex.Message}");
            return null;
        }
    }

    public async Task<bool> UpdatePortfolioUserAsync(int id, PortfolioUser user)
    {
        try
        {
            var response = await _httpClient.PutAsJsonAsync($"{ApiBaseUrl}/portfoliousers/{id}", user);
            return response.IsSuccessStatusCode;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error updating portfolio user: {ex.Message}");
            return false;
        }
    }

    public async Task<bool> DeletePortfolioUserAsync(int id)
    {
        try
        {
            var response = await _httpClient.DeleteAsync($"{ApiBaseUrl}/portfoliousers/{id}");
            return response.IsSuccessStatusCode;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error deleting portfolio user: {ex.Message}");
            return false;
        }
    }
}
