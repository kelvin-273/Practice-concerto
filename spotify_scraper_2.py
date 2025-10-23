"""
# Spotify Scraper 2
# This script scrapes Spotify artist information, including details about the artist, related artists, and top tracks.
This will be achieved by requesting the html content of the Spotify artist page and parsing it using XPath.
"""

import requests
from lxml import html


def scrape_spotify_artist(artist_name: str) -> None:
    """
    Scrapes Spotify artist information including related artists and top tracks.

    Args:
        artist_name (str): The name of the artist to search for.
    """
    # Construct the URL for the artist's page
    url = f"https://open.spotify.com/artist/{artist_name.replace(' ', '-')}"

    # Send a GET request to the URL
    response = requests.get(url)

    if response.status_code != 200:
        raise Exception(f"Error fetching data from Spotify: {response.status_code} - {response.text}")

    # Parse the HTML content using lxml
    tree = html.fromstring(response.content)

    # Extract artist information using XPath
    try:
        artist_info = tree.xpath('/html/body/div[5]/div/div[2]/div[6]/div/div[2]/div[1]/div/main/section/div/div[2]/div[3]/section[4]/div[2]/div[1]/div[4]/div/a/p/span/span/text()')
        print(f"Artist Info: {artist_info}")
    except Exception as e:
        print(f"Error extracting artist info: {e}")


"/html/body/div[5]/div/div[2]/div[6]/div/div[2]/div[1]/div/main/section/div/div[2]/div[3]/section[4]/div[2]/div[1]/div[4]/div/a/p/span/span"

if __name__ == "__main__":
    artist_name = input("Enter the artist name: ")
    try:
        scrape_spotify_artist(artist_name)
    except Exception as e:
        print(f"An error occurred: {e}")
