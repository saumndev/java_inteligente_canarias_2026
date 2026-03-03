# Command: gh-orgs
# Description: Lists all teams for a GitHub user with repository count
# Usage: ./gh-orgs.ps1 -Username "AlbertoBasalo" -Token $env:GITHUB_TOKEN

param(
    [Parameter(Mandatory=$true)]
    [string]$Username,
    
    [Parameter(Mandatory=$true)]
    [string]$Token
)

$headers = @{
    "Authorization" = "Bearer $Token"
    "Accept" = "application/vnd.github+json"
    "X-GitHub-Api-Version" = "2022-11-28"
}

Write-Host "Fetching teams for user: $Username" -ForegroundColor Cyan

# Get user teams
$teamsUrl = "https://api.github.com/user/teams"
$teamsResponse = Invoke-RestMethod -Uri $teamsUrl -Headers $headers

if ($teamsResponse.Count -eq 0) {
    Write-Host "No teams found for user $Username" -ForegroundColor Yellow
    exit 0
}

Write-Host "`nTeams for $Username`:" -ForegroundColor Green
Write-Host "==========================================`n"

foreach ($team in $teamsResponse) {
    $orgName = $team.organization.login
    $teamName = $team.name
    $teamSlug = $team.slug
    $description = $team.description ?? "N/A"
    
    # Get public repositories for this team/org
    $reposUrl = "https://api.github.com/orgs/$orgName/repos?type=public&per_page=100"
    $reposResponse = Invoke-RestMethod -Uri $reposUrl -Headers $headers
    $publicRepoCount = $reposResponse.Count
    
    Write-Host "Organization: $orgName"
    Write-Host "Team: $teamName"
    Write-Host "Description: $description"
    Write-Host "Public Repositories: $publicRepoCount"
    Write-Host "------------------------------------------"
}

Write-Host "`nFetch completed successfully!" -ForegroundColor Green
