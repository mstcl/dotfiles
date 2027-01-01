import pandas as pd

df = pd.read_csv("~/.local/share/cpu-stats-2027-01-01_14-07-51.csv")
print("Shape:", df.shape)
print(df.head())
print(df.tail())
print("\nSummary all rows:")
print(df.describe())

# Check load rows (e.g., pkg_watts > 60)
load_df = df[df["pkg_watts"] > 60]
print("\nLoad rows count:", len(load_df))
print(load_df.describe())
