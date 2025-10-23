"""
This script scrapes the Apple Music website to extract information about the related artists of a given artist.
"""

import requests
from bs4 import BeautifulSoup
from typing import List, Dict, Any
import random
import time


def get_related_artists(artist_name: str) -> List[Dict[str, Any]]:
    """
    Scrapes Apple Music to get related artists for a given artist.

    Args:
        artist_name (str): The name of the artist to search for.

    Returns:
        List[Dict[str, Any]]: A list of dictionaries containing related artists' names and URLs.
    """
    search_url = f"https://music.apple.com/us/search?term={artist_name.replace(' ', '%20')}&entity=musicArtist"
    print(f"Fetching related artists for '{artist_name}' from Apple Music...\tURL: {search_url}")
    response = requests.get(search_url)
    response_content = response.content
    # with open("apple_music_tree.html", "r") as f:
        # response_content = f.read()

    if response.status_code != 200:
        raise Exception(f"Error fetching data from Apple Music: {response.status_code} - {response.text}")
    # save tree to a file for debugging
    # with open("apple_music_tree.html", "wb") as f:
        # f.write(response.content)

    # Parse the HTML content
    soup = BeautifulSoup(response_content, 'html.parser')
    search_results = []

    # Find the section containing related artists
    for artist in soup.select("div.text-container > div > span > h3"):
        artist_name = artist.get_text(strip=True)
        artist_url = artist.find_parent("a")["href"] if artist.find_parent("a") else None
        if artist_name and artist_url:
            search_results.append({
                "name": artist_name,
                "url": artist_url
            })
    # Debugging: print the related artists found
    print(f"Found {len(search_results)} related artists.")
    for artist in search_results:
        print(f"Artist: {artist['name']}, URL: {artist['url']}")
    # # sort search results by edit distance from the original artist name
    # search_results.sort(key=lambda x: edit_distance(artist_name.lower(), x['name'].lower()))
    # # Debugging: print the sorted related artists
    # print("Sorted related artists by edit distance:")
    # for artist in search_results:
    #     print(f"Artist: {artist['name']}, URL: {artist['url']}")

    # If no artists found, return an empty list
    if not search_results:
        return []

    print("Choosing the first artist to fetch similar artists...")

    # Wait for Gaussian distributed random time with a mean of 3 seconds and a standard deviation of 1 second
    wait_time = max(0, int(random.gauss(3, 1)))
    print(f"Waiting for {wait_time} seconds before fetching related artists...")
    time.sleep(wait_time)

    related_artists = []
    # Fetch the first related artist's page to ensure the URL is valid
    # response = requests.get(search_results[0]['url'])
    response = requests.get(search_results[0]['url'] + "/see-all?section=similar-artists")
    response_content = response.content

    if response.status_code != 200:
        raise Exception(f"Error fetching data from related artist URL: {response.status_code} - {response.text}")

    # Parse the related artist's for Similar Artists
    related_artist_soup = BeautifulSoup(response_content, 'html.parser')
    # similar_artists_section = related_artist_soup.css.select("div.text-container > div > span > h3")
    similar_artists_section = related_artist_soup.css.select("#scrollable-page > main > div > div > div > ul > li > div > a > div > div.text-container.svelte-f2g5g5 > div > span > h3")

    if not similar_artists_section:
        print("No similar artists section found.")
        return related_artists

    # Extract similar artists from the related artist's page
    for similar_artist in similar_artists_section:
        similar_artist_name = similar_artist.get_text(strip=True)
        similar_artist_url = similar_artist.find_parent("a")["href"] if similar_artist.find_parent("a") else None
        if similar_artist_name and similar_artist_url:
            related_artists.append({
                "name": similar_artist_name,
                "url": similar_artist_url
            })

    # Debugging: print the similar artists found
    print(f"Found {len(related_artists)} similar artists.")
    # for artist in related_artists:
    #     print(f"Similar Artist: {artist['name']}, URL: {artist['url']}")

    return related_artists


def edit_distance(s1: str, s2: str) -> int:
    """
    Computes the edit distance between two strings using the Levenshtein distance algorithm.

    Args:
        s1 (str): The first string.
        s2 (str): The second string.

    Returns:
        int: The edit distance between the two strings.
    """
    if len(s1) < len(s2):
        return edit_distance(s2, s1)

    if len(s2) == 0:
        return len(s1)

    previous_row = list(range(len(s2) + 1))
    for i, c1 in enumerate(s1):
        current_row = [i + 1]
        for j, c2 in enumerate(s2):
            insertions = previous_row[j + 1] + 1
            deletions = current_row[j] + 1
            substitutions = previous_row[j] + (c1 != c2)
            current_row.append(min(insertions, deletions, substitutions))
        previous_row = current_row

    return previous_row[-1]


# SELECTOR_2 = "#scrollable-page > main > div > div:nth-child(16) > div > div.svelte-1dd7dqt.shelf > section > div > ul > li > div > div > a > div > div.text-container.svelte-f2g5g5 > div > span > h3"
SELECTOR_3 = "#scrollable-page > main > div > div > div > ul > li:nth-child(13) > div > a > div > div.text-container.svelte-f2g5g5 > div > span > h3"

if __name__ == "__main__":
    artist_name = input("Enter the artist name: ")
    try:
        related_artists = get_related_artists(artist_name)
        # related_artists = get_related_artists("Taylor Swift")
        if related_artists:
            print(f"Related artists for '{artist_name}':")
            for artist in related_artists:
                print(f"- {artist['name']} ({artist['url']})")
        else:
            print(f"No related artists found for '{artist_name}'.")
    except Exception as e:
        print(f"An error occurred: {e}")

    # save the related artists to a csv file by the artist name
    import csv
    with open(f"{artist_name.replace(' ', '_')}_related_artists.csv", "w", newline='', encoding='utf-8') as csvfile:
        fieldnames = ['name', 'url']
        writer = csv.DictWriter(csvfile, fieldnames=fieldnames)

        writer.writeheader()
        for artist in related_artists:
            writer.writerow(artist)
