"""
In this script, we will scrape the Spotify API to retrieve information about a specific artist.

We want to gather the following information:
- Artist Name
- Genres
- Popularity
- Followers
- Related Artists
- Top Tracks

Of the top tracks, we will also extract:
- Track Name
- Album Name
- Track Popularity
- Track Duration (in milliseconds)
- Other attributes like explicit content, danceability, energy, valence, and acousticness.
"""

import requests
import pandas as pd
import json
from pprint import pprint
from typing import List, Dict, Any


def get_spotify_access_token(client_id: str, client_secret: str) -> str:
    """
    Fetches an access token from Spotify API using client credentials.

    Parameters:
        client_id (str): Spotify API client ID.
        client_secret (str): Spotify API client secret.

    Returns:
        str: Access token for Spotify API.
    """
    auth_url = "https://accounts.spotify.com/api/token"
    headers = {
        "Content-Type": "application/x-www-form-urlencoded"
    }
    data = {
        "grant_type": "client_credentials"
    }
    response = requests.post(auth_url, headers=headers, data=data, auth=(client_id, client_secret))

    if response.status_code != 200:
        raise Exception(f"Error fetching access token: {response.status_code} - {response.text}")

    return response.json()['access_token']


def get_artist_info(artist_name: str, access_token: str) -> Dict[str, Any]:
    """
    Fetches artist information from Spotify API.

    Parameters:
        artist_name (str): Name of the artist to search for.
        access_token (str): Spotify API access token.

    Returns:
        Dict[str, Any]: Artist information including name, genres, popularity, followers,
                        related artists, and top tracks.
    """
    headers = {
        "Authorization": f"Bearer {access_token}"
    }

    # Search for the artist
    search_url = f"https://api.spotify.com/v1/search?q={artist_name}&type=artist"
    response = requests.get(search_url, headers=headers)

    if response.status_code != 200:
        raise Exception(f"Error fetching artist: {response.status_code} - {response.text}")

    search_results = response.json()

    if not search_results['artists']['items']:
        raise Exception("Artist not found.")

    artist = search_results['artists']['items'][0]

    # Get artist ID
    artist_id = artist['id']

    # Fetch artist details
    artist_details_url = f"https://api.spotify.com/v1/artists/{artist_id}"
    artist_details_response = requests.get(artist_details_url, headers=headers)

    if artist_details_response.status_code != 200:
        raise Exception(f"Error fetching artist details: {artist_details_response.status_code} - {artist_details_response.text}")

    artist_info = artist_details_response.json()
    pprint(artist_info)

    # Fetch related artists
    related_artists_url = f"https://api.spotify.com/v1/artists/{artist_id}/related-artists"
    related_artists_response = requests.get(related_artists_url, headers=headers)

    if related_artists_response.status_code != 200:
        raise Exception(f"Error fetching related artists: {related_artists_response.status_code} - {related_artists_response.text}")

    related_artists_info = related_artists_response.json()

    # Fetch top tracks
    top_tracks_url = f"https://api.spotify.com/v1/artists/{artist_id}/top-tracks?market=US"
    top_tracks_response = requests.get(top_tracks_url, headers=headers)

    if top_tracks_response.status_code != 200:
        raise Exception(f"Error fetching top tracks: {top_tracks_response.status_code} - {top_tracks_response.text}")

    top_tracks_info = top_tracks_response.json()

    return {
        "artist_name": artist_info['name'],
        "genres": artist_info['genres'],
        "popularity": artist_info['popularity'],
        "followers": artist_info['followers']['total'],
        "related_artists": [related_artist['name'] for related_artist in related_artists_info['artists']],
        "top_tracks": [
            {
                "track_name": track['name'],
                "album_name": track['album']['name'],
                "track_popularity": track['popularity'],
                "track_duration_ms": track['duration_ms'],
                "explicit": track['explicit'],
                "danceability": track.get('danceability', None),
                "energy": track.get('energy', None),
                "valence": track.get('valence', None),
                "acousticness": track.get('acousticness', None)
            }
            for track in top_tracks_info['tracks']
        ]
    }


if __name__ == "__main__":
    # Replace with your Spotify API credentials
    CLIENT_ID = "bc1fd746a64f478f9eacda35f47d0235"
    CLIENT_SECRET = "a137a41705a94130be0d8d35ac779637"
    ARTIST_NAME = "Taylor Swift"  # Example artist name
    try:
        access_token = get_spotify_access_token(CLIENT_ID, CLIENT_SECRET)
        artist_info = get_artist_info(ARTIST_NAME, access_token)

        # Print artist information
        print(json.dumps(artist_info, indent=2))

        # Convert top tracks to DataFrame for better visualization
        top_tracks_df = pd.DataFrame(artist_info['top_tracks'])
        print(top_tracks_df)

    except Exception as e:
        print(f"An error occurred: {e}")

