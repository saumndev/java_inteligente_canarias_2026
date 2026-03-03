#!/bin/bash
# Command: gh-orgs
# Description: Lists all teams for a GitHub user with repository count
# Usage: ./gh-orgs.sh -u "AlbertoBasalo" -t $GITHUB_TOKEN

USERNAME=""
TOKEN=""

while getopts "u:t:" opt; do
    case $opt in
        u) USERNAME="$OPTARG" ;;
        t) TOKEN="$OPTARG" ;;
        *) echo "Usage: $0 -u USERNAME -t TOKEN"; exit 1 ;;
    esac
done

if [ -z "$USERNAME" ] || [ -z "$TOKEN" ]; then
    echo "Error: Username and Token are required"
    echo "Usage: $0 -u USERNAME -t TOKEN"
    exit 1
fi

echo "Fetching teams for user: $USERNAME"

# Get user teams
TEAMS=$(curl -s -H "Authorization: Bearer $TOKEN" \
    -H "Accept: application/vnd.github+json" \
    -H "X-GitHub-Api-Version: 2022-11-28" \
    "https://api.github.com/user/teams")

if [ -z "$TEAMS" ] || [ "$(echo "$TEAMS" | jq 'length')" -eq 0 ]; then
    echo "No teams found for user $USERNAME"
    exit 0
fi

echo ""
echo "Teams for $USERNAME:"
echo "=========================================="
echo ""

echo "$TEAMS" | jq -r '.[] | 
    "Organization: \(.organization.login)\n" +
    "Team: \(.name)\n" +
    "Description: \(.description // "N/A")\n" +
    "------------------------------------------"' | while IFS= read -r line; do
    
    if [[ $line == Organization:* ]]; then
        ORG=$(echo "$line" | sed 's/Organization: //')
        echo "$line"
    elif [[ $line == Team:* ]]; then
        echo "$line"
    elif [[ $line == Description:* ]]; then
        echo "$line"
        # Get public repository count for the organization
        REPO_COUNT=$(curl -s -H "Authorization: Bearer $TOKEN" \
            -H "Accept: application/vnd.github+json" \
            -H "X-GitHub-Api-Version: 2022-11-28" \
            "https://api.github.com/orgs/$ORG/repos?type=public&per_page=1" \
            -I | grep -i "link:" | grep -o 'page=\([0-9]*\)' | tail -1 | grep -o '[0-9]*')
        
        if [ -z "$REPO_COUNT" ]; then
            REPO_COUNT=$(curl -s -H "Authorization: Bearer $TOKEN" \
                -H "Accept: application/vnd.github+json" \
                -H "X-GitHub-Api-Version: 2022-11-28" \
                "https://api.github.com/orgs/$ORG/repos?type=public&per_page=100" | jq 'length')
        fi
        
        echo "Public Repositories: $REPO_COUNT"
    else
        echo "$line"
    fi
done

echo ""
echo "Fetch completed successfully!"
