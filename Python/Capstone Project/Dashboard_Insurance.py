
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from ipywidgets import widgets, VBox
from IPython.display import display
import numpy as np

# Generated insurance data
np.random.seed(42)  # For reproducibility
regions = ["North", "South", "East", "West"]
policy_types = ["Health", "Auto", "Home", "Life"]
years = list(range(2020, 2025))

# Generated premiums to use in claim calculation
premiums = np.random.uniform(500, 5000, 100).round(2)

data = {
    "Policyholder": [f"Policyholder_{i}" for i in range(100)],
    "Policy Type": [np.random.choice(policy_types) for _ in range(100)],
    "Premium": premiums,
    "Claim": [round(np.random.uniform(0, p * 1.5), 2) if np.random.random() > 0.3 else 0 for p in premiums],
    "Region": [np.random.choice(regions) for _ in range(100)],
    "Start Year": [np.random.choice(years) for _ in range(100)]
}


# Created DataFrame
data = pd.DataFrame(data)

# Function to filter data based on dropdown selections
def filter_data(region, policy_type):
    filtered_data = data.copy()
    if region != "All":
        filtered_data = filtered_data[filtered_data["Region"] == region]
    if policy_type != "All":
        filtered_data = filtered_data[filtered_data["Policy Type"] == policy_type]
    return filtered_data

# Function to create a dashboard
def create_dashboard(filtered_data, region=None, policy_type=None):
    if filtered_data.empty:
        print("No data available for the selected filters.")
        return

    # SUMMARY STATISTICS
    total_premium = filtered_data["Premium"].sum()
    total_claims = filtered_data["Claim"].sum()
    num_policies = len(filtered_data)

    fig_cards = go.Figure()
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=num_policies,
        title="Total Policies",
        domain={'x': [0, 0.33], 'y': [0, 1]}
    ))
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=total_premium,
        title="Total Premium ($)",
        domain={'x': [0.33, 0.66], 'y': [0, 1]}
    ))
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=total_claims,
        title="Total Claims ($)",
        domain={'x': [0.66, 1], 'y': [0, 1]}
    ))
    fig_cards.update_layout(title="Summary Cards", height=250)
    fig_cards.show()

    # Bar Chart: Average Premium by Region
    avg_premium_by_region = filtered_data.groupby("Region")["Premium"].mean().reset_index()
    fig_bar = px.bar(
        avg_premium_by_region,
        x="Region",
        y="Premium",
        title="Average Premium by Region",
        labels={"Premium": "Average Premium ($)"}
    )
    fig_bar.show()

    # Pie Chart: Distribution of Policy Types
    policy_type_dist = filtered_data["Policy Type"].value_counts().reset_index()
    policy_type_dist.columns = ["Policy Type", "Count"]
    fig_pie = px.pie(
        policy_type_dist,
        names="Policy Type",
        values="Count",
        title="Policy Type Distribution"
    )
    fig_pie.show()

    # Line Chart: Premium Trends Over Years
    avg_premium_by_year = filtered_data.groupby("Start Year")["Premium"].mean().reset_index()
    fig_line = px.line(
        avg_premium_by_year,
        x="Start Year",
        y="Premium",
        title="Average Premium Trend Over Years",
        labels={"Premium": "Average Premium ($)"}
    )
    fig_line.show()
    # Scatter Plot: Premium vs Claim Amount
    fig_scatter = px.scatter(
        filtered_data,
        x="Premium",
        y="Claim",
        color="Region",
        size="Claim",
        hover_data=["Policyholder"],
        title="Premium vs Claim Amount",
        labels={"Premium": "Premium ($)", "Claim": "Claim ($)"}
    )
    fig_scatter.show()

    # Box Plot: Distribution of Premiums by Policy Type
    fig_box = px.box(
        filtered_data,
        x="Policy Type",
        y="Premium",
        color="Policy Type",
        title="Premium Distribution by Policy Type",
        labels={"Premium": "Premium ($)"}
    )
    fig_box.show()

# Unique dropdown options for Region and Policy Type
regions = ["All"] + sorted(data["Region"].unique())
policy_types = ["All"] + sorted(data["Policy Type"].unique())

# Dropdown-based Slicers
region_dropdown = widgets.Dropdown(
    options=regions,
    description="Region:"
)

policy_type_dropdown = widgets.Dropdown(
    options=policy_types,
    description="Policy Type:"
)

# Button to update the dashboard
update_button = widgets.Button(description="Update Dashboard")

# Function to handle button click
def on_button_click(b):
    filtered_data = filter_data(
        region=region_dropdown.value,
        policy_type=policy_type_dropdown.value
    )
    create_dashboard(
        filtered_data,
        region=region_dropdown.value,
        policy_type=policy_type_dropdown.value
    )

update_button.on_click(on_button_click)

# Display dropdowns and button
display(VBox([region_dropdown, policy_type_dropdown, update_button]))

# Initial dashboard display
initial_filtered_data = filter_data("All", "All")
create_dashboard(initial_filtered_data, "All", "All")
