from pathlib import Path
import numpy as np
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from IPython.display import clear_output, display
from ipywidgets import VBox, widgets


def generate_insurance_data(n_rows: int = 100, seed: int = 42) -> pd.DataFrame:
    rng = np.random.default_rng(seed)
    regions = ["North", "South", "East", "West"]
    policy_types = ["Health", "Auto", "Home", "Life"]
    years = list(range(2020, 2025))

    premiums = rng.uniform(500, 5000, n_rows).round(2)
    has_claim = rng.random(n_rows) > 0.3
    claim_ratios = rng.uniform(0, 1.5, n_rows)
    claims = np.where(has_claim, np.round(premiums * claim_ratios, 2), 0.0)

    return pd.DataFrame({
        "Policyholder": [f"Policyholder_{i}" for i in range(n_rows)],
        "Policy Type": rng.choice(policy_types, n_rows),
        "Premium": premiums,
        "Claim": claims,
        "Region": rng.choice(regions, n_rows),
        "Start Year": rng.choice(years, n_rows),
    })


def filter_data(df: pd.DataFrame, region: str, policy_type: str) -> pd.DataFrame:
    filtered = df.copy()
    if region != "All":
        filtered = filtered[filtered["Region"] == region]
    if policy_type != "All":
        filtered = filtered[filtered["Policy Type"] == policy_type]
    return filtered


def build_figures(filtered_data: pd.DataFrame) -> dict[str, go.Figure]:
    total_premium = filtered_data["Premium"].sum()
    total_claims = filtered_data["Claim"].sum()
    num_policies = len(filtered_data)

    fig_cards = go.Figure()
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=num_policies,
        title="Total Policies",
        domain={"x": [0, 0.32], "y": [0, 1]},
    ))
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=total_premium,
        number={"prefix": "$", "valueformat": ",.2f"},
        title="Total Premium",
        domain={"x": [0.34, 0.66], "y": [0, 1]},
    ))
    fig_cards.add_trace(go.Indicator(
        mode="number",
        value=total_claims,
        number={"prefix": "$", "valueformat": ",.2f"},
        title="Total Claims",
        domain={"x": [0.68, 1], "y": [0, 1]},
    ))
    fig_cards.update_layout(title="Summary Cards", height=240)

    avg_premium_by_region = (
        filtered_data.groupby("Region", as_index=False)["Premium"].mean()
    )
    fig_bar = px.bar(
        avg_premium_by_region,
        x="Region",
        y="Premium",
        title="Average Premium by Region",
        labels={"Premium": "Average Premium ($)"},
    )

    policy_type_dist = (
        filtered_data["Policy Type"]
        .value_counts()
        .rename_axis("Policy Type")
        .reset_index(name="Count")
    )
    fig_pie = px.pie(
        policy_type_dist,
        names="Policy Type",
        values="Count",
        title="Policy Type Distribution",
    )

    avg_premium_by_year = (
        filtered_data.groupby("Start Year", as_index=False)["Premium"].mean()
    )
    fig_line = px.line(
        avg_premium_by_year,
        x="Start Year",
        y="Premium",
        title="Average Premium Trend Over Years",
        labels={"Premium": "Average Premium ($)"},
    )

    fig_scatter = px.scatter(
        filtered_data,
        x="Premium",
        y="Claim",
        color="Region",
        size=filtered_data["Claim"].clip(lower=0),
        hover_data=["Policyholder"],
        title="Premium vs Claim Amount",
        labels={"Premium": "Premium ($)", "Claim": "Claim ($)"},
    )

    fig_box = px.box(
        filtered_data,
        x="Policy Type",
        y="Premium",
        color="Policy Type",
        title="Premium Distribution by Policy Type",
        labels={"Premium": "Premium ($)"},
    )

    figures = {
        "cards": fig_cards,
        "bar": fig_bar,
        "pie": fig_pie,
        "line": fig_line,
        "scatter": fig_scatter,
        "box": fig_box,
    }

    for fig in figures.values():
        fig.update_layout(
            template="plotly_white",
            margin=dict(t=60, b=60, l=60, r=40),
        )

    return figures


def export_figures_png(
    figures: dict[str, go.Figure],
    region: str,
    policy_type: str,
    export_dir: str = "assets",
) -> Path:
    out_path = Path(export_dir)
    out_path.mkdir(parents=True, exist_ok=True)

    safe_region = region.lower().replace(" ", "_")
    safe_policy = policy_type.lower().replace(" ", "_")

    for name, fig in figures.items():
        width = 1200
        height = 300 if name == "cards" else 650
        file_path = out_path / f"{name}_{safe_region}_{safe_policy}.png"
        fig.write_image(str(file_path), width=width, height=height, scale=2)

    return out_path


def render_dashboard(
    df: pd.DataFrame,
    region: str,
    policy_type: str,
    output_widget: widgets.Output,
    export_dir: str = "assets",
    show_in_browser: bool = False,
) -> None:
    filtered = filter_data(df, region, policy_type)
    with output_widget:
        clear_output(wait=True)
        if filtered.empty:
            print("No data available for the selected filters.")
            return

        figures = build_figures(filtered)
        out_path = export_figures_png(figures, region, policy_type, export_dir=export_dir)

        if show_in_browser:
            for fig in figures.values():
                fig.show()

        print(f"Saved PNGs to: {out_path.resolve()}")


def main(export_only: bool = True, show_in_browser: bool = False) -> None:
    df = generate_insurance_data(n_rows=100, seed=42)

    if export_only:
        output_area = widgets.Output()
        render_dashboard(
            df=df,
            region="All",
            policy_type="All",
            output_widget=output_area,
            export_dir="assets",
            show_in_browser=show_in_browser,
        )
        display(output_area)
        return

    region_options = ["All"] + sorted(df["Region"].unique().tolist())
    policy_options = ["All"] + sorted(df["Policy Type"].unique().tolist())

    region_dropdown = widgets.Dropdown(options=region_options, description="Region:")
    policy_type_dropdown = widgets.Dropdown(options=policy_options, description="Policy Type:")
    update_button = widgets.Button(description="Update Dashboard")
    output_area = widgets.Output()

    def on_button_click(_: widgets.Button) -> None:
        render_dashboard(
            df=df,
            region=region_dropdown.value,
            policy_type=policy_type_dropdown.value,
            output_widget=output_area,
            export_dir="assets",
            show_in_browser=show_in_browser,
        )

    update_button.on_click(on_button_click)
    display(VBox([region_dropdown, policy_type_dropdown, update_button, output_area]))
    render_dashboard(
        df=df,
        region="All",
        policy_type="All",
        output_widget=output_area,
        export_dir="assets",
        show_in_browser=show_in_browser,
    )


if __name__ == "__main__":
    main(export_only=True, show_in_browser=False)