using System.Net.Http.Json;
using SkillSnap.Client.Models;

namespace SkillSnap.Client.Services;

public class SkillService
{
    private readonly HttpClient _httpClient;
    private const string ApiBaseUrl = "http://localhost:5093/api";

    public SkillService(HttpClient httpClient)
    {
        _httpClient = httpClient;
    }

    public async Task<List<Skill>> GetSkillsAsync()
    {
        try
        {
            var skills = await _httpClient.GetFromJsonAsync<List<Skill>>($"{ApiBaseUrl}/skills");
            return skills ?? new List<Skill>();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error fetching skills: {ex.Message}");
            return new List<Skill>();
        }
    }

    public async Task<Skill?> GetSkillAsync(int id)
    {
        try
        {
            return await _httpClient.GetFromJsonAsync<Skill>($"{ApiBaseUrl}/skills/{id}");
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error fetching skill: {ex.Message}");
            return null;
        }
    }

    public async Task<Skill?> AddSkillAsync(Skill skill)
    {
        try
        {
            var response = await _httpClient.PostAsJsonAsync($"{ApiBaseUrl}/skills", skill);
            response.EnsureSuccessStatusCode();
            return await response.Content.ReadFromJsonAsync<Skill>();
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error adding skill: {ex.Message}");
            return null;
        }
    }

    public async Task<bool> UpdateSkillAsync(int id, Skill skill)
    {
        try
        {
            var response = await _httpClient.PutAsJsonAsync($"{ApiBaseUrl}/skills/{id}", skill);
            return response.IsSuccessStatusCode;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error updating skill: {ex.Message}");
            return false;
        }
    }

    public async Task<bool> DeleteSkillAsync(int id)
    {
        try
        {
            var response = await _httpClient.DeleteAsync($"{ApiBaseUrl}/skills/{id}");
            return response.IsSuccessStatusCode;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Error deleting skill: {ex.Message}");
            return false;
        }
    }
}
