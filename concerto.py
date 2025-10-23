import pandas as pd
import scipy as sp
import numpy as np
import random

# Set random seed for reproducibility
np.random.seed(42)

# Sample data options
artists = [
    ("Taylor Swift", "Pop", "Synthpop"),
    ("Metallica", "Rock", "Heavy Metal"),
    ("Drake", "Hip-Hop", "Trap"),
    ("Beyoncé", "R&B", "Soul"),
    ("Billie Eilish", "Pop", "Indie Pop"),
    ("The Rolling Stones", "Rock", "Classic Rock"),
    ("Eminem", "Hip-Hop", "Rap"),
    ("Lizzo", "Pop", "Funk"),
    ("Adele", "Pop", "Soul"),
    ("Post Malone", "Hip-Hop", "Pop Rap")
]

days_of_week = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
age_ranges = ["14-24", "25-54", "55+"]
years = list(range(2015, 2025))

# Generate 300 rows of data
data = []
for _ in range(300):
    artist, genre, subgenre = random.choice(artists)
    day = random.choice(days_of_week)
    year = random.choice(years)
    age_range = random.choices(age_ranges, weights=[0.3, 0.5, 0.2])[0]
    attendees = int(np.random.normal(loc=5000, scale=1500))
    attendees = max(attendees, 100)  # Ensure no negative or zero
    gender_demo = round(np.random.beta(a=2, b=2), 2)  # Between 0 and 1, more central values

    # Sales based on general trends and attendee numbers
    base_multiplier = attendees / 1000
    hot_food_sales = round(np.random.normal(loc=12, scale=3) * base_multiplier, 2)
    water_sales = round(np.random.normal(loc=5, scale=2) * base_multiplier, 2)
    beer_sales = round(np.random.normal(loc=15, scale=5) * base_multiplier, 2)
    wine_sales = round(np.random.normal(loc=8, scale=3) * base_multiplier, 2)
    cider_sales = round(np.random.normal(loc=6, scale=2) * base_multiplier, 2)
    spirits_sales = round(np.random.normal(loc=10, scale=4) * base_multiplier, 2)

    data.append([
        artist, genre, subgenre, day, year, age_range, attendees, gender_demo,
        hot_food_sales, water_sales, beer_sales, wine_sales, cider_sales, spirits_sales
    ])

# Create DataFrame
df = pd.DataFrame(data, columns=[
    "Artist Name", "Genre", "Subgenre", "Day of Week", "Year", "Age Range",
    "Number of Attendees", "Gender Demographic", "Hot Food Sales", "Water Sales",
    "Beer Sales", "Wine Sales", "Cider Sales", "Spirits Sales"
])

print(df)

print(pd.get_dummies(df))
