using Blazored.LocalStorage;
using Microsoft.AspNetCore.Components.Authorization;
using SkillSnap.Client.Models;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Security.Claims;

namespace SkillSnap.Client.Services;

/// <summary>
/// Service for handling user authentication including login, registration, and logout.
/// Manages JWT tokens in browser local storage and coordinates with authentication state provider.
/// </summary>
public class AuthService
{
    private readonly HttpClient _httpClient;
    private readonly ILocalStorageService _localStorage;
    private readonly AuthenticationStateProvider _authStateProvider;
    private const string ApiBaseUrl = "http://localhost:5093/api";
    private const string TokenKey = "authToken";

    public AuthService(
        HttpClient httpClient,
        ILocalStorageService localStorage,
        AuthenticationStateProvider authStateProvider)
    {
        _httpClient = httpClient;
        _localStorage = localStorage;
        _authStateProvider = authStateProvider;
    }

    public async Task<bool> LoginAsync(LoginRequest request)
    {
        try
        {
            Console.WriteLine($"Attempting login to: {ApiBaseUrl}/auth/login");
            var response = await _httpClient.PostAsJsonAsync($"{ApiBaseUrl}/auth/login", request);
            Console.WriteLine($"Login response status: {response.StatusCode}");

            if (!response.IsSuccessStatusCode)
            {
                return false;
            }

            var authResponse = await response.Content.ReadFromJsonAsync<AuthResponse>();

            if (authResponse == null || string.IsNullOrEmpty(authResponse.Token))
            {
                return false;
            }

            await _localStorage.SetItemAsync(TokenKey, authResponse.Token);
            await _localStorage.SetItemAsync("userEmail", authResponse.Email);
            await _localStorage.SetItemAsync("userFullName", authResponse.FullName);

            _httpClient.DefaultRequestHeaders.Authorization =
                new AuthenticationHeaderValue("Bearer", authResponse.Token);

            await ((CustomAuthStateProvider)_authStateProvider).NotifyUserAuthentication(authResponse.Token);

            return true;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Login error: {ex.Message}");
            return false;
        }
    }

    public async Task<bool> RegisterAsync(RegisterRequest request)
    {
        try
        {
            var response = await _httpClient.PostAsJsonAsync($"{ApiBaseUrl}/auth/register", request);

            if (!response.IsSuccessStatusCode)
            {
                var error = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"Registration failed: {error}");
                return false;
            }

            var authResponse = await response.Content.ReadFromJsonAsync<AuthResponse>();

            if (authResponse == null || string.IsNullOrEmpty(authResponse.Token))
            {
                return false;
            }

            await _localStorage.SetItemAsync(TokenKey, authResponse.Token);
            await _localStorage.SetItemAsync("userEmail", authResponse.Email);
            await _localStorage.SetItemAsync("userFullName", authResponse.FullName);

            _httpClient.DefaultRequestHeaders.Authorization =
                new AuthenticationHeaderValue("Bearer", authResponse.Token);

            await ((CustomAuthStateProvider)_authStateProvider).NotifyUserAuthentication(authResponse.Token);

            return true;
        }
        catch (Exception ex)
        {
            Console.WriteLine($"Registration error: {ex.Message}");
            return false;
        }
    }

    public async Task LogoutAsync()
    {
        await _localStorage.RemoveItemAsync(TokenKey);
        await _localStorage.RemoveItemAsync("userEmail");
        await _localStorage.RemoveItemAsync("userFullName");

        _httpClient.DefaultRequestHeaders.Authorization = null;

        await ((CustomAuthStateProvider)_authStateProvider).NotifyUserLogout();
    }

    public async Task<string?> GetTokenAsync()
    {
        return await _localStorage.GetItemAsync<string>(TokenKey);
    }
}
